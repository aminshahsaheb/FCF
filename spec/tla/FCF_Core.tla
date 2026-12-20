------------------------------ MODULE FCF_Core ------------------------------
(***************************************************************************)
(* FCF Core, bounded model, v0.4.                                          *)
(*                                                                         *)
(* STATUS: research draft. This module is checked with TLC on tiny         *)
(* constants (see formal/README.md). A passing run means "no violation in  *)
(* the explored bounded state space", not a proof, and not a statement     *)
(* about any real system.                                                  *)
(*                                                                         *)
(* Scope: one commitment per obligation, six independent regions           *)
(* (lifecycle, performance per claim, observation per claim, dispute,      *)
(* remedy, assignment), a destination with optional fencing, a conserved   *)
(* recovery group. Evidence authenticity is abstracted: the environment    *)
(* has a ground truth and an honest-but-fallible sensor.                   *)
(*                                                                         *)
(* Every guard has a switch in Bugs. Removing a guard must make TLC find   *)
(* a counterexample; otherwise the invariant has no teeth.                 *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

CONSTANTS
  Obligs, Principals, Agents, NoAgent, Claims,
  Capacity, GroupCap, Deadline, TTL, MaxTime, MaxVer, MaxGen, MaxTok,
  DestSupportsFence,
  Features,   \* subset of {"Assign","Evidence","Remedy","Reserve"}
  Bugs        \* subset of the bug names used below

ASSUME /\ NoAgent \notin Agents
       /\ Capacity \in Nat /\ GroupCap \in Nat

LifeStates    == {"PROPOSED", "ACCEPTED", "ACTIVE", "CLOSED", "EXPIRED"}
PerfStates    == {"PENDING", "CLAIMED", "VERIFIED", "BREACHED"}
ObsStates     == {"NOT_OBSERVED", "CURRENT", "STALE", "CONFLICTING", "UNKNOWN"}
BasisStates   == {"NONE", "EVIDENCE", "JUDGMENT"}
DisputeStates == {"NONE", "OPEN", "ADJUDICATED"}
RemedyStates  == {"NONE", "DUE", "SETTLED", "DEFAULTED"}
ResStates     == {"NONE", "HELD", "UNKNOWN", "RELEASING"}
Uncertain     == {"NOT_OBSERVED", "STALE", "CONFLICTING", "UNKNOWN"}

VARIABLES
  life, ver, acc, now,                         \* lifecycle and acceptance
  assign, gen, inflight, staleEffect,          \* assignment and destination effects
  truth, perf, basis, obs, obsVal,             \* evidence, per claim
  decObs, decVal, claimedBy,
  dispute, remedy, receipt, settleEv, resid,   \* dispute and remedy
  coll, collected,                             \* conserved recovery group
  rs, tok, rqIn, destMin, destApp              \* reservation and fencing

lifeV   == <<life, ver, acc>>
asgV    == <<assign, gen, inflight, staleEffect>>
evV     == <<truth, perf, basis, obs, obsVal, decObs, decVal, claimedBy>>
remV    == <<dispute, remedy, receipt, settleEv, resid, coll, collected>>
resV    == <<rs, tok, rqIn, destMin, destApp>>
vars    == <<lifeV, now, asgV, evV, remV, resV>>

Booked == Cardinality({o \in Obligs : rs[o] # "NONE"})
DestUsed == Cardinality({o \in Obligs : destApp[o] > 0})
MayHold(o) == destApp[o] > 0 \/ (rqIn[o] > 0 /\ rqIn[o] > destMin[o])

DerivedPerf(o) ==
  IF \E c \in Claims : perf[o][c] = "BREACHED" THEN "BREACHED"
  ELSE IF \A c \in Claims : perf[o][c] = "VERIFIED" THEN "VERIFIED"
  ELSE IF \E c \in Claims : perf[o][c] = "VERIFIED" THEN "PARTIALLY_VERIFIED"
  ELSE IF \E c \in Claims : perf[o][c] = "CLAIMED" THEN "CLAIMED"
  ELSE "PENDING"

Init ==
  /\ life = [o \in Obligs |-> "PROPOSED"]
  /\ ver = [o \in Obligs |-> 1]
  /\ acc = [o \in Obligs |-> [p \in Principals |-> 0]]
  /\ now = 0
  /\ assign = [o \in Obligs |-> NoAgent]
  /\ gen = [o \in Obligs |-> 0]
  /\ inflight = {}
  /\ staleEffect = FALSE
  /\ truth = [o \in Obligs |-> [c \in Claims |-> "NOTDONE"]]
  /\ perf = [o \in Obligs |-> [c \in Claims |-> "PENDING"]]
  /\ basis = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ obs = [o \in Obligs |-> [c \in Claims |-> "NOT_OBSERVED"]]
  /\ obsVal = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ decObs = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ decVal = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ claimedBy = [o \in Obligs |-> [c \in Claims |-> NoAgent]]
  /\ dispute = [o \in Obligs |-> "NONE"]
  /\ remedy = [o \in Obligs |-> "NONE"]
  /\ receipt = [o \in Obligs |-> FALSE]
  /\ settleEv = [o \in Obligs |-> FALSE]
  /\ resid = [o \in Obligs |-> FALSE]
  /\ coll = [o \in Obligs |-> 0]
  /\ collected = 0
  /\ rs = [o \in Obligs |-> "NONE"]
  /\ tok = [o \in Obligs |-> 0]
  /\ rqIn = [o \in Obligs |-> 0]
  /\ destMin = [o \in Obligs |-> 0]
  /\ destApp = [o \in Obligs |-> 0]

(* ------------------------------ lifecycle ------------------------------ *)
Tick ==
  /\ now < MaxTime /\ now' = now + 1
  /\ UNCHANGED <<lifeV, asgV, evV, remV, resV>>

Amend(o) ==     \* rulebook or commitment text changes: acceptances are bound to the version
  /\ life[o] \in {"PROPOSED", "ACCEPTED"} /\ ver[o] < MaxVer
  /\ ver' = [ver EXCEPT ![o] = @ + 1]
  /\ IF "NoVersionBinding" \in Bugs
       THEN UNCHANGED <<acc, life>>
       ELSE /\ acc' = [acc EXCEPT ![o] = [p \in Principals |-> 0]]
            /\ life' = [life EXCEPT ![o] = "PROPOSED"]
  /\ UNCHANGED <<now, asgV, evV, remV, resV>>

Accept(o, p) ==
  /\ life[o] = "PROPOSED"
  /\ (now < TTL \/ "AcceptAfterExpiry" \in Bugs)
  /\ acc[o][p] # ver[o]
  /\ acc' = [acc EXCEPT ![o][p] = ver[o]]
  /\ UNCHANGED <<life, ver, now, asgV, evV, remV, resV>>

Commit(o) ==
  /\ life[o] = "PROPOSED" /\ \A p \in Principals : acc[o][p] = ver[o]
  /\ life' = [life EXCEPT ![o] = "ACCEPTED"]
  /\ UNCHANGED <<ver, acc, now, asgV, evV, remV, resV>>

Expire(o) ==
  /\ life[o] = "PROPOSED" /\ now >= TTL
  /\ life' = [life EXCEPT ![o] = "EXPIRED"]
  /\ UNCHANGED <<ver, acc, now, asgV, evV, remV, resV>>

Activate(o) ==
  /\ life[o] = "ACCEPTED"
  /\ \/ \A p \in Principals : acc[o][p] = ver[o]
     \/ "NoVersionBinding" \in Bugs
  /\ life' = [life EXCEPT ![o] = "ACTIVE"]
  /\ UNCHANGED <<ver, acc, now, asgV, evV, remV, resV>>

(* ------------------------------ assignment ----------------------------- *)
Assign(o, a) ==
  /\ life[o] = "ACTIVE" /\ gen[o] < MaxGen
  /\ assign' = [assign EXCEPT ![o] = a]
  /\ gen' = [gen EXCEPT ![o] = @ + 1]
  /\ UNCHANGED <<lifeV, now, inflight, staleEffect, evV, remV, resV>>

Unassign(o) ==  \* executor revoked: the debt stays, only the permission to execute goes
  /\ assign[o] # NoAgent /\ gen[o] < MaxGen
  /\ assign' = [assign EXCEPT ![o] = NoAgent]
  /\ gen' = [gen EXCEPT ![o] = @ + 1]
  /\ UNCHANGED <<lifeV, now, inflight, staleEffect, evV, remV, resV>>

Send(o, a, c) ==  \* an agent emits an effect request toward the destination
  /\ life[o] = "ACTIVE" /\ assign[o] = a
  /\ inflight' = inflight \cup {<<o, a, gen[o], c>>}
  /\ UNCHANGED <<lifeV, now, assign, gen, staleEffect, evV, remV, resV>>

Deliver(o, a, g, c) ==   \* the destination decides; a fence token rejects stale generations
  /\ <<o, a, g, c>> \in inflight
  /\ LET valid == life[o] = "ACTIVE" /\ g = gen[o] /\ assign[o] = a
     IN /\ inflight' = inflight \ {<<o, a, g, c>>}
        /\ IF valid \/ "NoFence" \in Bugs
             THEN /\ truth' = [truth EXCEPT ![o][c] = "DONE"]
                  /\ staleEffect' = (staleEffect \/ ~valid)
             ELSE UNCHANGED <<truth, staleEffect>>
  /\ UNCHANGED <<lifeV, now, assign, gen, perf, basis, obs, obsVal,
                 decObs, decVal, claimedBy, remV, resV>>

Claim(o, c, a) ==
  /\ life[o] = "ACTIVE" /\ assign[o] = a /\ perf[o][c] = "PENDING"
  /\ perf' = [perf EXCEPT ![o][c] = "CLAIMED"]
  /\ claimedBy' = [claimedBy EXCEPT ![o][c] = a]
  /\ UNCHANGED <<lifeV, now, asgV, truth, basis, obs, obsVal, decObs, decVal, remV, resV>>

(* ------------------------------ evidence ------------------------------- *)
World(o, c) ==   \* something real happens in the world, independent of any claim
  /\ life[o] = "ACTIVE" /\ truth[o][c] = "NOTDONE"
  /\ truth' = [truth EXCEPT ![o][c] = "DONE"]
  /\ UNCHANGED <<lifeV, now, asgV, perf, basis, obs, obsVal, decObs, decVal, claimedBy, remV, resV>>

Observe(o, c) ==   \* fresh observation of the destination: the only way back to CURRENT (G3)
  /\ life[o] = "ACTIVE"
  /\ obs' = [obs EXCEPT ![o][c] = "CURRENT"]
  /\ obsVal' = [obsVal EXCEPT ![o][c] = truth[o][c]]
  /\ UNCHANGED <<lifeV, now, asgV, truth, perf, basis, decObs, decVal, claimedBy, remV, resV>>

Degrade(o, c, s) ==
  /\ obs[o][c] = "CURRENT" /\ s \in {"STALE", "UNKNOWN", "CONFLICTING"}
  /\ obs' = [obs EXCEPT ![o][c] = s]
  /\ UNCHANGED <<lifeV, now, asgV, truth, perf, basis, obsVal, decObs, decVal, claimedBy, remV, resV>>

Verify(o, c) ==   \* G1: only fresh, valid evidence verifies; a claim alone never does
  /\ life[o] = "ACTIVE" /\ perf[o][c] \in {"PENDING", "CLAIMED"}
  /\ \/ (obs[o][c] = "CURRENT" /\ obsVal[o][c] = "DONE")
     \/ ("TrustClaim" \in Bugs /\ perf[o][c] = "CLAIMED")
  /\ perf' = [perf EXCEPT ![o][c] = "VERIFIED"]
  /\ basis' = [basis EXCEPT ![o][c] = "EVIDENCE"]
  /\ UNCHANGED <<lifeV, now, asgV, truth, obs, obsVal, decObs, decVal, claimedBy, remV, resV>>

BreachEvidence(o, c) ==   \* G2: uncertainty never proves breach
  /\ life[o] = "ACTIVE" /\ now >= Deadline /\ perf[o][c] \in {"PENDING", "CLAIMED"}
  /\ \/ (obs[o][c] = "CURRENT" /\ obsVal[o][c] = "NOTDONE")
     \/ ("BreachOnUncertain" \in Bugs /\ obs[o][c] \in Uncertain)
  /\ perf' = [perf EXCEPT ![o][c] = "BREACHED"]
  /\ basis' = [basis EXCEPT ![o][c] = "EVIDENCE"]
  /\ decObs' = [decObs EXCEPT ![o][c] = obs[o][c]]
  /\ decVal' = [decVal EXCEPT ![o][c] = obsVal[o][c]]
  /\ UNCHANGED <<lifeV, now, asgV, truth, obs, obsVal, claimedBy, remV, resV>>

OpenDispute(o) ==
  /\ life[o] = "ACTIVE" /\ dispute[o] = "NONE"
  /\ dispute' = [dispute EXCEPT ![o] = "OPEN"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, receipt, remedy, settleEv, resid, coll, collected, resV>>

Adjudicate(o, c, verdict) ==   \* a ruling decides rights; it never refreshes observations (G3)
  /\ dispute[o] = "OPEN" /\ verdict \in {"BREACH", "FULFILLED"}
  /\ perf' = [perf EXCEPT ![o][c] = IF verdict = "BREACH" THEN "BREACHED" ELSE "VERIFIED"]
  /\ basis' = [basis EXCEPT ![o][c] = "JUDGMENT"]
  /\ dispute' = [dispute EXCEPT ![o] = "ADJUDICATED"]
  /\ UNCHANGED <<lifeV, now, asgV, truth, obs, obsVal, decObs, decVal, claimedBy,
                 remedy, receipt, settleEv, resid, coll, collected, resV>>

(* ------------------------- remedy and recovery -------------------------- *)
SetDue(o) ==
  /\ remedy[o] = "NONE" /\ (\E c \in Claims : perf[o][c] = "BREACHED")
  /\ remedy' = [remedy EXCEPT ![o] = "DUE"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, receipt, settleEv, resid, coll, collected, resV>>

ReceiptArrives(o) ==   \* the destination said "200 OK"
  /\ remedy[o] = "DUE" /\ ~receipt[o]
  /\ receipt' = [receipt EXCEPT ![o] = TRUE]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, settleEv, resid, coll, collected, resV>>

SettlementArrives(o) ==   \* the money actually moved; a receipt does not imply this
  /\ remedy[o] = "DUE" /\ receipt[o] /\ ~settleEv[o]
  /\ settleEv' = [settleEv EXCEPT ![o] = TRUE]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, receipt, resid, coll, collected, resV>>

Settle(o) ==
  /\ remedy[o] = "DUE"
  /\ \/ settleEv[o]
     \/ ("ReceiptIsSettlement" \in Bugs /\ receipt[o])
  /\ remedy' = [remedy EXCEPT ![o] = "SETTLED"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, receipt, settleEv, resid, coll, collected, resV>>

Default(o) ==
  /\ remedy[o] = "DUE"
  /\ remedy' = [remedy EXCEPT ![o] = "DEFAULTED"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, receipt, settleEv, resid, coll, collected, resV>>

RegisterResidual(o) ==   \* nothing owed vanishes: the unpaid claim becomes a new obligation
  /\ remedy[o] = "DEFAULTED" /\ ~resid[o]
  /\ resid' = [resid EXCEPT ![o] = TRUE]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, receipt, settleEv, coll, collected, resV>>

Collect(o, n) ==   \* joint liability: one conserved quantity shared by several obligations
  /\ remedy[o] = "DUE" /\ n \in 1..GroupCap
  /\ \/ collected + n <= GroupCap
     \/ ("NoGroupCap" \in Bugs /\ coll[o] + n <= GroupCap)
  /\ coll' = [coll EXCEPT ![o] = @ + n]
  /\ collected' = collected + n
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, receipt, settleEv, resid, resV>>

Close(o) ==
  /\ life[o] = "ACTIVE"
  /\ \/ \A c \in Claims : perf[o][c] \in {"VERIFIED", "BREACHED"}
     \/ "CloseWithPending" \in Bugs
  /\ dispute[o] # "OPEN"
  /\ remedy[o] # "DUE"
  /\ (DerivedPerf(o) = "BREACHED" => remedy[o] \in {"SETTLED", "DEFAULTED"})
  /\ (remedy[o] = "DEFAULTED" => (resid[o] \/ "CloseWithoutResidual" \in Bugs))
  /\ rs[o] = "NONE"
  /\ life' = [life EXCEPT ![o] = "CLOSED"]
  /\ UNCHANGED <<ver, acc, now, asgV, evV, remV, resV>>

(* ------------------------ reservation and fencing ----------------------- *)
Reserve(o) ==
  /\ life[o] = "ACTIVE" /\ rs[o] = "NONE" /\ tok[o] < MaxTok /\ Booked < Capacity
  /\ rs' = [rs EXCEPT ![o] = "HELD"]
  /\ tok' = [tok EXCEPT ![o] = @ + 1]
  /\ rqIn' = [rqIn EXCEPT ![o] = tok[o] + 1]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, destMin, destApp>>

DestApply(o) ==
  /\ rqIn[o] > 0
  /\ IF rqIn[o] > destMin[o] /\ destApp[o] = 0
       THEN destApp' = [destApp EXCEPT ![o] = rqIn[o]]
       ELSE UNCHANGED destApp
  /\ rqIn' = [rqIn EXCEPT ![o] = 0]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, rs, tok, destMin>>

LoseAck(o) ==   \* we never learn whether the destination applied the request
  /\ rs[o] = "HELD"
  /\ rs' = [rs EXCEPT ![o] = "UNKNOWN"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, tok, rqIn, destMin, destApp>>

RaiseFence(o) ==   \* only possible if the destination actually checks fence tokens
  /\ DestSupportsFence /\ rs[o] \in {"HELD", "UNKNOWN", "RELEASING"} /\ destMin[o] < tok[o]
  /\ destMin' = [destMin EXCEPT ![o] = tok[o]]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, rs, tok, rqIn, destApp>>

BeginRelease(o) ==
  /\ rs[o] \in {"HELD", "UNKNOWN"}
  /\ rs' = [rs EXCEPT ![o] = "RELEASING"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, tok, rqIn, destMin, destApp>>

DestRelease(o) ==
  /\ rs[o] = "RELEASING" /\ destApp[o] > 0
  /\ destApp' = [destApp EXCEPT ![o] = 0]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, rs, tok, rqIn, destMin>>

FinishRelease(o) ==   \* the book slot is freed only when the destination can no longer hold it
  /\ rs[o] = "RELEASING"
  /\ (~MayHold(o) \/ "ReleaseWithoutFence" \in Bugs)
  /\ rs' = [rs EXCEPT ![o] = "NONE"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remV, tok, rqIn, destMin, destApp>>

(* --------------------------------- next -------------------------------- *)
Next ==
  \/ Tick
  \/ \E o \in Obligs : Amend(o) \/ Commit(o) \/ Expire(o) \/ Activate(o)
  \/ \E o \in Obligs, p \in Principals : Accept(o, p)
  \/ ("Assign" \in Features /\
       (\/ \E o \in Obligs, a \in Agents : Assign(o, a)
        \/ \E o \in Obligs : Unassign(o)
        \/ \E o \in Obligs, a \in Agents, c \in Claims : Send(o, a, c) \/ Claim(o, c, a)
        \/ \E o \in Obligs, a \in Agents, g \in 0..MaxGen, c \in Claims : Deliver(o, a, g, c)))
  \/ ("Evidence" \in Features /\
       (\/ \E o \in Obligs, c \in Claims : World(o, c) \/ Observe(o, c) \/ Verify(o, c)
                                             \/ BreachEvidence(o, c)
        \/ \E o \in Obligs, c \in Claims, s \in ObsStates : Degrade(o, c, s)
        \/ \E o \in Obligs : OpenDispute(o)
        \/ \E o \in Obligs, c \in Claims, v \in {"BREACH", "FULFILLED"} : Adjudicate(o, c, v)))
  \/ ("Remedy" \in Features /\
       (\/ \E o \in Obligs : SetDue(o) \/ ReceiptArrives(o) \/ SettlementArrives(o)
                              \/ Settle(o) \/ Default(o) \/ RegisterResidual(o) \/ Close(o)
        \/ \E o \in Obligs, n \in 1..GroupCap : Collect(o, n)))
  \/ ("Reserve" \in Features /\
       \E o \in Obligs : Reserve(o) \/ DestApply(o) \/ LoseAck(o) \/ RaiseFence(o)
                         \/ BeginRelease(o) \/ DestRelease(o) \/ FinishRelease(o))

Spec == Init /\ [][Next]_vars

(* ------------------------------ invariants ------------------------------ *)
TypeOK ==
  /\ life \in [Obligs -> LifeStates]
  /\ perf \in [Obligs -> [Claims -> PerfStates]]
  /\ obs \in [Obligs -> [Claims -> ObsStates]]
  /\ basis \in [Obligs -> [Claims -> BasisStates]]
  /\ dispute \in [Obligs -> DisputeStates]
  /\ remedy \in [Obligs -> RemedyStates]
  /\ rs \in [Obligs -> ResStates]

\* INV-06/G9: a commitment is active only on acceptances bound to its current version
NoActiveUnaccepted ==
  \A o \in Obligs : life[o] \in {"ACCEPTED", "ACTIVE", "CLOSED"} =>
    \A p \in Principals : acc[o][p] = ver[o]

\* INV-10/G5: no effect from a revoked or superseded executor generation
NoStaleEffect == ~staleEffect

\* INV-05/G1: a verification based on evidence matches the world
NoFalseVerified ==
  \A o \in Obligs, c \in Claims :
    (perf[o][c] = "VERIFIED" /\ basis[o][c] = "EVIDENCE") => truth[o][c] = "DONE"

\* G2: breach rests on fresh evidence of non-performance, or on a ruling
NoUnsupportedBreach ==
  \A o \in Obligs, c \in Claims :
    perf[o][c] = "BREACHED" =>
      \/ (basis[o][c] = "JUDGMENT" /\ dispute[o] = "ADJUDICATED")
      \/ (basis[o][c] = "EVIDENCE" /\ decObs[o][c] = "CURRENT" /\ decVal[o][c] = "NOTDONE")

NoClaimWithoutExecutor ==
  \A o \in Obligs, c \in Claims : perf[o][c] = "CLAIMED" => claimedBy[o][c] \in Agents

\* INV-18: a receipt is not settlement
NoInvalidSettlement == \A o \in Obligs : remedy[o] = "SETTLED" => settleEv[o]

\* G4: closing needs every claim resolved, no open dispute, no open remedy, no lost claim
NoInvalidClose ==
  \A o \in Obligs : life[o] = "CLOSED" =>
    /\ \A c \in Claims : perf[o][c] \in {"VERIFIED", "BREACHED"}
    /\ dispute[o] # "OPEN"
    /\ remedy[o] # "DUE"
    /\ (DerivedPerf(o) = "BREACHED" => remedy[o] \in {"SETTLED", "DEFAULTED"})
    /\ (remedy[o] = "DEFAULTED" => resid[o])
    /\ rs[o] = "NONE"

\* INV-03 (group): joint recoveries never exceed the single claim
NoDoubleRecovery == collected <= GroupCap

\* INV-09: our books may never claim more than capacity, and neither may the destination
BooksSafe == Booked <= Capacity
DestinationSafe == DestUsed <= Capacity

Safety ==
  /\ TypeOK /\ NoActiveUnaccepted /\ NoStaleEffect /\ NoFalseVerified
  /\ NoUnsupportedBreach /\ NoClaimWithoutExecutor /\ NoInvalidSettlement
  /\ NoInvalidClose /\ NoDoubleRecovery /\ BooksSafe /\ DestinationSafe
=============================================================================
