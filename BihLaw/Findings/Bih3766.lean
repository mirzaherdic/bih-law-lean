import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3766: who calls the elections of the National Assembly and the President of Republika Srpska: the President for early elections of the Assembly, the Assembly otherwise (Ustav Republike Srpske čl. 72 st. 5, 70 st. 1 tač. 7) vs the Central Election Commission of BiH (Izborni zakon BiH čl. 14.3 st. 1, 1.14 st. 2)

Formalized in MH-2480, after the model of BIH-2997 (Kanton Sarajevo).

* Ustav RS čl. 72 st. 5: 'U slučaju da Narodna skupština skrati svoj mandat ili bude raspuštena, izbori za novu Narodnu skupštinu moraju se održati … Izbore raspisuje
  predsjednik Republike.' Čl. 70 st. 1 tač. 7: 'Narodna skupština: … raspisuje izbore za narodne poslanike i za predsjednika Republike'.
* Izborni zakon čl. 14.3 st. 1: 'Ako je neki izabrani organ raspušten, odnosno ako mu prestane mandat u skladu s ustavom i zakonom, Centralna izborna komisija BiH donosi odluku
  o raspisivanju prijevremenih izbora kojom se utvrđuje tačan datum održavanja izbora.' Čl. 1.14 st. 2: 'Centralna izborna komisija BiH raspisuje izbore u skladu s ovim zakonom …
  osim ako odredbama Poglavlja 14 ovog zakona nije drugačije određeno' (st. 1: 'Izbori na svim nivoima vlasti').

Modelling choices.
* Situation: an election, by the office filled and by its occasion. Repeated and postponed elections (čl. 14.1, 14.2) are left out: the Constitution does not speak of them.
* **One election is called by one body.** 'Raspisuje' names the body whose act calls it. If each text only asked that its body also issue such an act, both could be met
  (`no_collision_if_both_may_call`), but then one act would have no effect. An inference, as in BIH-2997.
* Within the Constitution čl. 72 st. 5 is the special rule for the early election of the Assembly: written as an `Exception` of čl. 70. The Constitution has no such rule for an early election
  of the President; there čl. 70 stays, and the Commission calls as well under čl. 14.3.
* Čl. 71 st. 4 leaves 'izbor i prestanak mandata narodnih poslanika' to a law; it does not take back what čl. 70 and 72 themselves lay down about the call.

**Priority.** Two legal orders; neither text gives way to the other (`unsettled_of_order_ne`). The Constitution of BiH, čl. III st. 3 tač. b, has the
entities comply with it 'kao i odluka institucija Bosne i Hercegovine'. If a state law is such a decision, that names the norm to apply; it does not remove
the collision.
-/

namespace BihLaw.Findings.Bih3766

/-- A provision of the Constitution of Republika Srpska. -/
def constitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

inductive Office where
  | assembly
  | president
  deriving Repr, DecidableEq

/-- Why the election is held. -/
inductive Occasion where
  /-- the four years have run out -/
  | regular
  /-- the Assembly has shortened its term -/
  | shortened
  /-- the President has dissolved the Assembly -/
  | dissolved
  /-- the mandate ended early in another way (a resignation) -/
  | endedEarly
  deriving Repr, DecidableEq

inductive Body where
  | nationalAssembly
  | presidentOfRepublic
  | centralCommission
  deriving Repr, DecidableEq

structure Election where
  office : Office
  occasion : Occasion
  deriving Repr, DecidableEq

/-- Čl. 72 st. 5: the Assembly has shortened its term or been dissolved. -/
def EarlyAssembly (e : Election) : Prop :=
  e.office = .assembly ∧ (e.occasion = .shortened ∨ e.occasion = .dissolved)

/-- Ustav RS čl. 72 st. 5 (quoted above). Conduct: the bodies whose act calls the election. -/
def presidentCalls : Norm Election (List Body) :=
  { source := constitution "čl. 72 st. 5"
    scope := EarlyAssembly
    deontic := .duty fun _ c => c = [.presidentOfRepublic] }

/-- Ustav RS čl. 70 st. 1 tač. 7 (quoted above). No condition; čl. 72 st. 5 is the exception. -/
def assemblyCalls : Norm Election (List Body) :=
  { source := constitution "čl. 70 st. 1 tač. 7"
    scope := fun _ => True
    exceptions := [{ source := constitution "čl. 72 st. 5", holds := EarlyAssembly }]
    deontic := .duty fun _ c => c = [.nationalAssembly] }

/-- Izborni zakon čl. 14.3 st. 1 (quoted above). Condition: the body is dissolved or its mandate has ended early. -/
def commissionCallsEarly : Norm Election (List Body) :=
  { source := election "čl. 14.3 st. 1"
    scope := fun e => e.occasion ≠ .regular
    deontic := .duty fun _ c => c = [.centralCommission] }

/-- Izborni zakon čl. 1.14 st. 2 (quoted above). No condition, elections at every level; the reservation for chapter 14 is the exception. -/
def commissionCalls : Norm Election (List Body) :=
  { source := election "čl. 1.14 st. 2"
    scope := fun _ => True
    exceptions := [{ source := election "čl. 1.14 st. 2 (Poglavlje 14)", holds := fun e => e.occasion ≠ .regular }]
    deontic := .duty fun _ c => c = [.centralCommission] }

/-- Two different single callers cannot both be the caller. -/
theorem one_caller {a b : Body} (h : a ≠ b) (c : List Body) : ¬ (c = [a] ∧ c = [b]) := by
  intro ⟨h1, h2⟩
  rw [h1] at h2
  exact h (List.cons.inj h2).1

/-- Witness: the Assembly has shortened its term. The Constitution has the President of the Republic call the election, the state law the Central Election Commission. -/
theorem conflict : GenuineConflict presidentCalls commissionCallsEarly :=
  ⟨⟨.assembly, .shortened⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl⟩,
      Norm.applies_of_no_exceptions rfl (fun h => Occasion.noConfusion h), fun c h => one_caller (by decide) c h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem collide_regular (o : Office) : Collide assemblyCalls commissionCalls ⟨o, .regular⟩ := by
  refine ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, fun c h => one_caller (by decide) c h⟩
  · intro e he h
    simp only [assemblyCalls, List.mem_singleton] at he
    subst he
    rcases h.2 with h | h <;> exact Occasion.noConfusion h
  · intro e he h
    simp only [commissionCalls, List.mem_singleton] at he
    subst he
    exact h rfl

/-- The same for regular elections, of the Assembly and of the President (`collide_regular`): the Assembly against the Commission. -/
theorem conflict_regular : GenuineConflict assemblyCalls commissionCalls :=
  ⟨⟨.assembly, .regular⟩, collide_regular .assembly, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The two texts on early elections read as asking only that their body also issue an act calling the election. -/
def presidentAlsoCalls : Norm Election (List Body) :=
  { presidentCalls with deontic := .duty fun _ c => .presidentOfRepublic ∈ c }

def commissionAlsoCallsEarly : Norm Election (List Body) :=
  { commissionCallsEarly with deontic := .duty fun _ c => .centralCommission ∈ c }

/-- Control: then two acts calling one election meet both. -/
theorem no_collision_if_both_may_call (e : Election) : ¬ Collide presidentAlsoCalls commissionAlsoCallsEarly e :=
  fun ⟨_, _, h⟩ => h [.presidentOfRepublic, .centralCommission]
    ⟨List.mem_cons_self _ _, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)⟩

end BihLaw.Findings.Bih3766
