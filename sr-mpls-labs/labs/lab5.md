# Lab 5: Ping works, VPN fails

**Goal:** create and diagnose the most misleading fault in the book.

**Start:** fresh `STAGE=full`

## Do

1. Run `scripts/flows.sh`. All nine flows should pass.
2. On r4:
   ```
   router isis CORE
      segment-routing mpls
         shutdown
   ```

## Predict

| Test | Pass, fail or partial? | Why |
|---|---|---|
| r1 pings 10.0.0.6 from its loopback | | |
| r1 still learns r6's SID and SRGB | | |
| BGP session between r1 and r6 | | |
| `scripts/flows.sh` | | |

What will r2 show for label 900006, and what will r1 show?

## Observe

Run all four tests, then check `show mpls route` on r1 and r2. **Find out** what EOS does with an SR next hop
that can't take labels. The book's IOS XR output says *Unlabelled*.

Now pin the path through r2 and r4 (Lab 2) and run the flows again. Capture on r2 eth1 and r4 eth1 to find
the exact router where packets disappear.

## Hand in: a one-page incident report

- **Symptom:** what a customer would say
- **Why the usual checks passed:** list each healthy-looking check and what it missed
- **Root cause:** with one capture and one command output as proof
- **Detection:** one check that would have caught it before a customer did

## Think about it

Without pinning, only some flows may fail. Why is that worse than everything failing?
