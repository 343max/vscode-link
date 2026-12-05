#!/bin/sh

usage() {
    cat <<'EOF'
Usage: vscode-link [options] [directory]

Prints a link that opens a remote SSH window in VS Code, VSCodium or
another VS Code compatible editor.

Options:
  -c, --codium           use the vscodium:// protocol (VSCodium)
  -i, --insiders         use the vscode-insiders:// protocol
  -p, --protocol SCHEME  use a custom URL scheme
  -h, --help             show this help

Environment:
  VSCODELINK_PROTOCOL    default URL scheme (default: vscode)
  VSCODELINK_HOST        host name to connect to
                         (default: $SSH_CONNECTION, then hostname)
EOF
}

PROTOCOL="${VSCODELINK_PROTOCOL:-vscode}"
WORKSPACE_ARG=

while [ $# -gt 0 ]; do
    case "$1" in
        -c|--codium)
            PROTOCOL="vscodium"
            ;;
        -i|--insiders)
            PROTOCOL="vscode-insiders"
            ;;
        -p|--protocol)
            if [ $# -lt 2 ]; then
                echo "vscode-link: $1 requires an argument" >&2
                exit 2
            fi
            PROTOCOL="$2"
            shift
            ;;
        --protocol=*)
            PROTOCOL="${1#*=}"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            if [ $# -gt 0 ]; then
                WORKSPACE_ARG="$1"
            fi
            break
            ;;
        -*)
            echo "vscode-link: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            WORKSPACE_ARG="$1"
            ;;
    esac
    shift
done

WORKSPACE="$(cd "${WORKSPACE_ARG:-$PWD}" && pwd -P)" || exit 1

if [ -n "$VSCODELINK_HOST" ]; then
    LINK_HOST="$VSCODELINK_HOST"
elif [ -n "$SSH_CONNECTION" ]; then
    LINK_HOST="$(echo "$SSH_CONNECTION" | awk '{print $3}')"
else
    LINK_HOST="$(hostname)"
fi

URL="$PROTOCOL://vscode-remote/ssh-remote+$USER@$LINK_HOST$WORKSPACE?windowId=_blank"
ENCODED="$(printf '%s' "$URL" | base64 | tr -d '\n')"

# Report the URL with the Program Status Protocol (OSC 7501), so a terminal
# that understands it can open the link itself instead of waiting for a
# click. Terminals that don't know the sequence ignore it. The id keeps the
# report away from the root record, which belongs to whatever runs in the
# terminal.
printf '\033]7501;state=idle:id=vscode_link:app=vscode_link:msg=%s\033\\' "$ENCODED"

printf '\033]1337;SetUserVar=%s=%s\007' open_url "$ENCODED"
printf '\033]8;;%s\033\\%s\033]8;;\033\\\n' "$URL" "$URL"
