"""Check that each rebuilt condition file holds exactly the rows of its per-node files."""
import csv, os, sys, collections, datetime as dt
SRC, DST = sys.argv[1], sys.argv[2]
ok_all = True; total = 0
by_src = collections.defaultdict(list)
for fn in sorted(f for f in os.listdir(DST) if f.endswith(".csv")):
    for r in csv.DictReader(open(os.path.join(DST, fn), encoding="utf-8"), delimiter=";"):
        by_src[r["Source_file"]].append(r)
for folder in sorted(d for d in os.listdir(SRC) if os.path.isdir(os.path.join(SRC, d))):
    for fn in sorted(f for f in os.listdir(os.path.join(SRC, folder)) if f.endswith(".csv")):
        orig = []
        for line in open(os.path.join(SRC, folder, fn), encoding="utf-8", errors="replace"):
            line = line.rstrip("\r\n"); q = line.split(";") if ";" in line else line.split(",")
            if len(q) >= 17 and q[0] != "device_id": orig.append(q)
        new = by_src[f"{folder}/{fn}"]
        def k_o(q): return (dt.datetime.strptime(q[8], "%Y-%m-%dT%H:%M:%S.%fZ").replace(tzinfo=dt.timezone.utc).timestamp(),
                            q[6], q[11], q[12], q[13], q[14], q[2], q[9])
        def k_n(r): return (float(r["DR_Time"]), r["Frequency_Hz"], r["RSSI_dBm"], r["ChannelRSSI_dBm"], r["SNR_dB"],
                            r["FrequencyOffset_Hz"], r["Payload_hex"], r["Airtime_s"])
        A = sorted(k_o(q) for q in orig); B = sorted(k_n(r) for r in new)
        ok = len(A) == len(B) and all(abs(a[0]-b[0]) < 1e-5 and a[1:] == b[1:] for a, b in zip(A, B))
        ok_all &= ok; total += len(A)
        if not ok: print("MISMATCH", folder, fn, len(A), len(B))
print(f"{total} rows checked from {len(by_src)} per-node files:", "ALL OK" if ok_all else "MISMATCH")
