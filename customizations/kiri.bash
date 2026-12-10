#!/usr/bin/env bash

if exists kiri; then
  export PATH="$HOME/.kiri/bin:$PATH"

  if [[ $OSTYPE == darwin* ]]; then
    target="/Applications/Kiri.app/Contents/Resources/bin/cli-plugins/docker-compose"
    link="$HOME/.docker/cli-plugins/docker-compose"

    if [[ (-L "$link" || ! -e "$link") &&
      "$(readlink "$link" 2>/dev/null)" != "$target" ]]; then
      ln -sfn "$target" "$link"
    fi

    # OpenSearch needs vm.max_map_count >= 262144 in Kiri's Linux VM.
    # Check the limit before starting the containers because it resets when the VM restarts.
    # Current there's no way to permanently set vm.max_map_count on Kiri
    a5() {
      if [[ $# -eq 2 && $1 == docker && $2 == up ]]; then
        local context
        context=$(command docker context show) || return

        if [[ $context == kiri ]]; then
          command docker --context kiri run --rm --privileged \
            --entrypoint /bin/sh busybox:1.37-glibc -ec '
               current=$(sysctl -n vm.max_map_count)
               if [ "$current" -lt 262144 ]; then
                 sysctl -w vm.max_map_count=262144 >/dev/null
               fi
             ' || return
        fi
      fi

      command a5 "$@"
    }
  fi
fi
