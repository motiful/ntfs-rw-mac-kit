<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/logo-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset=".github/logo-light.svg">
    <img alt="NTFS RW Mac Kit" src=".github/logo-light.svg" width="112">
  </picture>

  <h1>NTFS RW Mac Kit</h1>
  <p>Give family Macs a repeatable, free path to write NTFS external drives.</p>
</div>

<div align="center">

[![License: MIT][license-shield]][license-url]
[![macOS][macos-shield]][macos-url]
[![Homebrew][homebrew-shield]][homebrew-url]
[![FUSE-T][fuse-t-shield]][fuse-t-url]

</div>

<div align="center">
  <a href="#quick-start">Quick Start</a> &middot;
  <a href="#usage">Usage</a> &middot;
  <a href="docs/troubleshooting.md">Troubleshooting</a> &middot;
  <a href="#license">License</a>
</div>

---

## Why

macOS can read NTFS drives but normally cannot write to them. Paid drivers work,
but they add licenses, kernel-extension prompts, and confusion for non-technical
family members. This kit packages the community route that worked in practice:
FUSE-T, `ntfs-3g`, and Mounty.

Use this when you need to copy photos, videos, or archives from a Mac onto an
NTFS external drive without buying Paragon or reformatting the disk.

## Features

- Installs the free NTFS write stack: FUSE-T, `ntfs-3g`, and Mounty.
- Builds the FUSE-T-compatible `ntfs-3g` from the maintained community fork.
- Provides a double-click fallback mounter when Mounty UI state is confusing.
- Checks whether NTFS disks are actually writable instead of trusting app icons.
- Includes a Paragon cleanup helper for machines that tried the paid driver.
- Documents the real failure cases: busy mounts, Windows dirty flags, hibernation,
  and `chkdsk`.

## When To Use

| Situation | Use this kit? |
|---|---|
| You need occasional NTFS write access on macOS | Yes |
| You want a free alternative to Paragon/Tuxera | Yes |
| You can reformat the disk to exFAT | Prefer exFAT instead |
| The disk reports Windows hibernation or `chkdsk` errors | Repair on Windows first |
| You need enterprise-grade automatic fleet management | No |

## Quick Start

Download the release zip, unzip it, then double-click:

```text
scripts/install.command
```

After installation:

```text
1. Keep Mounty open in the menu bar.
2. Plug in the NTFS drive.
3. Click Mounty -> Re-mount <drive name>.
4. Enter your Mac password if prompted.
5. Copy files in Finder.
```

If Mounty does not behave, double-click:

```text
scripts/mount-ntfs-rw.command
```

## Install

### From Release

1. Download `ntfs-rw-mac-kit.zip` from the latest GitHub release.
2. Unzip it.
3. Double-click `scripts/install.command`.
4. Follow the terminal prompts.

### From Source

```bash
git clone https://github.com/motiful/ntfs-rw-mac-kit.git
cd ntfs-rw-mac-kit
chmod +x scripts/*.command scripts/*.sh
scripts/install.command
```

## Usage

### Normal Flow

Mounty is the friendly path:

```text
Open Mounty -> plug in NTFS disk -> Re-mount -> enter password -> use Finder
```

The successful writable mount may look like this:

```bash
fuse-t:/Elements on /Volumes/Elements (nfs)
```

That is normal. FUSE-T exposes a writable view even though Disk Utility may show
the raw NTFS partition as not mounted.

### Fallback Flow

If Mounty shows stale state or a vague error, run:

```text
scripts/mount-ntfs-rw.command
```

It lists external NTFS disks, unmounts the macOS read-only mount, and mounts the
selected disk read-write with `ntfs-3g`.

### Check Status

```text
scripts/check-status.command
```

This prints installed components, current NTFS/FUSE-T mounts, and a real write
test for mounted volumes.

## Prerequisites

| Requirement | Notes |
|---|---|
| macOS | Tested on macOS 26 with Apple Silicon |
| Homebrew | Installer can install it if missing |
| Xcode Command Line Tools | Required to build `ntfs-3g` |
| Admin password | Needed for FUSE-T package install and NTFS mounting |

## How It Works

The installer uses Homebrew to install FUSE-T and Mounty, then builds
`macos-fuse-t/ntfs-3g` so the NTFS driver links against `libfuse-t`. Mounty is
used as the menu-bar front end; the fallback script calls `ntfs-3g` directly.

```mermaid
flowchart LR
  A["NTFS external drive"] --> B["macOS read-only mount"]
  B --> C["Mounty or fallback script"]
  C --> D["ntfs-3g"]
  D --> E["FUSE-T writable mount"]
  E --> F["Finder copy / move"]
```

## Troubleshooting

Most problems are not mysterious once you inspect the real mount state. See
[Troubleshooting](docs/troubleshooting.md) for the common cases:

- Mounty does not list the disk.
- Mounty says the volume cannot be unmounted.
- `Resource busy`.
- Windows dirty flag, hibernation, or `chkdsk`.
- Paragon leftovers.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT - See [LICENSE](LICENSE).

## Acknowledgments

This kit wraps the work of the FUSE-T, NTFS-3G, and Mounty projects. It does not
replace them; it just makes the working path easier to repeat.

Crafted with [Readme Craft](https://github.com/motiful/readme-craft).

[license-shield]: https://img.shields.io/badge/license-MIT-green.svg
[license-url]: LICENSE
[macos-shield]: https://img.shields.io/badge/macOS-26%2B-blue.svg
[macos-url]: https://www.apple.com/macos/
[homebrew-shield]: https://img.shields.io/badge/Homebrew-required-orange.svg
[homebrew-url]: https://brew.sh/
[fuse-t-shield]: https://img.shields.io/badge/FUSE--T-supported-brightgreen.svg
[fuse-t-url]: https://www.fuse-t.org/
