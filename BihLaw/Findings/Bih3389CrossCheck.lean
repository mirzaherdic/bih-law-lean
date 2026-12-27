import BihLaw.Defeasible

/-!
# BIH-3389, second formalization (MH-2499)

Written from the claim and the articles alone. Čl. 879 of the law on obligations deals with changes of the travel programme.
St. 4: after essential changes without a justified reason the organiser must return 'u celini' what it received from the traveller
who withdrew because of them. St. 5: after essential changes made while the contract is being performed, the traveller who
withdraws bears the real costs of the services realised. St. 4 does not say when the change was made, and st. 5 does not say
whether it was justified, so an unjustified change during the journey falls under both.

What is an essential change and a justified reason is for a court: both are hypotheses of the theorem.
-/

namespace BihLaw.Findings.Bih3389CrossCheck

/-- A change of the programme: what is changed, and why. -/
structure Change where
  /-- Days of the agreed stay at the agreed place that fall away. -/
  daysLost : Nat
  /-- The change was "prouzrokovan[a] vanrednim okolnostima koje organizator putovanja nije mogao predvideti, izbeći ili
  otkloniti" (st. 1). -/
  extraordinary : Bool
  deriving Repr, DecidableEq

/-- The organiser of a journey (čl. 859) has changed the programme. The contract has no term of its own on this. -/
structure Situation where
  change : Change
  /-- "za vreme izvršavanja ugovora": the change was made during the performance of the contract. -/
  duringPerformance : Bool
  /-- The traveller withdrew. -/
  withdrew : Bool
  /-- … and did so because of the change ("koji je zbog toga odustao od putovanja"). -/
  becauseOfChange : Bool
  /-- What the organiser received from the traveller, in KM. -/
  received : Nat
  /-- "stvarne troškove ostvarenih usluga", in KM. -/
  realisedCosts : Nat
  deriving Repr, DecidableEq

/-- The final settlement: what the traveller is out of pocket, and the organiser keeps, once refund and any claim are set off
(KM). A refund the traveller must at once pay back in part is not a return 'u celini'. -/
abbrev Borne := Nat

def src (paragraph : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; \
Službene novine Federacije BiH 29/03, 42/11"
    article := "čl. 879 " ++ paragraph }

/-- 'Bitne izmene', used in st. 4 and st. 5. -/
def essential : OpenTerm Change :=
  { term := "bitne izmene"
    source := src "st. 4"
    decidedBy := "the court deciding the dispute between the traveller and the organiser"
    why := "the law does not say which changes of a programme are essential" }

/-- 'Opravdan razlog' of st. 4. -/
def justified : OpenTerm Change :=
  { term := "opravdanog razloga"
    source := src "st. 4"
    decidedBy := "the court deciding the dispute between the traveller and the organiser"
    why := "st. 4 does not define it; st. 1 allows changes only for extraordinary circumstances, but does not say that no other \
reason is justified for st. 4" }

/-- St. 4: "Ako su u programu putovanja izvršene bitne izmene bez opravdanog razloga, organizator putovanja mora u celini vratiti
ono što je primio od putnika koji je zbog toga odustao od putovanja." In force 1. 10. 1978 (čl. 1109). -/
def returnAll : Norm Situation Borne :=
  { source := src "st. 4"
    enacted := 19781001
    scope := fun s => essential.Holds s.change ∧ ¬ justified.Holds s.change ∧ s.withdrew = true ∧ s.becauseOfChange = true
    deontic := .duty fun _ c => c = 0 }

/-- St. 5: "Ako su bitne izmene u programu učinjene za vreme izvršavanja ugovora, putnik u slučaju odustanka snosi samo stvarne
troškove ostvarenih usluga." The costs fall on the traveller ('snosi'), and nothing else does ('samo'). -/
def bearCosts : Norm Situation Borne :=
  { source := src "st. 5"
    enacted := 19781001
    scope := fun s => essential.Holds s.change ∧ s.duringPerformance = true ∧ s.withdrew = true
    deontic := .duty fun s c => c = s.realisedCosts }

/-- On the third day of a ten-day seaside tour the organiser drops six of the days at the sea to save money. -/
def cut : Change := { daysLost := 6, extraordinary := false }

/-- A traveller who has paid 1000 KM goes home because of it. The three days realised cost 300 KM. -/
def witness : Situation :=
  { change := cut, duringPerformance := true, withdrew := true, becauseOfChange := true, received := 1000, realisedCosts := 300 }

/-- The conditions cross: st. 4 also covers a change before departure; st. 5 does not ask for the reason of the change or of the
withdrawal. -/
theorem unsettled (he : essential.Holds cut) (hj : ¬ justified.Holds cut) :
    ¬ Settled returnAll bearCosts ∧ ¬ Settled bearCosts returnAll :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with duringPerformance := false }) ⟨he, hj, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
    (not_moreSpecific_of (t := { witness with becauseOfChange := false }) ⟨he, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3389.** If dropping six days at the sea is an essential change and saving money no justified reason, the traveller must
end up bearing nothing (st. 4) and bearing 300 KM (st. 5). -/
theorem conflict (he : essential.Holds cut) (hj : ¬ justified.Holds cut) : GenuineConflict returnAll bearCosts :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨he, hj, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨he, rfl, rfl⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (show (0 : Nat) ≠ 300 by decide)⟩, unsettled he hj⟩

/-- St. 5 with the withdrawal, too, read as one because of the change. -/
def bearCostsCausal : Norm Situation Borne :=
  { bearCosts with scope := fun s => bearCosts.scope s ∧ s.becauseOfChange = true }

/-- The conflict does not rest on withdrawals for another reason: with st. 5 read causally the conditions still cross, once some
essential change has a justified reason (st. 1 supposes there are such changes). -/
theorem conflict_if_causal (he : essential.Holds cut) (hj : ¬ justified.Holds cut) (other : Change)
    (hoe : essential.Holds other) (hoj : justified.Holds other) : GenuineConflict returnAll bearCostsCausal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨he, hj, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨he, rfl, rfl⟩, rfl⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (show (0 : Nat) ≠ 300 by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with duringPerformance := false }) ⟨he, hj, rfl, rfl⟩
        (fun h => Bool.noConfusion h.1.2.1))
      (not_moreSpecific_of (t := { witness with change := other }) ⟨⟨hoe, rfl, rfl⟩, rfl⟩ (fun h => h.2.1 hoj))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control, the main objection: if st. 5 only continued st. 4 (the same unjustified changes, for the time of the performance, as
čl. 878 st. 4 stands beside st. 3), it would be the narrower rule and would prevail. St. 5 has no word that takes over the
conditions of st. 4. -/
theorem settled_if_case_of_st4 (he : essential.Holds cut) (hj : ¬ justified.Holds cut) :
    Settled { bearCosts with scope := fun s => returnAll.scope s ∧ s.duringPerformance = true } returnAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with duringPerformance := false }, ⟨he, hj, rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if st. 5 applied only to changes with a justified reason, no situation would fall under both. -/
theorem no_conflict_if_justified_only :
    ¬ GenuineConflict returnAll { bearCosts with scope := fun s => bearCosts.scope s ∧ justified.Holds s.change } :=
  fun ⟨_, hg⟩ => hg.1.1.1.2.1 hg.1.2.1.1.2

/-- Control: if 'snosi samo' were only an upper limit on what the traveller bears, the organiser could honour both by returning
everything. -/
theorem no_conflict_if_only_a_cap :
    ¬ GenuineConflict returnAll { bearCosts with deontic := .duty fun s c => c ≤ s.realisedCosts } :=
  fun ⟨_, hg⟩ => hg.1.2.2 0 ⟨rfl, Nat.zero_le _⟩

end BihLaw.Findings.Bih3389CrossCheck
