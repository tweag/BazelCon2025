#!/bin/bash
set -eu -o pipefail
{JQ} -cr "$@" > {OUTPUT}
