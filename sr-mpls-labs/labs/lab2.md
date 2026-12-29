# Lab 2: Follow one packet

**Goal:** see push, swap and pop on the wire.

**Start:** `STAGE=full`. r1 and r6 now have a customer VRF, with h1 and h6 attached.

## Pin the path

There are two equal paths, so make r1 use only the top one:

```
r1(config)# interface Ethernet2
r1(config-if)# isis metric 100
```

This only pins traffic **from r1**. Replies can still take either path, so look at echo *requests* only.

## Predict

For a ping from h1 to h6, write the label stack on each link, top label first. Call the VPN label `V`.

| Link | Stack | Top label's action at the next router |
|---|---|---|
| h1 to r1 | | |
| r1 to r2 | | |
| r2 to r4 | | |
| r4 to r6 | | |
| r6 to h6 | | |

## Do

1. On r1, find V: `show bgp vpn-ipv4 172.16.6.0/24` and `show ip route vrf CUST`.
2. Start captures on r2 eth1, r4 eth1, r6 eth1 and h6 eth1.
3. Run `docker exec clab-srmpls-h1 ping -c 5 172.16.6.10`.

## Answer

1. Which label changes along the way, and which never does?
2. Which router is the first to look at V? What would happen if r4 looked at it?
3. Find the bottom-of-stack bit in each packet. Where does it move?
4. Compare the label TTL and the IP TTL on each link. Does EOS copy the IP TTL into the label?
5. Traceroute from h1 to h6. Which core routers appear? Explain it using your answer to 4.
6. r1 pushed two labels. What is the largest IP packet that fits through a 1500-byte MPLS MTU?
