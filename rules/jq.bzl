def _jq_transform_impl(ctx):
    output = ctx.outputs.out
    if not output:
        output = ctx.actions.declare_file(ctx.label.name + ".json")

    wrapper_script = ctx.actions.declare_file(ctx.label.name + "_jq_wrapper.sh")

    ctx.actions.expand_template(
        output = wrapper_script,
        template = ctx.file._jq_wrapper_template,
        substitutions = {
            "{JQ}": ctx.executable._jq.path,
            "{OUTPUT}": output.path,
        },
        is_executable = True,
    )

    all_json_inputs = ctx.actions.declare_file(ctx.label.name + "_all_inputs.json")
    cat_args = ctx.actions.args()
    cat_args.add_all(ctx.files.srcs)
    ctx.actions.run_shell(
        inputs = ctx.files.srcs,
        outputs = [all_json_inputs],
        arguments = [cat_args],
        command = 'cat "$@" > "${OUTPUT_FILE}"',
        env = {
            "OUTPUT_FILE": all_json_inputs.path,
        },
        mnemonic = "ConcatenateJsonInputs",
    )

    jq_args = ctx.actions.args()
    jq_args.add_all(ctx.attr.args)
    jq_args.add(ctx.attr.expression)
    jq_args.add(all_json_inputs)
    ctx.actions.run(
        inputs = [all_json_inputs],
        outputs = [output],
        arguments = [jq_args],
        executable = wrapper_script,
        mnemonic = "JQTransform",
        tools = [ctx.executable._jq],
    )

    return [DefaultInfo(
        files = depset([output]),
        runfiles = ctx.runfiles([output]),
    )]

jq_transform = rule(
    implementation = _jq_transform_impl,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".json"],
            mandatory = True,
        ),
        "args": attr.string_list(),
        "out": attr.output(),
        "expression": attr.string(mandatory = True),
        "_jq": attr.label(
            default = "@multitool//tools/jq",
            executable = True,
            cfg = "host",
        ),
        "_jq_wrapper_template": attr.label(
            default = "//rules:jq_wrapper.sh.tpl",
            allow_single_file = True,
        ),
    },
)

def _jq_test_impl(ctx):
    wrapper_test_script = ctx.actions.declare_file(ctx.label.name + "_jq_test_wrapper.sh")
    ctx.actions.write(
        output = wrapper_test_script,
        content = """#!/bin/bash
set -eu -o pipefail
jq -e '{expression}' {input_files}
        """.format(
            input_files = " ".join([f.short_path for f in ctx.files.srcs]),
            expression = ctx.attr.expression,
        ),
        is_executable = True,
    )

    return [
        DefaultInfo(
            executable = wrapper_test_script,
            runfiles = ctx.runfiles(collect_default = True),
        ),
    ]

jq_test = rule(
    implementation = _jq_test_impl,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".json"],
            mandatory = True,
        ),
        "expression": attr.string(
            mandatory = True,
        ),
    },
    test = True,
)
