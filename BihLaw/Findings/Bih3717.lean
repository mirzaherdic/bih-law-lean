import BihLaw.Defeasible

/-!
# BIH-3717: 40 working days of annual leave for harmful work (Zakon o radu u Kantonu Sarajevo čl. 6) vs at most 30 without a collective agreement (FBiH Zakon o radu čl. 47 st. 1)

Formalized in MH-2460.

* KS čl. 6 st. 1: 'Zaposlenik koji najmanje 30% radnog vremena radi na poslovima na kojima se uz primjenu mjera zaštite na radu nije moguće zaštititi od štetnih
  uticaja ima pravo na godišnji odmor u trajanju od najmanje 30, a najviše do 45 radnih dana.' St. 2 lists that work, first 'pod djejstvom jonizujućih zračenja'.
* FBiH čl. 47 st. 1: '… u trajanju od najmanje 20 radnih dana, a najduže 30 radnih dana. Izuzetno godišnji odmor može da traje i duže od 30 radnih dana, ukoliko je to
  uređeno kolektivnim ugovorom, a prema prirodi posla i uvjetima rada.'
* FBiH čl. 19 st. 2: 'Kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu mogu se utvrditi povoljnija prava od prava utvrđenih ovim zakonom.' Čl. 49 st. 1:
  'Trajanje godišnjeg odmora duže od najkraćeg propisanog ovim zakonom, uređuje se kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu.'

**A rulebook or contract above 30 days.** Čl. 19 st. 2 may lift the cap for them; against that, the sentence 'Izuzetno … kolektivnim ugovorom' would say nothing. The
question is not needed: neither article names a cantonal law among what may give more, and in the witness no rulebook or contract gives more than 30 days. The
employer relies on the cantonal law alone. The conflict holds on both readings (`conflict_if_rulebook_may_exceed`).

**Is the range a permission?** 'Najmanje 30, a najviše do 45' leaves the employer every length in it, as a range of fines leaves every amount to the court. If the
canton gave a right to 30 days and said nothing of more, nothing would collide (`no_conflict_if_thirty_only`). Leave of exactly 30 days meets both laws (`shared`).

**Does the cantonal law still govern?** Open, and no theorem decides it. It carries out the FBiH law 43/99, which 26/16 čl. 183 ended. For its survival: 26/16
čl. 181 has the cantons adopt 'odnosno uskladiti' their regulations and ends none; no act list that was read shows a repeal (some issues were not checked), and the
canton's labour ministry lists the law. Against: its basis is gone. Every norm of it here takes `governs`; with `false` nothing collides (`no_conflict_if_ended`).

**Priority.** Two legal orders: neither *posterior* nor *specialis* orders them, and neither article gives way to the other law.
-/

namespace BihLaw.Findings.Bih3717

open BihLaw

/-- A worker's leave for one calendar year. -/
structure Case where
  /-- Share of the working time spent on the work of KS čl. 6 st. 2, in per cent. -/
  harmfulShare : Nat
  /-- A collective agreement regulates leave over 30 days by the nature and conditions of the work (FBiH čl. 47 st. 1). -/
  agreementAbove30 : Bool
  /-- A rulebook or a contract of employment lays down leave over 30 days (FBiH čl. 19 st. 2, 49 st. 1). -/
  rulebookAbove30 : Bool

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 19/00", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

/-- KS čl. 6 st. 1 (quoted above). Condition: at least 30 % of the working time on the listed work. Allowed: leave of 30 to 45 working days. In force 22. 9. 2000. -/
def longLeave (governs : Bool) : Norm Case Nat :=
  { source := cantonal "čl. 6 st. 1"
    enacted := 20000922
    scope := fun s => governs = true ∧ 30 ≤ s.harmfulShare
    deontic := .permission fun _ days => 30 ≤ days ∧ days ≤ 45 }

/-- FBiH čl. 47 st. 1: for every worker 20 to 30 working days. The second sentence ('Izuzetno … ukoliko je to uređeno kolektivnim ugovorom') is the exception. -/
def cap : Norm Case Nat :=
  { source := federal "čl. 47 st. 1"
    enacted := 20160414
    scope := fun _ => True
    exceptions := [{ source := federal "čl. 47 st. 1", holds := fun s => s.agreementAbove30 = true }]
    deontic := .duty fun _ days => 20 ≤ days ∧ days ≤ 30 }

/-- Half of the working time under ionising radiation; nothing at the employer gives more than 30 days. -/
def radiation : Case := { harmfulShare := 50, agreementAbove30 := false, rulebookAbove30 := false }

/-- The witness in words: a worker in Sarajevo spends half of the working time under ionising radiation. No collective agreement, rulebook or contract gives leave over
30 days; the employer gives 40 because the cantonal law allows it. The federal law stops at 30. -/
theorem conflict : GenuineConflict (longLeave true) cap :=
  ⟨radiation, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨trivial, by simp [cap, radiation]⟩,
      40, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The cap if čl. 19 st. 2 also let a rulebook or contract go above 30 days. -/
def capWithRulebook : Norm Case Nat :=
  { cap with exceptions := cap.exceptions ++ [{ source := federal "čl. 19 st. 2", holds := fun s => s.rulebookAbove30 = true }] }

/-- The same witness collides on that reading too: no rulebook or contract gives more. -/
theorem conflict_if_rulebook_may_exceed : GenuineConflict (longLeave true) capWithRulebook :=
  ⟨radiation, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨trivial, by simp [capWithRulebook, cap, radiation]⟩,
      40, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- With a collective agreement on longer leave nothing collides. -/
theorem no_collision_with_agreement (s : Case) (h : s.agreementAbove30 = true) : ¬ Collide (longLeave true) cap s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The one length both laws accept: 30 working days. -/
theorem shared (days : Nat) : (30 ≤ days ∧ days ≤ 45) ∧ (20 ≤ days ∧ days ≤ 30) ↔ days = 30 := by omega

/-- KS čl. 6 read as a right to 30 days that says nothing on more. -/
def thirtyOnly : Norm Case Nat :=
  { longLeave true with deontic := .permission fun _ days => days = 30 }

theorem no_conflict_if_thirty_only : ¬ GenuineConflict thirtyOnly cap := by
  rintro ⟨_, ⟨_, _, days, h, hn⟩, _⟩
  have h' : days = 30 := h
  subst h'
  exact hn ⟨by decide, by decide⟩

/-- If the cantonal law ended with the federal law 43/99, nothing collides. -/
theorem no_conflict_if_ended : ¬ GenuineConflict (longLeave false) cap :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

end BihLaw.Findings.Bih3717
