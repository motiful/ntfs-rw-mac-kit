#!/bin/zsh
set -u

print -r -- "Paragon NTFS cleanup"
print -r -- "This removes the commercial Paragon NTFS driver if it is installed."
print -r -- ""

if [[ -x "/Library/Application Support/Paragon Software/com.paragon-software.ntfs.uninstall" ]]; then
  print -r -- "Running Paragon's own uninstaller."
  sudo "/Library/Application Support/Paragon Software/com.paragon-software.ntfs.uninstall"
else
  print -r -- "Paragon uninstaller not found. Removing known leftovers where macOS allows it."
  sudo rm -rf \
    "/Applications/NTFS for Mac.app" \
    "/Library/Application Support/Paragon Software" \
    "/Library/Filesystems/ufsd_NTFS.fs" \
    "/Library/Extensions/ufsd_NTFS.kext" \
    "/Library/PreferencePanes/ParagonNTFS.prefPane" \
    "/Library/LaunchAgents/com.paragon-software.ntfs.notification-agent.plist" \
    "/Library/LaunchDaemons/com.paragon-software.ntfs.loader.plist" \
    "/Library/LaunchDaemons/com.paragon-software.ntfsd.plist" \
    "/usr/local/sbin/fsck_ufsd_NTFS" \
    "/usr/local/sbin/mount_ufsd_NTFS" \
    "/usr/local/sbin/newfs_ufsd_NTFS" 2>/dev/null || true
fi

if [[ -e "/Library/StagedExtensions/Library/Extensions/ufsd_NTFS.kext" ]]; then
  print -r -- ""
  print -r -- "Note: /Library/StagedExtensions/.../ufsd_NTFS.kext is still present."
  print -r -- "That path is protected by macOS. If it is not loaded, it is only a staged-extension cache."
fi

print -r -- ""
print -r -- "Loaded Paragon-related extensions:"
kextstat 2>/dev/null | grep -Ei 'paragon|ufsd|ntfs' || print -r -- "None found."

print -r -- ""
print -r -- "Press Enter to close..."
read -r reply
