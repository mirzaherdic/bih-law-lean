import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0386, cross-check (MH-629)

Second formalization, written without reading `BihLaw.Findings.Bih0386` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Act.** Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona 21/17, 24/20), a
bylaw of the cantonal Minister of Health, Labour and Social Policy. The 24/20 amendment touches only čl. 38 and 73;
čl. 20 is as published in 21/17.

* čl. 1 (scope and addressee): "Ovim pravilnikom utvrđuju se uvjeti … prostora, kadra i opreme … koje treba
  ispunjavati kantonalna bolnica (u daljem tekstu bolnica)." Every "bolnica" of the rulebook is the cantonal
  hospital.
* čl. 20 st. 2: "Bolnica mora imati najmanje:" followed by the minimum list of spaces (reception, wards, specialist
  rooms, …); visiting space is not on it.
* čl. 20 st. 4: "Bolnica može imati i prostor za prehranu i dnevni boravak pacijenta, te prostor za posjet
  pacijenta."
* čl. 20 st. 6: "Osim uvjeta iz stava 1. ovog člana bolnica mora imati i dodatno: • prostor za posjet pacijenta,
  • prostor za depoziciju leša (mrtvačnicu)."
* čl. 95: "Bolnica je dužna u roku od 24 mjeseca od dana stupanja na snagu ovog pravilnika uskladiti svoj rad sa
  odredbama istog." čl. 96: in force on the eighth day after publication (21/17 of 30 November 2017).

*Reading of st. 4.* 'može imati i' set against the 'mora imati najmanje' of st. 2 lists spaces beyond the minimum:
the hospital may have them and may do without them. The permission therefore makes lawful both having and not
having a visiting space (`allows` is every conduct). This facultative reading of 'može' is the one the claim
states ("optional"); on a reading of 'može imati' as a bare permission to have (silent on lacking), there is no
clash, since having the space honours both paragraphs.

*Reading of st. 6.* 'Osim uvjeta iz stava 1. ovog člana' adds to the sanitary-technical conditions of st. 1
(čl. 4-19); it names those conditions, not a moment, so the duty binds the hospital throughout its work, as st. 2
does, and not only at founding (čl. 1: conditions the hospital "treba ispunjavati"; čl. 95 makes existing
hospitals comply). Were st. 6 read as a condition for founding and starting work only, its scope would be strictly
narrower than st. 4's and *lex specialis* would settle the collision at founding.

*Transitional period.* čl. 95 gave an existing hospital 24 months to bring its work into line; it defers the duty
of st. 6, not the permission, and is encoded as an `Exception` to the duty (not folded into its scope). The
witness lies after that period (it ended in December 2019).

**Priority.** Two paragraphs of one article of one act: same legal order, rank and act, so no *lex posterior*; both
govern every cantonal hospital, so no *lex specialis*; neither paragraph yields to or overrides the other
(st. 6's 'Osim uvjeta iz stava 1.' refers to st. 1, not st. 4).

**Conduct.** Whether the hospital has a space for visits to patients ("prostor za posjet pacijenta").
-/

namespace BihLaw.Findings.Bih0386CrossCheck

open BihLaw

/-- A hospital on a given day. -/
structure Situation where
  /-- the institution is the cantonal hospital ("kantonalna bolnica (u daljem tekstu bolnica)", čl. 1) -/
  cantonalHospital : Bool
  /-- the hospital is still within the 24 months of čl. 95 to bring its work into line -/
  withinAlignmentPeriod : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the hospital has a "prostor za posjet pacijenta" -/
  hasVisitSpace : Bool
  deriving Repr, DecidableEq

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

/-- čl. 20 st. 4: "Bolnica može imati i prostor za prehranu i dnevni boravak pacijenta, te prostor za posjet
pacijenta." Condition: the cantonal hospital (čl. 1). Permission (facultative 'može', beyond the minimum of st. 2):
having or not having a visiting space is lawful. -/
def mayHave : Norm Situation Conduct :=
  { source := pravilnik "čl. 20 st. 4",
    scope := fun s => s.cantonalHospital = true,
    deontic := .permission fun _ _ => True }

/-- čl. 95: "Bolnica je dužna u roku od 24 mjeseca od dana stupanja na snagu ovog pravilnika uskladiti svoj rad
sa odredbama istog." Defers the duty while the period runs. -/
def alignmentPeriod : Exception Situation :=
  { source := pravilnik "čl. 95", holds := fun s => s.withinAlignmentPeriod = true }

/-- čl. 20 st. 6: "Osim uvjeta iz stava 1. ovog člana bolnica mora imati i dodatno: • prostor za posjet
pacijenta, …". Condition: the cantonal hospital (čl. 1). Duty: have a visiting space. Exception: čl. 95. -/
def mustHave : Norm Situation Conduct :=
  { source := pravilnik "čl. 20 st. 6",
    scope := fun s => s.cantonalHospital = true,
    exceptions := [alignmentPeriod],
    deontic := .duty fun _ c => c.hasVisitSpace = true }

/-- The cantonal hospital after the alignment period of čl. 95. -/
def witness : Situation := { cantonalHospital := true, withinAlignmentPeriod := false }

theorem mustHave_applies : mustHave.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [mustHave, List.mem_singleton] at he
  subst he
  simp [alignmentPeriod, witness]

theorem clash : Deontic.Clash mayHave.deontic mustHave.deontic witness :=
  ⟨⟨false⟩, trivial, by decide⟩

theorem unsettled : ¬ Settled mayHave mustHave ∧ ¬ Settled mustHave mayHave :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: the Cantonal Hospital of Unsko-sanski kanton after December 2019, when the 24 months of čl. 95
have run. čl. 20 st. 4 lets it do without a space for visits to patients (it 'može imati' one, beyond the
minimum of st. 2); čl. 20 st. 6 requires it to have one. Doing without is allowed by the first and unlawful under
the second. Both paragraphs of one article govern every cantonal hospital and neither yields: genuine. -/
theorem conflict : GenuineConflict mayHave mustHave :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, mustHave_applies, clash⟩, unsettled⟩

/-- Control: within the alignment period of čl. 95 the duty is deferred; no collision. -/
theorem no_collision_within_period :
    ¬ Collide mayHave mustHave { witness with withinAlignmentPeriod := true } :=
  fun h => h.2.1.2 alignmentPeriod (by simp [mustHave]) rfl

/-- Control for the reading: st. 4 read as a bare permission to have the space (silent on lacking it). -/
def mayHaveBare : Norm Situation Conduct :=
  { mayHave with deontic := .permission fun _ c => c.hasVisitSpace = true }

/-- On that reading nothing collides: whatever st. 4 then allows, st. 6 requires too. The conflict rests on
the facultative reading of 'može imati'. -/
theorem no_collision_bare (s : Situation) : ¬ Collide mayHaveBare mustHave s :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha

end BihLaw.Findings.Bih0386CrossCheck
