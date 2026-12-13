# Bundled logos

These are shown on the taskbar's start button. Which one is used is decided at
runtime by `src/distro-logo.vala`, from the `ID=` field of `/etc/os-release`.
Only `ID=` is matched, never `ID_LIKE=`, so Ubuntu and Linux Mint (which say
`ID_LIKE=debian`) do not get the Debian logo.

Order of preference: the logo bundled here for the running distro, then a logo
the system provides itself, then `m.svg`, then the freedesktop `start-here` icon.

They are installed to `$(datadir)/manokwari/logos/`.

| File | Shown when `ID=` is | What it is |
|---|---|---|
| `m.svg` | anything not listed below (generic) | Manokwari Reborn's own logo |
| `tumbleweed.svg` | `opensuse-tumbleweed` | openSUSE Tumbleweed logo |
| `leap.svg` | `opensuse-leap` | openSUSE Leap logo |
| `debian-swirl.svg` | `debian` | Debian swirl |
| `distributor-logo-blankon.svg` | `blankon` | BlankOn logo |

The BlankOn logo is matched on `ID=blankon`, as confirmed by the maintainer.

## Provenance and licenses

The statements below are the maintainer's, who copied the files from the
installs named here. They were not independently verified, except where a
source is cited.

- **`m.svg`**: original work by the Manokwari Reborn maintainer, licensed
  CC BY-SA. No version number has been stated yet.
- **`tumbleweed.svg`, `leap.svg`**: copied unmodified, only renamed, from
  `/usr/share/pixmaps/distribution-logos/` of an openSUSE Tumbleweed install
  and an openSUSE Leap install respectively, where the file is called
  `square-hicolor.svg`. License: **CC BY-SA 4.0 International**, as given by
  the `License:` field of the Tumbleweed `distribution-logos` package
  (`rpm -qi`), which is where the files come from. The Leap package's field was
  not checked. Note that `LICENSE.md` of the openSUSE artwork repository
  (https://github.com/openSUSE/artwork) says CC BY-SA 3.0 instead, and that
  repository's `logos/distros/` files are different versions (256x256) from
  the 128x128 ones the packages ship, so the repository's license is not the
  one recorded for these files. Credit: openSUSE Project contributors.
- **`debian-swirl.svg`**: copied unmodified from
  `/usr/share/icons/gnome/scalable/places/` of a Debian 13 install. The file's
  own header says it is a derivative work based on the Debian logo, credited to
  SZERVAC Attila, which is how Debian ships it in that icon theme. The license
  follows the Debian logo: the Debian Open Use Logo License, which Debian
  publishes at https://www.debian.org/logos/ as LGPL v3 or later or, at the
  user's option, CC BY-SA 3.0 Unported. The `License:` tag in
  `packaging/manokwari.spec` lists `CC-BY-SA-3.0` (this logo, second option)
  and `CC-BY-SA-4.0` (the openSUSE logos).
- **`distributor-logo-blankon.svg`**: BlankOn logo. License: CC BY-SA, as
  confirmed with the BlankOn developers. No version number has been stated
  yet; the developers may specify it more precisely later.
## Trademarks

The openSUSE, Debian and BlankOn names and logos belong to their respective
owners. Each is displayed only when Manokwari runs on that distribution, to
identify the system the user is on. Manokwari Reborn is an independent project
and is not affiliated with, or endorsed by, any of them (see the top-level
`README.md`).
