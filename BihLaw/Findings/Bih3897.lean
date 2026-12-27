import BihLaw.Defeasible

/-!
# BIH-3897: effect of the transfer of a share in a limited company from the entry in the share book (FBiH Zakon o privrednim društvima čl. 327 st. 1) and, when not entered, from the contract (čl. 327 st. 2): settled

Formalized in MH-84. Službene novine Federacije BiH 81/15, 75/21.

* čl. 327 st. 1: 'Prijenos i prijelaz udjela proizvodi pravni učinak prema društvu i trećim licima od trenutka upisa u knjigu udjela.'
* čl. 327 st. 2: 'Ako nije upisan u knjigu udjela, prijenos i prijelaz udjela proizvodi pravni učinak prema društvu od dana zaključivanja pravnog posla ili pravomoćnosti odluke o nasljeđivanju.'

**Why settled.** St. 2 opens with its own condition, the missing entry, and speaks of the company only. Every case of it is a case of st. 1, which covers all transfers and also third persons. St. 2 is the narrower rule of the same article and prevails (`settled`): before the entry the
transfer works towards the company and not towards third persons. St. 1 is not emptied: it decides everything about third persons (`third_persons_keep_st1`). Only its word 'društvu' then adds nothing, and a superfluous word is no conflict. An inference from the wording, not a clause.

**Readings not taken** (controls): st. 2 only for transfers that are never entered, and st. 1 for the others (`no_collision_if_never_entered`); st. 1 only for transfers entered at some time and st. 2 for those not entered on the day asked about (`conflict_if_entry_is_condition`).
-/

namespace BihLaw.Findings.Bih3897

open BihLaw

/-- Towards whom the transfer is to have effect. -/
inductive Side where
  | company
  | thirdPerson
  deriving DecidableEq, Repr

/-- A transfer of a share, asked about on one day, on or after the day of its ground. Days are counted from the contract, or from the day the decision on inheritance became final. -/
structure Transfer where
  /-- the entry in the share book; none: it is never entered -/
  entryDay : Option Nat
  /-- the day asked about -/
  day : Nat
  side : Side
  deriving Repr

/-- The transfer is in the share book on the day asked about. -/
def Transfer.Entered (s : Transfer) : Prop := ∃ e, s.entryDay = some e ∧ e ≤ s.day

/-- The conduct: whether the transfer is treated as effective, the acquirer as the member. -/
abbrev Effective := Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := article }

/-- Čl. 327 st. 1 (quoted above): effective towards the company and third persons from the entry, not before. -/
def fromEntry : Norm Transfer Effective :=
  { source := src "čl. 327 st. 1", enacted := 20151022, scope := fun _ => True, deontic := .duty fun s effective => effective = true ↔ s.Entered }

/-- Čl. 327 st. 2 (quoted above): not entered, towards the company: effective from the day of the ground. -/
def fromContract : Norm Transfer Effective :=
  { source := src "čl. 327 st. 2", enacted := 20151022, scope := fun s => s.side = .company ∧ ¬ s.Entered, deontic := .duty fun _ effective => effective = true }

/-- A contract of 1 May, entered on 1 June; a members' meeting on 15 May asks who the member is. -/
def witness : Transfer := { entryDay := some 31, day := 14, side := .company }

theorem witness_not_entered : ¬ witness.Entered := by
  rintro ⟨e, he, hd⟩
  have : (31 : Nat) = e := Option.some.inj he
  have : e ≤ 14 := hd
  omega

/-- St. 2 is strictly narrower than st. 1 and prevails. -/
theorem settled : Settled fromContract fromEntry :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, { witness with side := .thirdPerson }, trivial, fun h => Side.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- St. 2 never reaches third persons: st. 1 alone decides for them. -/
theorem third_persons_keep_st1 (s : Transfer) (h : s.side = .thirdPerson) : fromEntry.applies s ∧ ¬ fromContract.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, fun h' => Side.noConfusion (h.symm.trans h'.1.1)⟩

/-- The words do collide between the contract and the entry; the priority rule decides. -/
theorem literal_collision : Collide fromEntry fromContract witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, witness_not_entered⟩, fun _ ⟨h1, h2⟩ => witness_not_entered (h1.1 h2)⟩

/-- The reading not taken: st. 1 speaks only of transfers that are entered at some time. -/
def fromEntryIfEntered : Norm Transfer Effective := { fromEntry with scope := fun s => s.entryDay ≠ none }

/-- The reading not taken: st. 2 speaks only of transfers that are never entered. -/
def fromContractIfNever : Norm Transfer Effective := { fromContract with scope := fun s => s.side = .company ∧ s.entryDay = none }

/-- With both, no transfer falls under both paragraphs. -/
theorem no_collision_if_never_entered (s : Transfer) : ¬ Collide fromEntryIfEntered fromContractIfNever s :=
  fun h => h.1.1 h.2.1.1.2

/-- With the first alone the conditions cross, by the transfers never entered, and the conflict is genuine. -/
theorem conflict_if_entry_is_condition : GenuineConflict fromEntryIfEntered fromContract :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (fun h => Option.noConfusion h), Norm.applies_of_no_exceptions rfl ⟨rfl, witness_not_entered⟩, fun _ ⟨h1, h2⟩ => witness_not_entered (h1.1 h2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with side := .thirdPerson }) (fun h => Option.noConfusion h) (fun h => Side.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with entryDay := none }) ⟨rfl, fun ⟨_, he, _⟩ => Option.noConfusion he⟩ (fun h => h rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3897
