#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

set -euo pipefail

patch_dir="$(cd "$(dirname "$0")" && pwd)/patches"

# Keep the first-boot defaults except for edits to obsolete opkg files.
sed -i '\|^sed -i .* /etc/opkg[./]|d' package/lean/default-settings/files/zzz-default-settings

# Use apk add for local packages and keep dependency checks enabled.
filetransfer=feeds/luci/applications/luci-app-filetransfer
if grep -Fq 'IsIpkFile' "$filetransfer/luasrc/model/cbi/filetransfer.lua"; then
    git -C feeds/luci apply "$patch_dir/filetransfer-apk.patch"
    sed -i 's/^LUCI_TITLE:=LuCI page for IPK upload$/LUCI_TITLE:=LuCI file transfer and APK installation/' \
        "$filetransfer/Makefile"
fi

# Restore the lightweight SS client in the dev feed before make defconfig.
patch_file="$patch_dir/ss-libev.patch"
cd feeds/helloworld
if ! git apply --directory=luci-app-ssr-plus --reverse --check "$patch_file" 2>/dev/null; then
    git apply --directory=luci-app-ssr-plus "$patch_file"
fi

# Use the same APK file lists as the SSR Plus init script.
sed -i 's|return luci\.model\.ipkg\.installed(e)|return nixio.fs.access("/lib/apk/packages/" .. e .. ".list")|' \
    luci-app-ssr-plus/luasrc/model/cbi/shadowsocksr/client-config.lua
