# OpenWrt firmware for the Lenovo Newifi Y1S

This project builds Lean's LEDE for the Lenovo Newifi Y1S. The device profile is `lenovo_newifi-y1s` on `ramips/mt7620` (MIPS, `mipsel_24kc`). The firmware includes the SSR Plus LuCI app, the Shadowsocks-libev and ShadowsocksR-libev clients, dns2tcp, and simple-obfs. The firmware uses firewall4 and nftables for SSR Plus transparent proxying and UPnP. dnsmasq-full supports both nftset and ipset. The package manager is opkg.

## Download the firmware

For an OpenWrt sysupgrade, download the release asset ending in `-lenovo_newifi-y1s-squashfs-sysupgrade.bin`. The optional applications selected for this profile are already in the image. Each successful build also uploads an `OpenWrt_firmware_*` artifact to its workflow run. The project keeps the three most recent published releases. [GitHub Releases](https://github.com/insomniacdoll/actions-lenovo-y1s-lede/releases)

## Build or customize

The workflow is scheduled for Fridays at 08:00 UTC (16:00 in Shanghai). To start a build manually, open **Actions → Build OpenWrt → Run workflow** and select `main`. [Build workflow](https://github.com/insomniacdoll/actions-lenovo-y1s-lede/actions/workflows/build-openwrt.yml)

- Edit [`.config`](.config) to change the applications and SSR Plus options built into the firmware. The upstream device recipe allows 16,064 KiB for the image.
- Edit [`feeds.conf.default`](feeds.conf.default) to change package sources. Each build follows LEDE `master`, LuCI `openwrt-25.12`, and the SSR Plus project's `helloworld` feed on `dev`.
- [`diy-part2.sh`](diy-part2.sh) applies the [Libev client patch](patches/ss-libev.patch) before `make defconfig`. It restores the `ss-libev` node type, link and subscription imports, and the `ss-local` and `ss-redir` launch paths. Use a compatible cipher such as `aes-256-gcm` or `chacha20-ietf-poly1305`. SS 2022 requires a different client. The bundled plugin is simple-obfs.
- The patch was tested against [helloworld 8285189](https://github.com/fw876/helloworld/commit/82851899f9f67e565bac86017b6ca4b3fcaebeef). If the upstream `dev` branch changes incompatibly, the build stops at the patch step. Review the upstream changes and refresh the patch before rebuilding.
- Edit the [build workflow](.github/workflows/build-openwrt.yml) to change scheduling or publishing. CI checks the selected apps, clients and firewall settings after `make defconfig`. It verifies the network packages in the Y1S manifest and requires a nonempty sysupgrade image before publishing. Each release includes the resolved `config.full`.

## Credits and license

The firmware uses [Lean's LEDE](https://github.com/coolsnowwolf/lede) and [SSR Plus](https://github.com/fw876/helloworld). The build automation is based on P3TERX's Actions-OpenWrt template and is distributed under the MIT License. [Original template](https://github.com/P3TERX/Actions-OpenWrt) · [License](LICENSE)
