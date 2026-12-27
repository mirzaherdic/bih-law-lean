import BihLaw.Defeasible

/-!
# BIH-3891, cross-check (MH-2614)

Second formalization, written from the claim and the articles in `corpus/` only.

In Brčko the first-instance court dismisses the debtor's objection to an enforcement order. The order is now enforceable, but not final while an
appeal is open (čl. 16 st. 2, 3). Čl. 15 st. 5 puts off the creditor's satisfaction only until the decision on the objection; čl. 50 st. 3 says that
the claim cannot be forcibly fulfilled before the order is final.

* `conflict`: čl. 15 st. 5 read as letting the creditor be satisfied from that decision on, whether or not the order is final by then.
* `settled_if_only_pending`: if it is a rule only for orders not yet final, it is the narrower one and prevails.
* `no_collision_if_only_a_minimum`: if it only forbids satisfaction before the decision, waiting for finality honours both.
* `exceptional_cases_do_not_collide`, `no_collision_once_final`: controls.
-/

namespace BihLaw.Findings.Bih3891CrossCheck

/-- An enforcement order of the Osnovni sud under this law, and where its review stands. -/
structure Situation where
  /-- Enforcement under this law, not a special one (čl. 1). -/
  underThisLaw : Bool
  /-- The order rests on an authentic document ('vjerodostojna isprava'): čl. 50 st. 2 and 62 have their own rules. -/
  authenticDocument : Bool
  /-- The debtor filed an objection ('prigovor'). -/
  objectionFiled : Bool
  /-- The Osnovni sud has decided on it and the order stands. -/
  objectionDismissed : Bool
  /-- The order is final ('pravosnažno', čl. 16). -/
  final : Bool
  /-- A case of the second sentence of čl. 15 st. 5: maintenance, collection from the account of a company or trader for a creditor with such an
  account, or another case the law names. -/
  exceptional : Bool

structure Conduct where
  /-- The creditor's claim is satisfied by force from the debtor's property at this stage. -/
  satisfied : Bool

def law (article : String) : Source :=
  { jurisdiction := .brcko
    rank := .law
    act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 29/26"
    article := article }

/-- The case čl. 15 st. 5 speaks of, once the objection has been decided. -/
def decided (s : Situation) : Prop :=
  s.underThisLaw = true ∧ s.objectionFiled = true ∧ s.objectionDismissed = true

/-- čl. 50 st. 2: 'Izvršenje određeno na osnovu vjerodostojne isprave ne može se provesti prije pravosnažnosti rješenja o izvršenju.' -/
def authentic : Exception Situation :=
  { source := law "čl. 50 st. 2", holds := fun s => s.authenticDocument = true ∧ s.final = false }

/-- čl. 15 st. 5: 'Prigovor i žalba ne zaustavljaju tok izvršnog postupka, ali se namirenje tražioca izvršenja odlaže do donošenja odluke Osnovnog suda
po prigovoru.' Read as: from that decision on nothing puts the satisfaction off, and the creditor may be satisfied. The paragraph names no
finality, so the cases where the order is final by then are its cases too. -/
def satisfactionAfterObjection : Norm Situation Conduct :=
  { source := law "čl. 15 st. 5"
    scope := decided
    exceptions := [authentic]
    deontic := .permission fun _ c => c.satisfied = true }

/-- čl. 50 st. 3: 'Prije pravosnažnosti rješenja o izvršenju potraživanje ne može biti prinudno ispunjeno.' The exception is the second sentence of
čl. 15 st. 5: 'Izuzetno, … do namirenja će doći prije donošenja odluke po prigovoru.' -/
def noForceBeforeFinality : Norm Situation Conduct :=
  { source := law "čl. 50 st. 3"
    scope := fun s => s.underThisLaw = true ∧ s.final = false
    exceptions := [{ source := law "čl. 15 st. 5", holds := fun s => s.exceptional = true }]
    deontic := .duty fun _ c => c.satisfied = false }

/-- An order on a final judgment for a debt; the objection is dismissed and the eight days for the appeal (čl. 15 st. 4) are running. -/
def witness : Situation :=
  { underThisLaw := true, authenticDocument := false, objectionFiled := true, objectionDismissed := true, final := false, exceptional := false }

/-- The appeal has been dismissed too: the order is final. -/
def afterAppeal : Situation := { witness with final := true }

/-- The objection is not decided yet. -/
def beforeDecision : Situation := { witness with objectionDismissed := false }

theorem collide_at_witness : Collide satisfactionAfterObjection noForceBeforeFinality witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨true⟩, rfl, fun h => nomatch (h : true = false)⟩
  · intro e he
    simp only [satisfactionAfterObjection, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [authentic, witness]
  · intro e he
    simp only [noForceBeforeFinality, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [witness]

/-- In the witness čl. 15 st. 5 lets the creditor be satisfied and čl. 50 st. 3 forbids it. The conditions cross: the first also covers orders
already final, the second also orders whose objection is undecided. -/
theorem conflict : GenuineConflict satisfactionAfterObjection noForceBeforeFinality :=
  ⟨witness, collide_at_witness,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := afterAppeal) ⟨rfl, rfl, rfl⟩ (fun h => nomatch h.2))
      (not_moreSpecific_of (t := beforeDecision) ⟨rfl, rfl⟩ (fun h => nomatch h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 15 st. 5 as a rule on what an open objection or appeal does to the procedure: such an order is never final. -/
def satisfactionPendingAppeal : Norm Situation Conduct :=
  { satisfactionAfterObjection with scope := fun s => decided s ∧ s.final = false }

/-- On that reading čl. 15 st. 5 is strictly narrower than the ban and prevails: no defect. -/
theorem settled_if_only_pending : Settled satisfactionPendingAppeal noForceBeforeFinality :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, ⟨beforeDecision, ⟨rfl, rfl⟩, fun h => nomatch h.1.2.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 15 st. 5 as a ban only: no satisfaction before the decision on the objection, and nothing said about the time after it. -/
def noSatisfactionBeforeDecision : Norm Situation Conduct :=
  { source := law "čl. 15 st. 5"
    scope := fun s => s.underThisLaw = true ∧ s.objectionFiled = true
    deontic := .duty fun s c => s.objectionDismissed = false → c.satisfied = false }

/-- On that reading a creditor who waits for finality keeps both paragraphs. -/
theorem no_collision_if_only_a_minimum (s : Situation) : ¬ Collide noSatisfactionBeforeDecision noForceBeforeFinality s :=
  fun h => h.2.2 ⟨false⟩ ⟨fun _ => rfl, rfl⟩

/-- Control: the cases of the second sentence are taken out of the ban. -/
theorem exceptional_cases_do_not_collide (s : Situation) (h : s.exceptional = true) :
    ¬ Collide satisfactionAfterObjection noForceBeforeFinality s :=
  not_collide_of_defeated_right (a := satisfactionAfterObjection) (b := noForceBeforeFinality) ⟨_, List.mem_cons_self .., h⟩

/-- Control: once the order is final nothing collides. -/
theorem no_collision_once_final (s : Situation) (h : s.final = true) : ¬ Collide satisfactionAfterObjection noForceBeforeFinality s := by
  intro hc
  have hf : s.final = false := hc.2.1.1.2
  rw [h] at hf; cases hf

end BihLaw.Findings.Bih3891CrossCheck
