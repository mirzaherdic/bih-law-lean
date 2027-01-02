import BihLaw.Patterns.HouseRules

/-!
# BIH-4243: a prisoner's decayed tooth is treated: the prisoner pays (house rules of the prison in Zenica čl. 45 st. 2) vs the prison bears the costs of treatment (FBiH law on the execution of sanctions čl. 45 st. 2)

Formalized in MH-3685.

**The law**, čl. 45: 'Osuđenim osobama osigurava se ljekarska pomoć i bolničko liječenje.' 'Troškove liječenja snosi ustanova, osim ako se utvrdi da
se osuđeni namjerno ozlijedio.' Čl. 6: 'Osoba prema kojoj je primijenjena sankcija ne plaća troškove izvršenja, osim troškova novčane kazne, kao i
drugih troškova, u skladu sa zakonom.'

**The house rules**, čl. 45 st. 1: '… osuđenim osobama se omogućava liječenje usne šupljine i vađenje zuba u stomatološkoj ambulanti.' St. 2: 'Troškove
izrade zubne proteze, liječenja i popravke zuba snosi osuđena osoba.' Čl. 43 st. 1 counts 'zubna zaštita' as part of health care.

**The doubts**, each a control.
* *Is treating a tooth 'liječenje' in the law?* Taken as yes: the house rules use the same word. What the law means by it is a parameter (`lawCosts`), so
  the conflict needs only that treating a tooth is in it (`conflict_of_treatment`); a denture need not be. If the law means only a physician's help and
  hospital treatment (st. 1), or only what st. 1 of the house rules gives, nothing collides (`no_collision_if_teeth_are_no_treatment`).
* *Does st. 2 mean only what the prisoner asks for at their own cost* (čl. 44 st. 4, 45 st. 3 and 4)? It does not say so, and st. 3 is for teeth that were
  ill on arrival or for looks. `no_collision_if_only_own_wish`.
* *Is it left to the house rules?* Čl. 100 st. 1 leaves them 'način korištenja zdravstvene zaštite', the way care is used, not who pays; čl. 6 asks
  for a law. `no_conflict_if_left`.
-/

namespace BihLaw.Findings.Bih4243

open BihLaw BihLaw.Patterns.HouseRules

inductive Work where
  /-- 'liječenje usne šupljine' -/
  | mouth
  /-- 'vađenje zuba' -/
  | extraction
  /-- 'liječenje zuba' -/
  | toothTreatment
  /-- 'popravka zuba' -/
  | toothRepair
  /-- 'izrada zubne proteze' -/
  | denture
  deriving DecidableEq, Repr

/-- Dental work done on a prisoner of the prison in Zenica. -/
structure Care where
  work : Work
  /-- it was established that the prisoner hurt themselves on purpose -/
  selfInjury : Bool
  /-- the prisoner asked for a service the prison does not give, at their own cost -/
  ownWish : Bool
  deriving Repr

/-- Who bears the cost. -/
inductive Payer where
  | prison
  | prisoner
  | both
  deriving DecidableEq, Repr

/-- Čl. 45 st. 2, second half (quoted above). -/
def selfInjured : Exception Care := { source := executionLaw "čl. 45 st. 2", holds := fun s => s.selfInjury = true }

/-- Čl. 45 st. 2 of the law (quoted above). Condition: the work is 'liječenje', whose reach is `treatment`; exceptions: injury on purpose, and `more` in
the controls. Compliant: the prison pays. -/
def lawCosts (treatment : Work → Prop) (more : List (Exception Care) := []) : Norm Care Payer :=
  { source := executionLaw "čl. 45 st. 2"
    scope := fun s => treatment s.work
    exceptions := selfInjured :: more
    deontic := .duty fun _ c => c = .prison }

/-- The law read as the finding reads it: all care of teeth but a denture, which is left out as doubtful. -/
def treatsTeeth (w : Work) : Prop := w ≠ .denture

/-- Čl. 45 st. 2 of the house rules (quoted above). Condition: one of its three kinds of work. Compliant: the prisoner pays. -/
def rulesCosts : Norm Care Payer :=
  { source := zenica "čl. 45 st. 2"
    scope := fun s => s.work = .denture ∨ s.work = .toothTreatment ∨ s.work = .toothRepair
    deontic := .duty fun _ c => c = .prisoner }

/-- Witness: a tooth decays during the sentence and is treated in the prison's dental clinic; no injury, no special wish. -/
def witness : Care := { work := .toothTreatment, selfInjury := false, ownWish := false }

theorem collide_of {t : Work → Prop} {s : Care} (ht : t s.work) (hi : s.selfInjury = false)
    (hw : s.work = .toothTreatment ∨ s.work = .toothRepair) : Collide (lawCosts t) rulesCosts s := by
  refine ⟨⟨ht, ?_⟩, Norm.applies_of_no_exceptions rfl (Or.inr hw), fun c h => Payer.noConfusion (h.1.symm.trans h.2)⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion (hi.symm.trans h)

/-- Whatever else the law's 'liječenje' covers, the conflict stands if treating a tooth is in it. -/
theorem conflict_of_treatment (t : Work → Prop) (h : t .toothTreatment) : GenuineConflict (lawCosts t) rulesCosts :=
  genuine (s := witness) (collide_of h rfl (Or.inl rfl)) rfl rfl (fun h => h) (fun h => h)

/-- A prisoner's tooth decays during the sentence and is treated in the prison. The law has the prison bear the costs of treatment; the house rules have the
prisoner bear the costs of treating teeth. -/
theorem conflict : GenuineConflict (lawCosts treatsTeeth) rulesCosts :=
  conflict_of_treatment treatsTeeth (fun h => Work.noConfusion h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (lawCosts treatsTeeth) rulesCosts witness :=
  Patterns.HouseRules.law_prevails (collide_of (fun h => Work.noConfusion h) rfl (Or.inl rfl)) rfl rfl rfl (fun h => h) (fun h => h)

/-- Control, the reading not taken: the law's 'liječenje' takes in none of the work in st. 2. It covers the reading as a physician's help and hospital
treatment only, and the reading as what st. 1 of the house rules gives. -/
theorem no_collision_if_teeth_are_no_treatment (t : Work → Prop) (h1 : ¬ t .toothTreatment) (h2 : ¬ t .toothRepair) (h3 : ¬ t .denture) :
    ¬ GenuineConflict (lawCosts t) rulesCosts := by
  intro ⟨s, h⟩
  have ht : t s.work := h.1.1.1
  rcases h.1.2.1.1 with hw | hw | hw <;> rw [hw] at ht
  · exact h3 ht
  · exact h1 ht
  · exact h2 ht

/-- St. 2 read as speaking only of services the prisoner asked for at their own cost. -/
def rulesOwnWish : Norm Care Payer := { rulesCosts with scope := fun s => rulesCosts.scope s ∧ s.ownWish = true }

/-- Control, the reading not taken: on it, and with the law not paying for such services (čl. 47 puts a specialist the prisoner asks for at the
prisoner's cost), nothing collides. -/
theorem no_collision_if_only_own_wish (t : Work → Prop) :
    ¬ GenuineConflict (lawCosts t [{ source := executionLaw "čl. 47", holds := fun s => s.ownWish = true }]) rulesOwnWish :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h.1.2.1.1.2

/-- Control, the reading not taken: the law leaves to the house rules who pays. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftTo (zenica "").act (lawCosts treatsTeeth)) rulesCosts :=
  not_genuine_if_left_to rfl rfl rfl (fun h => h)

/-- Control: after an injury on purpose the law does not make the prison pay. -/
theorem no_collision_after_self_injury (t : Work → Prop) (s : Care) (h : s.selfInjury = true) : ¬ Collide (lawCosts t) rulesCosts s :=
  not_collide_of_defeated_left ⟨selfInjured, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih4243
