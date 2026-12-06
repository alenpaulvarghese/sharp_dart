use std::collections::HashMap;
use std::io::Cursor;
use std::pin::Pin;
use std::sync::{Arc, LazyLock, Mutex, MutexGuard};
use std::task::{Context, Poll};
use std::time::{Duration, Instant};

use crate::frb_generated::StreamSink;
use flutter_rust_bridge::frb;
use sharp_rs::{
    Angle, BlendMode, Color, FailOn, Fit, Format, Gravity, Metadata, Overlay, Sharp, SharpError,
};
use tokio::task::AbortHandle;

enum TaskState {
    Running(AbortHandle),
    CancelledBeforeStart(Instant),
}

const MAX_PRE_START_CANCELS: usize = 256;
const PRE_START_CANCEL_TTL: Duration = Duration::from_secs(5);

static ACTIVE_TASKS: LazyLock<Mutex<HashMap<u64, TaskState>>> =
    LazyLock::new(|| Mutex::new(HashMap::new()));

fn lock_tasks() -> MutexGuard<'static, HashMap<u64, TaskState>> {
    ACTIVE_TASKS.lock().unwrap_or_else(|e| e.into_inner())
}

struct TaskGuard {
    task_id: u64,
    abort_handle: Option<AbortHandle>,
}

impl TaskGuard {
    fn disarm(&mut self) {
        self.abort_handle = None;
    }
}

impl Drop for TaskGuard {
    fn drop(&mut self) {
        if let Some(handle) = self.abort_handle.take() {
            handle.abort();
        }
        let mut map = lock_tasks();
        map.remove(&self.task_id);
        if map.capacity() > 128 && map.len() * 4 < map.capacity() {
            map.shrink_to_fit();
        }
    }
}

fn prune_stale_cancellations(map: &mut HashMap<u64, TaskState>) {
    map.retain(|_, state| match state {
        TaskState::Running(_) => true,
        TaskState::CancelledBeforeStart(at) => at.elapsed() < PRE_START_CANCEL_TTL,
    });

    // Hard cap pre-start cancellations so bursts cannot grow the map unboundedly.
    let pre_start_count = map
        .values()
        .filter(|s| matches!(s, TaskState::CancelledBeforeStart(_)))
        .count();
    if pre_start_count >= MAX_PRE_START_CANCELS {
        let mut pre_starts: Vec<(u64, Instant)> = map
            .iter()
            .filter_map(|(&id, s)| match s {
                TaskState::CancelledBeforeStart(at) => Some((id, *at)),
                TaskState::Running(_) => None,
            })
            .collect();
        pre_starts.sort_by_key(|&(_, at)| at);
        let to_remove = pre_start_count - (MAX_PRE_START_CANCELS / 2);
        for (id, _) in pre_starts.into_iter().take(to_remove) {
            map.remove(&id);
        }
    }

    if map.capacity() > 128 && map.len() * 4 < map.capacity() {
        map.shrink_to_fit();
    }
}

/// Checks and consumes any early cancellation recorded before a pipeline started.
fn check_early_cancel(task_id: Option<u64>) -> Result<(), SharpErrorDto> {
    let Some(id) = task_id else {
        return Ok(());
    };
    let mut map = lock_tasks();
    if matches!(map.get(&id), Some(TaskState::CancelledBeforeStart(_))) {
        map.remove(&id);
        return Err(SharpErrorDto::Cancelled);
    }
    Ok(())
}

#[derive(Clone, Debug)]
pub enum SharpInputDto {
    Bytes(Vec<u8>),
    File(String),
}

#[derive(Clone, Copy, Debug)]
pub enum FitDto {
    Cover,
    Contain,
    Fill,
    Inside,
    Outside,
}

impl From<FitDto> for Fit {
    fn from(value: FitDto) -> Self {
        match value {
            FitDto::Cover => Fit::Cover,
            FitDto::Contain => Fit::Contain,
            FitDto::Fill => Fit::Fill,
            FitDto::Inside => Fit::Inside,
            FitDto::Outside => Fit::Outside,
        }
    }
}

#[derive(Clone, Copy, Debug)]
pub enum FailOnDto {
    None,
    Truncated,
    Error,
    Warning,
}

impl From<FailOnDto> for FailOn {
    fn from(value: FailOnDto) -> Self {
        match value {
            FailOnDto::None => FailOn::None,
            FailOnDto::Truncated => FailOn::Truncated,
            FailOnDto::Error => FailOn::Error,
            FailOnDto::Warning => FailOn::Warning,
        }
    }
}

#[derive(Clone, Copy, Debug)]
pub enum AngleDto {
    D90,
    D180,
    D270,
}

impl From<AngleDto> for Angle {
    fn from(value: AngleDto) -> Self {
        match value {
            AngleDto::D90 => Angle::D90,
            AngleDto::D180 => Angle::D180,
            AngleDto::D270 => Angle::D270,
        }
    }
}

#[derive(Clone, Copy, Debug)]
pub enum FormatDto {
    Jpeg,
    Png,
    Webp,
    Avif,
    Gif,
}

impl From<FormatDto> for Format {
    fn from(value: FormatDto) -> Self {
        match value {
            FormatDto::Jpeg => Format::Jpeg,
            FormatDto::Png => Format::Png,
            FormatDto::Webp => Format::Webp,
            FormatDto::Avif => Format::Avif,
            FormatDto::Gif => Format::Gif,
        }
    }
}

#[derive(Clone, Copy, Debug)]
pub struct ColorDto {
    pub r: u8,
    pub g: u8,
    pub b: u8,
    pub a: u8,
}

impl From<ColorDto> for Color {
    fn from(c: ColorDto) -> Self {
        Color::rgba(c.r, c.g, c.b, c.a)
    }
}

#[derive(Clone, Copy, Debug)]
pub enum GravityDto {
    Center,
    North,
    Northeast,
    East,
    Southeast,
    South,
    Southwest,
    West,
    Northwest,
}

impl From<GravityDto> for Gravity {
    fn from(g: GravityDto) -> Self {
        match g {
            GravityDto::Center => Gravity::Center,
            GravityDto::North => Gravity::North,
            GravityDto::Northeast => Gravity::Northeast,
            GravityDto::East => Gravity::East,
            GravityDto::Southeast => Gravity::Southeast,
            GravityDto::South => Gravity::South,
            GravityDto::Southwest => Gravity::Southwest,
            GravityDto::West => Gravity::West,
            GravityDto::Northwest => Gravity::Northwest,
        }
    }
}

#[derive(Clone, Copy, Debug)]
pub enum BlendModeDto {
    Over,
    Clear,
    Source,
    In,
    Out,
    Atop,
    Dest,
    DestOver,
    DestIn,
    DestOut,
    DestAtop,
    Xor,
    Add,
    Saturate,
    Multiply,
    Screen,
    Overlay,
    Darken,
    Lighten,
    ColourDodge,
    ColourBurn,
    HardLight,
    SoftLight,
    Difference,
    Exclusion,
}

impl From<BlendModeDto> for BlendMode {
    fn from(m: BlendModeDto) -> Self {
        match m {
            BlendModeDto::Over => BlendMode::Over,
            BlendModeDto::Clear => BlendMode::Clear,
            BlendModeDto::Source => BlendMode::Source,
            BlendModeDto::In => BlendMode::In,
            BlendModeDto::Out => BlendMode::Out,
            BlendModeDto::Atop => BlendMode::Atop,
            BlendModeDto::Dest => BlendMode::Dest,
            BlendModeDto::DestOver => BlendMode::DestOver,
            BlendModeDto::DestIn => BlendMode::DestIn,
            BlendModeDto::DestOut => BlendMode::DestOut,
            BlendModeDto::DestAtop => BlendMode::DestAtop,
            BlendModeDto::Xor => BlendMode::Xor,
            BlendModeDto::Add => BlendMode::Add,
            BlendModeDto::Saturate => BlendMode::Saturate,
            BlendModeDto::Multiply => BlendMode::Multiply,
            BlendModeDto::Screen => BlendMode::Screen,
            BlendModeDto::Overlay => BlendMode::Overlay,
            BlendModeDto::Darken => BlendMode::Darken,
            BlendModeDto::Lighten => BlendMode::Lighten,
            BlendModeDto::ColourDodge => BlendMode::ColourDodge,
            BlendModeDto::ColourBurn => BlendMode::ColourBurn,
            BlendModeDto::HardLight => BlendMode::HardLight,
            BlendModeDto::SoftLight => BlendMode::SoftLight,
            BlendModeDto::Difference => BlendMode::Difference,
            BlendModeDto::Exclusion => BlendMode::Exclusion,
        }
    }
}

#[derive(Clone, Debug)]
pub struct OverlayDto {
    pub input: SharpInputDto,
    pub gravity: Option<GravityDto>,
    pub left: Option<i32>,
    pub top: Option<i32>,
    pub blend: Option<BlendModeDto>,
    pub opacity: Option<f32>,
}

impl From<OverlayDto> for Overlay {
    fn from(dto: OverlayDto) -> Self {
        let mut overlay = match dto.input {
            SharpInputDto::Bytes(bytes) => Overlay::from_bytes(bytes),
            SharpInputDto::File(path) => Overlay::from_path(path),
        };
        if let Some(g) = dto.gravity {
            overlay = overlay.gravity(g.into());
        }
        if let (Some(left), Some(top)) = (dto.left, dto.top) {
            overlay = overlay.position(left, top);
        }
        if let Some(blend) = dto.blend {
            overlay = overlay.blend(blend.into());
        }
        if let Some(opacity) = dto.opacity {
            overlay = overlay.opacity(opacity);
        }
        overlay
    }
}

#[derive(Clone, Debug)]
pub enum SharpOpDto {
    Resize { width: Option<u32>, height: Option<u32> },
    Extract {
        left: u32,
        top: u32,
        width: u32,
        height: u32,
    },
    Rotate { angle: AngleDto },
    RotateAngle { degrees: f64 },
    Flip,
    Flop,
    AutoOrient,
    Grayscale,
    Blur { sigma: f64 },
    Sharpen { sigma: f64 },
    Negate,
    Trim { threshold: f64 },
    Extend {
        top: u32,
        right: u32,
        bottom: u32,
        left: u32,
    },
    Flatten { background: ColorDto },
    Modulate {
        brightness: f64,
        saturation: f64,
        hue: f64,
    },
    Composite { overlay: OverlayDto },
}

#[derive(Clone, Debug)]
pub struct ExifEntryDto {
    pub tag: String,
    pub value: String,
}

#[derive(Clone, Debug)]
pub struct PipelineSpecDto {
    pub input: SharpInputDto,
    pub ops: Vec<SharpOpDto>,
    pub fit: Option<FitDto>,
    pub background: Option<ColorDto>,
    pub without_enlargement: bool,
    pub format: Option<FormatDto>,
    pub quality: Option<u8>,
    pub animated: bool,
    pub keep_metadata: bool,
    pub exif: Vec<ExifEntryDto>,
    pub limit_input_pixels: Option<u64>,
    pub limit_input_channels: Option<u32>,
    pub limit_output_pixels: Option<u64>,
    pub fail_on: Option<FailOnDto>,
    pub allow_svg: bool,
    pub timeout_ms: Option<u64>,
}

#[derive(Clone, Debug)]
pub struct MetadataDto {
    pub format: String,
    pub width: u32,
    pub height: u32,
    pub channels: u32,
    pub has_alpha: bool,
    pub orientation: Option<u8>,
    pub pages: u32,
}

impl From<Metadata> for MetadataDto {
    fn from(m: Metadata) -> Self {
        Self {
            format: m.format,
            width: m.width,
            height: m.height,
            channels: m.channels,
            has_alpha: m.has_alpha,
            orientation: m.orientation,
            pages: m.pages,
        }
    }
}

#[derive(Clone, Debug)]
pub enum SharpErrorDto {
    InvalidArgument { message: String },
    UnsupportedInput { format: String },
    Vips { operation: String, message: String },
    InputDimensionsTooLarge { width: u32, height: u32, limit: u32 },
    TooManyChannels { channels: u32, limit: u32 },
    OutputTooLarge { pixels: u64, limit: u64 },
    InputTooLarge { pixels: u64, limit: u64 },
    Io { path: String, message: String },
    Cancelled,
    TimedOut,
    Unknown { message: String },
}

impl From<SharpError> for SharpErrorDto {
    fn from(err: SharpError) -> Self {
        match err {
            SharpError::InvalidArgument(message) => SharpErrorDto::InvalidArgument { message },
            SharpError::UnsupportedInput { format } => SharpErrorDto::UnsupportedInput { format },
            SharpError::Vips { operation, message } => SharpErrorDto::Vips {
                operation: operation.to_string(),
                message,
            },
            SharpError::InputDimensionsTooLarge {
                width,
                height,
                limit,
            } => SharpErrorDto::InputDimensionsTooLarge {
                width,
                height,
                limit,
            },
            SharpError::TooManyChannels { channels, limit } => {
                SharpErrorDto::TooManyChannels { channels, limit }
            }
            SharpError::OutputTooLarge { pixels, limit } => {
                SharpErrorDto::OutputTooLarge { pixels, limit }
            }
            SharpError::InputTooLarge { pixels, limit } => {
                SharpErrorDto::InputTooLarge { pixels, limit }
            }
            SharpError::Io { path, source } => SharpErrorDto::Io {
                path: path.display().to_string(),
                message: source.to_string(),
            },
            SharpError::Cancelled => SharpErrorDto::Cancelled,
            SharpError::TimedOut => SharpErrorDto::TimedOut,
            other => SharpErrorDto::Unknown {
                message: other.to_string(),
            },
        }
    }
}

#[derive(Clone, Debug)]
pub enum SharpStreamEventDto {
    Chunk(Vec<u8>),
    Error(SharpErrorDto),
}

fn build_sharp(spec: PipelineSpecDto) -> Result<Sharp, SharpErrorDto> {
    let sharp = match &spec.input {
        SharpInputDto::Bytes(bytes) => Sharp::from_bytes(bytes.clone()),
        SharpInputDto::File(path) => Sharp::from_path(path),
    };
    apply_pipeline_spec(sharp, spec)
}

fn apply_pipeline_spec(mut sharp: Sharp, spec: PipelineSpecDto) -> Result<Sharp, SharpErrorDto> {

    for op in spec.ops {
        sharp = match op {
            SharpOpDto::Resize { width, height } => match (width, height) {
                (Some(w), Some(h)) => sharp.resize(w, h),
                (Some(w), None) => sharp.resize_width(w),
                (None, Some(h)) => sharp.resize_height(h),
                (None, None) => {
                    return Err(SharpErrorDto::InvalidArgument {
                        message: "resize requires at least one of width or height".to_string(),
                    });
                }
            },
            SharpOpDto::Extract {
                left,
                top,
                width,
                height,
            } => sharp.extract(left, top, width, height),
            SharpOpDto::Rotate { angle } => sharp.rotate(angle.into()),
            SharpOpDto::RotateAngle { degrees } => sharp.rotate_angle(degrees),
            SharpOpDto::Flip => sharp.flip(),
            SharpOpDto::Flop => sharp.flop(),
            SharpOpDto::AutoOrient => sharp.auto_orient(),
            SharpOpDto::Grayscale => sharp.grayscale(),
            SharpOpDto::Blur { sigma } => sharp.blur(sigma),
            SharpOpDto::Sharpen { sigma } => sharp.sharpen(sigma),
            SharpOpDto::Negate => sharp.negate(),
            SharpOpDto::Trim { threshold } => sharp.trim(threshold),
            SharpOpDto::Extend {
                top,
                right,
                bottom,
                left,
            } => sharp.extend(top, right, bottom, left),
            SharpOpDto::Flatten { background } => sharp.flatten(background.into()),
            SharpOpDto::Modulate {
                brightness,
                saturation,
                hue,
            } => sharp.modulate(brightness, saturation, hue),
            SharpOpDto::Composite { overlay } => sharp.composite(overlay.into()),
        };
    }

    if let Some(fit) = spec.fit {
        sharp = sharp.fit(fit.into());
    }
    if let Some(bg) = spec.background {
        sharp = sharp.background(bg.into());
    }
    if spec.without_enlargement {
        sharp = sharp.without_enlargement();
    }
    if let Some(format) = spec.format {
        sharp = sharp.format(format.into());
    }
    if let Some(quality) = spec.quality {
        sharp = sharp.quality(quality);
    }
    if spec.animated {
        sharp = sharp.animated();
    }
    if spec.keep_metadata {
        sharp = sharp.keep_metadata();
    }
    for entry in spec.exif {
        sharp = sharp.with_exif(entry.tag, entry.value);
    }
    if let Some(pixels) = spec.limit_input_pixels {
        sharp = sharp.limit_input_pixels(pixels);
    }
    if let Some(channels) = spec.limit_input_channels {
        sharp = sharp.limit_input_channels(channels);
    }
    if let Some(pixels) = spec.limit_output_pixels {
        sharp = sharp.limit_output_pixels(pixels);
    }
    if let Some(fail_on) = spec.fail_on {
        sharp = sharp.fail_on(fail_on.into());
    }
    if spec.allow_svg {
        sharp = sharp.allow_svg();
    }
    if let Some(ms) = spec.timeout_ms {
        sharp = sharp.timeout(Duration::from_millis(ms));
    }

    Ok(sharp)
}

async fn run_cancellable<T, F>(task_id: Option<u64>, fut: F) -> Result<T, SharpErrorDto>
where
    T: Send + 'static,
    F: std::future::Future<Output = sharp_rs::Result<T>> + Send + 'static,
{
    let Some(id) = task_id else {
        return fut.await.map_err(SharpErrorDto::from);
    };

    check_early_cancel(Some(id))?;

    let handle = tokio::spawn(fut);
    let abort_handle = handle.abort_handle();
    {
        let mut map = lock_tasks();
        if matches!(map.get(&id), Some(TaskState::CancelledBeforeStart(_))) {
            map.remove(&id);
            abort_handle.abort();
            return Err(SharpErrorDto::Cancelled);
        }
        map.insert(id, TaskState::Running(abort_handle.clone()));
    }
    let mut guard = TaskGuard {
        task_id: id,
        abort_handle: Some(abort_handle),
    };

    let result = match handle.await {
        Ok(res) => res.map_err(SharpErrorDto::from),
        Err(join_err) if join_err.is_cancelled() => Err(SharpErrorDto::Cancelled),
        Err(join_err) => Err(SharpErrorDto::Unknown {
            message: join_err.to_string(),
        }),
    };
    guard.disarm();
    result
}

#[frb(sync)]
pub fn set_max_pipelines(max_pipelines: u32) {
    sharp_rs::set_max_pipelines(max_pipelines as usize);
}

#[frb(sync)]
pub fn set_concurrency(concurrency: u32) {
    let _ = sharp_rs::set_concurrency(concurrency as usize);
}

#[frb(sync)]
pub fn cancel_task(task_id: u64) -> bool {
    let mut map = lock_tasks();
    match map.remove(&task_id) {
        Some(TaskState::Running(handle)) => {
            handle.abort();
            true
        }
        Some(TaskState::CancelledBeforeStart(at)) => {
            map.insert(task_id, TaskState::CancelledBeforeStart(at));
            true
        }
        None => {
            prune_stale_cancellations(&mut map);
            map.insert(task_id, TaskState::CancelledBeforeStart(Instant::now()));
            false
        }
    }
}

pub async fn execute_to_bytes(
    spec: PipelineSpecDto,
    task_id: Option<u64>,
) -> Result<Vec<u8>, SharpErrorDto> {
    check_early_cancel(task_id)?;
    let sharp = build_sharp(spec)?;
    run_cancellable(task_id, async move { sharp.to_vec_async().await }).await
}

pub async fn execute_to_file(
    spec: PipelineSpecDto,
    output_path: String,
    task_id: Option<u64>,
) -> Result<(), SharpErrorDto> {
    check_early_cancel(task_id)?;
    let sharp = build_sharp(spec)?;
    run_cancellable(
        task_id,
        async move { sharp.to_file_async(output_path).await },
    )
    .await
}

pub async fn execute_metadata(
    spec: PipelineSpecDto,
    task_id: Option<u64>,
) -> Result<MetadataDto, SharpErrorDto> {
    check_early_cancel(task_id)?;
    let sharp = build_sharp(spec)?;
    let meta = run_cancellable(task_id, async move { sharp.metadata_async().await }).await?;
    Ok(meta.into())
}

struct SinkWriter {
    sink: StreamSink<SharpStreamEventDto>,
}

impl tokio::io::AsyncWrite for SinkWriter {
    fn poll_write(
        self: Pin<&mut Self>,
        _cx: &mut Context<'_>,
        buf: &[u8],
    ) -> Poll<std::io::Result<usize>> {
        if buf.is_empty() {
            return Poll::Ready(Ok(0));
        }
        match self.sink.add(SharpStreamEventDto::Chunk(buf.to_vec())) {
            Ok(()) => Poll::Ready(Ok(buf.len())),
            Err(e) => Poll::Ready(Err(std::io::Error::new(
                std::io::ErrorKind::BrokenPipe,
                format!("{e:?}"),
            ))),
        }
    }

    fn poll_flush(self: Pin<&mut Self>, _cx: &mut Context<'_>) -> Poll<std::io::Result<()>> {
        Poll::Ready(Ok(()))
    }

    fn poll_shutdown(self: Pin<&mut Self>, _cx: &mut Context<'_>) -> Poll<std::io::Result<()>> {
        Poll::Ready(Ok(()))
    }
}

/// Streams encoded chunks and terminal errors through `sink` so FRB's
/// `unawaited(...)` wrapper never throws an unhandled Zone exception.
pub async fn execute_to_stream(
    spec: PipelineSpecDto,
    task_id: Option<u64>,
    sink: StreamSink<SharpStreamEventDto>,
) {
    if let Err(err) = check_early_cancel(task_id) {
        let _ = sink.add(SharpStreamEventDto::Error(err));
        return;
    }

    let sharp = match build_sharp(spec) {
        Ok(s) => s,
        Err(err) => {
            let _ = sink.add(SharpStreamEventDto::Error(err));
            return;
        }
    };

    let error_sink = sink.clone();
    let res = run_cancellable(task_id, async move {
        match sharp.to_async_writer(SinkWriter { sink }).await {
            Ok(()) => Ok(()),
            // Dart consumer closed/cancelled the stream early; treat as clean stop.
            Err(SharpError::StreamIo(io_err))
                if io_err.kind() == std::io::ErrorKind::BrokenPipe =>
            {
                Ok(())
            }
            Err(err) => Err(err),
        }
    })
    .await;

    if let Err(err) = res {
        let _ = error_sink.add(SharpStreamEventDto::Error(err));
    }
}

pub async fn execute_batch_to_bytes(
    input: SharpInputDto,
    variants: Vec<PipelineSpecDto>,
    task_id: Option<u64>,
) -> Result<Vec<Vec<u8>>, SharpErrorDto> {
    check_early_cancel(task_id)?;
    if variants.is_empty() {
        return Ok(Vec::new());
    }

    // Share input bytes via Arc<[u8]> + Cursor with zero extra copies.
    enum BatchInput {
        Bytes(Arc<[u8]>),
        File(String),
    }
    let shared_input = match input {
        SharpInputDto::Bytes(bytes) => BatchInput::Bytes(Arc::from(bytes)),
        SharpInputDto::File(path) => BatchInput::File(path),
    };

    let mut sharps = Vec::with_capacity(variants.len());
    for variant in variants {
        let base = match &shared_input {
            BatchInput::Bytes(arc_bytes) => Sharp::from_reader(Cursor::new(Arc::clone(arc_bytes))),
            BatchInput::File(path) => Sharp::from_path(path),
        };
        sharps.push(apply_pipeline_spec(base, variant)?);
    }

    run_cancellable(task_id, async move {
        let count = sharps.len();
        let mut join_set = tokio::task::JoinSet::new();
        for (idx, sharp) in sharps.into_iter().enumerate() {
            join_set.spawn(async move {
                let bytes = sharp.to_vec_async().await?;
                Ok::<(usize, Vec<u8>), SharpError>((idx, bytes))
            });
        }

        let mut results: Vec<Option<Vec<u8>>> = vec![None; count];
        while let Some(joined) = join_set.join_next().await {
            match joined {
                Ok(Ok((idx, bytes))) => results[idx] = Some(bytes),
                Ok(Err(err)) => {
                    join_set.abort_all();
                    return Err(err);
                }
                Err(join_err) if join_err.is_cancelled() => {
                    return Err(SharpError::Cancelled);
                }
                Err(join_err) => {
                    join_set.abort_all();
                    return Err(SharpError::TaskFailed(join_err.to_string()));
                }
            }
        }

        Ok(results
            .into_iter()
            .map(|item| item.unwrap_or_default())
            .collect())
    })
    .await
}
