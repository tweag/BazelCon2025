load("//rules:jq.bzl", "jq_transform")

genrule(
    # //work:get_foo
    name = "get_foo",
    outs = ["foo.json"],
    srcs = ["//data:config1.json"],
    cmd = "jq '.foo' $< > $@",
)

jq_transform(
    # //work:extract_foo
    name = "extract_foo",
    srcs = [
        "//data:config1.json",
        "//data:config2.json",
    ],
    args = ["-Ss"],
    expression = "{ \"foos\" : .[].foo }",
)
