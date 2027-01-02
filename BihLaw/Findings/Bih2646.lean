import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2646 (rejected): a hip that has lost more than half of its movement in all directions: 'više od 50%' vs the range 30-50 % (Lista invaliditeta 63/21, point 49 c)

Rejected in MH-3073. Item c) in full:

'c)Teško ograničenje pokreta kod ograničenja kretnji zgloba kuka u smjeru abdukcije, adukcije i rotacije za 1/3 normalne pokretljivosti utvrđuje se
procenat od 30%. Kod ograničenja pokretljivosti zglobova kuka u svim smjerovima za polovinu normalne pokretljivosti utvrđuje se procenat 40%. Kod
smanjene pokretljivosti zgloba kuka u svim smjerovima više od jedne polovine utvrđuje se procenat više od 50%. | 30-50%'

The range stands beside the whole item, the last sentence is about one of its cases. So the sentence is the narrower rule and prevails (`settled`).
The range keeps the other two cases, whose figures lie in it (`range_keeps_other_cases`); the other way round the sentence would never apply. That the
range gives way in the one case is an inference, as no word says 'osim'. If the range were written for that very case, the two would be a genuine
conflict (`conflict_if_range_for_the_same_case`). Ankylosis has items of its own (d, e).
-/

namespace BihLaw.Findings.Bih2646

/-- A person with restricted movement of one hip. -/
structure Hip where
  /-- No movement at all: items d) and e). -/
  ankylosis : Bool
  /-- Abduction, adduction and rotation restricted by a third of the normal range. -/
  thirdInThreeDirections : Bool
  /-- The part of the normal range lost in every direction, in percent. -/
  lostInAll : Nat
  deriving Repr, DecidableEq

def src (a : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta"
    gazette := "Službene novine Federacije BiH 63/21", article := a }

/-- The last sentence of item c) (quoted above). Conditions: movement lost by more than a half in all directions; no ankylosis. -/
def sentence : Norm Hip Nat :=
  { source := src "Prilog tač. 49 c) (treća rečenica)"
    enacted := 20210910
    scope := fun h => h.ankylosis = false ∧ 50 < h.lostInAll
    deontic := .duty fun _ pct => 50 < pct }

/-- The range beside item c). Conditions: a case of the item, that is one of its three sentences; no ankylosis. -/
def range : Norm Hip Nat :=
  { source := src "Prilog tač. 49 c) (raspon)"
    enacted := 20210910
    scope := fun h => h.ankylosis = false ∧ (h.thirdInThreeDirections = true ∨ 50 ≤ h.lostInAll)
    deontic := .duty fun _ pct => 30 ≤ pct ∧ pct ≤ 50 }

def witness : Hip := { ankylosis := false, thirdInThreeDirections := true, lostInAll := 60 }

theorem moreSpecific : MoreSpecific sentence range :=
  ⟨fun h (hs : h.ankylosis = false ∧ 50 < h.lostInAll) =>
    (⟨hs.1, Or.inr (Nat.le_of_lt hs.2)⟩ : h.ankylosis = false ∧ (h.thirdInThreeDirections = true ∨ 50 ≤ h.lostInAll)),
   { ankylosis := false, thirdInThreeDirections := true, lostInAll := 50 }, ⟨rfl, Or.inl rfl⟩,
   (by decide : ¬ (false = false ∧ 50 < (50 : Nat)))⟩

/-- The words collide: no percentage is both over 50 and at most 50. -/
theorem words_collide : Collide sentence range witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 50 < (60 : Nat))⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
   fun c (h : 50 < c ∧ 30 ≤ c ∧ c ≤ 50) => by omega⟩

/-- The sentence on the one case prevails over the range of the whole item. -/
theorem settled : Settled sentence range :=
  settled_specialis_within_act rfl rfl rfl moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict sentence range :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The range is not emptied: half of the movement lost in all directions is its case and not the sentence's, and the item's 40 % lies in it. -/
theorem range_keeps_other_cases :
    ∃ h, range.applies h ∧ ¬ sentence.applies h ∧ 30 ≤ 40 ∧ 40 ≤ 50 :=
  ⟨{ ankylosis := false, thirdInThreeDirections := false, lostInAll := 50 },
   Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Nat.le_refl 50)⟩,
   fun h => Nat.lt_irrefl 50 h.1.2, by decide, by decide⟩

/-- The range on the other reading: written for the case of the last sentence too, as a rule on that case. -/
def rangeForTheCase : Norm Hip Nat := { range with scope := sentence.scope }

/-- Control: then neither is special and the conflict is genuine. -/
theorem conflict_if_range_for_the_same_case : GenuineConflict sentence rangeForTheCase :=
  ⟨witness,
   ⟨words_collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 50 < (60 : Nat))⟩, words_collide.2.2⟩,
   unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2646
