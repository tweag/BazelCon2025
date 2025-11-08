load("@rules_rust_prost//:defs.bzl", "rust_prost_library")

proto_library(
    name = "stardoc_output_proto",
    srcs = ["stardoc_output.proto"],
)

proto_library(
    name = "build_proto",
    srcs = ["build.proto"],
    deps = [":stardoc_output_proto"],
)

proto_library(
    name = "analysis_v2",
    srcs = ["analysis_v2.proto"],
    deps = [":build_proto"],
)

rust_prost_library(
    name = "analysis_v2_prost",
    proto = ":analysis_v2",
    visibility = ["//visibility:public"],
)
