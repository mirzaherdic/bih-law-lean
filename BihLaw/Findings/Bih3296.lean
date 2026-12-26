import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3296: union office of more than four years: the employment rests four years (ŽZH čl. 164 st. 1) vs for the whole office (FBiH čl. 168 st. 1)

Formalized in MH-2301. Acts: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"). Both are the corpus's consolidations, not official ones.

* ŽZH čl. 164 st. 1: 'Radniku izabranom na profesionalnu funkciju u sindikatu, prava i obveze iz radnog odnosa, na njegov zahtjev, miruju, a
  najdulje četiri godine od dana izbora, odnosno imenovanja.'
* FBiH čl. 168 st. 1: 'Radniku izabranom, odnosno imenovanom na neku od javnih dužnosti, … i radniku izabranom na profesionalnu funkciju u
  sindikatu, prava i obaveze iz radnog odnosa, na njegov zahtjev, miruju, a najduže na period koliko traje obavljanje te funkcije, od dana izbora
  odnosno imenovanja.'

**What collides.** On a day after the fourth year on which the office still lasts, the federal law has the rights and duties of the employment rest,
the cantonal law has them run again. The employer treats the worker as one or the other.

**Readings.** (1) 'Na njegov zahtjev, miruju, a najduže …' gives the rest for as long as the worker asks, up to the limit. If the federal limit were
only a ceiling and promised no length, the four years would respect it and nothing would collide (`no_collision_if_only_ceiling`). (2) The cantonal
law's own čl. 165 st. 1 has the federal rule for the same persons (BIH-3297). ŽZH čl. 164 still counts: *lex specialis* could only favour it, and
nothing in the cantonal law gives čl. 165 priority. Were čl. 165 to prevail, nothing would collide here (`no_collision_if_165_prevails`).

**Priority (čl. 1 of both laws).** Each law applies 'ako drugim zakonom ili međunarodnim ugovorom' does not provide otherwise. As decided in
MH-1001 (`BihLaw/Findings/Bih1320.lean`), the clause covers special laws (an exception to both norms here); neither general labour law is a
'drugi zakon' for the other, so neither norm `yields`. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices: four years as 48 months from the election. The witness is one term of five years; whether re-election starts a new period is open.
-/

namespace BihLaw.Findings.Bih3296

/-- A worker elected to office who asked that the employment rest, on a given day after the election. -/
structure Case where
  /-- 'izabranom na profesionalnu funkciju u sindikatu' -/
  unionOffice : Bool
  /-- 'izabranom, odnosno imenovanom na neku od javnih dužnosti' (čl. 165 ŽZH, čl. 168 FBiH) -/
  publicOffice : Bool
  /-- 'na njegov zahtjev': the worker asked for the rest for the whole term. -/
  requested : Bool
  /-- Months since the election. -/
  monthsSinceElection : Nat
  /-- The office still lasts. -/
  officeLasts : Bool
  /-- The employment has ended for another reason (expiry of a fixed term, notice). -/
  otherwiseEnded : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- ŽZH čl. 164 st. 1 (quoted above). Conduct: whether the rights and duties of the employment are treated as resting on that day.

Conditions encoded: a professional union office, the request, an employment not otherwise ended. Exception: čl. 1. Compliant: resting while the
office lasts within the four years, and never after them. -/
def cantonalFourYears : Norm Case Bool :=
  { source := zzhSrc "čl. 164 st. 1"
    enacted := 20170811
    scope := fun s => s.unionOffice = true ∧ s.requested = true ∧ s.otherwiseEnded = false
    exceptions := [specialLaw (zzhSrc "čl. 1")]
    deontic := .duty fun s rests =>
      (s.officeLasts = true → s.monthsSinceElection ≤ 48 → rests = true) ∧ (48 < s.monthsSinceElection → rests = false) }

/-- FBiH čl. 168 st. 1 (quoted above).

Conditions encoded: a public office or a professional union office, the request, an employment not otherwise ended. Exception: čl. 1.
Compliant: resting exactly while the office lasts. -/
def federalWholeOffice : Norm Case Bool :=
  { source := fbihSrc "čl. 168 st. 1"
    scope := fun s => (s.publicOffice = true ∨ s.unionOffice = true) ∧ s.requested = true ∧ s.otherwiseEnded = false
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun s rests => rests = s.officeLasts }

/-- The fifth year of a five-year term in a union office. -/
def witness : Case :=
  { unionOffice := true, publicOffice := false, requested := true, monthsSinceElection := 54, officeLasts := true, otherwiseEnded := false, specialLaw := false }

theorem collision : Collide cantonalFourYears federalWholeOffice witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨Or.inr rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · simp [cantonalFourYears, specialLaw, witness]
  · simp [federalWholeOffice, specialLaw, witness]
  · intro c ⟨h₁, h₂⟩
    exact Bool.noConfusion (Eq.trans (Eq.symm (h₁.2 (by decide))) h₂)

/-- A worker in Posušje was elected to a professional union office for five years and asked that the employment rest. In the fifth year the
office still lasts. Under the federal law the employment still rests; under the cantonal law the rest ended after four years. -/
theorem conflict : GenuineConflict cantonalFourYears federalWholeOffice :=
  ⟨witness, collision, unsettled_of_order_ne (by simp [cantonalFourYears, federalWholeOffice, zzhSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

/-- Control: within the four years both laws can be honoured. -/
theorem no_collision_within_four_years (s : Case) (h : s.monthsSinceElection ≤ 48) :
    ¬ Collide cantonalFourYears federalWholeOffice s :=
  fun ⟨_, _, hc⟩ => hc s.officeLasts ⟨⟨fun ho _ => ho, fun h' => absurd h' (by omega)⟩, rfl⟩

/-- The reading not taken: the federal limit as a ceiling alone (no rest after the office, nothing promised before). -/
def federalCeiling : Norm Case Bool :=
  { federalWholeOffice with deontic := .duty fun s rests => rests = true → s.officeLasts = true }

theorem no_collision_if_only_ceiling (s : Case) : ¬ Collide cantonalFourYears federalCeiling s := by
  intro ⟨_, _, hc⟩
  refine hc (s.officeLasts && decide (s.monthsSinceElection ≤ 48)) ⟨⟨fun ho hm => ?_, fun hm => ?_⟩, fun h => ?_⟩
  · simp [ho, hm]
  · have : ¬ s.monthsSinceElection ≤ 48 := by omega
    simp [this]
  · simp at h
    exact h.1

/-- Control: if ŽZH čl. 165 st. 1 displaced čl. 164 for union offices, nothing would collide with the federal law. -/
theorem no_collision_if_165_prevails (s : Case) :
    ¬ Collide { cantonalFourYears with
      exceptions := [{ source := zzhSrc "čl. 165 st. 1", holds := fun s => s.unionOffice = true }] } federalWholeOffice s :=
  fun ⟨⟨⟨hu, _⟩, ha⟩, _⟩ => ha _ (List.Mem.head _) hu

end BihLaw.Findings.Bih3296
