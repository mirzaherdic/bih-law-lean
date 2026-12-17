import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0431, cross-check (MH-550)

Second formalization, written without reading `BihLaw.Findings.Bih0431` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-550 and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` (93/22 with 132/22 and 67/26 applied by the
project, not an official consolidation; see its `meta.json`).

**The texts** (Zakon o obaveznom zdravstvenom osiguranju, Službeni glasnik Republike Srpske 93/22,
132/22, 67/26), čl. 44 "Medicinska sredstva", as it stands after 67/26 čl. 18:

* st. 4: "… utvrđivanje osnovanosti prijedloga vrši Komisija stručno-medicinskih konsultanata, koju
  rješenjem imenuje direktor Fonda."
* st. 5: "Na osnovu prijedloga Komisije iz stava 7. ovog člana rješenje donosi rukovodilac filijale."
* st. 6: "Osigurano lice ima pravo žalbe na rješenje iz stava 8. ovog člana u roku od 15 dana od dana
  dostavljanja rješenja, o kojoj rješenjem odlučuje direktor Fonda."
* st. 7: "Direktor Fonda imenuje Komisiju iz reda stručnih konsultanata koja u postupku po žalbi
  osiguranog lica vrši stručno-medicinsku ocjenu osnovanosti zahtjeva, te direktoru Fonda predlaže
  donošenje rješenje po žalbi."
* st. 8: "Članovi Komisije iz st. 7. i 10. ovog člana koji su zaposleni u Fondu nemaju pravo na
  naknadu, a ukoliko nisu zaposleni u Fondu imaju pravo na naknadu, koja ne može biti veća od 800 KM
  mjesečno."
* st. 9: the Fund's managing board "pravilnikom propisuje" the conditions, procedure and list of medical
  devices; st. 10: that pravilnik is published. st. 1–3 define the devices and who provides them and name
  no act.

**The dead rule.** st. 6's condition: the act appealed against is a *rješenje* and it is the one *iz
stava 8.* of this article, the act st. 8 provides for. The situation type lists every act čl. 44 provides
for, each with the paragraph that provides for it and its form (`Act`, `Act.paragraph`, `Act.isRjesenje`),
and `other` for any act outside čl. 44 (it is "iz stava" of no paragraph of this article). st. 8 provides
for no act: it gives the commission members a right to pay, or none, and a ceiling. So no act is one "iz
stava 8." (`defect`), whether or not it is a rješenje.

**Readings.**

* *'iz stava 8.' is the act that paragraph provides for*, as the act itself uses the words: čl. 3 st. 9
  "Osiguranik ima pravo žalbe na rješenje iz stava 8. ovog člana" where čl. 3 st. 8 says "rješenje donosi
  rukovodilac mjesno nadležne filijale". A payment to a commission member, or a decision fixing its amount,
  is not provided for in st. 8 (the paragraph names no act and no body that would take one), and would in
  any case not be a decision on a right of the insured person who st. 6 lets appeal; the rule is read as
  written, and such a decision is not in the type.
* *Why it is dead.* `meta.json` records that 67/26 čl. 18 deleted st. 4–6 and renumbered st. 7–13 as 4–10
  without changing the references inside them; the old st. 8 was the decision of the head of the branch
  office, now st. 5. What was meant (st. 5) is a reading the defect does not rest on; the repaired rule ("iz
  stava 5.") is live (`repaired_live`). The references in st. 5 ("Komisije iz stava 7.") and st. 8 ("st. 7.
  i 10.") are left by the same renumbering and are not conditions of st. 6.
* *st. 6 as a permission.* "ima pravo žalbe" gives the insured person a right of appeal within 15 days;
  `DeadRule` is about the condition only.
-/

namespace BihLaw.Findings.Bih0431CrossCheck

open BihLaw

/-- The acts čl. 44 provides for, and any act outside it. -/
inductive Act where
  /-- st. 4: the Commission "koju rješenjem imenuje direktor Fonda" -/
  | commissionAppointment
  /-- st. 5: "rješenje donosi rukovodilac filijale" -/
  | branchDecision
  /-- st. 6: the appeal, "o kojoj rješenjem odlučuje direktor Fonda" -/
  | appealDecision
  /-- st. 7: "Direktor Fonda imenuje Komisiju" for the appeal procedure -/
  | appealCommissionAppointment
  /-- st. 9: the managing board's "pravilnikom propisuje" -/
  | pravilnik
  /-- any act not provided for in čl. 44 -/
  | other
  deriving DecidableEq, Repr

/-- The paragraph of čl. 44 that provides for the act; `none` for an act outside the article. -/
def Act.paragraph : Act → Option Nat
  | .commissionAppointment => some 4
  | .branchDecision => some 5
  | .appealDecision => some 6
  | .appealCommissionAppointment => some 7
  | .pravilnik => some 9
  | .other => none

/-- Whether the act is a rješenje by the article's own words (st. 7 names no form; `other` is left open, as
it plays no part). -/
def Act.isRjesenje : Act → Bool
  | .commissionAppointment => true
  | .branchDecision => true
  | .appealDecision => true
  | .appealCommissionAppointment => false
  | .pravilnik => false
  | .other => true

/-- What st. 6 allows: an appeal lodged a number of days after service of the decision. -/
structure Appeal where
  daysAfterService : Nat

def zozo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

/-- čl. 44 st. 6: "Osigurano lice ima pravo žalbe na rješenje iz stava 8. ovog člana u roku od 15 dana od
dana dostavljanja rješenja". Conditions: the act is a rješenje and the one st. 8 provides for. -/
def appealSt6 : Norm Act Appeal :=
  { source := zozo "čl. 44 st. 6"
    scope := fun a => a.isRjesenje = true ∧ a.paragraph = some 8
    deontic := .permission fun _ ap => ap.daysAfterService ≤ 15 }

/-- No act čl. 44 provides for is provided for in st. 8, so no rješenje is one "iz stava 8.". -/
theorem defect : DeadRule appealSt6 := by
  intro a ⟨_, hp⟩
  cases a <;> simp [Act.paragraph] at hp

/-- The repaired st. 6, citing st. 5 (the decision of the head of the branch office, st. 8 before 67/26). -/
def appealRepaired : Norm Act Appeal :=
  { appealSt6 with scope := fun a => a.isRjesenje = true ∧ a.paragraph = some 5 }

theorem repaired_live : ¬ DeadRule appealRepaired :=
  not_deadRule_of_scope (s := Act.branchDecision) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0431CrossCheck
