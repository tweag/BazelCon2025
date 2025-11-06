genrule(
    # //work:get_foo
    name = "get_foo",
    outs = ["foo.json"],
    srcs = ["//data:config3.json"],
    cmd = "jq '.foo' data/config3.json > $@",
)
