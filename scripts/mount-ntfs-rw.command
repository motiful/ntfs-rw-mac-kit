#!/bin/zsh
set -u

NTFS_3G="/usr/local/bin/ntfs-3g"

fail() {
  print -r -- "ERROR: $*" >&2
  print -r -- ""
  print -r -- "Press Enter to close..."
  read -r reply
  exit 1
}

[[ -x "$NTFS_3G" ]] || fail "ntfs-3g not found at $NTFS_3G. Run install.command first."

typeset -a ids names
while IFS= read -r id; do
  [[ -z "$id" ]] && continue
  info="$(diskutil info "$id" 2>/dev/null || true)"
  name="$(print -r -- "$info" | awk -F': *' '/Volume Name/ {print $2; exit}')"
  [[ -z "$name" ]] && name="$id"
  ids+=("$id")
  names+=("$name")
done < <(diskutil list external physical | awk '/Windows_NTFS/ {print $NF}')

[[ "${#ids[@]}" -gt 0 ]] || fail "No external NTFS partition was found."

print -r -- "NTFS volumes:"
for (( i=1; i<=${#ids[@]}; i++ )); do
  print -r -- "  $i. ${names[$i]} (${ids[$i]})"
done

choice=1
if [[ "${#ids[@]}" -gt 1 ]]; then
  print -r -- ""
  print -r -- "Choose a volume number:"
  read -r choice
fi

[[ "$choice" == <-> ]] || fail "Invalid choice."
(( choice >= 1 && choice <= ${#ids[@]} )) || fail "Invalid choice."

id="${ids[$choice]}"
name="${names[$choice]}"
info="$(diskutil info "$id" 2>/dev/null || true)"
device="$(print -r -- "$info" | awk -F': *' '/Device Node/ {print $2; exit}')"
current_mount="$(print -r -- "$info" | awk -F': *' '/Mount Point/ {print $2; exit}')"
safe_name="$(print -r -- "$name" | tr '/:' '__')"
mount_point="/Volumes/$safe_name"

[[ -n "$device" ]] || fail "Could not find device node for $id."

print -r -- ""
print -r -- "Preparing $name ($device)."

if mount | awk '{print $3}' | grep -qx "$mount_point"; then
  probe="$mount_point/.ntfs_rw_probe_$$"
  if touch "$probe" 2>/dev/null; then
    rm -f "$probe"
    print -r -- "$name is already mounted read-write at $mount_point."
    print -r -- "Press Enter to close..."
    read -r reply
    exit 0
  fi
fi

if [[ -n "$current_mount" && "$current_mount" != "Not mounted" ]]; then
  print -r -- "Unmounting existing read-only mount at $current_mount."
  diskutil unmount "$current_mount" || diskutil unmount force "$current_mount" || fail "Could not unmount $current_mount."
fi

print -r -- "Mounting read-write with ntfs-3g. macOS may ask for your password."
sudo mkdir -p "$mount_point" || fail "Could not create $mount_point."
sudo "$NTFS_3G" "$device" "$mount_point" -olocal -ovolname="$name"
rc="$?"

if [[ "$rc" -ne 0 ]]; then
  print -r -- ""
  print -r -- "ntfs-3g failed with exit code $rc."
  print -r -- "If the message mentions unsafe state, hibernation, dirty flag, or chkdsk, repair the disk on Windows first."
  fail "Mount failed."
fi

probe="$mount_point/.ntfs_rw_probe_$$"
if touch "$probe" 2>/dev/null; then
  rm -f "$probe"
  print -r -- ""
  print -r -- "Success: $name is writable at $mount_point."
else
  fail "$name mounted, but the write test failed."
fi

print -r -- ""
print -r -- "Press Enter to close..."
read -r reply
