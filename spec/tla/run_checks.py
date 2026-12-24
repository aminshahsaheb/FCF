#!/usr/bin/env python3
"""Generate TLC configs, run them, and print a result table.
Usage: python3 run_checks.py [--all] [case ...]   (default: fast cases only; --all adds the heavy case)
Requires Java 21+ and tla2tools.jar in the current directory (or TLA2TOOLS=/path).
Each BUG case must produce a violation of the named invariant; each PASS case must pass."""
import subprocess, sys, re, os, time, json, shutil
JAR = os.environ.get("TLA2TOOLS", "tla2tools.jar")
TLC_TIMEOUT = int(os.environ.get("TLC_TIMEOUT", "600"))

BASE = dict(Principals="{p1, p2}", Agents="{a1, a2}", Claims="{c1}",
            Capacity=1, GroupCap=2, Deadline=1, TTL=1, MaxTime=2,
            MaxVer=2, MaxGen=2, MaxTok=2, DestSupportsFence="TRUE")

def cfg(name, obligs, features, bugs=(), **over):
    p = dict(BASE); p.update(over)
    fs = "{" + ", ".join(f'"{x}"' for x in features) + "}"
    bs = "{" + ", ".join(f'"{x}"' for x in bugs) + "}"
    lines = ["SPECIFICATION Spec", "INVARIANT TypeOK NoActiveUnaccepted NoLateAcceptance NoStaleEffect NoAssignmentAfterClose NoEffectAfterClose NoFalseVerified NoUnsupportedBreach VerifiedHistoryKept NoClaimWithoutExecutor NoInvalidSettlement NoInvalidClose NoDoubleRecovery BooksSafe DestinationSafe", "CHECK_DEADLOCK FALSE",
             "CONSTANTS", f"  Obligs = {obligs}", "  NoAgent = noagent"]
    for k, v in p.items(): lines.append(f"  {k} = {v}")
    lines += [f"  Features = {fs}", f"  Bugs = {bs}"]
    open(f"cases/{name}.cfg", "w").write("\n".join(lines) + "\n")

os.makedirs("cases", exist_ok=True)
O1, O2 = "{o1}", "{o1, o2}"
CASES = [  # name, obligs, features, bugs, expect ("pass" or violated invariant)
 ("pass_assign_evidence",   O1, ["Assign", "Evidence"], [], "pass"),
 ("pass_multiclaim",        O1, ["Assign", "Evidence", "Remedy"], [], "pass"),
 ("pass_remedy_group",      O2, ["Evidence", "Remedy"], [], "pass"),
 ("pass_reserve_fencing",   O2, ["Reserve"], [], "pass"),
 ("pass_reserve_no_fence_support", O2, ["Reserve"], [], "pass"),
 ("bug_NoVersionBinding",   O1, [], ["NoVersionBinding"], "NoActiveUnaccepted"),
 ("bug_AcceptAfterExpiry",  O1, [], ["AcceptAfterExpiry"], "NoLateAcceptance"),
 ("bug_NoFence",            O1, ["Assign"], ["NoFence"], "NoStaleEffect"),
 ("bug_CloseKeepsAssignment", O1, ["Assign", "Evidence", "Remedy"], ["CloseKeepsAssignment"], "NoAssignmentAfterClose"),
 ("bug_TrustClaim",         O1, ["Assign", "Evidence"], ["TrustClaim"], "NoFalseVerified"),
 ("bug_BreachOnUncertain",  O1, ["Evidence"], ["BreachOnUncertain"], "NoUnsupportedBreach"),
 ("bug_OverturnWithoutChallenge", O1, ["Evidence"], ["OverturnWithoutChallenge"], "VerifiedHistoryKept"),
 ("bug_ReceiptIsSettlement",O1, ["Evidence", "Remedy"], ["ReceiptIsSettlement"], "NoInvalidSettlement"),
 ("bug_CloseWithPending",   O1, ["Evidence", "Remedy"], ["CloseWithPending"], "NoInvalidClose"),
 ("bug_CloseWithoutResidual",O1, ["Evidence", "Remedy"], ["CloseWithoutResidual"], "NoInvalidClose"),
 ("bug_NoGroupCap",         O2, ["Evidence", "Remedy"], ["NoGroupCap"], "NoDoubleRecovery"),
 ("bug_ReleaseWithoutFence",O2, ["Reserve"], ["ReleaseWithoutFence"], "DestinationSafe"),
]
args = sys.argv[1:]
RUN_ALL = "--all" in args
only = [a for a in args if not a.startswith("--")]
HEAVY = set()   # cases to run only with --all (none at the moment; all 17 cases take about 3 minutes)
rows = []
for name, ob, fe, bu, expect in CASES:
    if only and name not in only: continue
    if not only and not RUN_ALL and name in HEAVY: continue
    over = {}
    if name == "pass_reserve_no_fence_support": over = {"DestSupportsFence": "FALSE"}
    if name == "pass_remedy_group": over = {"Principals": "{p1}", "MaxVer": 1, "MaxTime": 1, "GroupCap": 1}
    if name == "pass_multiclaim": over = {"Principals": "{p1}", "Claims": "{c1, c2}", "MaxVer": 1, "MaxTime": 1, "MaxGen": 1, "GroupCap": 1, "Agents": "{a1}"}
    cfg(name, ob, fe, bu, **over)
    t0 = time.time()
    try:
        r = subprocess.run(["java", "-XX:+UseParallelGC", "-cp", JAR, "tlc2.TLC", "-workers", "auto",
                            "-metadir", f"/tmp/tlc_{name}", "-config", f"cases/{name}.cfg", "FCF_Core.tla"],
                           capture_output=True, text=True, timeout=TLC_TIMEOUT)
        out = r.stdout + r.stderr
    except subprocess.TimeoutExpired:
        out = "TIMEOUT"
    shutil.rmtree(f"/tmp/tlc_{name}", ignore_errors=True)
    dt = time.time() - t0
    m = re.search(r"(\d+) states generated, (\d+) distinct states found", out)
    states = (m.group(1), m.group(2)) if m else ("?", "?")
    depth = re.search(r"depth of the complete state graph search is (\d+)", out)
    viol = re.search(r"Invariant (\w+) is violated", out)
    if "TIMEOUT" == out: status = "TIMEOUT"
    elif "No error has been found" in out: status = "pass"
    elif viol: status = "violated:" + viol.group(1)
    else: status = "ERROR"
    ok = (status == "pass" and expect == "pass") or (status == f"violated:{expect}")
    rows.append(dict(case=name, expect=expect, status=status, ok=ok, distinct=states[1], generated=states[0],
                     seconds=round(dt, 1)))
    print(f"{'OK ' if ok else 'BAD'} {name:34s} expect={expect:22s} got={status:34s} distinct={states[1]:>10s} {dt:6.1f}s", flush=True)
    if status == "ERROR": print(out[-1500:])
prev = {}
if os.path.exists("results.json"):
    prev = {r["case"]: r for r in json.load(open("results.json"))}
for r in rows: prev[r["case"]] = r
json.dump(list(prev.values()), open("results.json", "w"), indent=1)
rows = list(prev.values())
sys.exit(0 if all(r["ok"] for r in rows) else 1)
