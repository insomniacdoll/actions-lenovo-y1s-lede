# LEDE for Lenovo Newifi Y1S

GitHub Actions builds [Lean's LEDE](https://github.com/coolsnowwolf/lede) from `master` every Friday at 08:00 UTC (16:00 in Shanghai). The Y1S uses the `lenovo_newifi-y1s` profile on `ramips/mt7620` with the `mipsel_24kc` package architecture.

## Build outputs

The workflow keeps the three latest [GitHub Releases](https://github.com/insomniacdoll/actions-lenovo-y1s-lede/releases). Each run also uploads an `OpenWrt_firmware_*` artifact to **Actions**. The selected apps are built into the image.

| File | Purpose |
| --- | --- |
| `*-lenovo_newifi-y1s-squashfs-sysupgrade.bin` | Upgrade a compatible OpenWrt installation on the Y1S. |
| `config.full` | Resolved build settings. |
| `*.manifest` | Packages included in the firmware. |

## Copy and customize

1. Fork the repository or copy all files, including `.config`, `.github/` and `patches/`. Enable GitHub Actions.
2. Edit [`.config`](.config) to select built-in packages. Keep the image within the 16,064 KiB device limit and review the [network package checks](.github/scripts/check-network.sh).
3. Adjust the [package feeds](feeds.conf.default) or [build schedule](.github/workflows/build-openwrt.yml). [`diy-part2.sh`](diy-part2.sh) applies the [Libev client patch](patches/ss-libev.patch) to the `helloworld` feed. If the `dev` branch changes, check that the patch still applies.
4. Commit your changes to the default branch. Select **Actions → Build OpenWrt → Run workflow**.

## Main packages

- **Administration** — LuCI with Simplified Chinese translations, Bootstrap, file transfer, scheduled reboots and Wake-on-LAN.
- **Networking** — firewall4, nftables, dnsmasq-full, DDNS, UPnP, nlbwmon and vsftpd.
- **Proxies** — [SSR Plus](https://github.com/fw876/helloworld) with the Shadowsocks-libev and ShadowsocksR-libev clients, dns2tcp and simple-obfs.

## Licence

The build scripts are based on [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt) and use the [MIT Licence](LICENSE). LEDE and its packages retain their respective licences.
