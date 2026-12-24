import BihLaw.Findings.Bih1652

/-!
# BIH-1656 (rejected): alarm in the toilet and bathroom of a flat for persons with disabilities in Kanton Sarajevo: bell at 80 cm (KS Uredba 5/00 Prilog tač. 6.5) vs switch or cord at 60 cm (FBiH Uredba 48/09 čl. 18 st. 1 tač. 16, st. 3)

Examined in MH-1218. Sources and the description of the building are those of BIH-1652.

* KS Prilog tač. 6.5 ('Osnovna načela za projektovanje stanova koje koriste invalidna lica'): 'alarmno zvono obavezno ugraditi u
  kupatilu, WC-u i na otvorenim portalima (balkon, terasa, lođa), na visini 80 cm od poda'.
* FBiH čl. 18 st. 1 tač. 16: 'alarmni uređaj s prekidačem na pritisak ili vrpcom za povlačenje, na visini od 60 cm'; st. 3 applies it to the
  WC of an accessible flat; čl. 19 st. 1 tač. 6 to a bathroom with a WC.

**Why rejected: the two heights are of two parts of one device.** The federal item sets the height at which the alarm is set off, by a
switch or by a cord. The cantonal item sets where the bell ('zvono') is built in and says nothing of a switch or a cord. The cantonal
decree itself keeps the two apart: tač. 1.9 measures the 'potezni alarm' by where its cord ends ('čija vrpca seže do visine od 70 cm'),
and tač. 1.7 puts the 'alarmni uređaj s prekidačem na pritisak i vrpcom za povlačenje' of the public toilet at 60 cm. A bell at 80 cm with
a cord that ends at 60 cm is one ordinary device and honours both items (`compatible`).

`conflict_if_control_height` records the reading not taken: were the cantonal 80 cm the height at which the alarm is set off, the pair
would be a genuine conflict and the finding should be reopened.
-/

namespace BihLaw.Findings.Bih1656

open BihLaw BihLaw.Findings.Bih1652

/-- The toilet, or bathroom with a toilet, of a flat. -/
structure FlatToilet where
  building : Building
  /-- a flat used by a person with a disability (KS tač. 6.5). -/
  usedByDisabled : Bool
  /-- 'pristupačni stan' (čl. 18 st. 3, 22). -/
  accessibleFlat : Bool
  deriving DecidableEq, Repr

/-- The alarm put in: heights in centimetres of the bell and of the switch or the end of the cord. -/
structure Alarm where
  bell : Nat
  control : Nat
  deriving DecidableEq, Repr

/-- KS tač. 6.5. Condition encoded: a flat used by a person with a disability. -/
def cantonal : Norm FlatToilet Alarm :=
  { source := cantonSrc "Prilog tač. 6.5"
    enacted := 20000411
    scope := fun t => t.usedByDisabled = true
    deontic := .duty fun _ a => a.bell = 80 }

/-- Čl. 18 st. 1 tač. 16 with st. 3. Conditions encoded: a building of čl. 5, an accessible flat. The exceptions (čl. 1 st. 2, 52, 53)
only take cases out and are not needed for a rejection. -/
def federal : Norm FlatToilet Alarm :=
  { source := decreeSrc "čl. 18 st. 1 tač. 16"
    enacted := 20090804
    scope := fun t => t.building.inFed ∧ t.accessibleFlat = true
    deontic := .duty fun _ a => a.control = 60 }

/-- A bell at 80 cm with a cord ending at 60 cm honours both. -/
theorem compatible : ∃ a : Alarm, a.bell = 80 ∧ a.control = 60 := ⟨⟨80, 60⟩, rfl, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal := by
  intro ⟨_, ⟨_, _, hc⟩, _⟩
  exact hc ⟨80, 60⟩ ⟨rfl, rfl⟩

/-- An accessible flat in a block of twelve. -/
def flat : FlatToilet :=
  { building := { publicKS := false, collectiveHousing := true, canEmployDisabled := false, listedFed := false, flats := 12,
                  heritageDeparture := false, natureProtected := false },
    usedByDisabled := true, accessibleFlat := true }

/-- Both norms govern it: the rejection is not vacuous. -/
theorem both_govern : cantonal.applies flat ∧ federal.applies flat :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inr (by decide), rfl⟩⟩

/-- The cantonal height read as that of the switch or cord. -/
def cantonalControl : Norm FlatToilet Alarm :=
  { cantonal with deontic := .duty fun _ a => a.control = 80 }

/-- The reading not taken. -/
theorem conflict_if_control_height : GenuineConflict cantonalControl federal :=
  ⟨flat, ⟨Norm.applies_of_no_exceptions rfl both_govern.1.1, both_govern.2,
      fun a ⟨h1, h2⟩ => absurd (Eq.trans (Eq.symm h1) h2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1656
