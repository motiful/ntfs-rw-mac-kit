# Troubleshooting

## Mounty does not show the NTFS disk

Open Mounty first, then unplug and replug the NTFS disk. Mounty often detects
real disk insertion events more reliably than disks that were already mounted
before Mounty launched.

## Mounty says the volume cannot be unmounted

That message can mean two different things:

- Another app really is using the disk.
- Mounty successfully unmounted the macOS read-only NTFS mount, but `ntfs-3g`
  failed afterward and Mounty showed a generic error.

Run `scripts/check-status.command` to see the real state. If needed, run
`scripts/mount-ntfs-rw.command` to get clearer terminal output.

## `Resource busy`

The macOS read-only NTFS mount is still active. Eject the volume in Finder or
let `scripts/mount-ntfs-rw.command` unmount it before `ntfs-3g` runs.

## `unsafe state`, `hibernated`, `dirty`, or `chkdsk`

Repair the disk on Windows:

```powershell
chkdsk X: /f
powercfg /hibernate off
```

Replace `X:` with the drive letter Windows assigns to the NTFS disk. Then shut
Windows down fully before moving the disk back to macOS.

## The disk is writable but Disk Utility says it is not mounted

That is expected with FUSE-T. The raw NTFS partition can show as unmounted while
the writable FUSE-T view is mounted at `/Volumes/<name>`.

Check the real mount:

```bash
mount | grep fuse-t
```

## Paragon leftovers

If Paragon NTFS was installed before, run:

```bash
scripts/uninstall-paragon.command
```

macOS may keep a protected staged-extension cache under
`/Library/StagedExtensions`. If `kextstat`, `kmutil showloaded`, and
`systemextensionsctl list` do not show Paragon, that cache is not active.
