#!/usr/bin/env bash

if exists kiri; then
  export PATH="$HOME/.kiri/bin:$PATH"

  target="/Applications/Kiri.app/Contents/Resources/bin/cli-plugins/docker-compose"
  link="$HOME/.docker/cli-plugins/docker-compose"

  if [[ (-L "$link" || ! -e "$link") &&
    "$(readlink "$link" 2>/dev/null)" != "$target" ]]; then
    ln -sfn "$target" "$link"
  fi
fi
