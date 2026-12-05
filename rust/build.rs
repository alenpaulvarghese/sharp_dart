use std::env;

fn main() {
    println!("cargo:rerun-if-changed=build.rs");

    let target_os = env::var("CARGO_CFG_TARGET_OS").unwrap_or_default();
    match target_os.as_str() {
        "macos" | "ios" => {
            // Allow libflutter_sharp_bridge.dylib to locate sibling libvips-cpp.*.dylib
            // in the same directory (e.g., Frameworks/ in an app bundle or target/debug/).
            println!("cargo:rustc-cdylib-link-arg=-Wl,-rpath,@loader_path");
            println!(
                "cargo:rustc-cdylib-link-arg=-Wl,-install_name,@rpath/libflutter_sharp_bridge.dylib"
            );
            // Reserve Mach-O header space so Dart Build Hooks' install_name_tool
            // can rewrite install names to long temporary bundle paths.
            println!("cargo:rustc-cdylib-link-arg=-Wl,-headerpad_max_install_names");
        }
        "linux" | "android" => {
            println!("cargo:rustc-cdylib-link-arg=-Wl,-rpath,$ORIGIN");
            println!("cargo:rustc-cdylib-link-arg=-Wl,-soname,libflutter_sharp_bridge.so");
        }
        _ => {}
    }
}
