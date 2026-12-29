# Lab 8: Blind troubleshooting

**Goal:** find faults you didn't create, using a method instead of guessing.

**Start:** fresh `STAGE=full`. Run `scripts/flows.sh` first and make sure everything passes.

```bash
scripts/break.sh random     # makes one change without telling you what
scripts/break.sh reveal     # only after you've written your diagnosis
scripts/break.sh fix        # puts it back
```

There are 6 possible changes. **At least one of them doesn't break anything**, and saying so with proof is a valid diagnosis.

## Rules

1. No `show running-config`. Diagnose from behavior, databases, tables and captures.
2. Write a hypothesis **before** each command. If a command can't prove it wrong, pick a better one.
3. Commit your diagnosis before running `reveal`.

## Suggested order

1. **Scope:** all flows, some, or none? In one direction or both?
2. **Transport or service:** do loopbacks reach each other? Is the VPN route there?
3. **Advertised:** are the SID and SRGB in the IS-IS database?
4. **Installed:** is there an entry, and does it have a usable outgoing label?
5. **Forwarded:** where does the packet stop in a capture?

## Hand in, for each fault

| | |
|---|---|
| Symptom | |
| Hypotheses, in order | |
| What ruled each one out | |
| Root cause and proof | |
| Commands used | |

Do it until you've found all six. Watch the number of commands: it should fall.
