def _jq_transform_impl(name, srcs, expression, out = None, **kwargs):
    if not out:
        out = name

    native.genrule(
        name = name,
        srcs = srcs,
        outs = ["{}.json".format(out)],
        cmd = "{jq} '{expr}' $(SRCS) > $@".format(
            jq = "$(execpath @multitool//tools/jq)",
            expr = expression,
        ),
        tools = ["@multitool//tools/jq"],
        **kwargs
    )

_jq_transform_macro = macro(
    implementation = _jq_transform_impl,
    inherit_attrs = native.genrule,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".json"],
            mandatory = True,
        ),
        "out": attr.string(configurable = False),
        "expression": attr.string(mandatory = True),
        "outs": None,
        "cmd": None,
        "tools": None,
    },
)

# jq_transform = _jq_transform_impl
jq_transform = _jq_transform_macro
