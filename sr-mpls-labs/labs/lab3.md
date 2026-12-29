# Lab 3: PHP decisions

**Goal:** watch the same router do three different things because of flags someone else set.

**Start:** Lab 2, with the path still pinned through r2 and r4.

## Predict

r6 will advertise its SID three ways. For each, what is r4's entry for 900006, and what is on the r4-r6 link?

| r6 config | P flag | E flag | r4's action | Stack on r4-r6 |
|---|---|---|---|---|
| `node-segment ipv4 index 6` | | | | |
| `node-segment ipv4 index 6 no-php` | | | | |
| `node-segment ipv4 index 6 explicit-null` | | | | |

Then predict **r2's** entry for 900006 in each case.

## Do

1. Before each change, start an IS-IS capture on r6 eth1: `scripts/capture.sh r6 eth1 lab3-isis isis`.
2. Apply the config on r6. Check `show isis segment-routing prefix-segments` on r4 and `show mpls route` on r2 and r4.
3. Capture a ping on r6 eth1.

## Answer

1. In Wireshark, open r6's LSP and find the Prefix-SID flags. Do they match your table?
2. r2 and r4 received the same LSP. Write the two checks that make them behave differently.
3. With `no-php`, does the VPN ping still work? The book says IOS XR would drop a packet that arrives with
   its own Prefix-SID on top. **Find out** what EOS does.
4. With `explicit-null`, does r6 need more lookups than with PHP? What does it gain?

## Finish

Put r6 back to the plain `index 6`.
