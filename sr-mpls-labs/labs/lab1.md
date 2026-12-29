# Lab 1: Turn on SR and predict every label

**Goal:** work out a full forwarding table on paper, then check it.

**Start:** `STAGE=base`

## Predict

SRGB base will be 900000 on every router. Fill this in for **r1**, using only the topology:

| Destination | Local label | Next hop(s) | Pop or swap? | Outgoing label |
|---|---|---|---|---|
| r2 | | | | |
| r3 | | | | |
| r4 | | | | |
| r5 | | | | |
| r6 | | | | |

Do the same for **r4**. Look hard at the r4 to r5 row.

Also predict how many Adjacency-SIDs EOS allocates on r1. The book says two per adjacency on IOS XR.

## Do

On every router, with N as the router number:

```
mpls ip
router isis CORE
   segment-routing mpls
      no shutdown
interface Loopback0
   node-segment ipv4 index N
```

Turn it on **one router at a time**, starting with r6, and check `show mpls route` on r4 after each one.

## Check

```
show isis segment-routing
show isis segment-routing global-blocks
show isis segment-routing prefix-segments
show isis segment-routing adjacency-segments
show mpls route
show mpls lfib route
show isis database r1.00-00 detail
```

## Answer

1. With SR on only r6 and r4, does r4 have a label entry for r6? What about when r6 is the only one?
2. Which parts of the r1 LSP are the SRGB, the Prefix-SID and the Adjacency-SID?
3. r1 has no entry for its own label, 900001. Why doesn't it need one?
4. **Find out:** ping 10.0.0.6 from r1 while capturing on r2 eth1. Is the packet labeled? The book's
   IOS XR examples impose a label for this. What does EOS do, and what kind of traffic *would* use it?

## Stretch

Change **one metric on r1** so that r1 has two entries for label 900002: one Pop and one swap.
Explain why both are right.
