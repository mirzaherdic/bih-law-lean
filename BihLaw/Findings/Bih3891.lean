import BihLaw.Defeasible

/-!
# BIH-3891: Brčko enforcement order after the objection is dismissed and before it is final: satisfaction is put off only until the decision on the objection (Zakon o izvršnom postupku čl. 15 st. 5) vs no forced performance before finality (čl. 50 st. 3)

Formalized in MH-2590. Službeni glasnik Brčko distrikta BiH 29/26 (official consolidated text).

* Čl. 15 st. 5: 'Prigovor i žalba ne zaustavljaju tok izvršnog postupka, ali se namirenje tražioca izvršenja odlaže do donošenja odluke Osnovnog suda po prigovoru. Izuzetno, kada je izvršnom ispravom određena obaveza izdržavanja ili kada se izvršenje provodi naplatom s
  transakcijskog računa pravnog lica ili samostalnog preduzetnika, … do namirenja će doći prije donošenja odluke po prigovoru.'
* Čl. 50 st. 3: 'Prije pravosnažnosti rješenja o izvršenju potraživanje ne može biti prinudno ispunjeno.' St. 1: enforcement is carried out before finality too, unless the law provides otherwise for single acts of enforcement. St. 2: an order based on a credible document
  ('vjerodostojna isprava') cannot be carried out before it is final.
* Čl. 16 st. 1 to 3: without an objection in time the order is enforceable and final; once the objection is dismissed it is enforceable; it is final when no appeal is filed in time or the appeal is dismissed.
* Čl. 181 st. 1 and 188 st. 3: the employer and the bank pay the creditor 'nakon izvršnosti' of the order, not after finality. The same choice as čl. 15 st. 5, in single kinds of enforcement; čl. 181 has 'ako ovim zakonom nije drugačije određeno'.

**What collides.** The objection is dismissed, the debtor appeals. Čl. 15 st. 5 lets the creditor be paid now; čl. 50 st. 3 forbids it until the appeal is decided.

**Readings.**
1. *A permission, or only a shortest delay.* 'Odlaže do donošenja odluke' is read together with 'ne zaustavljaju tok': when the decision is given, satisfaction goes on. As a mere ban before the decision it would leave room for čl. 50 st. 3 (`no_collision_if_only_shortest_delay`). Taken: the first, because
   st. 5 says of the appeal too that it stops nothing. An inference.
2. *The conditions.* Taken: čl. 15 st. 5 speaks of every order whose objection was decided, also when it is already final, and čl. 50 st. 3 of every order not yet final, also when no objection was filed or decided. They cross. If čl. 15 st. 5 speaks only while a remedy is pending or still open, it is the
   narrower rule and prevails (`settled_if_only_before_finality`). No words decide; this is the main objection.
3. *Maintenance and business accounts.* There satisfaction comes even before the decision on the objection. That is always before finality, so it is the narrower rule and settled (`settled_for_maintenance`); those cases are left out of the finding.

Sale of seized things has its own rule (čl. 147 st. 1: after finality, with exceptions) and is not satisfaction; the witness is a payment from an account or a salary.
-/

namespace BihLaw.Findings.Bih3891

/-- How far the remedies against the order have come (čl. 16). -/
inductive Stage where
  /-- the eight days for an objection are running -/
  | open
  | objectionPending
  /-- the objection is dismissed and the time to appeal is running -/
  | objectionDismissed
  | appealPending
  /-- final after a dismissed objection -/
  | finalAfterObjection
  /-- final because no objection was filed -/
  | finalWithoutObjection
  deriving Repr, DecidableEq

def Stage.isFinal : Stage → Bool
  | .finalAfterObjection | .finalWithoutObjection => true
  | _ => false

/-- The Basic Court has decided the objection. -/
def Stage.decided : Stage → Bool
  | .objectionDismissed | .appealPending | .finalAfterObjection => true
  | _ => false

/-- An enforcement order that has not been set aside. -/
structure Order where
  stage : Stage
  /-- based on a credible document, not an enforceable title -/
  credibleDocument : Bool
  /-- maintenance, or one of the other cases of the second sentence of čl. 15 st. 5 -/
  maintenance : Bool
  deriving Repr

/-- Whether the creditor is now satisfied by force. -/
abbrev Satisfied := Bool

def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

/-- Čl. 50 st. 2: an order on a credible document waits for finality. -/
def credibleWaits : Exception Order :=
  { source := law "čl. 50 st. 2", holds := fun o => o.credibleDocument = true ∧ o.stage.isFinal = false }

/-- Čl. 15 st. 5, first sentence (quoted above): once the objection is decided, satisfaction may follow. -/
def mayAfterObjection : Norm Order Satisfied :=
  { source := law "čl. 15 st. 5"
    scope := fun o => o.maintenance = false ∧ o.stage.decided = true
    exceptions := [credibleWaits]
    deontic := .permission fun _ c => c = true }

/-- Čl. 50 st. 3 (quoted above). -/
def waitForFinality : Norm Order Satisfied :=
  { source := law "čl. 50 st. 3"
    scope := fun o => o.stage.isFinal = false
    deontic := .duty fun _ c => c = false }

/-- An enforceable title, no maintenance; the appeal is pending. -/
def witness : Order := ⟨.appealPending, false, false⟩

theorem may_applies : mayAfterObjection.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  simp only [mayAfterObjection, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- The witness in words: a creditor enforces a final judgment for a debt on the debtor's bank account. The Basic Court has dismissed the objection, and the debtor's appeal is before the Appellate Court. The objection is decided, so čl. 15 st. 5 no longer puts satisfaction off; the order is
enforceable but not final, so čl. 50 st. 3 forbids it. -/
theorem conflict : GenuineConflict mayAfterObjection waitForFinality :=
  ⟨witness, ⟨may_applies, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.finalAfterObjection, false, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨.objectionPending, false, false⟩) rfl (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Nothing collides once the order is final. -/
theorem no_collision_when_final (o : Order) (h : o.stage.isFinal = true) : ¬ Collide mayAfterObjection waitForFinality o :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Nor for an order on a credible document. -/
theorem no_collision_on_credible_document (o : Order) (h : o.credibleDocument = true) : ¬ Collide mayAfterObjection waitForFinality o :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) ⟨h, hc.2.1.1⟩

/-- Reading 1, not taken: čl. 15 st. 5 only forbids satisfaction before the objection is decided. -/
def shortestDelay : Norm Order Satisfied :=
  { source := law "čl. 15 st. 5"
    scope := fun o => o.maintenance = false ∧ o.stage = .objectionPending
    deontic := .duty fun _ c => c = false }

theorem no_collision_if_only_shortest_delay (o : Order) : ¬ Collide shortestDelay waitForFinality o :=
  fun h => h.2.2 false ⟨rfl, rfl⟩

/-- Reading 2, not taken: čl. 15 st. 5 only for an order not yet final. -/
def mayBeforeFinality : Norm Order Satisfied :=
  { mayAfterObjection with scope := fun o => o.maintenance = false ∧ o.stage.decided = true ∧ o.stage.isFinal = false }

theorem settled_if_only_before_finality : Settled mayBeforeFinality waitForFinality :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, ⟨.objectionPending, false, false⟩, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 15 st. 5, second sentence: satisfaction before the decision on the objection. -/
def maintenanceFirst : Norm Order Satisfied :=
  { source := law "čl. 15 st. 5"
    scope := fun o => o.maintenance = true ∧ o.stage = .objectionPending
    deontic := .duty fun _ c => c = true }

theorem settled_for_maintenance : Settled maintenanceFirst waitForFinality :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun o h => by show o.stage.isFinal = false; rw [h.2]; rfl, ⟨.objectionPending, false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3891
