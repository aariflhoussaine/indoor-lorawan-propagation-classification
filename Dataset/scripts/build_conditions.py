"""Rebuild the per-condition files (By_Environment_and_Condition format) from the original
per-node files, so that each condition file is exactly the concatenation of its per-node files."""
import csv, os, re, sys, datetime as dt
SRC, DST = sys.argv[1], sys.argv[2]
HEADER = ["DR_Time","Device_ID","Gateway_ID","FPort","Payload_hex","Bandwidth_kHz","SpreadingFactor_SF",
          "CodingRate","Frequency_Hz","DR_Timestamp","Airtime_s","RSSI_dBm","ChannelRSSI_dBm","SNR_dB",
          "FrequencyOffset_Hz","ChannelIndex","QoS","Conditions_1","Source_file"]
# Underground scenarios, grouped by the start time of the per-node files (Scenario 1 = the session
# that starts at 11:30 on 4 July and contains the LOS nodes 1-3; Scenario 2 = the session at 14:12).
UG = {"Node1_UP_LOS":"Scenario1","Node2_UP_LOS":"Scenario1","Node3_UP_LOS":"Scenario1",
      "Node4_LI7UP_NLOS":"Scenario1","Node5_BTUP_NLOS":"Scenario1","Node6_LCSE2UP_NLOS":"Scenario1",
      "Node7_LI3UP_NLOS":"Scenario1",
      "Node1_UP_NLOS":"Scenario2","Node2_UP_NLOS":"Scenario2","Node3_UP_NLOS":"Scenario2",
      "Node4_UP_NLOS":"Scenario2","Node5_LCSE1UP_NLOS":"Scenario2","Node6_LAIUP_NLOS":"Scenario2",
      "Node7_LEPEUP_NLOS":"Scenario2"}
def target(folder, name):
    """-> (condition file, Device_ID label to use, Conditions_1)"""
    if folder == "Nodes_Laboratory":
        k = re.match(r"Node(\d)_Labo_(N?LOS)", name)
        return f"Laboratory_{k.group(2)}.csv", None, ""
    if folder == "Nodes_Residential":
        k = re.match(r"Node(\d)_(N?LOS)_", name)
        return f"Residential_{k.group(2)}.csv", f"Node{k.group(1)}", ""   # position label, as in the original aggregate
    if folder == "Nodes_MultiFloorBuilding":
        return "MultiFloorBuilding_NLOS.csv", None, ""
    if folder == "Nodes_UndergroundIndustrial":
        return f"UndergroundIndustrial_{UG[name]}.csv", None, ("LOS" if "_LOS" in name else "NLOS")
    raise ValueError(folder)
def fnum(s):  # keep the original aggregate number style (e.g. 4.0)
    return "" if s == "" else (s if "." in s else s + ".0")
out = {}
for folder in sorted(os.listdir(SRC)):
    p = os.path.join(SRC, folder)
    if not os.path.isdir(p): continue
    for fn in sorted(os.listdir(p)):
        if not fn.endswith(".csv"): continue
        name = fn[:-4]; cfile, label, cond = target(folder, name)
        with open(os.path.join(p, fn), encoding="utf-8", errors="replace") as f:
            for line in f:
                line = line.rstrip("\r\n")
                if not line: continue
                q = line.split(";") if ";" in line else line.split(",")
                if len(q) < 17 or q[0] == "device_id": continue
                t = dt.datetime.strptime(q[8], "%Y-%m-%dT%H:%M:%S.%fZ").replace(tzinfo=dt.timezone.utc).timestamp()
                row = [f"{t:.6f}", label or q[0], q[10], q[1], q[2], q[3], q[4], q[5], q[6], fnum(q[7]), q[9],
                       q[11], q[12], q[13], q[14], fnum(q[15]), q[16], cond, f"{folder}/{fn}"]
                out.setdefault(cfile, []).append((t, row))
os.makedirs(DST, exist_ok=True)
for cfile, rows in sorted(out.items()):
    rows.sort(key=lambda x: x[0])
    ug = cfile.startswith("Underground")
    keep = [i for i, h in enumerate(HEADER) if ug or h != "Conditions_1"]   # Conditions_1 only for underground, as in the original files
    with open(os.path.join(DST, cfile), "w", newline="", encoding="utf-8") as g:
        w = csv.writer(g, delimiter=";", lineterminator="\n"); w.writerow([HEADER[i] for i in keep])
        for _, r in rows: w.writerow([r[i] for i in keep])
    print(f"{cfile:38s} {len(rows):6d} rows")
