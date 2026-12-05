Pod::Spec.new do |s|
  s.name             = 'flutter_sharp'
  s.version          = '0.1.0'
  s.summary          = 'High-performance Flutter image processing powered by sharp-rs and libvips.'
  s.description      = <<-DESC
    High-performance cross-platform Flutter image processing powered by sharp-rs and libvips,
    exposing a sharp-style fluent API via flutter_rust_bridge.
    Dynamically links libvips for LGPL-3.0-or-later compliance.
  DESC
  s.homepage         = 'https://github.com/alenpaulvarghese/sharp_dart'
  s.license          = { :file => '../../../LICENSE' }
  s.author           = { 'Alen Paul Varghese' => 'alenpaulvarghese@users.noreply.github.com' }

  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }

  s.script_phase = {
    :name => 'Build flutter_sharp Rust bridge and bundle dynamic libvips',
    :script => 'bash "${PODS_TARGET_SRCROOT}/build_rust_ios.sh"',
    :execution_position => :after_compile,
    :shell_path => '/bin/bash',
  }
end
