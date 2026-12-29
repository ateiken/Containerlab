#!/usr/bin/env bash
# SPOILERS BELOW. Run it, don't read it.
# Usage: break.sh random | break.sh <1-6> | break.sh reveal | break.sh fix
set -euo pipefail
S=/tmp/.srmpls-fault
eos() { docker exec "clab-srmpls-$1" Cli -p 15 -c "$2" >/dev/null; }
sr()  { eos "$1" $'configure\nrouter isis CORE\nsegment-routing mpls\n'"$2"$'\nend'; }
ans=( "" "r4: SR is shut down under IS-IS"
  "r3: Prefix-SID index changed to 2, which duplicates r2"
  "r2: 'mpls ip' removed, so labeled packets aren't forwarded"
  "r6: Prefix-SID removed from Loopback0"
  "r1: wrong VPN route-target import"
  "r5: SRGB base moved to 400000" )
apply() { case $1 in
  1) sr r4 shutdown;;
  2) eos r3 $'configure\ninterface Loopback0\nno node-segment ipv4 index 3\nnode-segment ipv4 index 2\nend';;
  3) eos r2 $'configure\nno mpls ip\nend';;
  4) eos r6 $'configure\ninterface Loopback0\nno node-segment ipv4 index 6\nend';;
  5) eos r1 $'configure\nrouter bgp 65000\nvrf CUST\nno route-target import vpn-ipv4 65000:100\nroute-target import vpn-ipv4 65000:999\nend';;
  6) eos r5 $'configure\nmpls label range isis-sr 400000 65536\nend'; sr r5 shutdown; sr r5 'no shutdown';;
  esac; }
undo() { case $1 in
  1) sr r4 'no shutdown';;
  2) eos r3 $'configure\ninterface Loopback0\nno node-segment ipv4 index 2\nnode-segment ipv4 index 3\nend';;
  3) eos r2 $'configure\nmpls ip\nend';;
  4) eos r6 $'configure\ninterface Loopback0\nnode-segment ipv4 index 6\nend';;
  5) eos r1 $'configure\nrouter bgp 65000\nvrf CUST\nno route-target import vpn-ipv4 65000:999\nroute-target import vpn-ipv4 65000:100\nend';;
  6) eos r5 $'configure\nno mpls label range isis-sr\nend'; sr r5 shutdown; sr r5 'no shutdown';;
  esac; }
case ${1:-} in
  random|[1-6])
    [ -f $S ] && { echo "A change is already active. Run 'fix' first."; exit 1; }
    n=$1; [ "$n" = random ] && n=$((RANDOM % 6 + 1))
    apply "$n"; echo "$n" > $S; echo "One change made. Start with scripts/flows.sh.";;
  reveal) [ -f $S ] && echo "${ans[$(cat $S)]}" || echo "Nothing active.";;
  fix) [ -f $S ] && { undo "$(cat $S)"; rm -f $S; echo "Reverted."; } || echo "Nothing active.";;
  *) sed -n '3p' "$0"; exit 1;;
esac
