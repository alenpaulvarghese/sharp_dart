cmake_minimum_required(VERSION 3.10)
set(PROJECT_NAME "flutter_sharp")
project(${PROJECT_NAME} LANGUAGES C)

set(RUST_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../rust")
set(PREBUILT_TAG "v0.2.1")
set(PREBUILT_URL "https://github.com/alenpaulvarghese/sharp_dart/releases/download/${PREBUILT_TAG}/flutter_sharp-linux-x64.tar.gz")
set(PREBUILT_SHA256 "3dfbed5e779ad29fbf7147788e2802f23c8f8565641b92c226d5bfc9da42bd45")

if(EXISTS "${RUST_DIR}/Cargo.toml" AND NOT "$ENV{SHARP_USE_PREBUILT}" STREQUAL "1")
  if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(CARGO_PROFILE "debug")
    set(CARGO_FLAGS "")
  else()
    set(CARGO_PROFILE "release")
    set(CARGO_FLAGS "--release")
  endif()

  set(RUST_TARGET_DIR "${RUST_DIR}/target/${CARGO_PROFILE}")
  set(BRIDGE_LIB "${RUST_TARGET_DIR}/libflutter_sharp_bridge.so")

  add_custom_target(flutter_sharp_rust_build ALL
    COMMAND cargo build --manifest-path "${RUST_DIR}/Cargo.toml" ${CARGO_FLAGS}
    WORKING_DIRECTORY "${RUST_DIR}"
    COMMENT "Building flutter_sharp_bridge Rust library"
  )

  file(GLOB VIPS_LIBS "${RUST_TARGET_DIR}/libvips-cpp.so*")
  set(flutter_sharp_bundled_libraries
    "${BRIDGE_LIB}"
    ${VIPS_LIBS}
    PARENT_SCOPE
  )
else()
  set(PREBUILT_DIR "${CMAKE_CURRENT_BINARY_DIR}/flutter_sharp_prebuilt_${PREBUILT_TAG}")
  set(PREBUILT_ARCHIVE "${PREBUILT_DIR}/flutter_sharp-linux-x64.tar.gz")
  file(MAKE_DIRECTORY "${PREBUILT_DIR}")
  if(NOT EXISTS "${PREBUILT_ARCHIVE}")
    file(DOWNLOAD "${PREBUILT_URL}" "${PREBUILT_ARCHIVE}"
      EXPECTED_HASH "SHA256=${PREBUILT_SHA256}"
      STATUS DOWNLOAD_STATUS
    )
    list(GET DOWNLOAD_STATUS 0 STATUS_CODE)
    if(NOT STATUS_CODE EQUAL 0)
      message(FATAL_ERROR "Failed to download ${PREBUILT_URL}: ${DOWNLOAD_STATUS}")
    endif()
  endif()
  execute_process(
    COMMAND "${CMAKE_COMMAND}" -E tar xzf "${PREBUILT_ARCHIVE}"
    WORKING_DIRECTORY "${PREBUILT_DIR}"
    RESULT_VARIABLE TAR_RESULT
  )
  if(NOT TAR_RESULT EQUAL 0)
    message(FATAL_ERROR "Failed to extract ${PREBUILT_ARCHIVE}")
  endif()
  file(GLOB PREBUILT_LIBS "${PREBUILT_DIR}/*.so*")
  set(flutter_sharp_bundled_libraries
    ${PREBUILT_LIBS}
    PARENT_SCOPE
  )
endif()
