# Root BUILD.bazel file for json.inc

load("@rules_pyo3//pyo3:defs.bzl", "pyo3_extension")
load("@rules_python//python:py_binary.bzl", "py_binary")

pyo3_extension(
    name = "action_lib",
    srcs = ["lib.rs"],
    deps = [
        "//proto:analysis_v2_prost",
        "@prost//:prost",
    ],
)

py_binary(
    name = "print_proto",
    srcs = ["print_proto.py"],
    main = "print_proto.py",
    deps = [
        ":action_lib",
        "@pip//rich",
        "@pip//click",
    ],
)
