#!/bin/zsh
set -u

print_section() {
  print -r -- ""
  print -r -- "== $* =="
}

print_section "Installed Components"
if command -v brew >/dev/null 2>&1; then
  print -r -- "Homebrew: $(brew --version | head -n 1)"
else
  print -r -- "Homebrew: missing"
fi

if pkgutil --pkgs | grep -q "org.fuse-t"; then
  print -r -- "FUSE-T: installed"
  pkgutil --pkgs | grep "org.fuse-t" | sed 's/^/  - /'
else
  print -r -- "FUSE-T: missing"
fi

if [[ -x /usr/local/bin/ntfs-3g ]]; then
  print -r -- "ntfs-3g: $(/usr/local/bin/ntfs-3g --version | head -n 1)"
  if otool -L /usr/local/bin/ntfs-3g 2>/dev/null | grep -q "libfuse-t"; then
    print -r -- "ntfs-3g link: FUSE-T"
  else
    print -r -- "ntfs-3g link: not FUSE-T"
  fi
else
  print -r -- "ntfs-3g: missing"
fi

if [[ -d /Applications/Mounty.app ]]; then
  print -r -- "Mounty: installed"
  pgrep -x Mounty >/dev/null && print -r -- "Mounty process: running" || print -r -- "Mounty process: not running"
else
  print -r -- "Mounty: missing"
fi

print_section "Current Mounts"
mount | grep -E 'ntfs|fuse-t|Elements|NO NAME' || print -r -- "No NTFS/FUSE-T mounts found."

print_section "External NTFS Partitions"
diskutil list external physical | awk '/Windows_NTFS/ {print "  " $0}' || true

print_section "Writable Check"
found=0
while IFS= read -r mount_point; do
  [[ -z "$mount_point" ]] && continue
  found=1
  probe="$mount_point/.ntfs_rw_probe_$$"
  if touch "$probe" 2>/dev/null; then
    rm -f "$probe"
    print -r -- "Writable: $mount_point"
  else
    print -r -- "Read-only or blocked: $mount_point"
  fi
done < <(mount | awk '/fuse-t:/ {print $3} / ntfs, / {print $3}')

[[ "$found" -eq 0 ]] && print -r -- "No mounted NTFS/FUSE-T volume to test."

print -r -- ""
print -r -- "Press Enter to close..."
read -r reply
