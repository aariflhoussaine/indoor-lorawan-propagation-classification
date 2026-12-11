# Node-RED Flows

Node-RED flow configurations used during data collection, exported directly
from the Node-RED editor (`Menu → Export → Clipboard/File`, full flow). These
are the flows referenced in Section 3.1.3 of the paper ("The data received is
then processed in real time by the Node-RED platform, which filters, decodes
and structures it before automatically exporting it to a CSV file").

## `nodered_flow_underground_industrial.json`

The flow used to collect the **Underground Industrial** environment dataset
(Section 3.2.4 of the paper; CSV outputs in
[`../By_Environment_and_Node/Nodes_UndergroundIndustrial/`](../By_Environment_and_Node/Nodes_UndergroundIndustrial/)
and the aggregate
[`../By_Environment_and_Condition/UndergroundIndustrial_Scenario1.csv`](../By_Environment_and_Condition/UndergroundIndustrial_Scenario1.csv) /
[`UndergroundIndustrial_Scenario2.csv`](../By_Environment_and_Condition/UndergroundIndustrial_Scenario2.csv)).

**Structure.** One MQTT broker node connects to The Things Network's EU1
endpoint (`eu1.cloud.thethings.network:1883`), feeding **seven parallel
pipelines**, one per physical node (`noeud1`–`noeud7`):

```
[mqtt in: v3/.../devices/noeudN/up] -> [function: parse + format] -> [file: append to CSV]
```

**MQTT broker settings** (from the exported `mqtt-broker` node): server
`eu1.cloud.thethings.network`, port 1883, MQTT protocol version 3.1.1,
clean session, keep-alive 60 s, subscriptions with QoS 0, no TLS. The
username and password (the TTN application API key) are not part of the
exported file and must be entered in the broker node after import.

- **`mqtt in`** — subscribes to the uplink topic for one node
  (`v3/datacollect@ttn/devices/noeudN/up`), receiving the raw JSON uplink
  message published by TTN each time that node's packet is received by the
  gateway.
- **`function`** — parses the TTN uplink JSON (`uplink_message`, `settings`,
  `rx_metadata`) and reformats it into the 17-field, semicolon-delimited row
  used throughout this dataset (`device_id`, `f_port`, `frm_payload`,
  `bandwidth`, `spreading_factor`, `coding_rate`, `frequency`,
  `dr_timestamp`, `dr_time`, `airtime`, `gw_id`, `rssi`, `channel_rssi`,
  `snr`, `frequency_offset`, `channel_index`, `qos`), writing a header row
  once per session.
- **`file`** — appends each formatted row to that node's dedicated CSV file
  (e.g. `Node1_UP_NLOS.csv`, `Node6_LAIUP_NLOS.csv`).

**Note.** The exported flow's file-node paths and per-node output filenames
reflect the state of the flow at the time of the last edit; node output
targets were repointed between the two measurement scenarios described in
Section 3.2.4 of the paper (see
[`../By_Environment_and_Node/Nodes_UndergroundIndustrial/README.md`](../By_Environment_and_Node/Nodes_UndergroundIndustrial/README.md)
for the reconstructed Scenario 1 / Scenario 2 mapping), so this single
exported file represents the flow's structure and per-field parsing logic
rather than a literal record of which scenario was being collected at every
moment.

**Importing this flow.** In the Node-RED editor: `Menu → Import`, paste or
select this file, then update each `file` node's output path to a location
on your own machine before deploying — the paths saved in this export point
to the original data-collection machine and will not exist elsewhere.

## Flows for the other three environments

The flows of the other three environments are archived next to the
underground flow, exported in the same way and without credentials:

| File | Environment | Pipelines (`mqtt in` -> `function` -> `file`) | Output files named in the export |
|---|---|---|---|
| `nodered_flow_laboratory.json` | Laboratory | 4 (`noeud1`-`noeud4`) | `Node1_NLOS.csv` ... `Node4_NLOS.csv` |
| `nodered_flow_multifloor_building.json` | Multi-floor building | 15 (`noeud1`-`noeud15`) | `Node1_NLOS.csv` ... `Node15_NLOS.csv` |
| `nodered_flow_residential.json` | Residential | 9 (`noeud1`-`noeud9`) | `Node1_NLOS.csv` ... `Node9_NLOS.csv` |
| `nodered_flow_underground_industrial.json` | Underground industrial | 7 (`noeud1`-`noeud7`) | `Node1_UP_NLOS.csv` ... `Node7_LEPEUP_NLOS.csv` |

**What is identical across the four flows** (checked by comparing the
exported files): the `function` code that parses the TTN uplink message
(identical in all four flows once whitespace is ignored), the 17-field
semicolon-delimited output row, the append mode of the `file` nodes
(`overwriteFile: false`), and the MQTT broker settings (server
`eu1.cloud.thethings.network`, port 1883, protocol version 3.1.1, clean
session, keep-alive 60 s, subscriptions with QoS 0, no TLS). Only the number of
pipelines, the subscribed topics and the output file paths differ. Each
pipeline reads only the first gateway entry of the message (`rx_metadata[0]`).

**Reading these exports.**

- The output file names in the three exports are generic (`NodeK_NLOS.csv`,
  whatever the condition). The files of this repository were named per
  deployment (position, floor, LOS/NLOS condition) after collection; the
  `By_Environment_and_Node/` README of each environment lists the names.
- An export lists the device topics that were subscribed, not which of them were
  active in a given recording session; that information is not part of the
  export.
- As for the underground flow, the output paths point to the original
  data-collection machine and must be changed before importing the flow
  elsewhere, and the TTN application API key (broker username and password) is not part of the exports.
