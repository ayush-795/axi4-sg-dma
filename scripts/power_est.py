import sys, re
from collections import defaultdict

def count_toggles(vcd_path, signal_regex=r"dut\..*"):
    pat = re.compile(signal_regex)
    toggles = defaultdict(int)
    with open(vcd_path, 'r') as f:
        id2sig, last = {}, {}
        for line in f:
            if line.startswith("$var"):
                parts = line.split()
                if len(parts) >= 5:
                    id2sig[parts[3]] = parts[4]
            elif line.startswith('#') or line.startswith('$'):
                continue
            else:
                if not line.strip():
                    continue
                val = line[0]
                sig_id = line[1:].strip()
                if sig_id in id2sig and pat.match(id2sig[sig_id]):
                    if sig_id in last and last[sig_id] != val:
                        toggles[id2sig[sig_id]] += 1
                    last[sig_id] = val
    return sum(toggles.values())

if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv)>1 else "wave.vcd"
    print("Total toggles (rough):", count_toggles(path))
