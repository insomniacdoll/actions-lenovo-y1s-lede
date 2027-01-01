#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 || ( $1 != config && $1 != manifest ) ]]; then
  echo "Usage: $0 config|manifest FILE PROFILE" >&2
  exit 2
fi

required=(
  apk-openssl openwrt-keyring luci-app-package-manager
  firewall4 nftables-json dnsmasq-full miniupnpd-nftables ipset kmod-ipt-ipset
  kmod-nft-core kmod-nft-fib kmod-nft-nat kmod-nft-nat6 kmod-nft-fullcone
  kmod-nft-offload kmod-nft-socket kmod-nft-tproxy
  luci-app-ssr-plus ip-full dns2tcp ipt2socks lyaml idn2 coreutils-timeout
  shadowsocks-libev-ss-local shadowsocks-libev-ss-redir simple-obfs-client
  shadowsocksr-libev-ssr-check shadowsocksr-libev-ssr-local shadowsocksr-libev-ssr-redir
)
forbidden=(
  firewall miniupnpd-iptables iptables ip6tables iptables-mod-tproxy kmod-ipt-offload
  shadowsocks-rust-sslocal vsftpd-alt
)

# Check actual packages in both stages, excluding SSR Plus Kconfig suboptions.
apps=$(sed -nE 's/^CONFIG_PACKAGE_(luci-app-[[:alnum:]-]+|vsftpd)=y$/\1/p' "$3")

case "$1" in
  config)
    if ! grep -Fxq 'CONFIG_USE_APK=y' "$2" || grep -Eq '^CONFIG_PACKAGE_(opkg|apk-mbedtls)=[ym]$' "$2"; then
      echo "::error::Expected CONFIG_USE_APK=y with opkg and apk-mbedtls disabled in $2"
      exit 1
    fi
    # Kconfig can omit disabled choices. Compare the enabled feed and SSR Plus settings.
    settings='^CONFIG_(FEED_[[:alnum:]_-]+|PACKAGE_luci-app-ssr-plus_[[:alnum:]_]+)=[ym]$'
    expected_settings=$(grep -E "$settings" "$3" | sort)
    actual_settings=$(grep -E "$settings" "$2" | sort)
    if ! diff -u <(echo "$expected_settings") <(echo "$actual_settings"); then
      echo "::error::defconfig changed the enabled feeds or SSR Plus options"
      exit 1
    fi
    # Feature switches do not appear as packages in the image manifest.
    required+=(
      dnsmasq_full_nftset dnsmasq_full_ipset luci-app-ssr-plus_Nftables_Transparent_Proxy
      luci-app-ssr-plus_INCLUDE_Shadowsocks_Libev_Client
      luci-app-ssr-plus_INCLUDE_ShadowsocksR_Libev_Client
    )
    forbidden+=(luci-app-ssr-plus_Iptables_Transparent_Proxy luci-app-ssr-plus_INCLUDE_Shadowsocks_Rust_Client)
    packages=$(sed -n 's/^CONFIG_PACKAGE_\([^=]*\)=y$/\1/p' "$2")
    ;;
  manifest)
    forbidden+=(opkg apk-mbedtls)
    packages=$(awk '{print $1}' "$2")
    ;;
esac

failed=0
expected=$(printf '%s\n' "${required[@]}" "$apps" | sort -u)
while IFS= read -r pkg; do
  [[ -n "$pkg" ]] || continue
  if ! grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Missing $pkg in $2"
    failed=1
  fi
done <<< "$expected"
for pkg in "${forbidden[@]}"; do
  if grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Unexpected $pkg in $2"
    failed=1
  fi
done
exit "$failed"
