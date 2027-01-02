import BihLaw.Findings.Bih2125

/-!
# BIH-4411: notice before a social care institution in Kanton 10 discharges a resident

* Kanton 10 Zakon o socijalnoj skrbi (KZ; Narodne novine Hercegbosanske županije 5/98, 6/23) čl. 96: 'Ako je daljni korisnikov boravak u ustanovi postao nemoguć,
  zbog promjena u psihofizičkim osobinama i ne postojanju uvijeta za odgovarajući tretman, ustanova je obvezna, najmanje 3 mjeseca prije otpuštanja korisnika,
  obavijestiti Centar za socijalnu skrb koji je donio odluku o smještaju, radi smještaja u drugu ustanovu ili radi promjene oblika socijalne skrbi.'
* FBiH Zakon o osnovama socijalne zaštite (FZ; title and gazettes: `BihLaw/Findings/Bih2125.lean`) čl. 44: 'Ako je dalji boravak lica smještenog u ustanovu postao
  nemoguć zbog promjena u njegovim psihofizičkim osobinama ili zbog nepostojanja uvjeta za odgovarajući tretman, ustanova je dužna, najviše dva mjeseca prije
  otpuštanja tog lica, obavijestiti centar za socijalni rad koji je donio odluku o njegovom smještaju, radi smještaja u drugu ustanovu ili rad primjene drugog oblika
  socijalne zaštite.'

**The reading taken.** Each article speaks of one act, telling the centre, and fixes its time: the day on which the centre is first told. Whoever was told three
months before cannot be told the same again two months before; a second letter is a reminder. This is an inference from 'obavijestiti': on the reading that any
letter within the window is enough, two letters keep both laws (`no_collision_if_any_letter_counts`).

**'Najviše'** is taken as printed. If it were a slip for 'najmanje', the longer notice would keep both (`no_collision_if_at_least`).

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4411

open BihLaw
open BihLaw.Findings.Bih2125 (federal)

/-- The Kanton 10 social care law. Shared with BIH-4412 to BIH-4415. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := article }

/-- A resident placed by a centre in an institution of social care in Kanton 10, whom the institution will discharge on a fixed day. -/
structure Discharge where
  /-- The resident's psychophysical characteristics changed. -/
  conditionChanged : Bool
  /-- The institution has no conditions for suitable treatment. -/
  noSuitableTreatment : Bool
  /-- Because of this the further stay has become impossible. -/
  stayImpossible : Bool
  /-- Calendar days from the day two months before the discharge to the discharge. -/
  twoMonths : Nat
  /-- Calendar days from the day three months before the discharge to the discharge. -/
  threeMonths : Nat
  /-- Three months are longer than two, whatever the day of discharge. -/
  longer : twoMonths < threeMonths

/-- KZ čl. 96 (quoted above). Conditions encoded: the stay is impossible because of changes in the resident **and** ('i') missing conditions for treatment.
Conduct: how many days before the discharge the centre is first told. Compliant: at least three months. -/
def atLeastThree : Norm Discharge Nat :=
  { source := cantonal "čl. 96"
    scope := fun s => s.stayImpossible = true ∧ s.conditionChanged = true ∧ s.noSuitableTreatment = true
    deontic := .duty fun s day => s.threeMonths ≤ day }

/-- FZ čl. 44 (quoted above). Conditions encoded: the stay is impossible because of changes in the person **or** ('ili') missing conditions for treatment.
Compliant: the centre is told at most two months before the discharge. -/
def atMostTwo : Norm Discharge Nat :=
  { source := federal "čl. 44"
    scope := fun s => s.stayImpossible = true ∧ (s.conditionChanged = true ∨ s.noSuitableTreatment = true)
    deontic := .duty fun s day => day ≤ s.twoMonths }

/-- Witness: a resident of a home in Livno has developed severe dementia, for which the home has neither staff nor rooms; it will discharge the resident on
1 October. Two months before is 1 August (61 days), three months before is 1 July (92 days). -/
def witness : Discharge :=
  { conditionChanged := true, noSuitableTreatment := true, stayImpossible := true, twoMonths := 61, threeMonths := 92, longer := by decide }

/-- No day is at least three and at most two months before the discharge: the two duties collide in every case the cantonal article covers. -/
theorem collide (s : Discharge) (h : atLeastThree.scope s) : Collide atLeastThree atMostTwo s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, .inl h.2.1⟩,
    fun _ ⟨h3, h2⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le s.longer (Nat.le_trans h3 h2))⟩

/-- The home must tell the centre before 1 July under the cantonal law and not before 1 August under the federal law. -/
theorem conflict : GenuineConflict atLeastThree atMostTwo :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- FZ čl. 44 with 'najmanje' in place of 'najviše'. -/
def atLeastTwo : Norm Discharge Nat :=
  { atMostTwo with deontic := .duty fun s day => s.twoMonths ≤ day }

/-- Control: if 'najviše' is a slip for 'najmanje', notice three months before keeps both laws. -/
theorem no_collision_if_at_least (s : Discharge) : ¬ Collide atLeastThree atLeastTwo s :=
  fun ⟨_, _, h⟩ => h s.threeMonths ⟨Nat.le_refl _, Nat.le_of_lt s.longer⟩

/-- A duty on the one notice, read as met by any of several letters. -/
def anyLetter (n : Norm Discharge Nat) (meets : Discharge → Nat → Prop) : Norm Discharge (List Nat) :=
  { source := n.source, scope := n.scope, deontic := .duty fun s letters => ∃ day ∈ letters, meets s day }

/-- Control: if any letter within the window is enough, one three months and one two months before keep both laws. -/
theorem no_collision_if_any_letter_counts (s : Discharge) :
    ¬ Collide (anyLetter atLeastThree fun s day => s.threeMonths ≤ day) (anyLetter atMostTwo fun s day => day ≤ s.twoMonths) s :=
  fun ⟨_, _, h⟩ => h [s.threeMonths, s.twoMonths]
    ⟨⟨_, .head _, Nat.le_refl _⟩, ⟨_, .tail _ (.head _), Nat.le_refl _⟩⟩

end BihLaw.Findings.Bih4411
