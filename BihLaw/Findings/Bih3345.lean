import BihLaw.Defects

/-!
# BIH-3345: decision on an appeal filed less than 12 hours before the assembly, after a ban received late (BPK Zakon o javnom okupljanju čl. 17 st. 3)

Formalized in MH-2367. The act: Službene novine Bosansko-podrinjskog kantona Goražde 11/15, no amendment known.

* Čl. 17 st. 3: 'Поступак рјешавања по жалби је хитан, а рјешење по жалби се мора донијети у року од најмање 12 сати прије одржавања мирног окупљања.'
* Čl. 17 st. 1: the organiser may appeal to the police commissioner 'најкасније у року од 24 сата по пријему рјешења'.
* Čl. 16 st. 2: the ban 'мора се донијети најкасније 48 сати прије пријављеног почетка одржавања мирног окупљања'.

Modelling choices.
* **Who is bound**: the police commissioner. The police administration issues the ban.
* **Issue and receipt**: čl. 16 st. 2 sets the hour for issuing ('донијети') the ban, and no article sets one for its delivery, while the time for the appeal runs from receipt. The defect needs that gap:
  with a ban received 48 hours before the assembly the duty can always be met (`met_if_received_48`).
* **'Мора … најмање 12 сати прије'** is a duty with a last hour, not the limit of a power. St. 3 asks only that the decision be issued, not served.
-/

namespace BihLaw.Findings.Bih3345

open BihLaw

/-- A ban of a peaceful assembly and the organiser's appeal. Every time is counted in hours before the assembly begins, so a larger number is earlier. -/
structure Appeal where
  /-- the ban is issued -/
  banIssued : Nat
  /-- the organiser receives it -/
  banReceived : Nat
  /-- the organiser files the appeal -/
  appeal : Nat
  deriving Repr

/-- The decision on the appeal, in hours before the assembly. -/
structure Decision where
  /-- the decision on the appeal is issued ('donijeti') -/
  issued : Nat
  deriving Repr

/-- čl. 17 st. 3 (quoted above). Conditions: an appeal under st. 1, that is against a ban, filed after its receipt and within 24 hours of it, before the assembly.
Compliant: the decision is not issued before the appeal it decides exists, and is issued at least 12 hours before the assembly. -/
def decideInTime : Norm Appeal Decision :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article := "čl. 17 st. 3" }
    scope := fun s => s.banReceived ≤ s.banIssued ∧ s.appeal ≤ s.banReceived ∧ s.banReceived ≤ s.appeal + 24 ∧ 0 < s.appeal
    deontic := .duty fun s c => c.issued ≤ s.appeal ∧ 12 ≤ c.issued }

/-- Where the duty governs, it cannot be met exactly when the appeal is filed less than 12 hours before the assembly. -/
theorem impossible_iff (s : Appeal) (h : decideInTime.scope s) : ImpossibleDutyAt decideInTime s ↔ s.appeal < 12 := by
  constructor
  · intro hi
    refine Nat.lt_of_not_le fun h => hi.2 ⟨s.appeal⟩ ?_
    exact ⟨Nat.le_refl _, h⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun c hc => ?_⟩
    have hc : c.issued ≤ s.appeal ∧ 12 ≤ c.issued := hc
    omega

/-- The ban is issued 48 hours before the assembly, received 30 hours before it, and appealed 10 hours before it. -/
def witness : Appeal := { banIssued := 48, banReceived := 30, appeal := 10 }

/-- The police administration bans the assembly 48 hours before it, in time; the organiser receives the ban 18 hours later and appeals 20 hours after that, in time. The decision was due two
hours before the appeal was filed. -/
theorem defect : ImpossibleDuty decideInTime :=
  ⟨witness, (impossible_iff witness (by simp [decideInTime, witness])).2 (by decide)⟩


/-! ## Controls -/

/-- A ban issued and received at least 48 hours before the assembly leaves time: the last hour for the appeal is 24 hours before it. -/
theorem met_if_received_48 (s : Appeal) (h : 48 ≤ s.banReceived) : ¬ ImpossibleDutyAt decideInTime s := by
  intro hi
  have ha : s.banReceived ≤ s.appeal + 24 := hi.1.1.2.2.1
  have := (impossible_iff s hi.1.1).1 hi
  omega

/-- The defect needs a ban received less than 36 hours before the assembly. -/
theorem needs_late_receipt (s : Appeal) (h : ImpossibleDutyAt decideInTime s) : s.banReceived < 36 := by
  have ha : s.banReceived ≤ s.appeal + 24 := h.1.1.2.2.1
  have := (impossible_iff s h.1.1).1 h
  omega

/-- The reading not taken: the time limit is meant only for appeals filed while it can still be kept. The article has no such words. -/
def onlyEarlyAppeals : Norm Appeal Decision :=
  { decideInTime with scope := fun s => decideInTime.scope s ∧ 12 ≤ s.appeal }

theorem met_if_only_early_appeals : ¬ ImpossibleDuty onlyEarlyAppeals := by
  intro ⟨s, ha, hu⟩
  have h : 12 ≤ s.appeal := ha.1.2
  exact hu ⟨s.appeal⟩ ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih3345
