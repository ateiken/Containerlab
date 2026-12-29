# Lab 6: Steering

**Goal:** make traffic take a path the IGP never would.

**Start:** fresh `STAGE=full`

## Part A: force traffic over the r4-r5 link

The metric-100 link is never used. Send h1 to h6 traffic along r1, r2, r4, **r5**, r6.

1. **Predict:** would {r5, r6} do it? What about {r4, r5, r6}? Say why each one fails.
2. Get r4's Adjacency-SID toward r5: `show isis segment-routing adjacency-segments`. Call it `A`.
3. Write the correct label stack. Then fill in what each link carries, with `V` as the VPN label:

| Link | Stack |
|---|---|
| r1 to r2 | |
| r2 to r4 | |
| r4 to r5 | |
| r5 to r6 | |

4. Build it on r1, replacing A with the real label:

```
router traffic-engineering
   segment-routing
      rib system-colored-tunnel-rib
      policy endpoint 10.0.0.6 color 100
         binding-sid 1000006
         path-group preference 100
            segment-list label-stack 900004 A 900006
!
route-map COLOR permit 10
   set extcommunity color 100 additive
!
router bgp 65000
   address-family vpn-ipv4
      neighbor 10.0.0.6 route-map COLOR in
```

5. Check `show traffic-engineering segment-routing policy`, then capture all four links.

**Find out:** whether cEOS forwards SR-TE policies. If the policy is active but nothing is forwarded, hand in
the control plane output and your paper stack table.

6. Shut and unshut the r4-r5 link. Did A change? What happens to the policy if it does?
7. Pin A to a fixed value: on r4 Ethernet3, `adjacency-segment ipv4 p2p label <value>`. Use `show mpls label ranges`
   to pick a safe one, and justify your choice.

## Part B: anycast

1. On r2 and r3, add a shared loopback and SID:

```
interface Loopback1
   ip address 10.0.0.23/32
   isis enable CORE
   isis passive
router isis CORE
   segment-routing mpls
      prefix-segment 10.0.0.23/32 index 23
```

2. On r1, compare the flags for index 23 with those for index 2. Which flag differs, and why should it?
3. Predict r1's entry for 900023. Then shut r1's link to r2 and check it again.
4. **Think about it:** shut only r2's *uplink* to r4. Does anycast traffic avoid r2? Should it?

## Hand in

The stack table, the captures you could get, and a paragraph on when you'd use an Adjacency-SID instead of anycast.
