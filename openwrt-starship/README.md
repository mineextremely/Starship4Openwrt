# Starship for OpenWrt / ImmortalWrt

OpenWrt/ImmortalWrt package sources for [Starship](https://starship.rs/), built
from the official prebuilt static musl binaries. No Rust toolchain is needed on
the build host or on the target device.

| Distribution | Package manager | Format |
|---|---|---|
| OpenWrt <= 24.10 | opkg | IPK |
| OpenWrt >= 25.12 | apk | APK |
| ImmortalWrt | as shipped | IPK / APK |

## Layout

```text
openwrt-starship/
├── Makefile   # package definition (version, download, install rules)
├── LICENSE    # upstream Starship ISC license (redistributed)
├── README.md
└── files/     # optional local binary (not used, binary is downloaded)
```

The binary is downloaded at build time from the upstream GitHub release and
verified against its SHA256; it is intentionally not committed to this repository.

## Build

```sh
# 1. Fetch and extract the SDK matching the target release
#    (ImmortalWrt 25.12.2, rockchip/armv8 shown; 454 MB)
S=sdk/immortalwrt-sdk-25.12.2-rockchip-armv8_gcc-14.3.0_musl.Linux-x86_64
# 2. Install the package sources
cp -a openwrt-starship "$S/package/starship"
# 3. Build
cd "$S"
make defconfig
make package/starship/compile V=s
# 4. Result
ls bin/packages/*/base/starship-*.apk
```

## Install

Individual packages built outside the official build farm are not signed, so
install with `--allow-untrusted`:

```sh
apk add --allow-untrusted /tmp/starship-1.28.0-r1.apk
command -v starship   # /usr/bin/starship
starship --version
```

The package installs only `/usr/bin/starship` and the upstream ISC license at
`/usr/share/licenses/starship/LICENSE`. It never touches `/etc/profile`,
`/etc/bash.bashrc`, `~/.bashrc` or any other shell configuration.

Enable it yourself, for example in `~/.bashrc`:

```sh
eval "$(starship init bash)"
```

Uninstall:

```sh
apk del starship
```

## Verification

Validated on 2026-12-11 with the GitHub Actions build and a real device:

| Check | Result |
|---|---|
| Package | `starship-1.28.0-r1.apk`, 4,519,957 bytes, `Architecture: aarch64_generic` |
| Binary | byte-identical to the upstream release asset (10,126,224 bytes, sha256 `ab98585106a5480dfd9b44daff3f6d064bb2dbc6fd266a287d87d079912fb372`) |
| Package sha256 | `b6bd1215…f6e5e` (ImmortalWrt 25.12.2 SDK), `d9a3e649…0c1153` (OpenWrt 25.12.0 SDK) |
| Device | OEC BOX (RK3566), ImmortalWrt SNAPSHOT `armsr/armv8`, apk-tools 3.0.5 |
| Install | `apk add --allow-untrusted` registers the package, `/usr/bin/starship` present |
| Run | `command -v starship` → `/usr/bin/starship`, `starship --version` → 1.28.0 (commit ba23125) |
| Shell hook | `eval "$(starship init bash)"` succeeds |
| No config changes | `/etc/profile`, `/etc/bash.bashrc`, `~/.bashrc`, `~/.profile`, `/etc/config/system` hashes unchanged before/after install |
| Uninstall | `apk del starship` removes binary and license, config untouched, reinstall works |

The package content and the binary hash are also asserted in CI (`apk adbdump`,
`apk extract`, `qemu-aarch64-static starship --version`). `scripts/verify-device.sh`
re-runs the device acceptance test:

```sh
scp starship-1.28.0-r1.apk scripts/verify-device.sh root@<device>:/tmp/
ssh root@<device> 'sh /tmp/verify-device.sh /tmp/starship-1.28.0-r1.apk'
```

Note: on this test device an unrelated package in the `world` file (from a third-party
feed) is truncated upstream, so `apk add/del` itself can exit non-zero. The acceptance
script treats that as a warning; starship installation and removal are still checked
strictly.

## Scope

- Phase 1 (done): ImmortalWrt 25.12+ / `aarch64_generic` (RK3566), APK — built and
  verified on a real device.
- Later: OpenWrt 24.10 IPK, more architectures, release automation.

Starship is licensed under the ISC license. This is an unofficial packaging
project and is not affiliated with or endorsed by the Starship project.
