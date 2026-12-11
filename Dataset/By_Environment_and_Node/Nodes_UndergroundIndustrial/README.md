# Raw Per-Node Files — Underground Industrial Environment

14 files, across Scenario 1 and Scenario 2 (see Section 3.2.4 and Table 5
of the paper). Read by
[`../../../Experimental Results Analysis/CalculPDR.m`](../../../Experimental%20Results%20Analysis/CalculPDR.m).

```
Node1_UP_LOS.csv
Node2_UP_LOS.csv
Node3_UP_LOS.csv
Node4_LI7UP_NLOS.csv
Node5_BTUP_NLOS.csv
Node6_LCSE2UP_NLOS.csv
Node7_LI3UP_NLOS.csv
Node1_UP_NLOS.csv
Node2_UP_NLOS.csv
Node3_UP_NLOS.csv
Node4_UP_NLOS.csv
Node5_LCSE1UP_NLOS.csv
Node6_LAIUP_NLOS.csv
Node7_LEPEUP_NLOS.csv
```

**Scenario mapping.** Filenames do not carry an explicit "Scenario1" /
"Scenario2" label. As described in Section 3.2.4 of the paper, Scenario 1 has
nodes 1-3 in LOS and nodes 4-7 in NLOS, and Scenario 2 has seven NLOS nodes.
The mapping, hard-coded in `CalculPDR.m` and used to build
`../../By_Environment_and_Condition/UndergroundIndustrial_Scenario1.csv` and
`UndergroundIndustrial_Scenario2.csv`, follows the two recording sessions:

- **Scenario 1** (session starting at 11:30 UTC on 4 July 2025): the first 7 files above.
- **Scenario 2** (session starting at 14:12 UTC): the last 7 files above.

Note that the same physical node hardware was reused across the two
scenarios (see Section 3.2.4 of the paper): the 14 files above correspond
to only 7 distinct physical devices.

**Row-count note.** `Node6_LAIUP_NLOS.csv` contains noticeably fewer
transmission-attempt rows than the other files in this folder (roughly a
quarter of the typical count), consistent with a shorter measurement
session for this particular node/position rather than a data error; PDR is
computed the same way regardless (received / expected, from the node's own
timestamp span).

Each file contains one row per packet received by the gateway (17 columns, no header
names relied upon -- columns are read by position; column 9 is the transmission
timestamp). Undelivered transmissions are not recorded: the expected number of
transmissions is computed from the first and last timestamps and the fixed 30-second
interval, so that PDR = packets received / expected transmissions.
