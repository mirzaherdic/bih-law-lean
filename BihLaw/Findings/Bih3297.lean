import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3297: union office of more than four years within the cantonal law: rest for four years (čl. 164 st. 1) vs for the whole office (čl. 165 st. 1)

Formalized in MH-2301. Act: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"; the
corpus's consolidation, not an official one).

* ŽZH čl. 164 st. 1: 'Radniku izabranom na profesionalnu funkciju u sindikatu, prava i obveze iz radnog odnosa, na njegov zahtjev, miruju, a
  najdulje četiri godine od dana izbora, odnosno imenovanja.'
* ŽZH čl. 165 st. 1: 'Radniku izabranom, odnosno imenovanom na neku od javnih dužnosti, u tijela Bosne i Hercegovine, … i radniku izabranom na
  profesionalnu funkciju u sindikatu, prava i obveze iz radnog odnosa, na njegov zahtjev, miruju, a najduže na razdoblje koliko traje obavljanje te
  funkcije, od dana izbora odnosno imenovanja.'

**Is čl. 164 lex specialis?** Not on the method's test (`docs/method/conflicts.md`, "Two fine ranges for one act", MH-1247): alternatives that are
different facts are compared one by one. Čl. 165 joins two groups, each with its own 'radniku izabranom'; a public office is no kind of union
office. For union officers the two articles have the same condition word for word, so neither is narrower (`conflict`). Compared whole, čl. 164
would be narrower and prevail (`settled_if_compared_whole`); but the union limb of čl. 165 would then decide no term above four years.

**Two limits read together?** 'Najdulje' is in both. If each article only set a ceiling, an employment that rests four years and no longer than the
office would respect both (`no_collision_if_only_ceilings`). Taken here: čl. 165 gives the rest, on request, for as long as the office lasts; its
main clause 'na njegov zahtjev, miruju' would otherwise promise nothing. This and the comparison above are the doubts of the finding.

**Other rules.** One act and one enactment (11/17; 23/25 changed neither article): no *posterior*. Čl. 19 st. 3 (the right most favourable to the
worker) orders the law, agreements, work rules and contracts among each other, not two articles of the law. Čl. 1 (special laws) would reach both
norms alike and is left out of the situation type.
-/

namespace BihLaw.Findings.Bih3297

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
  deriving Repr

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

/-- What čl. 164 st. 1 asks: resting while the office lasts within four years (48 months), and never after them. -/
def FourYears (s : Case) (rests : Bool) : Prop :=
  (s.officeLasts = true → s.monthsSinceElection ≤ 48 → rests = true) ∧ (48 < s.monthsSinceElection → rests = false)

/-- ŽZH čl. 164 st. 1 (quoted above). Conduct: whether the rights and duties of the employment are treated as resting on that day.

Conditions encoded: a professional union office, the request, an employment not otherwise ended. -/
def fourYears : Norm Case Bool :=
  { source := zzhSrc "čl. 164 st. 1"
    enacted := 20170811
    scope := fun s => s.unionOffice = true ∧ s.requested = true ∧ s.otherwiseEnded = false
    deontic := .duty FourYears }

/-- ŽZH čl. 165 st. 1 (quoted above), its rule for union officers.

Conditions encoded: a professional union office, the request, an employment not otherwise ended. Compliant: resting exactly while the office lasts. -/
def wholeOffice : Norm Case Bool :=
  { source := zzhSrc "čl. 165 st. 1"
    enacted := 20170811
    scope := fun s => s.unionOffice = true ∧ s.requested = true ∧ s.otherwiseEnded = false
    deontic := .duty fun s rests => rests = s.officeLasts }

/-- Čl. 165 st. 1 taken whole, public offices included. -/
def wholeArticle : Norm Case Bool :=
  { wholeOffice with
    scope := fun s => (s.publicOffice = true ∨ s.unionOffice = true) ∧ s.requested = true ∧ s.otherwiseEnded = false }

/-- The fifth year of a five-year term in a union office. -/
def witness : Case :=
  { unionOffice := true, publicOffice := false, requested := true, monthsSinceElection := 54, officeLasts := true, otherwiseEnded := false }

theorem collision : Collide fourYears wholeOffice witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact Bool.noConfusion (Eq.trans (Eq.symm (h₁.2 (by decide))) h₂)

/-- A worker is elected to a professional union office for five years and asks that the employment rest. In the fifth year the office still
lasts: under čl. 165 the employment rests, under čl. 164 it no longer does. Both articles name this worker in the same words. -/
theorem conflict : GenuineConflict fourYears wholeOffice :=
  ⟨witness, collision, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The comparison not taken: against čl. 165 as a whole, čl. 164 is strictly narrower and prevails. -/
theorem settled_if_compared_whole : Settled fourYears wholeArticle :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inr h.1, h.2⟩,
      { witness with unionOffice := false, publicOffice := true }, ⟨Or.inl rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: within the four years both articles can be honoured. -/
theorem no_collision_within_four_years (s : Case) (h : s.monthsSinceElection ≤ 48) : ¬ Collide fourYears wholeOffice s :=
  fun ⟨_, _, hc⟩ => hc s.officeLasts ⟨⟨fun ho _ => ho, fun h' => absurd h' (by omega)⟩, rfl⟩

/-- The reading not taken: čl. 165 as a ceiling alone. -/
def officeCeiling : Norm Case Bool :=
  { wholeOffice with deontic := .duty fun s rests => rests = true → s.officeLasts = true }

theorem no_collision_if_only_ceilings (s : Case) : ¬ Collide fourYears officeCeiling s := by
  intro ⟨_, _, hc⟩
  refine hc (s.officeLasts && decide (s.monthsSinceElection ≤ 48)) ⟨⟨fun ho hm => ?_, fun hm => ?_⟩, fun h => ?_⟩
  · simp [ho, hm]
  · have : ¬ s.monthsSinceElection ≤ 48 := by omega
    simp [this]
  · simp at h
    exact h.1

end BihLaw.Findings.Bih3297
