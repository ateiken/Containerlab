# Lab 4: Mismatched SRGBs

**Goal:** see why one SRGB everywhere is worth insisting on.

**Start:** fresh `STAGE=full`

## Predict

r4 will change its SRGB base to **400000**. Everyone else stays at 900000.

| Router | SID | Local label | Outgoing label toward its next hop |
|---|---|---|---|
| r2 | r6 | | |
| r4 | r6 | | |
| r4 | r3 | | |
| r1 | r4 | | |
| r6 | r1 (both paths) | | |

1. Which routers will ever send a 400000-range label?
2. Does h1 to h6 still work?

## Do

```
r4(config)# mpls label range isis-sr 400000 65536
```

EOS may need SR restarted under IS-IS before it applies. Check `show mpls label ranges` and
`show isis segment-routing global-blocks`, then compare `show mpls route` with your table. Capture on
r2 eth1 and r4 eth1 to see the label change.

## Answer

1. On paper: r1 wants to send a packet with the segments {r4, r6}. Write the two labels it pushes, and say
   which router reads each one.
2. r2 and r4 now share an anycast SID. Show why no single stack works for {anycast, r6}.
3. Give r4 a range of only **3** labels in a thought experiment. Which SIDs break, and for whom?
4. How would you explain to a manager why this design "works" but shouldn't ship?
