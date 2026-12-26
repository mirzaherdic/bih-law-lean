import BihLaw.Defeasible

/-!
# BIH-3356: set-off of a recognised claim for non-material damage from an injury to health or a death

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; the
corpus text is ekavian and not a gazette page).

* čl. 204 st. 1: "Potraživanje naknade nematerijalne štete prelazi na naslednika samo ako je priznato pravnosnažnom
  odlukom ili pismenim sporazumom."; st. 2: "Pod istim uslovima, to potraživanje može biti predmet ustupanja,
  prebijanja i prinudnog izvršenja."
* čl. 341 tač. 4: "Ne može prestati prebijanjem: … potraživanje naknade štete pričinjene oštećenjem zdravlja ili
  prouzrokovanjem smrti".

The other reading (čl. 204 only ends the personal tie of the claim, and čl. 341 limits it) is at the end:
`no_collision_if_general_limit`.
-/

namespace BihLaw.Findings.Bih3356

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A claim for compensation of damage that one side wants to end by set-off. The claim was not assigned (čl. 340). -/
structure Claim where
  /-- The damage is non-material ('nematerijalna šteta', čl. 200, 204); otherwise material. -/
  nonMaterial : Bool
  /-- 'priznato pravnosnažnom odlukom' (čl. 204 st. 1). -/
  finalDecision : Bool
  /-- 'priznato … pismenim sporazumom' (čl. 204 st. 1). -/
  writtenAgreement : Bool
  /-- 'pričinjene oštećenjem zdravlja' (čl. 341 tač. 4). -/
  injuryToHealth : Bool
  /-- 'prouzrokovanjem smrti' (čl. 341 tač. 4). -/
  death : Bool
  /-- 'ako oba potraživanja glase na novac ili druge zamenljive stvari istog roda i iste kakvoće' (čl. 336), between
  the same two persons. -/
  mutualSameKind : Bool
  /-- 'ako su oba dospela' (čl. 336). -/
  bothDue : Bool
  /-- The counterclaim fell due only after a third person attached the claim ('tek pošto je neko treći stavio zabranu',
  čl. 342). -/
  counterclaimDueAfterAttachment : Bool
  deriving Repr

/-- What is done with the claim. -/
inductive Act where
  /-- One side declares set-off (čl. 337 st. 1) and the claim ends by it. -/
  | endBySetOff
  /-- The claim is left to be paid. -/
  | leave
  deriving Repr, DecidableEq

/-- Čl. 204 st. 2 with st. 1: a claim for non-material damage recognised by a final decision or a written agreement may be
set off. The general conditions of set-off (čl. 336) are part of the scope: čl. 204 does not say what set-off is. Čl. 342
(the attachment) is written elsewhere, so it is an exception. -/
def maySetOff : Norm Claim Act :=
  { source := zoo "čl. 204 st. 1, 2"
    scope := fun s => s.nonMaterial = true ∧ (s.finalDecision = true ∨ s.writtenAgreement = true) ∧
      s.mutualSameKind = true ∧ s.bothDue = true
    exceptions := [{ source := zoo "čl. 342", holds := fun s => s.counterclaimDueAfterAttachment = true }]
    deontic := .permission fun _ a => a = .endBySetOff }

/-- Čl. 341 tač. 4: a claim for damage caused by injury to health or by causing death cannot end by set-off. The point
does not distinguish material from non-material damage, nor a recognised claim from another. -/
def noSetOff : Norm Claim Act :=
  { source := zoo "čl. 341 tač. 4"
    scope := fun s => s.injuryToHealth = true ∨ s.death = true
    deontic := .duty fun _ a => a ≠ .endBySetOff }

/-- A final judgment awards the injured person a sum for physical pain from an injury to health; the person liable has a due
money claim against the injured person. No attachment, no death. -/
def witness : Claim :=
  { nonMaterial := true, finalDecision := true, writtenAgreement := false, injuryToHealth := true, death := false,
    mutualSameKind := true, bothDue := true, counterclaimDueAfterAttachment := false }

theorem maySetOff_applies : maySetOff.applies witness := by
  refine ⟨⟨rfl, Or.inl rfl, rfl, rfl⟩, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

theorem collide : Collide maySetOff noSetOff witness :=
  ⟨maySetOff_applies, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .endBySetOff, rfl, fun h => h rfl⟩

/-- The conditions cross. Čl. 204 also covers honour and reputation (no injury, no death); čl. 341 tač. 4 also covers
material damage. One act, no clause on priority. -/
theorem unsettled : ¬ Settled maySetOff noSetOff ∧ ¬ Settled noSetOff maySetOff :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with injuryToHealth := false }) ⟨rfl, Or.inl rfl, rfl, rfl⟩
      (fun h => h.elim Bool.noConfusion Bool.noConfusion))
    (not_moreSpecific_of (t := { witness with nonMaterial := false }) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness čl. 204 st. 2 allows the set-off (non-material damage, recognised by a final judgment, both claims due and
in money) and čl. 341 tač. 4 excludes it (the damage was caused by an injury to health). -/
theorem conflict : GenuineConflict maySetOff noSetOff := ⟨witness, collide, unsettled⟩

/-! ## The reading not taken -/

/-- Čl. 204 st. 2 if it only ended the personal tie of the claim, so that čl. 341 tač. 4 limited it like any other claim. -/
def maySetOffWithinLimits : Norm Claim Act :=
  { maySetOff with
    exceptions := { source := zoo "čl. 341 tač. 4", holds := noSetOff.scope } :: maySetOff.exceptions }

theorem no_collision_if_general_limit : ¬ GenuineConflict maySetOffWithinLimits noSetOff := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1⟩) h

/-- On that reading čl. 204 st. 2 still has cases of its own: a recognised claim for injury to honour. -/
theorem limited_rule_not_empty : maySetOffWithinLimits.applies { witness with injuryToHealth := false } := by
  refine ⟨⟨rfl, Or.inl rfl, rfl, rfl⟩, ?_⟩
  intro e he h
  cases he with
  | head => exact h.elim Bool.noConfusion Bool.noConfusion
  | tail _ he =>
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h

end BihLaw.Findings.Bih3356
