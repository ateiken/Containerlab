#!/usr/bin/env bash
# Usage: capture.sh <node> <ethN> <name> [tcpdump filter]
#   LAB=srlevels capture.sh r4 eth1 lab7-r3-r4
set -euo pipefail
[ $# -ge 3 ] || { sed -n '2,3p' "$0"; exit 1; }
LAB=${LAB:-srmpls}; node=$1; intf=$2; name=$3; shift 3
dir="$(cd "$(dirname "$0")/.." && pwd)/pcaps"
echo "Capturing $node $intf to pcaps/$name.pcap (Ctrl-C to stop)"
sudo ip netns exec "clab-$LAB-$node" tcpdump -U -nni "$intf" -w - "$@" > "$dir/$name.pcap"
