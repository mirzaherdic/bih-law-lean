import BihLaw.Defeasible

/-!
# BIH-2621: a foster carer deleted from the register before the negative decision is final

FBiH Zakon o hraniteljstvu (Službene novine Federacije BiH 19/17):

* čl. 29: 'U slučajevima donošenja rješenja o ne ispunjavanju uvjeta za obavljanje hraniteljstva, odnosno rješenja o prestanku važenja rješenja
  …, centar po službenoj dužnosti obavještava kantonalno i federalno ministarstvo, koji će u roku tri dana od dana prijema obavijesti izvršiti
  brisanje potencijalnog hranitelja ili hranitelja iz registra hranitelja.'
* čl. 51 st. 1: 'Ministarstvo vodi centralni registar potencijalnih hranitelja i hranitelja u Federaciji …'
* čl. 27 st. 2: the positive decision 'prestaje važiti i danom pravomoćnosti rješenja o ne ispunjavanju uvjeta'.

**Final.** 'Pravomoćno' is a decision against which neither an appeal nor an administrative lawsuit is possible (Zakon o upravnom postupku, ZUP,
čl. 13). So the positive decision outlives the appeal: it also lasts while a lawsuit is pending.

**The appeal.** ZUP čl. 228 st. 1: 'U toku roka za žalbu rješenje se ne može izvršiti. Kad je žalba propisno izjavljena, rješenje se ne može izvršiti
sve dok se rješenje koje je doneseno o žalbi ne dostavi stranci.' Čl. 29 is silent on it and ZUP fills what a special law leaves open (čl. 3), so
the deletion is taken to wait for that long (an inference: the deletion carries the decision out). It is an exception of čl. 29 here. A lawsuit does
not stop execution ('Tužba, po pravilu, ne sprečava izvršenje', Zakon o upravnim sporovima čl. 17 st. 1), so the collision is left for the
time between the decision on the appeal and finality.
-/

namespace BihLaw.Findings.Bih2621

open BihLaw

/-- A person about whom the centre has made decisions, as they stand on a given day. -/
structure Carer where
  /-- A decision that the conditions are met was issued (čl. 25 st. 3). -/
  positiveDecision : Bool
  /-- The carer has died (čl. 27 st. 1). -/
  died : Bool
  /-- A decision that the conditions are not met was made later (čl. 26 st. 5). -/
  negativeDecision : Bool
  /-- The period for an appeal still runs, or an appeal was made and the decision on it is not delivered (ZUP čl. 228 st. 1). -/
  appealOpen : Bool
  /-- The negative decision is 'pravomoćno': no appeal and no lawsuit is possible. -/
  negativeFinal : Bool
  /-- A decision ending the positive one was made (čl. 27 st. 3). -/
  cessationDecision : Bool
  /-- The ministries received the centre's notice. -/
  noticeReceived : Bool
  /-- Full days since that receipt. -/
  daysSinceNotice : Nat

/-- What the register shows at the end of that day. -/
inductive Entry where
  | kept
  | deleted
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article := article }

def zup : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 228 st. 1" }

/-- Čl. 29 (quoted above). Conditions: one of the two decisions was made, the notice was received and the three days have run out. Compliant: the
entry is gone. Exception: ZUP čl. 228 st. 1. -/
def deletion : Norm Carer Entry :=
  { source := law "čl. 29"
    scope := fun s => (s.negativeDecision = true ∨ s.cessationDecision = true) ∧ s.noticeReceived = true ∧ 3 ≤ s.daysSinceNotice
    exceptions := [ { source := zup, holds := fun s => s.appealOpen = true } ]
    deontic := .duty fun _ e => e = .deleted }

/-- The positive decision is in force: issued, and not ended by death, by the finality of a negative one (čl. 27 st. 1 and 2) or by a
decision under st. 3. When the last takes effect is not said; the case is left out. -/
def StillCarer (s : Carer) : Prop :=
  s.positiveDecision = true ∧ s.died = false ∧ ¬ (s.negativeDecision = true ∧ s.negativeFinal = true) ∧ s.cessationDecision = false

/-- Čl. 51 st. 1 with čl. 27 st. 2 (quoted above): the register is one of the carers and potential carers, so it holds each of them. Čl. 2 a) and h):
the centre has established that a potential carer meets the conditions; a carer also has a contract. -/
def register : Norm Carer Entry :=
  { source := law "čl. 51 st. 1"
    scope := StillCarer
    deontic := .duty fun _ e => e = .kept }

/-- Witness: after a revision the centre decided that a carer no longer meets the conditions. The cantonal ministry rejected the appeal; the carer has
brought a lawsuit in time. The federal ministry received the centre's notice three days ago. -/
def witness : Carer :=
  { positiveDecision := true, died := false, negativeDecision := true, appealOpen := false, negativeFinal := false
    cessationDecision := false, noticeReceived := true, daysSinceNotice := 3 }

/-- A carer whose negative decision is final: čl. 29 only. -/
def finalCase : Carer := { witness with negativeFinal := true }

/-- A carer without any negative decision: čl. 51 only. -/
def ordinaryCase : Carer := { witness with negativeDecision := false }

/-- The negative decision was made and notified, so the entry must be gone; it is not final, so the person is still a carer whom the register has to
hold. The conditions of the two articles cross, so neither is the special rule. -/
theorem conflict : GenuineConflict deletion register := by
  refine ⟨witness, ⟨⟨⟨Or.inl rfl, rfl, Nat.le_refl _⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · intro e h
    simp only [deletion, List.mem_singleton] at h
    subst h
    simp [witness]
  · simp [register, StillCarer, witness]
  · rintro c ⟨h, h'⟩
    rw [h] at h'
    cases h'
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := finalCase) ⟨Or.inl rfl, rfl, Nat.le_refl _⟩ ?_)
      (not_moreSpecific_of (t := ordinaryCase) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · simp [register, StillCarer, finalCase, witness]
    · simp [register, StillCarer, ordinaryCase, witness]
    · simp [deletion, ordinaryCase, witness]

/-- Control: during the appeal nothing collides, as ZUP čl. 228 st. 1 puts the deletion off. -/
theorem no_collision_during_appeal (s : Carer) (h : s.appealOpen = true) : ¬ Collide deletion register s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Čl. 29 if 'donošenja rješenja' meant a negative decision that has become final. -/
def deletionOnceFinal : Norm Carer Entry :=
  { deletion with
    scope := fun s => ((s.negativeDecision = true ∧ s.negativeFinal = true) ∨ s.cessationDecision = true) ∧ s.noticeReceived = true ∧
      3 ≤ s.daysSinceNotice }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_final_meant (s : Carer) : ¬ Collide deletionOnceFinal register s := by
  rintro ⟨⟨⟨h, _⟩, _⟩, ⟨⟨_, _, hn, hc⟩, _⟩, _⟩
  rcases h with h | h
  · exact hn h
  · rw [hc] at h
    cases h

/-- Čl. 51 st. 1 if it only says who keeps the register and leaves every deletion to čl. 29. -/
def registerLeavingDeletion : Norm Carer Entry :=
  { register with exceptions := [ { source := law "čl. 29", holds := deletion.scope } ] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_deletion_left (s : Carer) : ¬ Collide deletion registerLeavingDeletion s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

end BihLaw.Findings.Bih2621
