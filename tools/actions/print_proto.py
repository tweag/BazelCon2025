import os

import click
from rich import print
from tools.actions.action_lib import get_action_graph


@click.command()
@click.argument("target")
def main(target):
    os.chdir(os.environ["BUILD_WORKSPACE_DIRECTORY"])
    """Get action graph for the specified target."""
    print(get_action_graph(target))


if __name__ == "__main__":
    main()
