import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1890CrossCheck

/-!
# BIH-1892, cross-check (MH-1724)

Second formalization, written without reading `BihLaw.Findings.Bih1892` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1724 and the texts in `corpus/state/`.
The situation, the sources and the law's norm `right` are those of `Bih1890CrossCheck`, written in the same session.

**Readings**

* 'Podnio tri mjeseca prije isteka važenja odobrenja boravka' can mean within the last three months (the claim's reading, and
  the only one with a purpose), exactly three months before the end, or three months or more before it. `Reading` keeps all
  three. The witness applies exactly three months before the end, a case of each, so the conflict rests on none of them.
* The laws ask for approved residence, not for any time left of it. The document's own validity is fixed at two years
  (travel documents law čl. 29 st. 5, Zakon o strancima čl. 42 st. 3) and is not tied to the residence.
* The rulebook was made under Zakon o strancima čl. 46 st. 2, on the form and contents of the document, the papers enclosed,
  the handling and 'druga tehnička pitanja'. No clause of the two laws leaves further grounds of refusal to it, so the
  law's norm yields to nothing. The days of entry into force play no part between ranks; the law's is not given.
* The conventions of čl. 42 st. 1 are not in the corpus: that their conditions are met is a fact of the situation.
-/

namespace BihLaw.Findings.Bih1892CrossCheck

open BihLaw
open BihLaw.Findings.Bih1890CrossCheck hiding refusal witness conflict

/-- The readings of 'tri mjeseca prije isteka'. -/
inductive Reading where
  | within
  | exactly
  | atLeast
  deriving Repr, DecidableEq

/-- Whether an application with `m` full months and `d` days left falls under the words. -/
def Reading.covers : Reading → Nat × Nat → Prop
  | .within, (m, d) => m < 3 ∨ (m = 3 ∧ d = 0)
  | .exactly, (m, d) => m = 3 ∧ d = 0
  | .atLeast, (m, _) => 3 ≤ m

/-- Rulebook čl. 7 st. 1: "Zahtjev za izdavanje putne isprave odbit će se podnosiocu zahtjeva u sljedećim slučajevima: …
f) ako je podnosilac zahtjeva, zahtjev za izdavanje putne isprave podnio tri mjeseca prije isteka važenja odobrenja
boravka". Permanent residence has no end, so the point never reaches it. -/
def refusal (r : Reading) : Norm Situation Decision where
  source := rulebook "čl. 7 st. 1 tač. f"
  enacted := 20160910
  scope s := entitled s ∧ ∃ t, s.left = some t ∧ r.covers t
  deontic := .duty fun _ c => c = .refuse

/-- An application made with the time `t` left. -/
def withLeft (t : Nat × Nat) : Situation := { plain with left := some t }

theorem collision (r : Reading) (t : Nat × Nat) (h : r.covers t) :
    GenuineConflictAt (right true) (refusal r) (withLeft t) := by
  refine ⟨⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨⟨rfl, rfl, rfl⟩, t, rfl, h⟩, ?_⟩, .issue, rfl, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩
  · intro e he
    simp only [right, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with h | h | h | h | h | h | h | h | h <;> subst h <;> simp [withLeft, plain]
  · intro e he; cases he
  · intro h; cases h

/-- **Witness:** a stateless person applies exactly three months before the approved residence ends, and the application is
decided within the 30 days of rulebook čl. 5 st. 7, while the residence runs. No bar of either law holds, so the document
may be issued; the rulebook orders a refusal. -/
theorem conflict : GenuineConflict (right true) (refusal .within) :=
  ⟨withLeft (3, 0), collision _ _ (.inr ⟨rfl, rfl⟩)⟩

/-- The same witness on every reading of the words. -/
theorem conflict_every_reading (r : Reading) : GenuineConflict (right true) (refusal r) :=
  ⟨withLeft (3, 0), collision _ _ (by cases r <;> simp [Reading.covers])⟩

/-- On the claim's reading, also a month and a half before the end. -/
theorem conflict_later : GenuineConflictAt (right true) (refusal .within) (withLeft (1, 15)) :=
  collision _ _ (.inl (by decide))

/-- Control: permanent residence is outside the point. -/
theorem permanent_no_conflict (r : Reading) (s : Situation) (h : s.left = none) :
    ¬ GenuineConflictAt (right true) (refusal r) s := by
  intro hc
  obtain ⟨t, ht, _⟩ := hc.1.2.1.1.2
  rw [h] at ht
  cases ht

end BihLaw.Findings.Bih1892CrossCheck
