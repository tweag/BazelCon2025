exports_files(
    ["config1.json", "config2.json"],
    visibility = ["//visibility:public"],
)

genrule(
    name = "config3",
    outs = ["config3.json"],
    cmd = "jq -Ss 'add' $(OUTS) > $@",
    srcs = [
        ":config1.json",
        ":config2.json",
    ],
    visibility = ["//visibility:public"],
)
