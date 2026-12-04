#!/usr/bin/env bash
set -euo pipefail

REPO="aemonge/tmux-peeker"
BINARY="tmux-peeker"
INSTALL_DIR="/usr/local/bin"

# Directory of this script when run as a file ("./install.sh"); empty when piped
# (`curl | bash` leaves BASH_SOURCE unset). Used to detect a source checkout.
SOURCE_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ]; then
    SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)" || SOURCE_DIR=""
fi
# Parse flags
for arg in "$@"; do
    case "$arg" in
        --help|-h)
            echo "Usage: install.sh"
            exit 0
            ;;
    esac
done

# --- Helpers ---

info()  { printf '\033[1;34m→\033[0m %s\n' "$*"; }
ok()    { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
skip()  { printf '\033[1;33m⊘\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m⚠\033[0m %s\n' "$*"; }
fail()  { printf '\033[1;31m✗\033[0m %s\n' "$*"; exit 1; }

ask() {
    local prompt="$1"
    local default="${2:-Y}"
    local yn
    if [ "$default" = "Y" ]; then
        printf '\033[1m%s\033[0m [Y/n] ' "$prompt"
    else
        printf '\033[1m%s\033[0m [y/N] ' "$prompt"
    fi
    read -r yn </dev/tty || yn=""
    yn="${yn:-$default}"
    case "$yn" in
        [Yy]*) return 0 ;;
        *) return 1 ;;
    esac
}

detect_platform() {
    local os arch
    os="$(uname -s | tr '[:upper:]' '[:lower:]')"
    arch="$(uname -m)"

    case "$os" in
        linux)  OS="linux" ;;
        darwin) OS="darwin" ;;
        *)      fail "Unsupported OS: $os" ;;
    esac

    case "$arch" in
        x86_64|amd64)   ARCH="amd64" ;;
        arm64|aarch64)  ARCH="arm64" ;;
        *)              fail "Unsupported architecture: $arch" ;;
    esac
}

latest_version() {
    curl -fsSL --max-time 15 "https://api.github.com/repos/${REPO}/releases/latest" \
        | grep '"tag_name"' \
        | head -1 \
        | sed -E 's/.*"([^"]+)".*/\1/'
}

# Where `go install` puts binaries. The source build targets the same directory
# so it replaces a previous `go install` copy in place.
go_bin_dir() {
    local gobin
    gobin="$(go env GOBIN)"
    [ -z "$gobin" ] && gobin="$(go env GOPATH)/bin"
    printf '%s\n' "$gobin"
}

# True when this script lives inside a clone of the repository.
in_source_checkout() {
    [ -n "$SOURCE_DIR" ] \
        && [ -f "${SOURCE_DIR}/go.mod" ] \
        && grep -q "^module github.com/${REPO}\$" "${SOURCE_DIR}/go.mod"
}

# Prints what the installed binary reports about itself, never an assumption.
report_installed() {
    local path="$1" version
    version="$("$path" --version 2>/dev/null || echo "${BINARY} unknown")"
    ok "${version} installed to ${path}"
}

# --- Steps ---

# The clone's version when `git describe` yields a single clean token, "dev"
# otherwise — mirrors tmux-peeker.tmux's clone_version so no stray output can
# reach the linker through -X.
source_version() {
    local v
    v="$(git -C "$SOURCE_DIR" describe --tags --always --dirty 2>/dev/null || true)"
    case "$v" in
        *[!A-Za-z0-9._-]*|"") echo dev ;;
        *) printf '%s\n' "$v" ;;
    esac
}

install_from_source() {
    local version target
    version="$(source_version)"
    target="$(go_bin_dir)/${BINARY}"
    info "Source checkout detected: building ${BINARY} ${version} from ${SOURCE_DIR} (working tree, not the latest release)"
    mkdir -p "$(dirname "$target")"
    (cd "$SOURCE_DIR" && go build -ldflags "-s -w -X main.version=${version}" \
        -o "$target" ./cmd/"${BINARY}")
    report_installed "$target"
}

install_binary() {
    info "Installing ${BINARY}..."

    # Inside a clone, install the working tree: `go install @latest` fetches the
    # latest release and would silently shadow unreleased local fixes.
    if command -v go &>/dev/null && in_source_checkout; then
        install_from_source
        return
    fi

    # Try go install first
    if command -v go &>/dev/null; then
        if ask "  Go detected. Use 'go install'?"; then
            local module="github.com/${REPO}" version gobin
            # Stamp the resolved release so `--version` never reports "dev".
            # GitHub's release is the source of truth: the Go proxy's @latest can
            # lag a fresh tag by minutes, while @<version> is served on demand.
            version="$(latest_version 2>/dev/null || true)"
            if [ -z "$version" ]; then
                version="$(go list -m -f '{{.Version}}' "${module}@latest" 2>/dev/null || true)"
            fi
            if [ -n "$version" ]; then
                go install -ldflags "-X main.version=${version}" "${module}/cmd/${BINARY}@${version}"
            else
                go install "${module}/cmd/${BINARY}@latest"
            fi
            gobin="$(go_bin_dir)"
            report_installed "${gobin}/${BINARY}"
            if ! command -v "${BINARY}" &>/dev/null; then
                # go install succeeded but the binary isn't on PATH.
                # This is common when GOPATH/bin (or GOBIN) is not in PATH.
                warn "${gobin} is not on your PATH"
                warn "  Add this to your shell config (e.g. ~/.zshrc or ~/.bashrc):"
                warn "  export PATH=\"${gobin}:\$PATH\""
            fi
            return
        fi
    fi

    # Fall back to GitHub Release download
    detect_platform
    local version
    version="$(latest_version)" || fail "Could not determine latest version"
    local name="${BINARY}_${version#v}_${OS}_${ARCH}"
    local url="https://github.com/${REPO}/releases/download/${version}/${name}.tar.gz"

    info "Downloading ${BINARY} ${version} (${OS}/${ARCH})..."
    local tmp
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT

    curl -fsSL "$url" -o "${tmp}/${name}.tar.gz" \
        || fail "Download failed. Check https://github.com/${REPO}/releases"
    tar -xzf "${tmp}/${name}.tar.gz" -C "$tmp"

    # Determine install path
    if [ -w "$INSTALL_DIR" ]; then
        install -m 755 "${tmp}/${BINARY}" "${INSTALL_DIR}/${BINARY}"
        report_installed "${INSTALL_DIR}/${BINARY}"
    else
        local local_bin="${HOME}/.local/bin"
        mkdir -p "$local_bin"
        install -m 755 "${tmp}/${BINARY}" "${local_bin}/${BINARY}"
        report_installed "${local_bin}/${BINARY}"
        if ! echo "$PATH" | grep -q "$local_bin"; then
            warn "Add ${local_bin} to your PATH"
        fi
    fi
}

is_oh_my_tmux() {
    # Hybrid detection mirroring tmux/popup.go's isOhMyTmux:
    #   A) symlink whose target lives under a `.tmux/` directory.
    #      Match both absolute (`/home/u/.tmux/.tmux.conf`) and relative
    #      (`.tmux/.tmux.conf`) targets — the upstream installer uses the
    #      latter via `ln -s .tmux/.tmux.conf ~/.tmux.conf`.
    #   B) first line is the oh-my-tmux heredoc signature `# : << 'EOF'`
    local conf="$1"
    [ -e "$conf" ] || return 1
    if [ -L "$conf" ]; then
        local target
        target="$(readlink "$conf")"
        case "$target" in
            */.tmux/*|.tmux/*) return 0 ;;
        esac
    fi
    local first
    first="$(head -n1 "$conf" 2>/dev/null || true)"
    [ "$first" = "# : << 'EOF'" ]
}

setup_keybind() {
    info "Setting up tmux keybinding..."
    if command -v "$BINARY" &>/dev/null; then
        "$BINARY" setup-keybind m
        ok "Keybinding added: prefix + m → tmux-peeker popup"
    else
        local conf=""
        local xdg="${XDG_CONFIG_HOME:-}"
        if [ -n "$xdg" ] && [ -f "${xdg}/tmux/tmux.conf" ]; then
            conf="${xdg}/tmux/tmux.conf"
        elif [ -f "${HOME}/.config/tmux/tmux.conf" ]; then
            conf="${HOME}/.config/tmux/tmux.conf"
        else
            conf="${HOME}/.tmux.conf"
        fi
        local line="bind-key m run-shell 'TMUX_PEEKER_ORIGIN_SESSION=#{q:session_name} \"tmux-peeker\" popup'"
        local marker='# tmux-peeker popup keybinding'

        # Route to .tmux.conf.local for oh-my-tmux users — the main conf gets
        # processed via `cut -c3- | sh`, and any non-`# `-prefixed line we add
        # there becomes invalid shell at reload time.
        if is_oh_my_tmux "$conf"; then
            local local_conf
            case "$conf" in
                */.tmux.conf) local_conf="${conf}.local" ;;
                */tmux.conf)  local_conf="$(dirname "$conf")/tmux.conf.local" ;;
                *)            local_conf="${conf}.local" ;;
            esac
            if [ -f "$local_conf" ] && grep -qF "$marker" "$local_conf"; then
                ok "Keybinding already exists in ${local_conf}"
            else
                local tagged="${line}  ${marker}"
                if [ -f "$local_conf" ] && grep -qF '# "$@"' "$local_conf"; then
                    # Insert before the sentinel line oh-my-tmux marks as off-limits.
                    awk -v ins="$tagged" '
                        /^# "\$@"[[:space:]]*$/ && !done { print ""; print ins; print ""; done=1 }
                        { print }
                    ' "$local_conf" > "${local_conf}.tmp" && mv "${local_conf}.tmp" "$local_conf"
                else
                    printf '\n%s\n' "$tagged" >> "$local_conf"
                fi
                ok "Detected oh-my-tmux. Keybinding added to ${local_conf}"
                if [ -n "${TMUX:-}" ]; then
                    tmux source-file "$local_conf" 2>/dev/null && ok "tmux config reloaded"
                fi
            fi
            return 0
        fi

        if [ -f "$conf" ] && grep -qF "$marker" "$conf"; then
            ok "Keybinding already exists in ${conf}"
        else
            printf '%s  %s\n' "$line" "$marker" >> "$conf"
            ok "Keybinding added to ${conf}"
            if [ -n "${TMUX:-}" ]; then
                tmux source-file "$conf" 2>/dev/null && ok "tmux config reloaded"
            fi
        fi
    fi
}

# --- Main ---

echo ""
echo "  ⚡ tmux-peeker installer"
echo ""

# Step 1: Install binary
if ask "[1/2] Install ${BINARY} binary?"; then
    install_binary
else
    skip "${BINARY} binary installation skipped"
fi
echo ""

# Step 2: tmux keybinding
if ask "[2/2] Configure tmux keybinding (prefix+m)?"; then
    setup_keybind
else
    skip "Keybinding setup skipped"
fi

echo ""
echo "  Done! Run 'tmux-peeker' in tmux to start."
echo ""
