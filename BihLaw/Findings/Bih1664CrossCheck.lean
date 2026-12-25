import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1664, cross-check (MH-1500)

Second formalization, written without reading `BihLaw.Findings.Bih1664` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1500 and the text of the act in `corpus/` (čl. 1 to 6, 57 to 70).

**The texts.** Čl. 5 st. 3 (as replaced by 20/17): "Utvrđivanje osnovice i bodova vrši se u pregovorima sa reprezentativnim
sindikatom … Ukoliko se ne postigne dogovor, Vlada FBiH, vlade kantona, odnosno gradska i opštinska vijeća će utvrditi
osnovicu i bod, pri čemu visina osnovice ne može biti niža od prethodno dogovorene, odnosno važeće." Čl. 59 (as replaced by
111/12), in the part on cantons, municipalities and cities: "(1) Vlade kantona, odnosno općinski načelnici i gradonačelnici u
dogovoru sa sindikatom će utvrditi osnovicu za obračun plaća u skladu sa članom 5. ovog Zakona. (2) Ne može se utvrditi veća
osnovica od osnovice utvrđene na federalnom nivou."

**One quantity.** Both speak of the "osnovica za obračun plaće", an amount in KM (čl. 2 tač. 8). The point ("bod") is a
separate element (čl. 5 st. 2), and neither the floor nor the ceiling is about it.

**No clause orders them.** Čl. 59 st. 1 sends the canton to čl. 5, floor included, and st. 2 has no exception for a higher
base in force. Neither is the special rule: čl. 5 st. 3 also binds the Government of the Federation, čl. 59 st. 2 also binds a base
set by agreement. Both are provisions of one act, so the later amendment of čl. 5 does not order them.

**The situation can arise lawfully.** The floor of čl. 5 st. 3 holds only without an agreement. If the Federation and its
unions agree on a lower base, a canton whose base equalled the old federal one is then above the new one.
-/

namespace BihLaw.Findings.Bih1664CrossCheck

open BihLaw

/-- The level of government whose salary base is being set. -/
inductive Level where
  | federation
  | canton
  /-- a municipality or a city -/
  | local
  deriving DecidableEq, Repr

/-- One setting of the salary base for a budget year. Amounts in fening. -/
structure Setting where
  level : Level
  /-- an agreement with the representative union was reached in the negotiations (čl. 5 st. 3) -/
  agreement : Bool
  /-- the base agreed earlier, if there was one ("prethodno dogovorene") -/
  agreedBefore : Option Nat
  /-- the base in force ("važeće") -/
  inForce : Nat
  /-- the base set at the federal level for the same period (čl. 59 st. 2) -/
  federalBase : Nat
  deriving DecidableEq, Repr

/-- The conduct: the base the authority sets, or `none` if it sets none. -/
abbrev Base := Option Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- Čl. 5 st. 3, second sentence. Conditions: no agreement was reached ("Ukoliko se ne postigne dogovor"); the authority is
the Government of FBiH, of a canton, or a city or municipal council, which is every `Level`. Duty: set the base ("će
utvrditi"), not lower than the one agreed before or, where none was agreed, the one in force. -/
def floor : Norm Setting Base :=
  { source := src "čl. 5 st. 3"
    scope := fun s => s.agreement = false
    deontic := .duty fun s c => ∃ b, c = some b ∧ s.agreedBefore.getD s.inForce ≤ b }

/-- The floor on the reading easiest to meet: a base not lower than one of the two is enough. -/
def weakFloor : Norm Setting Base :=
  { floor with
    deontic := .duty fun s c => ∃ b, c = some b ∧ (s.agreedBefore.getD s.inForce ≤ b ∨ s.inForce ≤ b) }

/-- Čl. 59 st. 2, with the authorities of st. 1 and the title of part V: a canton, municipality or city. It has no condition
on the agreement. A base, if set, is not above the federal one; setting none does not breach this paragraph. -/
def ceiling : Norm Setting Base :=
  { source := src "čl. 59 st. 2"
    scope := fun s => s.level ≠ .federation
    deontic := .duty fun s c => ∀ b, c = some b → b ≤ s.federalBase }

/-- A canton with an agreed base in force of 330 KM; the federal base was since lowered by agreement to 315 KM; the canton's
own negotiations failed. (Fictional amounts.) -/
def witness : Setting :=
  { level := .canton, agreement := false, agreedBefore := some 33000, inForce := 33000, federalBase := 31500 }

/-- The Federation's own setting: under čl. 5 st. 3 only. -/
def federal : Setting := { witness with level := .federation }

/-- A canton's setting by agreement: under čl. 59 st. 2 only. -/
def agreed : Setting := { witness with agreement := true }

theorem unsettled : ¬ Settled floor ceiling ∧ ¬ Settled ceiling floor :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := federal) rfl (fun h => h rfl))
    (not_moreSpecific_of (t := agreed) (by simp [ceiling, agreed, witness]) (by simp [floor, agreed]))
    (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)

theorem unsettled_weak : ¬ Settled weakFloor ceiling ∧ ¬ Settled ceiling weakFloor :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := federal) rfl (fun h => h rfl))
    (not_moreSpecific_of (t := agreed) (by simp [ceiling, agreed, witness]) (by simp [weakFloor, floor, agreed]))
    (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)

/-- The two collide in every setting without agreement, outside the Federation's own, where the base agreed before (or in
force) is above the federal one. -/
theorem collide_of_above {s : Setting} (hn : s.agreement = false) (hl : s.level ≠ .federation)
    (h : s.federalBase < s.agreedBefore.getD s.inForce) : Collide floor ceiling s :=
  ⟨Norm.applies_of_no_exceptions rfl hn, Norm.applies_of_no_exceptions rfl hl,
    fun _ ⟨⟨b, hb, h₁⟩, h₂⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h (Nat.le_trans h₁ (h₂ b hb)))⟩

/-- **The conflict.** The canton's government must set a base of at least 330 KM (čl. 5 st. 3) and may not set one above
315 KM (čl. 59 st. 2). It falls under the first because no agreement was reached, under the second because it is a canton. -/
theorem conflict : GenuineConflict floor ceiling :=
  ⟨witness, collide_of_above rfl (by simp [witness]) (by decide), unsettled⟩

/-- The conflict does not depend on how "prethodno dogovorene, odnosno važeće" is read. -/
theorem conflict_weak_floor : GenuineConflict weakFloor ceiling :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (by simp [ceiling, witness]),
    fun _ ⟨⟨b, hb, h₁⟩, h₂⟩ => by
      have h₁ : 33000 ≤ b ∨ 33000 ≤ b := h₁
      have h₂ : b ≤ 31500 := h₂ b hb
      omega⟩, unsettled_weak⟩

/-- Control: where that base is not above the federal one, keeping it honours both. -/
theorem no_collision_if_not_above {s : Setting} (h : s.agreedBefore.getD s.inForce ≤ s.federalBase) :
    ¬ Collide floor ceiling s :=
  fun ⟨_, _, hc⟩ => hc (some (s.agreedBefore.getD s.inForce))
    ⟨⟨_, rfl, Nat.le_refl _⟩, fun _ hb => by cases hb; exact h⟩

/-! ### Added after the comparison with `BihLaw.Findings.Bih1664`

The first module notes that čl. 5 st. 3, split into one rule per level, would be the narrower norm
(`Bih1664.settled_if_split_by_level`). That result needs the split on one side only. -/

/-- Čl. 5 st. 3 for cantons, cities and municipalities alone. -/
def floorBelowFederation : Norm Setting Base :=
  { floor with scope := fun s => s.level ≠ .federation ∧ s.agreement = false }

/-- Čl. 59 st. 2 for a base set without an agreement alone. -/
def ceilingWithoutAgreement : Norm Setting Base :=
  { ceiling with scope := fun s => s.level ≠ .federation ∧ s.agreement = false }

/-- With both provisions split by the cases they cover, their conditions are the same and neither is special. -/
theorem conflict_if_both_split : GenuineConflict floorBelowFederation ceilingWithoutAgreement :=
  have hs : witness.level ≠ .federation ∧ witness.agreement = false := ⟨by simp [witness], rfl⟩
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs,
    (collide_of_above hs.2 hs.1 (by decide)).2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

end BihLaw.Findings.Bih1664CrossCheck
