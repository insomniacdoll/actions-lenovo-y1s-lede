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

set -eu

# Restore the lightweight SS client in the dev feed before make defconfig.
patch_file="$(cd "$(dirname "$0")" && pwd)/patches/ss-libev.patch"
cd feeds/helloworld
if ! git apply --directory=luci-app-ssr-plus --reverse --check "$patch_file" 2>/dev/null; then
    git apply --directory=luci-app-ssr-plus "$patch_file"
fi
