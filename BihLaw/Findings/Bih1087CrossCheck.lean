import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1087, cross-check (MH-1228)

Second formalization, made from the claim and the text in `corpus/` only: the Zakon o obrazovanju odraslih osoba
of Srednjobosanski kanton (Službene novine Srednjobosanskog kantona 5/17, 10/21), čl. 47a st. 1, inserted by 10/21,
with čl. 8 st. 1 (who is a provider), čl. 10 st. 1 (the Register) and čl. 49 (entry into force).

**Reading.** 'Ovaj zakon' is the act the words stand in, as in the rest of čl. 47a st. 1 itself ('uskladiti svoje
opće akte s ovim zakonom') and in čl. 45, 47, 48 and 49. If the period is instead counted from the entry into force
of the amending law 10/21, the duty can be met: `possible_if_counted_from_amendment`.
-/

namespace BihLaw.Findings.Bih1087CrossCheck

/-- 5/17 was published on 14 April 2017 (the masthead of the issue). -/
def actPublished : Date := ⟨2017, 4, 14⟩

/-- čl. 49: "Ovaj zakon stupa na snagu osmoga dana od dana objave u 'Službenim novinama Srednjobosanskog
kantona'." -/
def actInForce : Date := actPublished.addDays 8

theorem actInForce_eq : actInForce = ⟨2017, 4, 22⟩ := by decide

/-- 10/21 was published on 12 October 2021. -/
def amendmentPublished : Date := ⟨2021, 10, 12⟩

/-- 10/21, which inserted čl. 47a, entered into force on the eighth day after its publication (its čl. 5, as
recorded in the act's `meta.json`). Before this day nobody had the duty of čl. 47a. -/
def dutyInForce : Date := amendmentPublished.addDays 8

theorem dutyInForce_eq : dutyInForce = ⟨2021, 10, 20⟩ := by decide

/-- 'U roku od jedne godine od dana …': the last day is the same date of the next year. -/
def oneYearFrom (d : Date) : Date := { d with year := d.year + 1 }

/-- A person or body on 20 October 2021, when čl. 47a began to bind. -/
structure Subject where
  /-- It is a provider of adult education ('organizator obrazovanja odraslih osoba', čl. 8 st. 1: 'ustanove,
  organizacije i drugi pravni subjekti koji ispunjavaju uvjete za osnivanje i rad'). -/
  provider : Bool
  /-- The day it was registered in the canton, if it was. -/
  registeredInCanton : Option Date
  /-- The day its general acts were brought into line with the law, if that happened before 20 October 2021. -/
  alreadyAligned : Option Date

/-- What it does under čl. 47a st. 1. -/
structure Conduct where
  /-- The day its general acts are aligned with the law. -/
  alignedOn : Date
  /-- The day it applies for entry in the Register of čl. 10 st. 1. -/
  appliedOn : Date

/-- When the alignment can take place: on the day it did, if it was done before the duty began; otherwise not
before the day on which the acts were still not aligned. -/
def AlignmentPossible (s : Subject) (c : Conduct) : Prop :=
  match s.alreadyAligned with
  | some d => c.alignedOn = d
  | none => dutyInForce ≤ c.alignedOn

def source : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o obrazovanju odraslih osoba",
    gazette := "Službene novine Srednjobosanskog kantona 5/17, 10/21", article := "čl. 47a st. 1" }

/-- čl. 47a st. 1: "Organizatori obrazovanja odraslih osoba koji su registrovani na području Kantona obavezni su
uskladiti svoje opće akte s ovim zakonom u roku od jedne godine od dana stupanja na snagu ovoga zakona te, nakon
usklađivanja, podnijeti zahtjev za upis u Registar organizatora obrazovanja odraslih osoba, koji vodi Ministarstvo."

Scope: a provider that is registered in the canton when the article begins to bind ('koji su registrovani').
Compliance: its general acts are aligned within one year of `start`, and it applies for entry in the Register after
the alignment. `start` is the day 'ovaj zakon' entered into force. The article has no exception. -/
def align (start : Date) : Norm Subject Conduct :=
  { source := source
    enacted := 20211020
    scope := fun s => s.provider = true ∧ ∃ d, s.registeredInCanton = some d ∧ d ≤ dutyInForce
    deontic := .duty fun s c =>
      AlignmentPossible s c ∧ c.alignedOn ≤ oneYearFrom start ∧ c.alignedOn ≤ c.appliedOn }

/-- The year of the act ended on 22 April 2018, before the duty began. -/
theorem period_over : oneYearFrom actInForce = ⟨2018, 4, 22⟩ ∧ oneYearFrom actInForce < dutyInForce := by
  decide

/-- Whoever is not aligned on 20 October 2021 cannot meet the duty, whenever it was registered. -/
theorem unmeetable (s : Subject) (h : s.alreadyAligned = none) :
    (align actInForce).deontic.Unmeetable s := by
  intro c hc
  obtain ⟨h1, h2, _⟩ := hc
  simp only [AlignmentPossible, h] at h1
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le period_over.2 (Nat.le_trans h1 h2))

/-- A provider first registered in the canton in 2020 (here on 1 September) whose general acts are not aligned with
the law on 20 October 2021. -/
def witness : Subject :=
  { provider := true, registeredInCanton := some ⟨2020, 9, 1⟩, alreadyAligned := none }

/-- **The defect.** The witness is a provider registered in the canton, so čl. 47a st. 1 binds it from 20 October
2021. It can align its acts on that day at the earliest, while the year counted from the entry into force of 'ovaj
zakon' (22 April 2017) ended on 22 April 2018. No conduct complies. -/
theorem defect : ImpossibleDuty (align actInForce) :=
  ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, _, rfl, by decide⟩, unmeetable witness rfl⟩

/-- A provider that had aligned its acts by 22 April 2018 meets the duty by applying for entry: the defect concerns
those not aligned in time, not every provider. -/
theorem possible_if_aligned_in_time (s : Subject) (d : Date) (h : s.alreadyAligned = some d)
    (hd : d ≤ oneYearFrom actInForce) : ¬ (align actInForce).deontic.Unmeetable s := by
  intro hu
  refine hu ⟨d, d⟩ ⟨?_, hd, Nat.le_refl _⟩
  simp only [AlignmentPossible, h]

/-- On the other reading (the year counted from the entry into force of 10/21, to 20 October 2022) every provider the
article binds that is not yet aligned can comply: the defect rests on the words 'ovoga zakona' meaning the act. -/
theorem possible_if_counted_from_amendment (s : Subject) (h : s.alreadyAligned = none) :
    ¬ (align dutyInForce).deontic.Unmeetable s := by
  intro hu
  refine hu ⟨dutyInForce, dutyInForce⟩ ⟨?_, by decide, Nat.le_refl _⟩
  simp only [AlignmentPossible, h]
  exact Nat.le_refl _

end BihLaw.Findings.Bih1087CrossCheck
