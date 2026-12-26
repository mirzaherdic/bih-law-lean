import BihLaw.Defeasible

/-!
# BIH-3389: unjustified essential change of the travel programme during the journey

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

Čl. 879:
* st. 4: "Ako su u programu putovanja izvršene bitne izmene bez opravdanog razloga, organizator putovanja mora u celini vratiti
  ono što je primio od putnika koji je zbog toga odustao od putovanja."
* st. 5: "Ako su bitne izmene u programu učinjene za vreme izvršavanja ugovora, putnik u slučaju odustanka snosi samo stvarne
  troškove ostvarenih usluga."

The readings that remove the collision are at the end: st. 4 only for changes before the journey, st. 5 only for justified
changes, st. 5 as a mere ceiling, and a full return followed by a separate claim for the services.
-/

namespace BihLaw.Findings.Bih3389

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- What was changed in the programme, and why. -/
structure ProgrammeChange where
  what : String
  reason : String
  deriving Repr

/-- St. 4 and 5: the change is essential. -/
def essentialChange : OpenTerm ProgrammeChange :=
  { term := "bitne izmene"
    source := zoo "čl. 879 st. 4, 5"
    decidedBy := "the court deciding the dispute between the traveller and the organiser"
    why := "the law does not say which changes of the programme are essential" }

/-- St. 4: the change has no justified reason. -/
def withoutReason : OpenTerm ProgrammeChange :=
  { term := "bez opravdanog razloga"
    source := zoo "čl. 879 st. 4"
    decidedBy := "the court deciding the dispute between the traveller and the organiser"
    why := "the law gives no list of reasons; st. 1 allows changes only for extraordinary circumstances" }

/-- The organiser changed the programme and the traveller withdrew. Sums in fening. -/
structure Change where
  change : ProgrammeChange
  /-- 'za vreme izvršavanja ugovora' (st. 5). -/
  duringPerformance : Bool
  /-- The traveller withdrew: 'odustao od putovanja' (st. 4), 'u slučaju odustanka' (st. 5). -/
  withdrew : Bool
  /-- The change is why: 'zbog toga' (st. 4). -/
  becauseOfChange : Bool
  /-- 'ono što je primio od putnika' (st. 4). -/
  received : Nat
  /-- 'stvarni troškovi ostvarenih usluga' (st. 5). -/
  realCosts : Nat
  deriving Repr

/-- How the two settle: what the organiser returns and what the traveller then pays it for the services. -/
structure Settlement where
  returned : Nat
  paidForServices : Nat
  deriving Repr

/-- St. 4: the traveller has back all the organiser received, and is not charged a part of it again. 'Mora u celini vratiti'
is read by its result: a return with one hand and a charge with the other is no return in full. -/
def returnAll : Norm Change Settlement :=
  { source := zoo "čl. 879 st. 4"
    scope := fun s => essentialChange.Holds s.change ∧ withoutReason.Holds s.change ∧ s.withdrew = true ∧
      s.becauseOfChange = true
    deontic := .duty fun s c => c.returned = s.received ∧ c.paidForServices = 0 }

/-- St. 5: the traveller bears the real costs of the services provided, no more and no less. What it bears is what the
organiser received and did not return, with what it pays afterwards. St. 5 names no reason for the change. -/
def bearCosts : Norm Change Settlement :=
  { source := zoo "čl. 879 st. 5"
    scope := fun s => essentialChange.Holds s.change ∧ s.duringPerformance = true ∧ s.withdrew = true
    deontic := .duty fun s c => (s.received - c.returned) + c.paidForServices = s.realCosts }

/-- On the fourth day of a journey for 2,000 KM the organiser drops an essential part of the programme without a justified
reason; the traveller withdraws for that. The services of three days cost 600 KM. -/
def witness : Change :=
  { change := { what := "the three days in the mountains, half of the journey, are dropped", reason := "a cheaper contract" },
    duringPerformance := true, withdrew := true, becauseOfChange := true,
    received := 200000, realCosts := 60000 }

theorem returnAll_applies (h : Determined [essentialChange, withoutReason] witness.change) : returnAll.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨h _ (List.Mem.head _), h _ (List.Mem.tail _ (List.Mem.head _)), rfl, rfl⟩

theorem bearCosts_applies (h : Determined [essentialChange, withoutReason] witness.change) : bearCosts.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨h _ (List.Mem.head _), rfl, rfl⟩

theorem collide (h : Determined [essentialChange, withoutReason] witness.change) : Collide returnAll bearCosts witness := by
  refine ⟨returnAll_applies h, bearCosts_applies h, ?_⟩
  intro c ⟨⟨h1, h2⟩, h3⟩
  have h1' : c.returned = 200000 := h1
  have h3' : (200000 - c.returned) + c.paidForServices = 60000 := h3
  omega

/-- The conditions cross: st. 4 also covers a change before the journey, st. 5 also a justified one, and a withdrawal
for another reason (the case used here, since no proof can say that a reason is justified). One act, no clause. -/
theorem unsettled (h : Determined [essentialChange, withoutReason] witness.change) :
    ¬ Settled returnAll bearCosts ∧ ¬ Settled bearCosts returnAll :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with duringPerformance := false }) (returnAll_applies h).1
      (fun h => Bool.noConfusion h.2.1))
    (not_moreSpecific_of (t := { witness with becauseOfChange := false }) (bearCosts_applies h).1
      (fun h => Bool.noConfusion h.2.2.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness st. 4 has the traveller get back the whole 2,000 KM (essential change, no justified reason, withdrawal for
it) and st. 5 has it bear 600 KM (essential change during performance, withdrawal). It is a conflict if the court
finds the change essential and without a justified reason. -/
theorem conflict (h : Determined [essentialChange, withoutReason] witness.change) : GenuineConflict returnAll bearCosts :=
  ⟨witness, collide h, unsettled h⟩

/-! ## The readings not taken -/

/-- St. 4 if st. 5 were the rule for every change during performance. -/
def returnAllBefore : Norm Change Settlement :=
  { returnAll with exceptions := [{ source := zoo "čl. 879 st. 5", holds := bearCosts.scope }] }

theorem no_collision_if_st5_rules_performance : ¬ GenuineConflict returnAllBefore bearCosts := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- St. 5 if it were only for changes with a justified reason. -/
def bearCostsJustified : Norm Change Settlement :=
  { bearCosts with exceptions := [{ source := zoo "čl. 879 st. 4", holds := returnAll.scope }] }

theorem no_collision_if_st5_only_justified : ¬ GenuineConflict returnAll bearCostsJustified := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- St. 5 if 'snosi samo' were a ceiling and gave the organiser nothing. -/
def bearAtMost : Norm Change Settlement :=
  { bearCosts with deontic := .duty fun s c => (s.received - c.returned) + c.paidForServices ≤ s.realCosts }

theorem no_collision_if_ceiling : ¬ GenuineConflict returnAll bearAtMost := by
  intro ⟨s, h⟩
  refine h.1.2.2 ⟨s.received, 0⟩ ⟨⟨rfl, rfl⟩, ?_⟩
  show (s.received - s.received) + 0 ≤ s.realCosts
  omega

/-- St. 4 if the organiser could return everything and then charge the services. -/
def returnThenCharge : Norm Change Settlement :=
  { returnAll with deontic := .duty fun s c => c.returned = s.received }

theorem no_collision_if_charged_after : ¬ GenuineConflict returnThenCharge bearCosts := by
  intro ⟨s, h⟩
  refine h.1.2.2 ⟨s.received, s.realCosts⟩ ⟨rfl, ?_⟩
  show (s.received - s.received) + s.realCosts = s.realCosts
  omega

end BihLaw.Findings.Bih3389
