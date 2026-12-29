# Lab 0: Baseline and image check

**Goal:** a working IS-IS network, and proof that your image can run the rest.

**Start:** `STAGE=base`

1. On r1, run `show version`. Is it 4.32.1F or newer?
2. Run `show isis neighbors` on every router. You should have 8 adjacencies, seen from both ends.
3. Run `show ip route 10.0.0.6` on r1. How many next hops are there? Why?
4. Run `ping 10.0.0.6 source 10.0.0.1` on r1.
5. Run `show ip route 10.0.0.5` on r4. **Predict first:** the two are directly connected, so does
   traffic use that link?
6. Run `show mpls label ranges` on r1 and find the IS-IS SR range and the dynamic range. Compare them
   with the IOS XR ranges in chapter 4.

**Think about it:** nothing here uses labels yet. What do you expect `show mpls route` to show?
