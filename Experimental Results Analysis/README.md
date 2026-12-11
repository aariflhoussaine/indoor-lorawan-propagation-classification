# Experimental Results Analysis

MATLAB scripts reproducing the empirical radio link characterization
presented in Section 4.1 of the paper (RSSI, frequency resilience, SNR,
multi-dimensional correlation, and Packet Delivery Rate). This folder
contains **scripts only** — all data is kept separately under
[`../Dataset/`](../Dataset/), so the same raw files can be reused by both the
MATLAB scripts here and the Python notebook in
[`../Machine Learning-Based Environment Classification/`](../Machine%20Learning-Based%20Environment%20Classification/)
without duplication.

## Scripts and Corresponding Paper Output

| Script | Paper figure/table | Reads from | Description |
|---|---|---|---|
| `rssi_boxplot_by_environment.m` | Figure 10 | `Dataset/By_Environment_and_Condition/` | RSSI distribution across environments, conditions and scenarios |
| `rssi_vs_frequency.m` | Figure 11 | `Dataset/By_Environment_and_Condition/` | Average RSSI per frequency channel, with ±1 SD error bars |
| `snr_histograms_by_environment.m` | Figure 12 | `Dataset/By_Environment_and_Condition/` | SNR distribution (relative-frequency histograms, 0.25 dB bins) |
| `correlation_3d.m` | Figure 13 and Spearman table | `Dataset/By_Environment_and_Condition/` (panels a, c, d) and `Dataset/By_Environment_and_Node/Nodes_MultiFloorBuilding/` (panel b) | SNR–RSSI–distance 3D scatter plots, one panel per environment; also writes the Spearman rank correlations of RSSI and SNR with distance (`correlation_spearman.csv`) |
| `CalculPDR.m` | Table 8 | `Dataset/By_Environment_and_Node/` | Per-node Packet Delivery Rate, pooled per environment/condition with 95% Wilson confidence intervals |
| `wilson_ci.m` | (used by `CalculPDR.m`) | — | Wilson score confidence interval for a binomial proportion (helper function, not run directly) |

## Data Sources — Two Different Granularities

Three of the six scripts above (`rssi_boxplot_by_environment.m`,
`rssi_vs_frequency.m`, `snr_histograms_by_environment.m`) and three panels of
`correlation_3d.m` read the **aggregate, per-environment-and-condition** CSV files from
[`../Dataset/By_Environment_and_Condition/`](../Dataset/By_Environment_and_Condition/).
These files contain only successfully received packets and are sufficient
for RSSI/SNR/frequency/distance analysis.

`CalculPDR.m` and panel (b) of `correlation_3d.m` are the exceptions.

**Panel (b) of `correlation_3d.m`** reads the 15 per-node files of the
multi-floor building. Table 4 gives one distance per *deployment* (floor and
position), and the same hardware was reused across floors (15 deployments,
6 distinct `Device_ID`s), so a `Device_ID` does not identify a distance. The
aggregate file has no floor/position column, so each per-node file is treated
as one deployment and receives its Table 4 distance (26 to 48.2 m). These files
have no header row, so columns are read by position
(13 = `ChannelRSSI_dBm`, 14 = `SNR_dB`); packets with a missing SNR are dropped
(12,398 of 12,500 packets are plotted).

`CalculPDR.m` computes the PDR: computing a Packet Delivery Rate requires
knowing every transmission *attempt*, including packets that were never
received, which is only recoverable from the **per-node** raw files (one CSV
per physical node, spanning its full transmission timeline) in
[`../Dataset/By_Environment_and_Node/`](../Dataset/By_Environment_and_Node/).
This is why PDR calculation uses a separate, finer-grained data source.

## Running the Scripts

All scripts assume MATLAB's current working directory is this folder
(`Experimental Results Analysis/`) and use relative paths (`../Dataset/...`)
accordingly. Each script can be run independently and directly (no shared
setup script is required); each writes its output figure (PDF) and a CSV of the
exact plotted values into the subfolder [`resultats_matlab/`](resultats_matlab/),
created automatically on first run. Only the files used in the paper are saved:

| Script | Files written to `resultats_matlab/` |
|---|---|
| `rssi_boxplot_by_environment.m` | `Fig10.pdf`, `rssi_boxplot_data_summary.csv` |
| `rssi_vs_frequency.m` | `Fig11.pdf`, `rssi_vs_frequency_data.csv` |
| `snr_histograms_by_environment.m` | `Fig12.pdf`, `snr_histogram_data.csv` |
| `correlation_3d.m` | `Fig13.pdf`, `correlation_3d_data_all.csv`, `correlation_spearman.csv` (Spearman table) |
| `CalculPDR.m` | `Table7_PDR_with_CI.csv` (PDR table of the paper) |
| `pdr_session_window_and_node_tests.m` | `PDR_session_window.csv`, `PDR_session_window_summary.csv` (session-window PDR, Section 4.1), `Node_level_tests.csv`, `Node_level_env_means.csv` (tests with the per-node recording as the unit, Section 4.1) |

```matlab
% From within MATLAB, with the current folder set to
% "Experimental Results Analysis/":
run('rssi_boxplot_by_environment.m')
run('rssi_vs_frequency.m')
run('snr_histograms_by_environment.m')
run('correlation_3d.m')   % also writes correlation_spearman.csv
run('CalculPDR.m')   % also prints a ready-to-paste LaTeX version of Table 8
run('pdr_session_window_and_node_tests.m')   % session-window PDR and node-level tests
```

## Notes on `CalculPDR.m`

- Consolidates what were previously four separate per-environment scripts
  into a single script, to avoid duplicating the PDR-calculation logic
  (`calculerPDR_fromTable`, Wilson interval pooling) four times.
- The Underground Industrial environment's Scenario 1 / Scenario 2 mapping
  is reconstructed from filenames via an explicit lookup table inside the
  script (filenames do not carry an explicit scenario label); see the
  comment block at the top of the script and
  [`../Dataset/By_Environment_and_Node/Nodes_UndergroundIndustrial/README.md`](../Dataset/By_Environment_and_Node/Nodes_UndergroundIndustrial/README.md)
  for the full mapping.
- Outputs `resultats_matlab/Table7_PDR_with_CI.csv`, matching Table 8 of the
  manuscript (Environment, Config, PDR %, 95% CI, Mean PDR %); the file name
  keeps the numbering of an earlier version of the manuscript.
- **Definition.** The PDR of a node is the number of received packets divided
  by the expected number, floor(T / 30 s) + 1, where T is the time between the
  first and the last packet received from that node. Packets lost before the
  first or after the last received packet are not counted, so the PDR is the
  delivery rate within that window and may overestimate the rate over the whole
  campaign. Counts are pooled per condition, the 95 % Wilson intervals are
  computed on the pooled counts (they assume independent packets and are
  therefore optimistic: they are descriptive, not formal tests), and the
  "Mean PDR" of an environment is the unweighted mean of its condition PDRs.

## Notes on `correlation_3d.m`

- Colour encodes distance in panels (b) and (c); in panel (c) LOS and NLOS are
  distinguished by marker shape.
- Besides the figure, it writes one CSV per panel
  (`correlation_3d_data_all.csv`, the exact plotted points) and
  `correlation_spearman.csv`: Spearman rank correlations of RSSI and SNR with
  distance per environment and condition, computed on those same points
  (`n` = packets with valid RSSI, SNR and distance). The table printed in the
  console and the manuscript's Spearman table should match.

## Known Data Note (RSSI vs. Channel RSSI)

`RSSI_dBm` and `ChannelRSSI_dBm` are two distinct fields in the dataset:
`RSSI_dBm` is the network server's SNR-adjusted signal estimate, while
`ChannelRSSI_dBm` is the raw, uncorrected per-channel receiver reading. Some
scripts explicitly use `ChannelRSSI_dBm` (`rssi_vs_frequency.m`,
`correlation_3d.m`) to keep the plotted quantity statistically independent
of SNR; this is documented in-line in those scripts and in
[`../Dataset/By_Environment_and_Condition/README.md`](../Dataset/By_Environment_and_Condition/README.md).
