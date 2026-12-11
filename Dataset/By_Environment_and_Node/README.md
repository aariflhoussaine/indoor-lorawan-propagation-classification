# By Environment and Node

Raw per-node CSV files, organized in one subfolder per environment, used
for the Packet Delivery Rate (PDR) calculation (Table 8 of the paper) and for
panel (b) of Fig. 13 (multi-floor building, one distance per deployment). Unlike the aggregate files in
[`../By_Environment_and_Condition/`](../By_Environment_and_Condition/), each
file here covers **the complete transmission timeline of one physical
node**. Every row is a packet that was received; the number of expected
transmissions is computed from the first and last timestamps and the fixed
30-second interval, which is what the PDR calculation requires. These files
come from the Node-RED export of the network-server messages; the aggregate
files in `../By_Environment_and_Condition/` are their concatenation (see the
`Source_file` column there).

## Structure

```
By_Environment_and_Node/
├── Nodes_Residential/            (13 files,  9 positions, 4 boards)
├── Nodes_Laboratory/             ( 8 files,  4 physical nodes)
├── Nodes_MultiFloorBuilding/     (15 files,  6 physical nodes -- see note below)
└── Nodes_UndergroundIndustrial/  (14 files,  7 physical nodes -- see note below)
```

Total: 50 files, 26 deployment labels across the four environments
(9 + 4 + 6 + 7 = 26), matching the node count used in the group-aware,
node-level cross-validation described in Section 4.2.4 of the paper. Seven
physical boards (`noeud1`-`noeud7`) were used in all (see
[`../Board_Mapping.csv`](../Board_Mapping.csv)).

**Note on the gateway timestamps.** In every environment, each device ID appears
in two files whose time spans overlap by 3.5 to 8 h, although one board cannot
be at two positions at once and the sessions were successive. The mean
frequency offset of two files with the same device ID differs by a median of
3.5 Hz (maximum 25 Hz), against 68 Hz between different device IDs, which
supports the use of the same board. The absolute gateway time of at least one
session per environment is therefore not reliable; time differences within a
file (regular 30 s spacing, used for the PDR) are not affected.

Each subfolder has its own README with the exact file listing and any
environment-specific naming or mapping notes. All four subfolders are read
by a single script:

| Script | Location |
|---|---|
| `CalculPDR.m` | [`../../Experimental Results Analysis/CalculPDR.m`](../../Experimental%20Results%20Analysis/CalculPDR.m) |

## Column Format

Each file has the same 17-column structure as the aggregate files in
`By_Environment_and_Condition/` (see that folder's README for the full
column dictionary), with no header row relied upon by the reading script —
columns are read by position. Column 9 is the transmission timestamp used
to compute the expected number of transmissions (from the fixed 30-second
interval) against the number of rows actually present in the file (received
packets), giving PDR = received / expected for that node.

## Note on Physical Node Reuse (Multi-floor and Underground)

In the Multi-floor building and Underground Industrial environments, the
same physical node hardware was redeployed across floors or scenarios
during the measurement campaign. This means the number of raw files is
higher than the number of distinct physical devices:

- **Multi-floor building:** 15 files correspond to only **6** distinct
  physical node identifiers (device IDs `noeud1`–`noeud6`), each redeployed
  across the 5 floors of the building.
- **Underground Industrial:** 14 files correspond to only **7** distinct
  physical node identifiers (device IDs `noeud1`–`noeud7`), each redeployed
  across the two scenarios.

This is documented explicitly in Sections 3.2.3 and 3.2.4 of the paper and
is accounted for in the node-group identifier used for group-aware
cross-validation in Section 4.2.4 (grouping is by environment + device ID,
not by filename).
