import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0432, cross-check (MH-550)

Second formalization, written without reading `BihLaw.Findings.Bih0432` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-550 and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` (93/22 with 132/22 and 67/26 applied by the
project, not an official consolidation; see its `meta.json`).

**The texts** (Zakon o obaveznom zdravstvenom osiguranju, Službeni glasnik Republike Srpske 93/22,
132/22, 67/26), čl. 64 "Postupak odlučivanja o prijedlogu za odobravanje liječenja izvan Republike", as it
stands after 67/26 čl. 28:

* st. 1: the proposal is considered by the Commission "koju rješenjem imenuje direktor Fonda".
* st. 2: the Commission "vrši ocjenu osnovanosti prijedloga, te ukoliko je prijedlog osnovan, određuje
  zdravstvenu ustanovu izvan Republike … u kojoj se osiguranom licu odobrava liječenje …".
* st. 3: "Izuzetno od stava 2. ovog člana, u slučaju kada zdravstvena ustanova tercijarnog nivoa iz člana
  63. stav 1. ovog zakona predloži upućivanje na liječenje ili dijagnostički postupak izvan Republike, a
  komisija iz stava 2. ovog člana utvrdi da se zdravstvena usluga može pružiti u zdravstvenoj ustanovi u
  Republici sa kojom Fond ima zaključen ugovor, osigurano lice na osnovu uputnice ostvaruje pristup
  zdravstvenoj zaštiti u Republici."
* st. 4: the same where the Fund has no contract with the institution: "osigurano lice ostvaruje pristup
  zdravstvenoj zaštiti u Republici na osnovu rješenja Fonda."
* st. 5: "Na osnovu prijedloga Komisije iz stava 2. ovog člana, rješenje donosi rukovodilac filijale."
* st. 6: "Osigurano lice ima pravo žalbe na rješenje iz stava 3. ovog člana u roku od 15 dana od dana
  dostavljanja rješenja, o kojoj odlučuje direktor Fonda."
* st. 7: "Direktor Fonda imenuje Komisiju" for the appeal, which proposes "donošenje rješenja po žalbi".
* st. 8: the commission members' pay (no act).

**The dead rule.** st. 6's condition: the act appealed against is a *rješenje* and it is the one *iz
stava 3.* of this article, the act st. 3 provides for. The situation type lists every act čl. 64 provides
for, each with the paragraph that provides for it and its form (`Act`, `Act.paragraph`, `Act.isRjesenje`),
and `other` for any act outside čl. 64. In st. 3 the Commission's finding is the finding of st. 2 ("komisija
iz stava 2. ovog člana utvrdi"), and the only document st. 3 itself names is the referral (*uputnica*), on
which the insured person obtains care; st. 3 names no rješenje, unlike st. 4 ("na osnovu rješenja Fonda").
So no act is a rješenje provided for in st. 3 (`defect`).

**Readings.**

* *'iz stava 3.' is the act that paragraph provides for*, as the act itself uses the words (čl. 3 st. 9
  "rješenje iz stava 8. ovog člana", where čl. 3 st. 8 says "rješenje donosi rukovodilac mjesno nadležne
  filijale"). A rješenje of the head of the branch office taken under st. 5 in a case that st. 3 describes
  is "iz stava 5.", not "iz stava 3."; the referral is not a rješenje (the act does not define *uputnica*;
  it is a referral, čl. 98 st. 8 "elektronskih uputnica", not a decision of the Fund on a right).
* *Why it is dead.* `meta.json` records that 67/26 čl. 28 replaced st. 2, inserted st. 3 and 4 and renumbered
  st. 3–6 as 5–8; the old st. 3 was the decision of the head of the branch office, now st. 5, and st. 6 was
  not changed. What was meant (st. 5) is a reading the defect does not rest on; the repaired rule ("iz stava
  5.") is live (`repaired_live`). The reference in st. 8 ("st. 1. i 5.") is left by the same renumbering and is
  not a condition of st. 6.
* *st. 6 as a permission.* "ima pravo žalbe" gives the insured person a right of appeal within 15 days;
  `DeadRule` is about the condition only.
-/

namespace BihLaw.Findings.Bih0432CrossCheck

open BihLaw

/-- The acts čl. 64 provides for, and any act outside it. -/
inductive Act where
  /-- st. 1: the Commission "koju rješenjem imenuje direktor Fonda" -/
  | commissionAppointment
  /-- st. 2 (and the finding st. 3, 4 refer to): the Commission's assessment of the proposal -/
  | commissionAssessment
  /-- st. 3: "na osnovu uputnice" -/
  | referral
  /-- st. 4: "na osnovu rješenja Fonda" -/
  | fundDecisionDomestic
  /-- st. 5: "rješenje donosi rukovodilac filijale" -/
  | branchDecision
  /-- st. 6: the decision on the appeal, "o kojoj odlučuje direktor Fonda" (st. 7: "rješenja po žalbi") -/
  | appealDecision
  /-- st. 7: "Direktor Fonda imenuje Komisiju" for the appeal procedure -/
  | appealCommissionAppointment
  /-- any act not provided for in čl. 64 -/
  | other
  deriving DecidableEq, Repr

/-- The paragraph of čl. 64 that provides for the act; `none` for an act outside the article. -/
def Act.paragraph : Act → Option Nat
  | .commissionAppointment => some 1
  | .commissionAssessment => some 2
  | .referral => some 3
  | .fundDecisionDomestic => some 4
  | .branchDecision => some 5
  | .appealDecision => some 6
  | .appealCommissionAppointment => some 7
  | .other => none

/-- Whether the act is a rješenje by the article's own words (`other` is left open, as it plays no part). -/
def Act.isRjesenje : Act → Bool
  | .commissionAppointment => true
  | .commissionAssessment => false
  | .referral => false
  | .fundDecisionDomestic => true
  | .branchDecision => true
  | .appealDecision => true
  | .appealCommissionAppointment => false
  | .other => true

/-- What st. 6 allows: an appeal lodged a number of days after service of the decision. -/
structure Appeal where
  daysAfterService : Nat

def zozo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

/-- čl. 64 st. 6: "Osigurano lice ima pravo žalbe na rješenje iz stava 3. ovog člana u roku od 15 dana od
dana dostavljanja rješenja". Conditions: the act is a rješenje and the one st. 3 provides for. -/
def appealSt6 : Norm Act Appeal :=
  { source := zozo "čl. 64 st. 6"
    scope := fun a => a.isRjesenje = true ∧ a.paragraph = some 3
    deontic := .permission fun _ ap => ap.daysAfterService ≤ 15 }

/-- The only act st. 3 provides for is the referral, which is not a rješenje. -/
theorem defect : DeadRule appealSt6 := by
  intro a ⟨hr, hp⟩
  cases a <;> simp [Act.paragraph, Act.isRjesenje] at hp hr

/-- The repaired st. 6, citing st. 5 (the decision of the head of the branch office, st. 3 before 67/26). -/
def appealRepaired : Norm Act Appeal :=
  { appealSt6 with scope := fun a => a.isRjesenje = true ∧ a.paragraph = some 5 }

theorem repaired_live : ¬ DeadRule appealRepaired :=
  not_deadRule_of_scope (s := Act.branchDecision) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0432CrossCheck
