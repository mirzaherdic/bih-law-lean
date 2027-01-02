import BihLaw.Findings.Bih4411

/-!
# BIH-4305: notice before a social care institution in Posavina Canton discharges a resident

* Posavina Zakon o socijalnoj zaštiti (PZ; Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25) čl. 63: 'Ako je daljnji korisnikov boravak u ustanovi
  postao nemoguć, zbog promjena u psihofizičkim osobinama i nepostojanju uvjeta za odgovarajuću skrb, ustanova je obvezna najmanje tri mjeseca prije otpuštanja
  korisnika obavijestiti nadležno tijelo socijalne zaštite koje je i donijelo odluku o smještaju radi smještaja u drugu ustanovu ili radi promjene oblika
  socijalne skrbi.'
* FBiH Zakon o osnovama socijalne zaštite (FZ) čl. 44: quoted in `BihLaw/Findings/Bih4411.lean`.

The conditions are those of the Kanton 10 article of BIH-4411, so its situation type and its federal norm are used here. The body to be told is the one that
decided on the placement in both laws.

**The reading taken**, as in BIH-4411: 'najviše' as printed, and one notice with one date, the day on which the body is first told. 'Najviše' stands in both
texts of the 1999 law that were read, the Government's register page and a retyped Croatian copy, so it is no error of one copyist; whether the law itself has a
slip for 'najmanje', neither says. Each other reading is a control below.

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4305

open BihLaw
open BihLaw.Findings.Bih4411 (Discharge atMostTwo atLeastTwo anyLetter)

/-- The Posavina law on social protection. Shared with BIH-4311, BIH-4312 and BIH-4324. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o socijalnoj zaštiti"
    gazette := "Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25", article := article }

/-- PZ čl. 63 (quoted above). Conditions encoded: the stay is impossible because of changes in the resident **and** ('i') missing conditions for care.
Conduct: how many days before the discharge the body is first told. Compliant: at least three months. -/
def atLeastThree : Norm Discharge Nat :=
  { source := cantonal "čl. 63"
    scope := fun s => s.stayImpossible = true ∧ s.conditionChanged = true ∧ s.noSuitableTreatment = true
    deontic := .duty fun s day => s.threeMonths ≤ day }

/-- Witness: a resident of a home in Orašje has developed severe dementia, for which the home has neither staff nor rooms; it will discharge the resident on
1 October. Two months before is 1 August (61 days), three months before is 1 July (92 days). -/
def witness : Discharge :=
  { conditionChanged := true, noSuitableTreatment := true, stayImpossible := true, twoMonths := 61, threeMonths := 92, longer := by decide }

/-- No day is at least three and at most two months before the discharge: the two duties collide in every case the cantonal article covers. -/
theorem collide (s : Discharge) (h : atLeastThree.scope s) : Collide atLeastThree atMostTwo s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, .inl h.2.1⟩,
    fun _ ⟨h3, h2⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le s.longer (Nat.le_trans h3 h2))⟩

/-- The home must tell the body no later than 1 July under the cantonal law and no earlier than 1 August under the federal law. -/
theorem conflict : GenuineConflict atLeastThree atMostTwo :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings on which nothing collides -/

/-- If 'najviše' is a slip for 'najmanje', or only limits how early the institution can be required to give notice (so that an earlier notice is no breach),
notice three months before keeps both laws. -/
theorem no_collision_if_earlier_notice_complies (s : Discharge) : ¬ Collide atLeastThree atLeastTwo s :=
  fun ⟨_, _, h⟩ => h s.threeMonths ⟨Nat.le_refl _, Nat.le_of_lt s.longer⟩

/-- If any letter within the window is enough, one three months and one two months before keep both laws. -/
theorem no_collision_if_any_letter_counts (s : Discharge) :
    ¬ Collide (anyLetter atLeastThree fun s day => s.threeMonths ≤ day) (anyLetter atMostTwo fun s day => day ≤ s.twoMonths) s :=
  fun ⟨_, _, h⟩ => h [s.threeMonths, s.twoMonths]
    ⟨⟨_, .head _, Nat.le_refl _⟩, ⟨_, .tail _ (.head _), Nat.le_refl _⟩⟩

end BihLaw.Findings.Bih4305
