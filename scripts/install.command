#!/bin/zsh
set -euo pipefail

PROJECT_NAME="NTFS RW Mac Kit"
NTFS3G_REPO="https://github.com/macos-fuse-t/ntfs-3g.git"
BUILD_DIR="${TMPDIR:-/tmp}/ntfs-3g-fuse-t-build"

say() {
  print -r -- ""
  print -r -- "==> $*"
}

warn() {
  print -r -- ""
  print -r -- "!! $*"
}

fail() {
  print -r -- ""
  print -r -- "ERROR: $*" >&2
  print -r -- "Press Enter to close..."
  read -r reply
  exit 1
}

require_macos() {
  [[ "$(uname -s)" == "Darwin" ]] || fail "This installer only supports macOS."
}

ensure_brew() {
  if command -v brew >/dev/null 2>&1; then
    say "Homebrew found: $(brew --version | head -n 1)"
    return
  fi

  warn "Homebrew is required and was not found."
  print -r -- "Install Homebrew now? This uses the official Homebrew installer. [y/N]"
  read -r answer
  if [[ "$answer" != [yY] ]]; then
    fail "Homebrew is required. Install it from https://brew.sh/ and run this again."
  fi

  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  command -v brew >/dev/null 2>&1 || fail "Homebrew installed, but brew is not on PATH. Open a new Terminal and run this installer again."
}

ensure_xcode_tools() {
  if xcode-select -p >/dev/null 2>&1; then
    say "Xcode Command Line Tools found."
    return
  fi

  warn "Xcode Command Line Tools are required to build ntfs-3g."
  print -r -- "macOS will open the installer. After it finishes, run this installer again."
  xcode-select --install || true
  fail "Waiting for Xcode Command Line Tools installation."
}

warn_about_paragon() {
  local found=0
  for path in \
    "/Applications/NTFS for Mac.app" \
    "/Library/Extensions/ufsd_NTFS.kext" \
    "/Library/Filesystems/ufsd_NTFS.fs" \
    "/Library/PreferencePanes/ParagonNTFS.prefPane"; do
    [[ -e "$path" ]] && found=1
  done

  if [[ "$found" -eq 1 ]]; then
    warn "Paragon NTFS files were detected."
    print -r -- "Commercial NTFS drivers can conflict with Mounty/ntfs-3g."
    print -r -- "Run scripts/uninstall-paragon.command after this installer, or uninstall Paragon manually."
  fi
}

install_fuse_t() {
  say "Installing FUSE-T."
  brew install --cask fuse-t

  if ! pkgutil --pkgs | grep -q "org.fuse-t"; then
    warn "Homebrew downloaded FUSE-T, but the system package may not be installed yet."
    local pkg
    pkg="$(find "$(brew --prefix)/Caskroom/fuse-t" -name 'fuse-t-macos-installer-*.pkg' | sort | tail -n 1)"
    [[ -n "$pkg" ]] || fail "Could not find the FUSE-T package."
    sudo /usr/sbin/installer -pkg "$pkg" -target /
  fi

  pkgutil --pkgs | grep -q "org.fuse-t" || fail "FUSE-T package receipts were not found after installation."
}

install_build_deps() {
  say "Installing build dependencies."
  brew install git automake autoconf libtool libgcrypt pkg-config gnutls
}

ntfs3g_is_ready() {
  [[ -x /usr/local/bin/ntfs-3g ]] || return 1
  otool -L /usr/local/bin/ntfs-3g 2>/dev/null | grep -q "libfuse-t" || return 1
}

build_ntfs3g() {
  if ntfs3g_is_ready; then
    say "ntfs-3g is already installed and linked to FUSE-T."
    /usr/local/bin/ntfs-3g --version | head -n 1 || true
    return
  fi

  say "Building ntfs-3g for FUSE-T."
  rm -rf "$BUILD_DIR"
  git clone "$NTFS3G_REPO" "$BUILD_DIR"

  cd "$BUILD_DIR"
  export CPPFLAGS="-I/usr/local/include/fuse"
  export LDFLAGS="-L/usr/local/lib -lfuse-t -Wl,-rpath,/usr/local/lib"
  export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:$(brew --prefix)/lib/pkgconfig"

  ./autogen.sh
  ./configure \
    --prefix=/usr/local \
    --exec-prefix=/usr/local \
    --with-fuse=external \
    --sbindir=/usr/local/bin \
    --bindir=/usr/local/bin
  make -j"$(sysctl -n hw.ncpu)"
  sudo make install

  ntfs3g_is_ready || fail "ntfs-3g installed, but it is not linked to FUSE-T."
  /usr/local/bin/ntfs-3g --version | head -n 1 || true
}

install_mounty() {
  say "Installing Mounty."
  brew install --cask mounty
  defaults write com.cu4uc.mounty shouldStartAtLogin -bool true
  defaults write com.cu4uc.mounty showDisclaimer -bool false
  open -a Mounty || true
}

main() {
  print -r -- "$PROJECT_NAME"
  print -r -- "Free NTFS write support for macOS using FUSE-T + ntfs-3g + Mounty."

  require_macos
  ensure_brew
  ensure_xcode_tools
  warn_about_paragon
  install_fuse_t
  install_build_deps
  build_ntfs3g
  install_mounty

  say "Done."
  print -r -- "How to use:"
  print -r -- "1. Keep Mounty open in the menu bar."
  print -r -- "2. Plug in an NTFS disk."
  print -r -- "3. Click Mounty -> Re-mount <disk name>."
  print -r -- "4. Enter your Mac password if prompted."
  print -r -- ""
  print -r -- "If Mounty looks confused, run scripts/mount-ntfs-rw.command."
  print -r -- ""
  print -r -- "Press Enter to close..."
  read -r reply
}

main "$@"
