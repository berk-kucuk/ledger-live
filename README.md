# ledger-live

[Ledger Live](https://www.ledger.com/ledger-live), the desktop companion app
for Ledger hardware wallets, packaged for the `[mazelinux]` repository.

The package repackages the official AppImage unchanged. `prepare()` extracts
it, points the `.desktop` entry at the installed binary and removes the
AppImage's self-updater (`app-update.yml`), so updates arrive through pacman
instead. The app is installed to `/opt/ledger-live` and started with
`ledger-live-desktop`.

| | |
|---|---|
| Upstream | <https://github.com/LedgerHQ/ledger-live> |
| Source | `https://download.live.ledger.com/ledger-live-desktop-<version>-linux-x86_64.AppImage` |
| Checksum | SHA-512, matching Ledger's published [signatures](https://www.ledger.com/ledger-live/lld-signatures) and `latest-linux.yml` |

The AppImage is downloaded straight from Ledger and verified against the
SHA-512 in the `PKGBUILD`; nothing else is added to it. You can check this by
reading the `PKGBUILD` or by rebuilding the package yourself (see below).

The device is only detected over USB when the Ledger udev rules are installed,
which is why the package depends on `ledger-udev`.

> This is an unofficial package. It is not affiliated with or endorsed by
> Ledger SAS.

## Installation

### From the Maze repository

**On Maze Linux** the repository is already configured:

```bash
sudo pacman -S ledger-live
```

**On Arch Linux and Arch-based distributions**, add the repository once:

1. Import and trust the Maze signing key:

   ```bash
   curl -O https://mazerepo.berkkucukk.com.tr/packages/mazelinux.gpg
   gpg --show-keys --with-fingerprint mazelinux.gpg
   sudo pacman-key --add mazelinux.gpg
   sudo pacman-key --lsign-key 7C4D515A6B930CB04794CEF6147C8159B3E2EE5F
   ```

   The fingerprint `gpg` prints must be `7C4D 515A 6B93 0CB0 4794  CEF6 147C 8159 B3E2 EE5F`.

2. Add the repository to the end of `/etc/pacman.conf`:

   ```ini
   [mazelinux]
   SigLevel = Required DatabaseOptional
   Server = https://mazerepo.berkkucukk.com.tr/packages
   ```

3. Sync and install:

   ```bash
   sudo pacman -Syu ledger-live
   ```

Optionally install `mazelinux-keyring` as well; it keeps the signing key up to date through pacman.

Remove with `sudo pacman -Rns ledger-live`.

### Build from source

```bash
sudo pacman -S --needed base-devel git
git clone https://github.com/berk-kucuk/ledger-live.git
cd ledger-live
makepkg -si
```

`ledger-udev` has to be installable (from `[mazelinux]` or the AUR) for
`makepkg -si` to resolve dependencies.

## Updating

New releases are tracked with [nvchecker](https://github.com/lilydjwu/nvchecker)
through `.nvchecker.toml`, which reads the version from Ledger's
`latest-linux.yml`. To bump the package, set `pkgver` and reset `pkgrel=1`.

`updpkgsums` writes down the hash of whatever it downloaded, so check the file
**before** trusting it:

```bash
makepkg -o --skipchecksums          # download only
./check-appimage.sh                  # compare with Ledger's latest-linux.yml
```

`check-appimage.sh` compares the AppImage's SHA-512 with the one in Ledger's
`latest-linux.yml` (what Ledger Live's own updater trusts) and with the
`PKGBUILD`. Then also check it against the **signed** hash list on Ledger's
[signatures page](https://www.ledger.com/ledger-live/lld-signatures), following
the steps given there — that list is signed with Ledger's key, so it does not
rely on the download server alone. Ledger publishes no PGP key for these files,
which is why the `PKGBUILD` has no `validpgpkeys`. Only when both agree:

```bash
updpkgsums
makepkg --printsrcinfo > .SRCINFO
```

## License

Ledger Live is © Ledger SAS and released under the MIT License. The package
installs the license text to `/usr/share/licenses/ledger-live/LICENSE`.
