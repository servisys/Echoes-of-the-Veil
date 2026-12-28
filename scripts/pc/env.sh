# The tools of the Windows PC that builds the game, for Git Bash. Everything
# lives in one folder and nothing is installed: see README.md beside this.
# usage: source env.sh TOOLS
tools="$(cd "${1:?tools folder}" && pwd)"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export VEIL_TOOLS="$tools"
export PATH="$here/bin:$PATH"
export APKSIGNER="$here/bin/apksigner"
# Python writes text as the scripts expect it: UTF-8, with Unix line ends.
export PYTHONUTF8=1 PYTHONPATH="$(cygpath -m "$here/python")"
export NODE_PATH="$(cygpath -m "$tools/node/node_modules")"
export PLAYWRIGHT_BROWSERS_PATH="$(cygpath -m "$tools/browsers")"
CHROMIUM="$(find "$tools/browsers" -name 'chrome-headless-shell.exe' -o -name 'headless_shell.exe' | head -1)"
[ -z "$CHROMIUM" ] || export CHROMIUM="$(cygpath -m "$CHROMIUM")"
