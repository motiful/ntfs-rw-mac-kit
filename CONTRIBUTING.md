# Contributing

Thanks for improving NTFS RW Mac Kit.

## Local Checks

```bash
zsh -n scripts/*.command scripts/*.sh
shellcheck scripts/*.command scripts/*.sh
```

`shellcheck` is optional because these scripts target zsh and macOS-specific
tools. Treat shellcheck findings as useful review hints, not an absolute gate.

## Pull Requests

1. Keep scripts double-click friendly.
2. Preserve clear Chinese/English user-facing output where possible.
3. Do not add paid driver dependencies.
4. Do not bypass macOS security protections.
5. Explain any command that writes to `/usr/local`, `/Library`, or `/Volumes`.

## Safety

This project should never force-write a hibernated or unsafe NTFS volume. If
`ntfs-3g` reports dirty state, hibernation, or `chkdsk`, surface that message
and ask the user to repair the disk on Windows.
