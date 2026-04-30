# OS dispatch helper; pass a darwin command and a linux command (strings).
[private]
run_by_os darwin_cmd linux_cmd:
    #!/usr/bin/env bash
    set -euo pipefail
    os="$(uname -s)"

    if [[ "$os" == "Darwin" ]]; then
      eval {{ darwin_cmd }}
    elif [[ "$os" == "Linux" ]]; then
      eval {{ linux_cmd }}
    else
      echo "Unsupported OS: $os" >&2
      exit 1
    fi
