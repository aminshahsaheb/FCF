------------------------------ MODULE FCF_Core ------------------------------
(***************************************************************************)
(* FCF Core, bounded model, v0.4.1.                                          *)
(*                                                                         *)
(* STATUS: research draft, checked with TLC on tiny constants (see         *)
(* README.md). A passing run means "no violation in the explored bounded   *)
(* state space"; it is not a proof and says nothing about a real system.   *)
(*                                                                         *)
(* Scope: one commitment per obligation; independent regions (lifecycle,   *)
(* performance per claim, observation per claim, dispute, remedy,          *)
(* assignment); a destination that checks fence tokens; one conserved      *)
(* recovery claim shared by the obligations (settlement is the only        *)
(* recovery path); an amount-bearing residual claim after default.         *)
(*                                                                         *)
(* Every guard has a switch in Bugs. Removing a guard must make TLC find   *)
(* a counterexample, otherwise the invariant has no teeth.                 *)
(*                                                                         *)
(* v0.5 changes after independent review: Close revokes the executor and   *)
(* bumps the generation (the destination cannot see our lifecycle, only    *)
(* fence tokens); verification history survives a ruling; settlement and   *)
(* collection share one account; the residual claim carries an amount;     *)
(* Claims must be non-empty; TypeOK covers every variable.                 *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

CONSTANTS
  Obligs, Principals, Agents, NoAgent, Claims,
  Capacity, GroupCap, Deadline, TTL, MaxTime, MaxVer, MaxGen, MaxTok,
  DestSupportsFence,
  Features,   \* subset of {"Assign","Evidence","Remedy","Reserve"}
  Bugs        \* subset of the bug names used below

ASSUME /\ NoAgent \notin Agents
       /\ Claims # {}
       /\ Capacity \in Nat /\ GroupCap \in Nat /\ GroupCap > 0

LifeStates    == {"PROPOSED", "ACCEPTED", "ACTIVE", "CLOSED", "EXPIRED"}
PerfStates    == {"PENDING", "CLAIMED", "VERIFIED", "BREACHED"}
ObsStates     == {"NOT_OBSERVED", "CURRENT", "STALE", "CONFLICTING", "UNKNOWN"}
BasisStates   == {"NONE", "EVIDENCE", "JUDGMENT"}
DisputeStates == {"NONE", "OPEN", "ADJUDICATED"}
RemedyStates  == {"NONE", "DUE", "SETTLED", "DEFAULTED"}
ResStates     == {"NONE", "HELD", "UNKNOWN", "RELEASING"}
Uncertain     == {"NOT_OBSERVED", "STALE", "CONFLICTING", "UNKNOWN"}

VARIABLES
  life, ver, acc, lateAcc, now,                  \* lifecycle and acceptance
  assign, gen, inflight, staleEffect,            \* assignment, destination effects
  effectAfterClose,
  truth, perf, basis, obs, obsVal,               \* evidence, per claim
  decObs, decVal, claimedBy, everVerified, challenged,
  dispute, remedy, receipt, resAmt, coll, collected,   \* dispute, remedy, recovery
  rs, tok, rqIn, destMin, destApp                \* reservation and fencing

lifeV == <<life, ver, acc, lateAcc>>
asgV  == <<assign, gen, inflight, staleEffect, effectAfterClose>>
evV   == <<truth, perf, basis, obs, obsVal, decObs, decVal, claimedBy, everVerified, challenged>>
remV  == <<dispute, remedy, receipt, resAmt, coll, collected>>
resV  == <<rs, tok, rqIn, destMin, destApp>>
vars  == <<lifeV, now, asgV, evV, remV, resV>>

Booked   == Cardinality({o \in Obligs : rs[o] # "NONE"})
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
  /\ lateAcc = [o \in Obligs |-> FALSE]
  /\ now = 0
  /\ assign = [o \in Obligs |-> NoAgent]
  /\ gen = [o \in Obligs |-> 0]
  /\ inflight = {}
  /\ staleEffect = FALSE
  /\ effectAfterClose = FALSE
  /\ truth = [o \in Obligs |-> [c \in Claims |-> "NOTDONE"]]
  /\ perf = [o \in Obligs |-> [c \in Claims |-> "PENDING"]]
  /\ basis = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ obs = [o \in Obligs |-> [c \in Claims |-> "NOT_OBSERVED"]]
  /\ obsVal = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ decObs = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ decVal = [o \in Obligs |-> [c \in Claims |-> "NONE"]]
  /\ claimedBy = [o \in Obligs |-> [c \in Claims |-> NoAgent]]
  /\ everVerified = [o \in Obligs |-> [c \in Claims |-> FALSE]]
  /\ challenged = [o \in Obligs |-> [c \in Claims |-> FALSE]]
  /\ dispute = [o \in Obligs |-> "NONE"]
  /\ remedy = [o \in Obligs |-> "NONE"]
  /\ receipt = [o \in Obligs |-> FALSE]
  /\ resAmt = [o \in Obligs |-> 0]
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

Amend(o) ==     \* the commitment text or rulebook changes: acceptances are bound to the version
  /\ life[o] \in {"PROPOSED", "ACCEPTED"} /\ ver[o] < MaxVer
  /\ ver' = [ver EXCEPT ![o] = @ + 1]
  /\ IF "NoVersionBinding" \in Bugs
       THEN UNCHANGED <<acc, life>>
       ELSE /\ acc' = [acc EXCEPT ![o] = [p \in Principals |-> 0]]
            /\ life' = [life EXCEPT ![o] = "PROPOSED"]
  /\ UNCHANGED <<lateAcc, now, asgV, evV, remV, resV>>

Accept(o, p) ==
  /\ life[o] = "PROPOSED"
  /\ (now < TTL \/ "AcceptAfterExpiry" \in Bugs)
  /\ acc[o][p] # ver[o]
  /\ acc' = [acc EXCEPT ![o][p] = ver[o]]
  /\ lateAcc' = [lateAcc EXCEPT ![o] = @ \/ now >= TTL]
  /\ UNCHANGED <<life, ver, now, asgV, evV, remV, resV>>

Commit(o) ==
  /\ life[o] = "PROPOSED" /\ \A p \in Principals : acc[o][p] = ver[o]
  /\ life' = [life EXCEPT ![o] = "ACCEPTED"]
  /\ UNCHANGED <<ver, acc, lateAcc, now, asgV, evV, remV, resV>>

Expire(o) ==
  /\ life[o] = "PROPOSED" /\ now >= TTL
  /\ life' = [life EXCEPT ![o] = "EXPIRED"]
  /\ UNCHANGED <<ver, acc, lateAcc, now, asgV, evV, remV, resV>>

Activate(o) ==
  /\ life[o] = "ACCEPTED"
  /\ \/ \A p \in Principals : acc[o][p] = ver[o]
     \/ "NoVersionBinding" \in Bugs
  /\ life' = [life EXCEPT ![o] = "ACTIVE"]
  /\ UNCHANGED <<ver, acc, lateAcc, now, asgV, evV, remV, resV>>

(* ------------------------------ assignment ----------------------------- *)
Assign(o, a) ==
  /\ life[o] = "ACTIVE" /\ gen[o] < MaxGen
  /\ assign' = [assign EXCEPT ![o] = a]
  /\ gen' = [gen EXCEPT ![o] = @ + 1]
  /\ UNCHANGED <<lifeV, now, inflight, staleEffect, effectAfterClose, evV, remV, resV>>

Unassign(o) ==  \* executor revoked: the debt stays, only the permission to execute goes
  /\ assign[o] # NoAgent /\ gen[o] < MaxGen
  /\ assign' = [assign EXCEPT ![o] = NoAgent]
  /\ gen' = [gen EXCEPT ![o] = @ + 1]
  /\ UNCHANGED <<lifeV, now, inflight, staleEffect, effectAfterClose, evV, remV, resV>>

Send(o, a, c) ==  \* an agent emits an effect request toward the destination
  /\ life[o] = "ACTIVE" /\ assign[o] = a
  /\ inflight' = inflight \cup {<<o, a, gen[o], c>>}
  /\ UNCHANGED <<lifeV, now, assign, gen, staleEffect, effectAfterClose, evV, remV, resV>>

\* The destination knows fence tokens (generation, executor), not our lifecycle.
Deliver(o, a, g, c) ==
  /\ <<o, a, g, c>> \in inflight
  /\ LET valid == g = gen[o] /\ assign[o] = a
     IN /\ inflight' = inflight \ {<<o, a, g, c>>}
        /\ IF valid \/ "NoFence" \in Bugs
             THEN /\ truth' = [truth EXCEPT ![o][c] = "DONE"]
                  /\ staleEffect' = (staleEffect \/ ~valid)
                  /\ effectAfterClose' = (effectAfterClose \/ life[o] = "CLOSED")
             ELSE UNCHANGED <<truth, staleEffect, effectAfterClose>>
  /\ UNCHANGED <<lifeV, now, assign, gen, perf, basis, obs, obsVal, decObs, decVal,
                 claimedBy, everVerified, challenged, remV, resV>>

Claim(o, c, a) ==
  /\ life[o] = "ACTIVE" /\ assign[o] = a /\ perf[o][c] = "PENDING"
  /\ perf' = [perf EXCEPT ![o][c] = "CLAIMED"]
  /\ claimedBy' = [claimedBy EXCEPT ![o][c] = a]
  /\ UNCHANGED <<lifeV, now, asgV, truth, basis, obs, obsVal, decObs, decVal,
                 everVerified, challenged, remV, resV>>

(* ------------------------------ evidence ------------------------------- *)
World(o, c) ==   \* something real happens in the world, independent of any claim
  /\ life[o] = "ACTIVE" /\ truth[o][c] = "NOTDONE"
  /\ truth' = [truth EXCEPT ![o][c] = "DONE"]
  /\ UNCHANGED <<lifeV, now, asgV, perf, basis, obs, obsVal, decObs, decVal, claimedBy,
                 everVerified, challenged, remV, resV>>

Observe(o, c) ==   \* fresh observation: the only way back to CURRENT (G3)
  /\ life[o] = "ACTIVE"
  /\ obs' = [obs EXCEPT ![o][c] = "CURRENT"]
  /\ obsVal' = [obsVal EXCEPT ![o][c] = truth[o][c]]
  /\ UNCHANGED <<lifeV, now, asgV, truth, perf, basis, decObs, decVal, claimedBy,
                 everVerified, challenged, remV, resV>>

Degrade(o, c, s) ==
  /\ obs[o][c] = "CURRENT" /\ s \in {"STALE", "UNKNOWN", "CONFLICTING"}
  /\ obs' = [obs EXCEPT ![o][c] = s]
  /\ UNCHANGED <<lifeV, now, asgV, truth, perf, basis, obsVal, decObs, decVal, claimedBy,
                 everVerified, challenged, remV, resV>>

Verify(o, c) ==   \* G1: only fresh, valid evidence verifies; a claim alone never does
  /\ life[o] = "ACTIVE" /\ perf[o][c] \in {"PENDING", "CLAIMED"}
  /\ \/ (obs[o][c] = "CURRENT" /\ obsVal[o][c] = "DONE")
     \/ ("TrustClaim" \in Bugs /\ perf[o][c] = "CLAIMED")
  /\ perf' = [perf EXCEPT ![o][c] = "VERIFIED"]
  /\ basis' = [basis EXCEPT ![o][c] = "EVIDENCE"]
  /\ everVerified' = [everVerified EXCEPT ![o][c] = TRUE]
  /\ UNCHANGED <<lifeV, now, asgV, truth, obs, obsVal, decObs, decVal, claimedBy,
                 challenged, remV, resV>>

BreachEvidence(o, c) ==   \* G2: uncertainty never proves breach
  /\ life[o] = "ACTIVE" /\ now >= Deadline /\ perf[o][c] \in {"PENDING", "CLAIMED"}
  /\ \/ (obs[o][c] = "CURRENT" /\ obsVal[o][c] = "NOTDONE")
     \/ ("BreachOnUncertain" \in Bugs /\ obs[o][c] \in Uncertain)
  /\ perf' = [perf EXCEPT ![o][c] = "BREACHED"]
  /\ basis' = [basis EXCEPT ![o][c] = "EVIDENCE"]
  /\ decObs' = [decObs EXCEPT ![o][c] = obs[o][c]]
  /\ decVal' = [decVal EXCEPT ![o][c] = obsVal[o][c]]
  /\ UNCHANGED <<lifeV, now, asgV, truth, obs, obsVal, claimedBy, everVerified,
                 challenged, remV, resV>>

OpenDispute(o) ==
  /\ life[o] = "ACTIVE" /\ dispute[o] = "NONE"
  /\ dispute' = [dispute EXCEPT ![o] = "OPEN"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, remedy, receipt, resAmt, coll, collected, resV>>

\* G7: a verification is challenged explicitly; the record of it is never erased
Challenge(o, c) ==
  /\ life[o] = "ACTIVE" /\ perf[o][c] = "VERIFIED" /\ ~challenged[o][c] /\ dispute[o] = "NONE"
  /\ challenged' = [challenged EXCEPT ![o][c] = TRUE]
  /\ dispute' = [dispute EXCEPT ![o] = "OPEN"]
  /\ UNCHANGED <<lifeV, now, asgV, truth, perf, basis, obs, obsVal, decObs, decVal, claimedBy,
                 everVerified, remedy, receipt, resAmt, coll, collected, resV>>

Adjudicate(o, c, verdict) ==   \* a ruling decides rights; it never refreshes observations (G3)
  /\ dispute[o] = "OPEN" /\ verdict \in {"BREACH", "FULFILLED"}
  /\ (perf[o][c] = "VERIFIED" => (challenged[o][c] \/ "OverturnWithoutChallenge" \in Bugs))
  /\ perf' = [perf EXCEPT ![o][c] = IF verdict = "BREACH" THEN "BREACHED" ELSE "VERIFIED"]
  /\ basis' = [basis EXCEPT ![o][c] = "JUDGMENT"]
  /\ everVerified' = [everVerified EXCEPT ![o][c] = @ \/ verdict = "FULFILLED"]
  /\ dispute' = [dispute EXCEPT ![o] = "ADJUDICATED"]
  /\ UNCHANGED <<lifeV, now, asgV, truth, obs, obsVal, decObs, decVal, claimedBy, challenged,
                 remedy, receipt, resAmt, coll, collected, resV>>

(* ------------------------- remedy and recovery -------------------------- *)
SetDue(o) ==
  /\ remedy[o] = "NONE" /\ (\E c \in Claims : perf[o][c] = "BREACHED")
  /\ remedy' = [remedy EXCEPT ![o] = "DUE"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, receipt, resAmt, coll, collected, resV>>

ReceiptArrives(o) ==   \* the destination said "200 OK"
  /\ remedy[o] = "DUE" /\ ~receipt[o]
  /\ receipt' = [receipt EXCEPT ![o] = TRUE]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, resAmt, coll, collected, resV>>

\* Settlement is the only recovery path: money that actually moved, counted once against
\* the single shared claim. A receipt alone never counts.
SettlementArrives(o, n) ==
  /\ remedy[o] = "DUE" /\ receipt[o] /\ n \in 1..GroupCap
  /\ \/ collected + n <= GroupCap
     \/ ("NoGroupCap" \in Bugs /\ coll[o] + n <= GroupCap)
  /\ coll' = [coll EXCEPT ![o] = @ + n]
  /\ collected' = collected + n
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, receipt, resAmt, resV>>

Settle(o) ==   \* the shared claim is fully recovered (possibly by another obligor's payment)
  /\ remedy[o] = "DUE"
  /\ \/ collected = GroupCap
     \/ ("ReceiptIsSettlement" \in Bugs /\ receipt[o])
  /\ remedy' = [remedy EXCEPT ![o] = "SETTLED"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, receipt, resAmt, coll, collected, resV>>

Default(o) ==
  /\ remedy[o] = "DUE" /\ collected < GroupCap
  /\ remedy' = [remedy EXCEPT ![o] = "DEFAULTED"]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, receipt, resAmt, coll, collected, resV>>

RegisterResidual(o) ==   \* nothing owed vanishes: the outstanding amount becomes a new obligation
  /\ remedy[o] = "DEFAULTED" /\ resAmt[o] = 0 /\ collected < GroupCap
  /\ resAmt' = [resAmt EXCEPT ![o] = GroupCap - collected]
  /\ UNCHANGED <<lifeV, now, asgV, evV, dispute, remedy, receipt, coll, collected, resV>>

\* Closing revokes the executor and bumps the generation, so the destination rejects any
\* request still in flight. Remaining rights are settled, reified or ruled on first.
Close(o) ==
  /\ life[o] = "ACTIVE"
  /\ \/ \A c \in Claims : perf[o][c] \in {"VERIFIED", "BREACHED"}
     \/ "CloseWithPending" \in Bugs
  /\ dispute[o] # "OPEN"
  /\ remedy[o] # "DUE"
  /\ (DerivedPerf(o) = "BREACHED" => remedy[o] \in {"SETTLED", "DEFAULTED"})
  /\ (remedy[o] = "DEFAULTED" => (resAmt[o] > 0 \/ "CloseWithoutResidual" \in Bugs))
  /\ rs[o] = "NONE"
  /\ life' = [life EXCEPT ![o] = "CLOSED"]
  /\ IF "CloseKeepsAssignment" \in Bugs
       THEN UNCHANGED <<assign, gen>>
       ELSE /\ assign' = [assign EXCEPT ![o] = NoAgent]
            /\ gen' = [gen EXCEPT ![o] = @ + 1]
  /\ UNCHANGED <<ver, acc, lateAcc, now, inflight, staleEffect, effectAfterClose, evV, remV, resV>>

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
        \/ \E o \in Obligs, a \in Agents, g \in 0..(MaxGen + 1), c \in Claims : Deliver(o, a, g, c)))
  \/ ("Evidence" \in Features /\
       (\/ \E o \in Obligs, c \in Claims : World(o, c) \/ Observe(o, c) \/ Verify(o, c)
                                             \/ BreachEvidence(o, c) \/ Challenge(o, c)
        \/ \E o \in Obligs, c \in Claims, s \in ObsStates : Degrade(o, c, s)
        \/ \E o \in Obligs : OpenDispute(o)
        \/ \E o \in Obligs, c \in Claims, v \in {"BREACH", "FULFILLED"} : Adjudicate(o, c, v)))
  \/ ("Remedy" \in Features /\
       (\/ \E o \in Obligs : SetDue(o) \/ ReceiptArrives(o) \/ Settle(o) \/ Default(o)
                              \/ RegisterResidual(o) \/ Close(o)
        \/ \E o \in Obligs, n \in 1..GroupCap : SettlementArrives(o, n)))
  \/ ("Reserve" \in Features /\
       \E o \in Obligs : Reserve(o) \/ DestApply(o) \/ LoseAck(o) \/ RaiseFence(o)
                         \/ BeginRelease(o) \/ DestRelease(o) \/ FinishRelease(o))

Spec == Init /\ [][Next]_vars

(* ------------------------------ invariants ------------------------------ *)
TypeOK ==
  /\ life \in [Obligs -> LifeStates]
  /\ ver \in [Obligs -> 1..MaxVer]
  /\ acc \in [Obligs -> [Principals -> 0..MaxVer]]
  /\ lateAcc \in [Obligs -> BOOLEAN]
  /\ now \in 0..MaxTime
  /\ assign \in [Obligs -> Agents \cup {NoAgent}]
  /\ gen \in [Obligs -> 0..(MaxGen + 1)]
  /\ inflight \subseteq (Obligs \X Agents \X (0..MaxGen) \X Claims)
  /\ staleEffect \in BOOLEAN /\ effectAfterClose \in BOOLEAN
  /\ truth \in [Obligs -> [Claims -> {"NOTDONE", "DONE"}]]
  /\ perf \in [Obligs -> [Claims -> PerfStates]]
  /\ basis \in [Obligs -> [Claims -> BasisStates]]
  /\ obs \in [Obligs -> [Claims -> ObsStates]]
  /\ obsVal \in [Obligs -> [Claims -> {"NONE", "NOTDONE", "DONE"}]]
  /\ decObs \in [Obligs -> [Claims -> ObsStates \cup {"NONE"}]]
  /\ decVal \in [Obligs -> [Claims -> {"NONE", "NOTDONE", "DONE"}]]
  /\ claimedBy \in [Obligs -> [Claims -> Agents \cup {NoAgent}]]
  /\ everVerified \in [Obligs -> [Claims -> BOOLEAN]]
  /\ challenged \in [Obligs -> [Claims -> BOOLEAN]]
  /\ dispute \in [Obligs -> DisputeStates]
  /\ remedy \in [Obligs -> RemedyStates]
  /\ receipt \in [Obligs -> BOOLEAN]
  /\ resAmt \in [Obligs -> 0..GroupCap]
  /\ coll \in [Obligs -> 0..GroupCap]
  /\ collected \in 0..(GroupCap * Cardinality(Obligs))
  /\ rs \in [Obligs -> ResStates]
  /\ tok \in [Obligs -> 0..MaxTok]
  /\ rqIn \in [Obligs -> 0..MaxTok]
  /\ destMin \in [Obligs -> 0..MaxTok]
  /\ destApp \in [Obligs -> 0..MaxTok]

\* INV-06/G9: a commitment is active only on acceptances bound to its current version
NoActiveUnaccepted ==
  \A o \in Obligs : life[o] \in {"ACCEPTED", "ACTIVE", "CLOSED"} =>
    \A p \in Principals : acc[o][p] = ver[o]

\* G9: no acceptance after the time limit
NoLateAcceptance == \A o \in Obligs : ~lateAcc[o]

\* INV-10/G5: no effect from a revoked or superseded executor generation
NoStaleEffect == ~staleEffect

\* G4/G5: closing ends the executor's permission; nothing lands after the close
NoAssignmentAfterClose == \A o \in Obligs : life[o] = "CLOSED" => assign[o] = NoAgent
NoEffectAfterClose == ~effectAfterClose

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

\* G7: a ruling can overturn a verification only after an explicit challenge
VerifiedHistoryKept ==
  \A o \in Obligs, c \in Claims :
    (perf[o][c] = "BREACHED" /\ everVerified[o][c]) => challenged[o][c]

NoClaimWithoutExecutor ==
  \A o \in Obligs, c \in Claims : perf[o][c] = "CLAIMED" => claimedBy[o][c] \in Agents

\* INV-18: a receipt is not settlement; SETTLED means the shared claim is fully recovered
NoInvalidSettlement == \A o \in Obligs : remedy[o] = "SETTLED" => collected = GroupCap

\* G4: closing needs every claim resolved, no open dispute, no open remedy, no lost claim
NoInvalidClose ==
  \A o \in Obligs : life[o] = "CLOSED" =>
    /\ \A c \in Claims : perf[o][c] \in {"VERIFIED", "BREACHED"}
    /\ dispute[o] # "OPEN"
    /\ remedy[o] # "DUE"
    /\ (DerivedPerf(o) = "BREACHED" => remedy[o] \in {"SETTLED", "DEFAULTED"})
    /\ (remedy[o] = "DEFAULTED" => resAmt[o] > 0)
    /\ rs[o] = "NONE"

\* INV-03 (group): joint recoveries never exceed the single claim
NoDoubleRecovery == collected <= GroupCap

\* INV-09: our books may never claim more than capacity, and neither may the destination
BooksSafe == Booked <= Capacity
DestinationSafe == DestUsed <= Capacity
=============================================================================
