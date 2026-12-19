# sbx-maki-rust
Docker SBX Maki Rust

## Docker Hub Image

```bash
docker pull freecoderhub/sbx-maki-rust
```

## Docker SBX Agent Kit (`spec.yaml`)

```yaml
schemaVersion: "2"
kind: sandbox
name: sbx-maki-rust-agent
permissions:
  network:
    allow:
      - "*"
sandbox:
  image: "docker.io/freecoderhub/sbx-maki-rust:latest"
  entrypoint: ["maki", "--yolo"]
agentInstructions:
  content: |
    Inside Docker sandbox. `sudo` is passwordless for package installs.
setup:
  install:
    - description: "Update Installation"
      user: "0"
      command: |
        ( /usr/bin/apt-get update &&
          /usr/bin/apt-get upgrade -y &&
          ln -sf /usr/share/zoneinfo/Asia/Hong_Kong /etc/localtime &&
          echo "Asia/Hong_Kong" > /etc/timezone
        ) > /tmp/update_ubuntu.txt 2>&1
    - description: "Update Rust"
      user: "1000"
      command: /home/agent/.cargo/bin/rustup update > /tmp/update_rust.txt 2>&1
    - description: "Update Maki"
      user: "1000"
      command: /usr/bin/curl -fsSL https://maki.sh | sh > /tmp/update_maki.txt 2>&1
    - description: "Update sandbox persistence"
      user: "0"
      command: |
        cat << 'FEOF' >> /etc/sandbox-persistent.sh
        export PATH="HOME/.local:PATH"
        export PATH="HOME/.local/bin:PATH"
        export PATH="HOME/.cargo/bin:PATH"
        export NODE_PATH="/usr/local/lib/node_modules"
        export TZ="Asia/Hong_Kong"
        export CAMOFOX_PRESETS_FILE="\$HOME/camofox-geo-presets.json"
        export CAMOFOX_CLI_USER="sam"
        FEOF
```

## Docker SBX Launcher Scripts

### Linux / macOS (`run.sh`)

```sh
#!/bin/sh
set -eu

# Get the directory where this script lives
script_dir="(CDPATH= cd -- "(dirname -- "\$0")" && pwd)"

# Get the parent directory (equivalent to ..)
working_dir="(dirname -- "script_dir")"

sandbox_name="sbx-maki-rust-sandbox"

# Always remove the sandbox on exit (even on Ctrl+C or non-zero exit)
cleanup() {
    sbx rm --force "\$sandbox_name" >/dev/null 2>&1 || true
}
trap cleanup EXIT

# Run the sandbox command (sandbox kit as first positional arg, workspace second)
sbx run \
    --name "\$sandbox_name" \
    "\$script_dir" \
    "\$working_dir"
```

### Windows (`run.cmd`)

```bat
@echo off
set "script_dir=%~dp0"
for %%I in ("%~dp0..") do set "working_dir=%%~fI"
sbx run --name sbx-maki-rust-sandbox "%script_dir%" "%working_dir%"
sbx rm --force sbx-maki-rust-sandbox
```

