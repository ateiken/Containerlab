#!/usr/bin/env bash
# Pings h6 from nine source addresses on h1, so that flows can hash onto both ECMP paths.
set -uo pipefail
for i in $(seq 10 18); do
  if docker exec clab-srmpls-h1 ping -c 2 -W 1 -I 172.16.1.$i 172.16.6.$i >/dev/null 2>&1
  then echo "172.16.1.$i -> 172.16.6.$i  ok"; else echo "172.16.1.$i -> 172.16.6.$i  FAIL"; fi
done
