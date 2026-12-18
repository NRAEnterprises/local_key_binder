#!/bin/sh
set -e

if [ -n "${TERMUX_VERSION:-}" ] || [ -d /data/data/com.termux ]; then
    IS_TERMUX=1
    BIN_DIR="$PREFIX/bin"
else
    IS_TERMUX=0
    PREFIX="${PREFIX:-$HOME/.local}"
    BIN_DIR="$PREFIX/bin"
fi

if ! command -v ponyc >/dev/null 2>&1; then
    echo "FATAL: ponyc not found in PATH" >&2
    if [ "$IS_TERMUX" -eq 1 ]; then
        echo "  termux: pkg install ponyc" >&2
    else
        echo "  desktop: ponyup update ponyc release" >&2
    fi
    exit 1
fi

echo "Building local_key_binder..."
ponyc --bin-name gen_keys -o build .

install -d "$BIN_DIR"
install -m 0755 build/gen_keys "$BIN_DIR/gen_keys"

cat > "$BIN_DIR/gen_keys_agent" <<'WRAP'
#!/bin/sh
exec gen_keys agent "$@"
WRAP
chmod 0755 "$BIN_DIR/gen_keys_agent"

cat > "$BIN_DIR/gen_keys_dev" <<'WRAP'
#!/bin/sh
exec gen_keys dev "$@"
WRAP
chmod 0755 "$BIN_DIR/gen_keys_dev"

echo "Installed:"
echo "  $BIN_DIR/gen_keys"
echo "  $BIN_DIR/gen_keys_agent"
echo "  $BIN_DIR/gen_keys_dev"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        echo
        echo "NOTE: $BIN_DIR is not in your PATH."
        echo "  Add to ~/.zshrc or ~/.bashrc: export PATH=\"$BIN_DIR:\$PATH\""
        ;;
esac
