import argparse
import json
import math
import statistics
from collections import defaultdict
from pathlib import Path


def read_runs(paths):
    samples = defaultdict(list)
    metadata = None
    expected = {"edit_120": 6, "edit_18000": 6, "grep_result": 5, "save_shfmt": 6, "input_to_change": 119}
    for path in paths:
        with path.open() as log:
            rows = [json.loads(line) for line in log]
        if not rows or rows[-1].get("complete") is not True:
            raise SystemExit(f"Incomplete benchmark in {path}")
        header = rows[0].copy()
        startup = header.pop("startup_ms")
        header.pop("config")
        if header.get("schema") != 5 or metadata not in (None, header):
            raise SystemExit(f"Incompatible benchmark in {path}")
        metadata = header
        samples["startup"].append(startup)
        counts = defaultdict(int)
        for row in rows[1:-1]:
            name = row["action"]
            counts[name] += 1
            if counts[name] != row["iteration"]:
                raise SystemExit(f"Missing or repeated sample in {path}")
            if row["iteration"] > 1:
                samples[name].append(row["ms"])
                if name == "input_to_change":
                    samples["input_to_buffer"].append(row["buffer_ms"])
                    samples["input_dispatch"].append(row["dispatch_ms"])
            elif name == "input_to_change":
                samples["first_key"].append(row["ms"])
        if counts != expected:
            raise SystemExit(f"Unexpected sample counts in {path}")
    for times in samples.values():
        if not all(math.isfinite(t) and t >= 0 for t in times):
            raise SystemExit("Invalid timing")
        times.sort()
    return metadata, samples


def quantile(times, p):
    return times[math.ceil(p * len(times)) - 1]


def main():
    parser = argparse.ArgumentParser(description="Summarize Neovim timings in ms and compare matching runs.")
    parser.add_argument("logs", type=Path, nargs="+")
    parser.add_argument("--baseline", type=Path, nargs="+")
    args = parser.parse_args()
    metadata, samples = read_runs(args.logs)
    baseline = {}
    if args.baseline:
        previous, baseline = read_runs(args.baseline)
        if previous != metadata or len(args.logs) != len(args.baseline) or len(args.logs) < 3:
            raise SystemExit("Use equal sets of at least three runs with matching profiles and workloads")
    print(metadata)
    print(f"{'action':18} {'n':>5} {'p50':>8} {'p95':>8} {'p99':>8} {'max':>8}  baseline p50")
    failed = []
    for name, times in samples.items():
        median = statistics.median(times)
        p95 = quantile(times, 0.95)
        p99 = quantile(times, 0.99)
        report = f"{name:18} {len(times):5} {median:8.2f} {p95:8.2f} {p99:8.2f} {times[-1]:8.2f}"
        if baseline:
            old = statistics.median(baseline[name])
            report += f"  {old:8.2f}"
            if median > old + max(0.5, 0.25 * old):
                failed.append(name + " p50")
            if len(times) >= 100:
                tail = quantile(baseline[name], 0.95)
                if p95 > tail + max(1.0, 0.35 * tail):
                    failed.append(name + " p95")
        print(report)
    if failed:
        raise SystemExit("Regression in " + ", ".join(failed))


if __name__ == "__main__":
    main()
