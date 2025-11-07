genrule(
    # //work:get_foo
    name = "get_foo",
    outs = ["foo.json"],
    srcs = ["//data:config1.json"],
    cmd = "jq '.foo' $< > $@",
)
