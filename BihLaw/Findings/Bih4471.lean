import BihLaw.Findings.Bih4411

/-!
# BIH-4471: notice before a social care institution in Županija Zapadnohercegovačka discharges a resident

* The canton's Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (KZ) čl. 73: 'Ako je daljnji korisnikov boravak u
  ustanovi postao nemoguć, zbog promjena u psihotjelesnim osobinama i nepostojanju uvjeta za odgovarajući tretman, ustanova je obvezna najmanje tri mjeseca
  prije otpuštanja korisnika obavjestiti centar za socijalni rad koji je donio odluku o smještaju radi smještaja u drugu ustanovu ili radi promjene oblika
  socijalne zaštite.'
* FBiH Zakon o osnovama socijalne zaštite (FZ) čl. 44: quoted in `BihLaw/Findings/Bih4411.lean`.

The conditions are those of the Kanton 10 article of BIH-4411, so its situation type and its federal norm are used here.

**The reading taken**, as in BIH-4411 and BIH-4305: 'najviše' as printed, and one notice with one date, the day on which the centre is first told. No words
decide either. Each other reading is a control below.

**Priority.** Two legal orders and no clause by which either gives way. FZ čl. 8 has the canton regulate 'u skladu sa ustavom i ovim zakonom': that names the
norm to follow and settles no pair.
-/

namespace BihLaw.Findings.Bih4471

open BihLaw
open BihLaw.Findings.Bih4411 (Discharge atMostTwo atLeastTwo anyLetter)

/-- KZ čl. 73 (quoted above). Conditions encoded: the stay is impossible because of changes in the resident **and** ('i') missing conditions for treatment.
Conduct: how many days before the discharge the centre is first told. Compliant: at least three months. -/
def atLeastThree : Norm Discharge Nat :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
        gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
        article := "čl. 73" }
    scope := fun s => s.stayImpossible = true ∧ s.conditionChanged = true ∧ s.noSuitableTreatment = true
    deontic := .duty fun s day => s.threeMonths ≤ day }

/-- Witness: a resident of a home in Široki Brijeg has developed severe dementia, for which the home has neither staff nor rooms; it will discharge the
resident on 1 October. Two months before is 1 August (61 days), three months before is 1 July (92 days). -/
def witness : Discharge :=
  { conditionChanged := true, noSuitableTreatment := true, stayImpossible := true, twoMonths := 61, threeMonths := 92, longer := by decide }

/-- No day is at least three and at most two months before the discharge: the two duties collide in every case the cantonal article covers. -/
theorem collide (s : Discharge) (h : atLeastThree.scope s) : Collide atLeastThree atMostTwo s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, .inl h.2.1⟩,
    fun _ ⟨h3, h2⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le s.longer (Nat.le_trans h3 h2))⟩

/-- The home must tell the centre no later than 1 July under the cantonal law and no earlier than 1 August under the federal law. -/
theorem conflict : GenuineConflict atLeastThree atMostTwo :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings on which nothing collides -/

/-- If 'najviše' is a slip for 'najmanje', or only limits how early the institution can be required to give notice (so that an earlier notice is no breach),
notice three months before keeps both laws. -/
theorem no_collision_if_at_least (s : Discharge) : ¬ Collide atLeastThree atLeastTwo s :=
  fun ⟨_, _, h⟩ => h s.threeMonths ⟨Nat.le_refl _, Nat.le_of_lt s.longer⟩

/-- If any letter within the window is enough, one three months and one two months before keep both laws. -/
theorem no_collision_if_any_letter_counts (s : Discharge) :
    ¬ Collide (anyLetter atLeastThree fun s day => s.threeMonths ≤ day) (anyLetter atMostTwo fun s day => day ≤ s.twoMonths) s :=
  fun ⟨_, _, h⟩ => h [s.threeMonths, s.twoMonths]
    ⟨⟨_, .head _, Nat.le_refl _⟩, ⟨_, .tail _ (.head _), Nat.le_refl _⟩⟩

end BihLaw.Findings.Bih4471
