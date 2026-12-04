cmake_minimum_required(VERSION 3.14)
set(PROJECT_NAME "flutter_sharp")
project(${PROJECT_NAME} LANGUAGES C)

set(RUST_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../rust")
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
  set(CARGO_PROFILE "debug")
  set(CARGO_FLAGS "")
else()
  set(CARGO_PROFILE "release")
  set(CARGO_FLAGS "--release")
endif()

set(RUST_TARGET_DIR "${RUST_DIR}/target/${CARGO_PROFILE}")
set(BRIDGE_LIB "${RUST_TARGET_DIR}/flutter_sharp_bridge.dll")
set(VIPS_LIB "${RUST_TARGET_DIR}/libvips-42.dll")

add_custom_target(flutter_sharp_rust_build ALL
  COMMAND cargo build --manifest-path "${RUST_DIR}/Cargo.toml" ${CARGO_FLAGS}
  WORKING_DIRECTORY "${RUST_DIR}"
  COMMENT "Building flutter_sharp_bridge Rust library"
)

set(flutter_sharp_bundled_libraries
  "${BRIDGE_LIB}"
  "${VIPS_LIB}"
  PARENT_SCOPE
)
