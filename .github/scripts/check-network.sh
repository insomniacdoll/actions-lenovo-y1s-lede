#!/usr/bin/env bash
set -euo pipefail

required=(
  firewall4 nftables-json dnsmasq-full miniupnpd-nftables ipset kmod-ipt-ipset
  kmod-nft-core kmod-nft-fib kmod-nft-nat kmod-nft-nat6 kmod-nft-fullcone
  kmod-nft-offload kmod-nft-socket kmod-nft-tproxy
  luci-app-ssr-plus ip-full dns2tcp ipt2socks lyaml idn2 coreutils-timeout
  shadowsocks-libev-ss-local shadowsocks-libev-ss-redir simple-obfs-client
  shadowsocksr-libev-ssr-check shadowsocksr-libev-ssr-local shadowsocksr-libev-ssr-redir
)
forbidden=(
  firewall miniupnpd-iptables iptables ip6tables iptables-mod-tproxy kmod-ipt-offload
  shadowsocks-rust-sslocal
)

case "$1" in
  config)
    # Feature switches do not appear as packages in the image manifest.
    required+=(
      dnsmasq_full_nftset dnsmasq_full_ipset luci-app-ssr-plus_Nftables_Transparent_Proxy
      luci-app-ssr-plus_INCLUDE_Shadowsocks_Libev_Client
      luci-app-ssr-plus_INCLUDE_ShadowsocksR_Libev_Client
    )
    forbidden+=(luci-app-ssr-plus_Iptables_Transparent_Proxy luci-app-ssr-plus_INCLUDE_Shadowsocks_Rust_Client)
    packages=$(sed -n 's/^CONFIG_PACKAGE_\([^=]*\)=y$/\1/p' "$2")
    ;;
  manifest) packages=$(awk '{print $1}' "$2") ;;
  *) echo "Usage: $0 config|manifest FILE" >&2; exit 2 ;;
esac

failed=0
for pkg in "${required[@]}"; do
  if ! grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Missing $pkg in $2"
    failed=1
  fi
done
for pkg in "${forbidden[@]}"; do
  if grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Unexpected $pkg in $2"
    failed=1
  fi
done
exit "$failed"
