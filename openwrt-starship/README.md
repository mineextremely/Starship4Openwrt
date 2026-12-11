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

## Scope

- Phase 1 (this repository): ImmortalWrt 25.12+ / `aarch64_generic` (RK3566), APK.
- Later: OpenWrt 24.10 IPK, more architectures, release automation.

Starship is licensed under the ISC license. This is an unofficial packaging
project and is not affiliated with or endorsed by the Starship project.
