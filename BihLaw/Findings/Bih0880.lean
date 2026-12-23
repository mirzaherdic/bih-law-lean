import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0880: the director may decide at the family's request that no autopsy is done, death within 24 hours of admission not being on the cantonal list of mandatory autopsies (HBŽ Zakon o zdravstvenoj zaštiti čl. 122 st. 1 and 2) vs an autopsy 'se mora provesti' when death occurs within 24 hours of admission (FBiH Zakon o zdravstvenoj zaštiti čl. 209 st. 2 tač. 3)

Kanton 10: Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; 11/05 with 10/22 applied in
`corpus/`, not an official consolidation; 10/22 changes only čl. 43–46). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 changes only čl. 53). Formalized in MH-830.

The texts.
* HBŽ čl. 122 st. 1: 'Kada je građanin umro u zdravstvenoj ustanovi ravnatelj, na zahtjev osobe iz uže obitelji, odnosno
  staratelja umrlog građanina, može odlučiti da se obdukcija ne provodi.' St. 2: 'Obdukcija se mora provesti: - ako se radi
  o neprirodnoj ili nagloj smrti; - ako smrt nastupi tijekom dijagnostičkog ili terapeutskog zahvata, i - ako to izričito
  zahtijeva doktor medicine koji je liječio umrloga.'
* FBiH čl. 209 st. 1 gives the director the same waiver, at the request of listed relatives or the guardian; st. 2:
  'Izuzetno od stava 1. ovoga člana, obdukcija se mora provesti: 1) ako se radi o neprirodnoj smrti ili smrti nepoznatog
  uzroka; 2) ako smrt nastupi tokom dijagnostičkog ili terapijskog zahvata; 3) ako smrt nastupi u roku od 24 časa od
  prijema lica u zdravstvenu ustanovu; 4) ako je lice učestvovalo u kliničkom ispitivanju lijeka ili medicinskog
  proizvoda, odnosno drugom naučnom ispitivanju u zdravstvenoj ustanovi, 5) ako je lice umrlo u zavodu za izvršenje
  krivičnih sankcija …'. Čl. 226 st. 1 tač. 2 fines the institution that does not perform it.

Why both govern. The federal law governs health care 'na teritoriji Federacije' (čl. 1), the cantonal one in the canton
(čl. 1); both articles address the director of a health institution about a death in it. Neither defers to the other.

Readings of 'nagla smrt' (`Sudden`), the cantonal term that could close the gap.
* `unexpected` (taken): a sudden, unexpected death; the expected death of a known terminal illness is not one.
* `within24h`: every death within 24 hours of admission counts as sudden too. Then the two laws agree on tač. 3
  (`no_collision_within24hReading`), but the federal list still reaches natural, expected deaths the cantonal one does
  not, such as that of a participant in a clinical trial weeks after admission (tač. 4): `conflict_trial` holds on both
  readings.

Why no reconciling rule decides. Two legal orders: *lex specialis* and *lex posterior* do not order the norms and neither
yields (`unsettled_of_order_ne`). That federal law may prevail makes the cantonal permission unlawful where it collides; it
does not settle the collision.

Modelling choices.
* The cause of death is known in every case modelled; 'smrt nepoznatog uzroka' (tač. 1) and forced placement (tač. 5) are
  left out: further federal cases, which would only widen the federal duty.
* Hours from admission to death are whole hours; 'u roku od 24 časa' is at most 24.
* 'uža obitelj' (not defined in the cantonal law) includes the spouse, whom federal čl. 209 st. 1 lists first.
* Each point of cantonal st. 2 suffices alone; it bounds the waiver as an exception.
-/

namespace BihLaw.Findings.Bih0880

open BihLaw

/-- A death of known cause and the requests made about the autopsy. -/
structure Death where
  /-- The person died in a health institution. -/
  inInstitution : Bool
  /-- Whole hours from admission to death. -/
  hoursSinceAdmission : Nat
  /-- The spouse, another person of the close family or the guardian asked that no autopsy be performed. -/
  familyAskedWaiver : Bool
  /-- 'neprirodna smrt' (both laws). -/
  unnatural : Bool
  /-- The death came suddenly and unexpectedly. -/
  unexpected : Bool
  /-- During a diagnostic or therapeutic intervention (both laws). -/
  duringIntervention : Bool
  /-- 'ako to izričito zahtijeva doktor medicine koji je liječio umrloga' (cantonal st. 2 alineja 3). -/
  treatingDoctorDemands : Bool
  /-- The person took part in a clinical trial or other study in the institution (federal st. 2 tač. 4). -/
  clinicalTrial : Bool
  deriving Repr

/-- Whether the autopsy is performed. -/
inductive Autopsy where
  | performed
  | notPerformed
  deriving Repr, DecidableEq

/-- Two readings of 'nagla smrt' (cantonal čl. 122 st. 2 alineja 1). -/
inductive Sudden where
  | unexpected
  | within24h
  deriving DecidableEq, Repr

/-- Whether a death is 'nagla', on a reading. -/
def Sudden.holds : Sudden → Death → Prop
  | .unexpected, d => d.unexpected = true
  | .within24h, d => d.unexpected = true ∨ d.hoursSinceAdmission ≤ 24

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- HBŽ čl. 122 st. 2: "Obdukcija se mora provesti: …", three cases, each enough. -/
def cantonalList (r : Sudden) : Exception Death :=
  { source := cantonSrc "čl. 122 st. 2"
    holds := fun d => (d.unnatural = true ∨ r.holds d) ∨ d.duringIntervention = true ∨ d.treatingDoctorDemands = true }

/-- HBŽ čl. 122 st. 1 (quoted above).

Conditions encoded: a death in a health institution; a request of the close family or the guardian. Exception: the list of
st. 2. Allowed: the autopsy is not performed. -/
def cantonalWaiver (r : Sudden) : Norm Death Autopsy :=
  { source := cantonSrc "čl. 122 st. 1"
    scope := fun d => d.inInstitution = true ∧ d.familyAskedWaiver = true
    exceptions := [cantonalList r]
    deontic := .permission fun _ a => a = .notPerformed }

/-- FBiH čl. 209 st. 2 tač. 3: "Izuzetno od stava 1. ovoga člana, obdukcija se mora provesti: … 3) ako smrt nastupi u roku
od 24 časa od prijema lica u zdravstvenu ustanovu;".

Conditions encoded: a death in a health institution (st. 1), at most 24 hours after admission. Compliant: the autopsy is
performed. -/
def federalWithin24h : Norm Death Autopsy :=
  { source := fbihSrc "čl. 209 st. 2 tač. 3"
    scope := fun d => d.inInstitution = true ∧ d.hoursSinceAdmission ≤ 24
    deontic := .duty fun _ a => a = .performed }

/-- FBiH čl. 209 st. 2 tač. 4: "ako je lice učestvovalo u kliničkom ispitivanju lijeka ili medicinskog proizvoda, odnosno
drugom naučnom ispitivanju u zdravstvenoj ustanovi". -/
def federalTrial : Norm Death Autopsy :=
  { source := fbihSrc "čl. 209 st. 2 tač. 4"
    scope := fun d => d.inInstitution = true ∧ d.clinicalTrial = true
    deontic := .duty fun _ a => a = .performed }

/-- Witness: a patient with a known terminal cancer is admitted to the Županijska bolnica Livno and dies of it, as
expected, ten hours later; the spouse asks for no autopsy. -/
def witness : Death :=
  { inInstitution := true, hoursSinceAdmission := 10, familyAskedWaiver := true, unnatural := false,
    unexpected := false, duringIntervention := false, treatingDoctorDemands := false, clinicalTrial := false }

/-- A participant in a clinical trial who dies of the same illness, as expected, three weeks after admission. -/
def trialDeath : Death := { witness with hoursSinceAdmission := 504, clinicalTrial := true }

theorem waiver_applies : (cantonalWaiver .unexpected).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [cantonalWaiver, List.mem_singleton] at he
  subst he
  simp [cantonalList, Sudden.holds, witness]

theorem collide : Collide (cantonalWaiver .unexpected) federalWithin24h witness :=
  ⟨waiver_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 10 ≤ 24)⟩,
    ⟨.notPerformed, rfl, fun h => Autopsy.noConfusion h⟩⟩

/-- The witness in words: in 2026 a patient with a known terminal cancer is admitted to the hospital in Livno and dies of
it ten hours later. The death is natural and expected, not during an intervention, and the treating doctor demands
nothing; the spouse asks that no autopsy be done. Cantonal čl. 122 st. 1 lets the director decide so, none of the cases of
st. 2 being present. Federal čl. 209 st. 2 tač. 3 says the autopsy must be performed, because death came within 24 hours of
admission. Two legal orders, neither yields: no reconciling rule decides. -/
theorem conflict : GenuineConflict (cantonalWaiver .unexpected) federalWithin24h :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same clash with federal tač. 4, on either reading of 'nagla smrt'. -/
theorem conflict_trial (r : Sudden) : GenuineConflict (cantonalWaiver r) federalTrial := by
  refine ⟨trialDeath, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.notPerformed, rfl, fun h => Autopsy.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [cantonalWaiver, List.mem_singleton] at he
  subst he
  cases r <;> simp [cantonalList, Sudden.holds, trialDeath, witness]

/-- If every death within 24 hours of admission is 'nagla', the two laws agree on tač. 3. -/
theorem no_collision_within24hReading (d : Death) : ¬ Collide (cantonalWaiver .within24h) federalWithin24h d :=
  fun hc => not_collide_of_defeated_left
    ⟨cantonalList .within24h, List.mem_singleton.mpr rfl, Or.inl (Or.inr (Or.inr hc.2.1.1.2))⟩ hc

/-- Control: more than 24 hours after admission tač. 3 does not govern. -/
theorem no_collision_later (r : Sudden) (d : Death) (h : 24 < d.hoursSinceAdmission) :
    ¬ Collide (cantonalWaiver r) federalWithin24h d :=
  fun hc => Nat.not_le.mpr h hc.2.1.1.2

/-- Control: where the treating doctor expressly demands the autopsy, the cantonal waiver does not govern either. -/
theorem no_collision_doctor (r : Sudden) (d : Death) (h : d.treatingDoctorDemands = true) :
    ¬ Collide (cantonalWaiver r) federalWithin24h d :=
  not_collide_of_defeated_left ⟨cantonalList r, List.mem_singleton.mpr rfl, Or.inr (Or.inr h)⟩

end BihLaw.Findings.Bih0880
