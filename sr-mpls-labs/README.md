# SR-MPLS labs: chapters 1-5

Hands-on companion to *Segment Routing, Part I*, using Arista cEOS in containerlab.

## How each lab works

1. **Predict.** Fill in the prediction tables before you touch the CLI. Commit them.
2. **Observe.** Run the commands and take the captures.
3. **Explain.** For anything you got wrong, write down which part of your mental model was off.

The Git history then shows your prediction came before your answer. A wrong prediction with a
good explanation is worth more than a right one with none.

## The labs

| Lab | Topic | Chapters | You hand in |
|---|---|---|---|
| 0 | Baseline and image check | - | `show version`, adjacencies, one passing ping |
| 1 | Turn on SR and predict every label | 2, 3, 5 | Prediction table, corrected table |
| 2 | Follow one packet with captures | 3 | 4 pcaps and an annotated label walk |
| 3 | PHP decisions: pop, swap or explicit-null | 3, 5 | Pcaps for 3 flag settings, decision rules |
| 4 | Mismatched SRGBs | 4 | Prediction table, two-label stack worked out |
| 5 | Ping works, VPN fails | 3, 5 | A one-page incident report |
| 6 | Steering with Adjacency-SIDs and anycast | 1, 2 | Per-link stack table, pcaps, trade-offs |
| 7 | Crossing a level border | 5 | Border flag table with evidence |
| 8 | Blind troubleshooting | 1-5 | Incident report for each fault |

Copy `reports/TEMPLATE.md` to `reports/labN.md` for each lab. Answers are in `solutions/`.

## Core topology (labs 0-6 and 8)

```
        r2 ------ r4
       / |         | \
h1 - r1  |         |  r6 - h6
       \ |         | /
        r3 ------ r5
```

- r1 and r6 are PEs. r2 to r5 are P routers.
- Every link has metric 10, except **r4-r5, which is 100**.
- rN has loopback `10.0.0.N/32` and SID index `N`.
- The link between rX and rY (X < Y) is `10.1.XY.0/24`, and each router's address ends in its number.

| Router | Ethernet1 | Ethernet2 | Ethernet3 |
|---|---|---|---|
| r1 | r2 | r3 | h1 |
| r2 | r1 | r4 | r3 |
| r3 | r1 | r5 | r2 |
| r4 | r2 | r6 | r5 |
| r5 | r3 | r6 | r4 |
| r6 | r4 | r5 | h6 |

Lab 7 uses the smaller topology in `levels/`.

## Before you start

- **cEOS version matters.** Older cEOS-lab images build the MPLS control plane but can't forward
  labeled packets. Reports of the first working release differ (4.31.2F and 4.32.1F), so use
  **4.32.1F or newer**.
- **RAM.** Six cEOS nodes is a lot for WSL. Check `free -h` and raise the limit in `.wslconfig` if needed.
- **Docker Engine inside WSL** is assumed. The capture script needs to see the container network namespaces.

```bash
export CEOS_IMAGE=ceos:4.34.2F          # your image tag

cd core
sudo -E STAGE=base containerlab deploy -t topology.clab.yml --reconfigure
```

`STAGE` picks the starting configs:

| Stage | Contains | Used for |
|---|---|---|
| `base` | IP and IS-IS only | Labs 0 and 1 |
| `full` | Adds SR and an L3VPN between r1 and r6 | Labs 2-6 and 8 |

`--reconfigure` wipes the running lab, so it is also how you reset between labs.

Open a CLI with `docker exec -it clab-srmpls-r1 Cli`.

## Captures

```bash
# from the repo root
scripts/capture.sh r2 eth2 lab2-r2-r4      # Ctrl-C to stop; writes pcaps/lab2-r2-r4.pcap
```

Useful Wireshark filters: `mpls`, `mpls.label == 900006`, `isis.lsp`, `icmp`.

## Ground rules

- **These labs have not been run on cEOS.** The base syntax follows netlab's published EOS
  templates and Arista's documentation. If EOS rejects a line, use `?` and write down the difference.
- The book describes IOS XR. Where EOS differs, or where I don't know what it does, the lab says
  **Find out**. Those have no answer key entry beyond what to look for.
