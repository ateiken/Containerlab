# Lab 7: Crossing a level border

**Goal:** prove who sets the PHP flag at a border, and why. This is the "is Node1 the ABR?" quiz question in real life.

**Start:** the smaller topology.

```bash
sudo containerlab destroy -t core/topology.clab.yml    # frees the RAM
cd levels
sudo -E containerlab deploy -t topology.clab.yml --reconfigure
```

```
r1 ---- r2 ---- r3 ---- r4 ---- r5
|--- Level-1 ---|--- Level-2 ---|
             r3 is L1L2
```

r3 plays the same part as an ABR. EOS leaks Level-1 routes into Level-2 by default, so watch r1, r2 and r3's
loopbacks travel right.

## Predict

What does r3's **Level-2** LSP say about each prefix, and what does r4 do with the label?

| Prefix | Owner | Advertised into L2 by | R flag | P flag | r4: pop or swap? |
|---|---|---|---|---|---|
| 10.0.0.1/32 | r1 | | | | |
| 10.0.0.2/32 | r2 | | | | |
| 10.0.0.3/32 | r3 | | | | |

Then predict r5's action for all three. Does r5 care about the P flag?

## Check

```
r4# show isis segment-routing prefix-segments
r4# show mpls route
r4# show isis database level-2 r3.00-00 detail
```

Capture the LSPs from the repo root with `LAB=srlevels scripts/capture.sh r4 eth1 lab7-lsp isis`, then clear or flap an adjacency.

## Answer

1. r1's own LSP has P unset, yet r4 sees it set. Which router changed it, and in whose LSP?
2. Suppose r3 forgot to set P for r1's prefix. Trace a VPN packet from r5 to r1 and name the router that drops it.
3. Does r2 have labels for r4 and r5? Why, or why not? How does it reach them at all?
4. Look for r4's Adjacency-SIDs from r1. What does that tell you about building an end-to-end explicit path?

## Stretch: do it again with OSPF

Rebuild the chain with r3 as an ABR between areas 1 and 0. The SR syntax is similar: `segment-routing mpls` and
`no shutdown` under `router ospf`, with `node-segment` still on the loopback. Use
`show ip ospf segment-routing prefix-segments` and find the opaque LSAs (`7.x`, `8.x` and `4.x`).

**Find out** whether EOS carries Prefix-SIDs between OSPF areas. If r4 has the route to r1 but no SID, that is a
result too: which LSA is missing?
