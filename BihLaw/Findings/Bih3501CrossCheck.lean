import BihLaw.Defeasible

/-!
# BIH-3501, cross-check (MH-2560)

Second formalization, written without reading `BihLaw.Findings.Bih3501` or the finding's explanation
(`docs/method/cross-check.md`).

* Krivični zakonik Republike Srpske, čl. 9 st. 3: "Na učinioca krivičnog djela koje je propisano zakonom sa određenim
  vremenskim trajanjem, primijeniće se taj zakon bez obzira na to kada mu se sudi, osim ako tim zakonom nije drugačije
  određeno." (st. 2, the general rule: the law changed after the offence and before the final judgment, "primijeniće se
  zakon koji je najblaži za učinioca").
* Ustav Republike Srpske, čl. 110 st. 3: "Kažnjiva djela utvrđuju se i kazne za njih izriču prema zakonu, odnosno prema
  drugom propisu, koji je važio u vrijeme izvršenja dela, osim ako je novi zakon, odnosno propis, blaži za učinioca."
* Covenant, čl. 15 st. 1: "Ako poslije izvršenja ovog krivičnog djela zakon predviđa lakšu kaznu, krivac treba da se
  koristi time."

**Reading.** The Constitution and the Covenant make no exception for a law of set duration. That such a law's end shows
changed circumstances, not a milder view of the act, explains čl. 9 st. 3 but is in neither text. The conflict needs more
than the expiry: a **new** law that punishes the same act more mildly. Where the set-duration law merely lapses and no new
law exists, the Constitution leaves the law of the time of the offence in place (`no_conflict_without_new_law`).
-/

namespace BihLaw.Findings.Bih3501CrossCheck

open BihLaw

/-- An offence judged, before the final judgment, under a law that may have been followed by a new one. -/
structure Trial where
  /-- the offence is prescribed by a law "sa određenim vremenskim trajanjem", in force when it was committed -/
  setDurationLaw : Bool
  /-- that law itself provides otherwise ("osim ako tim zakonom nije drugačije određeno") -/
  lawProvidesOtherwise : Bool
  /-- a new law on the same act took effect after the offence -/
  newLaw : Bool
  /-- longest prison sentence under the law of the time of the offence, in months -/
  oldMaxMonths : Nat
  /-- longest prison sentence under the new law, in months (all else in the two laws alike) -/
  newMaxMonths : Nat
  deriving Repr, DecidableEq

/-- The law the court applies. -/
inductive Applied where
  | lawOfTheOffence
  | newLaw
  deriving Repr, DecidableEq

/-- The new law is milder for the offender. -/
def Milder (s : Trial) : Prop := s.newLaw = true ∧ s.newMaxMonths < s.oldMaxMonths

def constitution : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05", article := "čl. 110 st. 3" }

def covenant : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)"
    article := "čl. 15 st. 1" }

def code : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article := "čl. 9 st. 3" }

/-- čl. 110 st. 3: every punishable act; the law of the time of the offence, unless the new law is milder, then that. -/
def milderLaw : Norm Trial Applied where
  source := constitution
  scope _ := True
  deontic := .duty fun s c => (Milder s → c = .newLaw) ∧ (¬ Milder s → c = .lawOfTheOffence)

/-- Covenant čl. 15 st. 1, third sentence: a lighter penalty provided after the offence benefits the offender. -/
def lighterPenalty : Norm Trial Applied where
  source := covenant
  scope := Milder
  deontic := .duty fun _ c => c = .newLaw

/-- čl. 9 st. 3: an offence under a set-duration law is judged under that law whenever the trial is, unless that law
provides otherwise. -/
def setDuration : Norm Trial Applied where
  source := code
  scope s := s.setDurationLaw = true
  exceptions := [{ source := code, holds := fun s => s.lawProvidesOtherwise = true }]
  deontic := .duty fun _ c => c = .lawOfTheOffence

/-- An offence under a law of set duration punishable with up to five years; before the final judgment a new law
punishes the same act with up to two years; the set-duration law has no rule of its own on its later application. -/
def witness : Trial :=
  { setDurationLaw := true, lawProvidesOtherwise := false, newLaw := true, oldMaxMonths := 60, newMaxMonths := 24 }

theorem setDuration_applies : setDuration.applies witness :=
  ⟨rfl, by simp [setDuration, witness]⟩

theorem witness_milder : Milder witness := by simp [Milder, witness]

/-- The Constitution requires the new, milder law; čl. 9 st. 3 requires the law of the time of the offence. A law
against its constitution is never settled. -/
theorem conflict : GenuineConflict milderLaw setDuration :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, setDuration_applies,
      fun _ h => Applied.noConfusion ((h.1.1 witness_milder).symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant : GenuineConflict lighterPenalty setDuration :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_milder, setDuration_applies,
      fun _ h => Applied.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without a new law the two norms agree. -/
theorem no_conflict_without_new_law (s : Trial) (h : s.newLaw = false) : ¬ GenuineConflictAt milderLaw setDuration s :=
  fun hg => hg.1.2.2 .lawOfTheOffence ⟨⟨fun hm => by simp [Milder, h] at hm, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih3501CrossCheck
