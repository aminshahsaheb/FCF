# E3: discovery interviews

**Status: not started.** `[Open]`

## Aim

Find out whether anyone has a real, costly problem here, who owns it, and who would pay. This is discovery, not market sizing: about 23 to 28 interviews of 25 to 30 minutes.

## Principle

Start from their experience, not from FCF. Do not say in the first five minutes what we might sell. A good interview ends with a real problem, a named owner and a path to purchase, not with enthusiasm for our idea.

## Groups and questions

**A. Teams running agents in production or pilot (about 15).** Where are agents used and with what permissions? The last time an agent did something unexpected: what happened, what did the destination show, who noticed? How did you establish that an operation really took place: agent log, or the destination? What stops a cancelled action running late, a restart repeating an action, two agents acting on one trigger? What did the last problem cost in hours, money or customers? Which tools do you use, what did you last pay for something similar, who decides, and what would make you order an independent assessment? Closing question: what makes an audit report untrustworthy to you?

**B. Technical evaluators and auditors (5 to 8).** What technical steps do you run for a coding agent, who runs the test and who approves it, what is manual versus automatic? Is a full trace enough, or do you check the destination? For each of: effect after cancel, late effect after timeout, replay after restart, reuse of an approval, duplicate triggers, destination fencing, credential paths outside the gate, safe release of unknown reservations: do your tests cover it? What evidence do you need to accept a PASS, must you be able to reproduce a failure, what makes you reject an outside tool's report? Who has authority to buy a test pack? Must output map to AIUC-1, SOC 2 or another framework? **In your current process, who actually runs the technical test, and what is the auditor's exact role?** Do not ask for confidential assessment material; documented, publishable coverage is enough.

**C. Insurers and enterprise buyers (3 to 5).** Which agent use carries the most risk? What recent automated or agentic incident cost money, and who bore it? What evidence of correct execution do you accept: a system log, an independent receipt from the destination? If a request was sent but settlement is unclear, how do you decide? Does independent assessment affect an insurance or purchasing decision today, and is it mandatory? Which budget pays? What would make you reject an assessment even if it found many defects?

## What to record

Organization type and size; role (buyer, technical lead, auditor, insurer); agent status (pilot, operational, production); last failure (no confidential detail); current evidence (log, trace, receipt, settlement); cost; existing tools; gap; real budget; pilot commitment.

## Outcomes

| Result | Action |
|---|---|
| Certifiers and auditors already cover these tests fully | Change direction |
| They cover them but lack automation | Explore cooperation and a test pack |
| No clear technical coverage and a buyer will pay | Continue an independent pilot |

## Roles to keep apart

An organization may hold several of these; interview each role separately and record which one the person speaks for: agent operator; technical evaluator (runs the tests); standard owner; auditor (reviews evidence and controls); buyer and budget owner; underwriter (accepts the risk).

## Evidence of commercial interest, weakest to strongest

Polite interest; a technical session; a written pilot request; a paid pilot; a repeat purchase. Record the strongest step reached, not the friendliest conversation.

## Prospect lists stay private

Names, contact routes and outreach status belong in a private tracker, not in this public repository.
