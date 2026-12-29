# Answers: labs 5-8

**Spoilers for lab 8 are at the bottom.**

## Lab 5

| Test | Result | Why |
|---|---|---|
| Loopback ping | Pass | IP routing doesn't need SR |
| r1 learns r6's SID and SRGB | Yes | r4 still floods LSPs it doesn't use |
| BGP session | Up | It is only TCP between loopbacks |
| Flows | Partial | Flows hashed through r2 and r4 fail, and the rest use r3 and r5 |

- r1 looks healthy, because both of its next hops run SR. The problem is one hop further on, where r1 can't see it.
- r2 has no usable outgoing label toward r4. How EOS displays that is yours to find out.
- With the path pinned, all of h1's requests should fail, and r2 should be where they stop.
- Replies can fail too: r6 also has two paths, and one goes through r4.
- Good detection: compare the SR-capable node count with the IS-IS neighbor list, or test the label path itself.
- Partial failure is worse because retries and monitoring often land on the good path, so nobody believes the ticket.

## Lab 6

**Part A**
- {r5, r6}: r1 reaches r5 through r3, so it never touches r4.
- {r4, r5, r6}: gets to r4, but r4's shortest path to r5 is through **r6**. It would pass r6 and come back.
- Correct stack: **{900004, A, 900006}**.

| Link | Stack |
|---|---|
| r1 to r2 | 900004, A, 900006, V |
| r2 to r4 | A, 900006, V |
| r4 to r5 | 900006, V |
| r5 to r6 | V |

- r2 pops 900004 because it is the penultimate hop for r4. r4 pops A and uses the link. r5 pops 900006.
- If A changes, the policy points at a label that no longer means that link. That is the case for a fixed value.
- Pick a fixed value from the SRLB, or another range no protocol allocates from. Published EOS output shows the SRLB
  starting at 965536.

**Part B**
- Index 23 should have N unset, because it names a group. A `prefix-segment` isn't a node segment.
- r1's entry for 900023: Pop toward both r2 and r3. With the r2 link down, only r3 remains.
- r2 is still the closest member even with a dead uplink, so traffic still goes there. It then crosses r2-r3, which works
  here but is a detour. Anycast follows the IGP distance to the loopback, not whether that router is a good way onward.

## Lab 7

| Prefix | Owner | Advertised into L2 by | R | P | r4 |
|---|---|---|---|---|---|
| 10.0.0.1/32 | r1 | r3 | 1 | 1 | Swap 900001 |
| 10.0.0.2/32 | r2 | r3 | 1 | 1 | Swap 900002 |
| 10.0.0.3/32 | r3 | r3 | 0 | 0 | Pop |

This is the book's behavior. If EOS shows something else, work out whether forwarding would still be right.

- r5 swaps for all three. Its next hop is r4, which isn't the advertiser, so it ignores the flag.
- Question 1: r3 changed it, in **r3's own** Level-2 LSP. r1's LSP is untouched and never leaves Level-1.
- Question 2: r4 pops too early, r3 receives the VPN label on top, and **r3 drops it**.
- Question 3: Level-2 prefixes aren't leaked down by default, so r2 has no routes or labels for r4 and r5. It uses a
  default route toward r3, if r3 sets the attached bit. A default route has no SID.
- Question 4: links stay inside their level, and so do their Adjacency-SIDs. A path across the border needs a
  controller or manual input.
- OSPF: a missing SID with a working route means r3 made the Summary LSA but no Extended Prefix LSA for area 0.

## Lab 8 (spoilers)

| # | Change | Symptom to expect | Proof |
|---|---|---|---|
| 1 | r4: SR shut down | Some flows fail | r4 missing from the SR global blocks |
| 2 | r3 uses index 2, same as r2 | Transit h1-h6 flows should be fine; labels to r2 or r3 are suspect | Two prefixes with one SID in `prefix-segments` |
| 3 | r2: `mpls ip` removed | Flows through r2 fail while the SR database may look perfect | Labeled packets enter r2 and don't leave |
| 4 | r6: Prefix-SID removed | h1 to h6 fails for all flows, because r1 has no tunnel to r6 | r6 absent from `prefix-segments`, but its SRGB is present |
| 5 | r1: wrong route-target | h1 to h6 fails for all flows, with transport healthy | Route in `show bgp vpn-ipv4`, not in the VRF |
| 6 | r5: SRGB base 400000 | **Nothing breaks** once SR has restarted | Labels change at r5, and all flows pass |

- 1 and 3 look alike from the edge. The difference is whether r4 or r2 has *withdrawn* from SR, or is still
  advertising it while not forwarding. The second kind is harder to find.
- 4 and 5 look alike to the customer. Split them by asking whether the VPN route is in the VRF.
- For 2, **find out** which prefix EOS keeps. The book says IOS XR logs it and doesn't use the conflicting SIDs.
