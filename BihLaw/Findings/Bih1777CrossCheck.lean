import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1777, cross-check (MH-1583)

Second formalization, written without reading `BihLaw.Findings.Bih1777` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

* Cantonal law, čl. 73 st. 1: "Novčanom kaznom od 300 KM do 2.400 KM kaznit će se za prekršaj predškolska ustanova ako: …"
  (five items); čl. 74 st. 1: "Novčanom kaznom od 200 KM do 2000 KM kaznit će se predškolska ustanova i drugo pravno lice
  koje realizuje kraće i druge specijalizovane programe bez odobrenja Ministarstva za obrazovanje."
* FBiH Zakon o prekršajima (ZoP), čl. 22 st. 4: "Novčana kazna … ne može se propisati u iznosu nižem od … za pravno lice u
  iznosu nižem od 500,00 KM, …"

**Readings.**

* "Predškolska ustanova ima svojstvo pravnog lica" (čl. 18 st. 4); čl. 74 st. 1 also names "drugo pravno lice".
* Čl. 74 st. 1 does not say 'za prekršaj', but its st. 2 does ("Za prekršaj iz prethodnog stava"): it is a misdemeanour.
* The fine is the one the body sentences the offender to for one misdemeanour. Under čl. 22 st. 3 ZoP the court sets it
  within the prescribed range; under čl. 54 st. 2 a misdemeanour order imposes 'minimalnu novčanu kaznu', so there the low
  minimum is itself the fine. The half remitted for prompt payment (čl. 23 st. 2) is not a lower fine imposed.
* Čl. 19 ZoP lets a court go below the minimum prescribed for the misdemeanour, "ali ne ispod najmanje zakonske mjere te
  vrste kazne": for a legal person, the 500 KM of čl. 22 st. 4. So mitigation does not make a lower fine lawful.
* A caution or a conditional sentence (čl. 25, 27) imposes no such fine and is outside.

**Priority.** Čl. 12 st. 2: "Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne
mjere predviđene ovim zakonom i u granicama koje određuje ovaj zakon"; st. 1 names the cantons' laws among those
provisions. Čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
ovaj zakon." So the limits bind the body that sentences too, not only the assembly that prescribes. The clause names the
norm to apply across two legal orders, which makes the cantonal provision unlawful where it collides; it does not settle
the pair (`docs/method/conflicts.md`). The cantonal law has no clause giving way to it.
-/

namespace BihLaw.Findings.Bih1777CrossCheck

open BihLaw BihLaw.Patterns

def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14", article }

/-- The misdemeanours, by article. -/
inductive Offence where
  /-- čl. 73 st. 1 tač. 1: not keeping the prescribed records -/
  | noRecords
  /-- čl. 73 st. 1 tač. 2: not assessing the staff -/
  | noStaffAssessment
  /-- čl. 73 st. 1 tač. 3: not sending the staff to medical checks -/
  | noMedicalChecks
  /-- čl. 73 st. 1 tač. 4: no yearly report and programme by 30 September -/
  | noYearlyReport
  /-- čl. 73 st. 1 tač. 5: hindering supervision -/
  | supervisionHindered
  /-- čl. 74 st. 1: shorter and specialized programmes without the approval of the Ministry -/
  | programmesWithoutApproval
  deriving Repr, DecidableEq

/-- The prescribed range, in KM. -/
def Offence.range : Offence → Nat × Nat
  | .noRecords => (300, 2400)
  | .noStaffAssessment => (300, 2400)
  | .noMedicalChecks => (300, 2400)
  | .noYearlyReport => (300, 2400)
  | .supervisionHindered => (300, 2400)
  | .programmesWithoutApproval => (200, 2000)

/-- Who is sentenced. -/
inductive Offender where
  /-- 'predškolska ustanova' -/
  | preschool
  /-- 'drugo pravno lice' (čl. 74 st. 1 only) -/
  | otherLegalPerson
  /-- 'odgovorno lice' (st. 2 of each article, another range) -/
  | responsiblePerson
  deriving Repr, DecidableEq

/-- One misdemeanour for which a fine is imposed.

* `legalPerson`: the offender is a 'pravno lice'.
* `decidedOn`: the day of the ruling or order, `YYYYMMDD`. -/
structure Case where
  offence : Offence
  offender : Offender
  legalPerson : Bool
  decidedOn : Nat
  deriving Repr, DecidableEq

/-- čl. 73 st. 1; čl. 74 st. 1: any fine within the range may be imposed for the misdemeanour. -/
def cantonalRange : Norm Case (Qty .fening) :=
  { source := cantonal "čl. 73 st. 1; čl. 74 st. 1"
    enacted := 20091230
    scope := fun k => (k.offender = .preschool ∨
        (k.offender = .otherLegalPerson ∧ k.offence = .programmesWithoutApproval)) ∧
      20091230 ≤ k.decidedOn
    deontic := .permission fun k c => km k.offence.range.1 ≤ c ∧ c ≤ km k.offence.range.2 }

/-- Čl. 22 st. 4 ZoP with čl. 19: no fine under 500 KM for a legal person, since the law entered into force (čl. 114).
Binding on what a canton prescribes (čl. 12 st. 2) and applied over it (čl. 113 st. 2). -/
def atLeast500 : Norm Case (Qty .fening) :=
  { source := zop "čl. 22 st. 4; čl. 19; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.legalPerson = true ∧ 20140814 ≤ k.decidedOn
    deontic := atLeast fun _ => km 500 }

theorem unsettled : ¬ Settled cantonalRange atLeast500 ∧ ¬ Settled atLeast500 cantonalRange :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every misdemeanour of the list collides in every case both norms govern: its minimum is allowed and too low. -/
theorem collide_of_both {k : Case} (hc : cantonalRange.scope k) (hf : atLeast500.scope k) :
    Collide cantonalRange atLeast500 k := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, km k.offence.range.1, ?_, ?_⟩
  · refine ⟨Nat.le_refl _, ?_⟩
    show (km k.offence.range.1).val ≤ (km k.offence.range.2).val
    cases k.offence <;> decide
  · intro h
    have h' : (km 500).val ≤ (km k.offence.range.1).val := h
    revert h'
    cases k.offence <;> decide

/-- A preschool institution sentenced in 2026 for the misdemeanour `o`. -/
def witness (o : Offence) : Case :=
  { offence := o, offender := .preschool, legalPerson := true, decidedOn := 20260901 }

/-- For each misdemeanour: the cantonal article allows its minimum (300 or 200 KM), and čl. 22 st. 4 ZoP no fine under
500 KM, as the institution is a legal person (čl. 18 st. 4). -/
theorem conflict_each (o : Offence) : GenuineConflictAt cantonalRange atLeast500 (witness o) :=
  ⟨collide_of_both ⟨.inl rfl, by cases o <;> decide⟩ ⟨rfl, by cases o <;> decide⟩, unsettled⟩

/-- The conflict, in the witness for čl. 73 st. 1 tač. 1. -/
theorem conflict : GenuineConflict cantonalRange atLeast500 :=
  ⟨witness .noRecords, conflict_each _⟩

end BihLaw.Findings.Bih1777CrossCheck
