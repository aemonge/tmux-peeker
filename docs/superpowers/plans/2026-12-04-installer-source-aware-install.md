Status: implemented 2026-12-04

# Installer: source-aware, version-honest install

## Goal

`install.sh` run from inside a clone must install the working tree, not the latest
GitHub release. Every install path must report the installed path and the version
the binary itself prints, and the `go install` path must stamp that version instead
of leaving `--version` at `dev`.

## Background

Root cause of the "still opaque" report: `./install.sh` from the clone ran
`go install …@latest`, which resolved to `v0.2.0` (pre-fix), installed it to
`GOBIN=~/.local/bin` with no `-ldflags`, and the tmux binding launched it. The
binary reported `dev`, indistinguishable from a dev build.

## Decisions

1. **Clone detection**: `BASH_SOURCE[0]` is non-empty and the script's directory
   holds a `go.mod` with `module github.com/aemonge/tmux-peeker`. Piped
   `curl | bash` has an empty `BASH_SOURCE` → release path unchanged.
2. **Source build needs Go**; without Go it falls through to the release path.
3. **Source build target = Go's bin dir** (`go env GOBIN`, else `GOPATH/bin`) — the
   same place `go install` lands, so a stale `go install` copy is overwritten in
   place. The existing `gobin` snippet becomes `go_bin_dir()` reused by both paths.
4. **Version sources**: source build → `source_version()`: `git -C "$dir" describe
   --tags --always --dirty`, kept only when it is a single clean token (`[A-Za-z0-9._-]`),
   otherwise `dev` — mirrors `tmux-peeker.tmux`'s `clone_version` so no stray
   output can reach the linker through `-X` (found during verification: the devbox
   git wrapper prints its denial to stdout). `go install` → `go list -m -f
   '{{.Version}}' module@latest`, then `go install -ldflags "-X main.version=<v>"
   cmd@<v>`; if resolution fails, plain `@latest` (unstamped) — never fatal.
5. **Report**: every path ends with `ok "$("<path>" --version) installed to <path>"`.
6. Prompts `[1/2]`, `[2/2]`, `setup_keybind`, and the bind line string are unchanged.

## Steps

1. `install.sh`
   - Add `SOURCE_DIR` (top-level, empty when piped), `in_source_checkout`,
     `go_bin_dir`, `install_from_source`, `report_installed`.
   - `install_binary`: first branch → `command -v go && in_source_checkout` →
     `install_from_source`. Go-install branch → stamp resolved version, report via
     `report_installed`, keep PATH warning. Release-download branch → `report_installed`.
2. `CHANGELOG.md` `[Unreleased]` → `### Fixed`: installer entry.
3. `README.md` standalone-installer paragraph: one sentence on in-clone behaviour.

## Verification

```sh
shellcheck install.sh tmux-peeker.tmux
go test ./...

# Source path (sandbox): builds the tree into a temp GOBIN. Version reads "dev"
# here only because the devbox git wrapper denies `git describe`; outside it is
# the tag/hash. HOME is temp so step [2/2] cannot touch the real tmux.conf.
tmp="$(mktemp -d)"; GOPATH="$(go env GOPATH)" GOBIN="$tmp/bin" HOME="$tmp/home" \
  PATH="$tmp/bin:$PATH" GOFLAGS=-buildvcs=false ./install.sh
"$tmp/bin/tmux-peeker" --version && grep -a -c 'bg=terminal' "$tmp/bin/tmux-peeker"

# Release path (sandbox): a copy without go.mod must still take go install, stamped.
mkdir -p "$tmp/rel" "$tmp/home2" "$tmp/bin2" && cp install.sh "$tmp/rel/"
GOPATH="$(go env GOPATH)" GOBIN="$tmp/bin2" HOME="$tmp/home2" PATH="$tmp/bin2:$PATH" \
  bash "$tmp/rel/install.sh"
"$tmp/bin2/tmux-peeker" --version    # expect: tmux-peeker v0.2.0
rm -rf "$tmp"
```

## Validation (A — release route)

Done means `main` is pushed, `v0.2.1` is released, and the README's remote
installer installs it. Network git and `~/.local/bin` are blocked in the devbox
sandbox, so the Human runs these outside it:

```sh
git push origin main
git tag v0.2.1 && git push origin v0.2.1   # release.yml publishes on v* tags
go list -m -f '{{.Version}}' github.com/aemonge/tmux-peeker@latest   # expect v0.2.1
curl -fsSL https://raw.githubusercontent.com/aemonge/tmux-peeker/main/install.sh | bash
tmux-peeker --version                        # expect tmux-peeker v0.2.1
```

Then `prefix + m` → transparent popup. After the push, the agent re-verifies the
piped path (`BASH_SOURCE` empty → `go install`, stamped) against the remote
script into temp dirs.

## Out of scope

- Makefile `-buildvcs=false` for devbox builds (declined).
- PATH shadow warning when another `tmux-peeker` precedes the installed one.
