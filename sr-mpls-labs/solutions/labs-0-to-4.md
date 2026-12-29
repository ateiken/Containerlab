# Answers: labs 0-4

## Lab 0
- r1 has two next hops for r6 (r2 and r3), each path costing 30.
- r4 reaches r5 **through r6** at cost 20. The direct link costs 100.
- `show mpls route` should have no SR entries yet.

## Lab 1

**r1**

| Destination | Local | Next hop | Action | Outgoing |
|---|---|---|---|---|
| r2 | 900002 | r2 | Pop | - |
| r3 | 900003 | r3 | Pop | - |
| r4 | 900004 | r2 | Swap | 900004 |
| r5 | 900005 | r3 | Swap | 900005 |
| r6 | 900006 | r2 and r3 | Swap | 900006 on both |

**r4**

| Destination | Local | Next hop | Action | Outgoing |
|---|---|---|---|---|
| r1 | 900001 | r2 | Swap | 900001 |
| r2 | 900002 | r2 | Pop | - |
| r3 | 900003 | r2 | Swap | 900003 |
| r5 | 900005 | **r6** | Swap | 900005 |
| r6 | 900006 | r6 | Pop | - |

- r5 is r4's neighbor, but not its *next hop*, so r4 swaps. Being adjacent isn't what makes you the penultimate hop.
- Adjacency-SIDs: published EOS output shows one per adjacency, so expect 2 on r1, not 4. Confirm it.
- Question 1: r4 needs SR itself to have entries at all.
- Question 3: with PHP, r1's neighbors remove 900001 before the packet arrives.
- Question 4: I expect plain IP to stay unlabeled on EOS, with BGP services using the SR tunnel. Trust your capture.
- Stretch: set r1 Ethernet1 to metric 20. r2 then costs 20 directly and 20 through r3, so r1 pops toward r2 and swaps
  to 900002 toward r3. The check is made per next hop, not per router.

## Lab 2

| Link | Stack | Next router's action |
|---|---|---|
| h1 to r1 | none | Push two labels |
| r1 to r2 | 900006, V | Swap |
| r2 to r4 | 900006, V | Pop |
| r4 to r6 | V | Pop V, look up in VRF CUST |
| r6 to h6 | none | - |

- V never changes, and r6 is the only router that understands it. r4 would find no entry, or the wrong one.
- The bottom-of-stack bit stays on V throughout. It never moves; the top label is what disappears.
- Question 6: 1500 - 8 = 1492 bytes.

## Lab 3

| Config | P | E | r4 | Stack on r4-r6 |
|---|---|---|---|---|
| plain | 0 | 0 | Pop | V |
| `no-php` | 1 | 0 | Swap to 900006 | 900006, V |
| `explicit-null` | 1 | 1 | Swap to 0 | 0, V |

- The explicit-null row is the book's behavior: P must be set when E is. Check that EOS advertises both.
- r2 swaps to 900006 in all three cases. Its next hop is r4, which isn't the advertiser, so the flags don't apply to it.
- The two checks: is my next hop the advertiser? If so, what do the flags ask for?
- Explicit-null costs an extra lookup and keeps the traffic class bits. With a VPN label underneath, those bits already
  survive on V, so the benefit is clearest with a single label.

## Lab 4

| Router | SID | Local | Outgoing |
|---|---|---|---|
| r2 | r6 | 900006 | **400006** to r4 |
| r4 | r6 | **400006** | Pop to r6 |
| r4 | r3 | **400003** | 900003 to r2 |
| r1 | r4 | 900004 | 900004 to r2 |
| r6 | r1 | 900001 | **400001** to r4, and 900001 to r5 |

- Only r4's neighbors send 400000-range labels, and only toward r4. h1 to h6 still works.
- {r4, r6} is **{900004, 400006}**. r2 reads the first, using its own SRGB. r4 reads the second, using r4's.
- Anycast on r2 and r4: r2 needs 900006 underneath and r4 needs 400006, and r1 can't know which will get the packet.
- A 3-label range covers indexes 0-2. SIDs 3, 5 and 6 have no label on r4, so any path **through** r4 to them
  fails. In this topology that means r2 to r6, which half of the h1 to h6 flows depend on. Reaching r4 itself still works
  with PHP, because its neighbors pop the label and never need one from r4's range.
