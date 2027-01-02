import BihLaw.Findings.Bih4114

/-!
# BIH-4115: a primary school class of Kanton 10 with two pupils with lighter difficulties in development: 18 to 25 pupils (Government's decision 9/02 čl. 4 st. 3) against at most 17 (minister's rulebook 5/21 čl. 6 st. 2)

Formalized in MH-3651. The sources, dates and the priority between the two bylaws are those of BIH-4114 (`BihLaw.Findings.Bih4114`, module doc, "Priority").

**The decision** (9/02), čl. 4 st. 3: "Razredni odjel u koji su uključeni učenici s lakšim teškoćama u razvoju ima od 18 - 25 učenika, razmjerno broju učenika s teškoćama u razvoju." Čl. 24: such pupils are included in a
regular school, and "u razredni odjel ne može biti uključeno više od tri učenika s teškoćama u razvoju".

**The rulebook** (5/21), čl. 6 st. 1: "U razredni odjel mogu se upisati najviše do 2 učenika s teškoćama u razvoju." St. 2: "Ukoliko neki od učenika iz stavka 1. ovog članka ima pomoćnika u nastavi, broj učenika se ne smanjuje.", with the
table "Broj učenika u odjelu s teškoćama u razvoju | Maksimalan broj učenika u odjelu": "2 učenika u odjelu | 17 učenika", "1 učenik u odjelu | 19 učenika".

**What decides the result.**
* The decision above the rulebook, as in BIH-4114: genuine (`conflict`).
* The two as equals, the decision compared with the row for two pupils: the conditions cross (one pupil with lighter difficulties: the decision only; two with severe ones: the row only), and the later rulebook prevails
  (`settled_without_hierarchy`).
* The two as equals, the decision compared with the whole of čl. 6, on every class with pupils with difficulties: the decision, on lighter ones only, is the narrower and earlier rule. *Specialis* and *posterior* point opposite ways and the
  conflict is genuine without any hierarchy (`conflict_if_compared_whole`).
No words decide between these.

**Other choices.** 'Ima od 18 - 25' is read as a duty; 'razmjerno' moves the number inside the range and not below 18. The words on the assistant are an exception of the table. With one such pupil 18 and 19 honour both
(`both_met_with_one`).
-/

namespace BihLaw.Findings.Bih4115

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih4114

/-- A regular class of a primary school of the canton. -/
structure SchoolClass where
  /-- pupils 's lakšim teškoćama u razvoju' -/
  lighter : Nat
  /-- pupils with other, more severe difficulties -/
  severe : Nat
  /-- one of them has a teaching assistant ('pomoćnika u nastavi') -/
  assistant : Bool
  deriving Repr

/-- All pupils 's teškoćama u razvoju'. -/
def SchoolClass.difficulties (s : SchoolClass) : Nat := s.lighter + s.severe

/-- Decision čl. 4 st. 3 (quoted above). Condition: pupils with lighter difficulties are included. Conduct: the number of pupils in the class. -/
def standard : Norm SchoolClass (Qty .count) :=
  decisionNorm "čl. 4 st. 3" (fun s => 1 ≤ s.lighter) (within (fun _ => ⟨18⟩) (fun _ => ⟨25⟩))

/-- Rulebook čl. 6 st. 2, first sentence: with an assistant the number is not reduced. -/
def assistantException : Exception SchoolClass :=
  { source := { jurisdiction := .canton "10", rank := .bylaw, act := rulebookAct, gazette := "Narodne novine Hercegbosanske županije 5/21", article := "čl. 6 st. 2" }
    holds := fun s => s.assistant = true }

/-- Rulebook čl. 6 st. 2, the row '2 učenika u odjelu | 17 učenika'. Condition: two pupils with difficulties of whatever degree. -/
def rowTwo : Norm SchoolClass (Qty .count) :=
  { rulebookNorm "čl. 6 st. 2" (fun s => s.difficulties = 2) (atMost fun _ => ⟨17⟩) with exceptions := [assistantException] }

/-- Rulebook čl. 6 st. 2, the row '1 učenik u odjelu | 19 učenika'. -/
def rowOne : Norm SchoolClass (Qty .count) :=
  { rulebookNorm "čl. 6 st. 2" (fun s => s.difficulties = 1) (atMost fun _ => ⟨19⟩) with exceptions := [assistantException] }

/-- Two pupils with lighter difficulties, no assistant. -/
def witness : SchoolClass := ⟨2, 0, false⟩

theorem witness_no_assistant {e : Exception SchoolClass} (he : e ∈ [assistantException]) : ¬ e.holds witness := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion (show false = true from h)

theorem collide : Collide standard rowTwo witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by decide : 1 ≤ 2), ⟨rfl, fun _ he => witness_no_assistant he⟩, ?_⟩
  intro c h
  have h1 : 18 ≤ c.val := h.1.1
  have h2 : c.val ≤ 17 := h.2
  omega

theorem standard_not_narrower : ¬ MoreSpecific standard rowTwo :=
  not_moreSpecific_of (t := ⟨1, 0, false⟩) (Nat.le_refl 1) (by show ¬ ((1 : Nat) + 0 = 2); decide)

/-- The witness: a class with two pupils with lighter difficulties, neither with an assistant. The decision wants 18 to 25 pupils, the rulebook at most 17; no number is both. The rulebook is later, but on the reading taken it may not
depart from the Government's standard: no reconciling rule decides. -/
theorem conflict : GenuineConflict standard rowTwo :=
  ⟨witness, collide, unsettled_of_outranks rfl (fun h => h) (show 20021030 ≤ 20210609 by decide) standard_not_narrower (fun h => h) (fun h => h)⟩

/-! ## The other readings -/

/-- The two bylaws as equals, the rows compared one by one: the later rulebook prevails. -/
theorem settled_without_hierarchy : Settled rowTwo (equalRank standard) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide : rulebookAct ≠ decisionAct), (by decide : 0 < 20021030), (by decide : 20021030 < 20210609)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact standard_not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20210609 < 20021030)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

/-- Čl. 6 of the rulebook as one rule on every class with pupils with difficulties: at most two of them (st. 1), and the size the table gives (st. 2). -/
def wholeArticle : Norm SchoolClass (Qty .count) :=
  rulebookNorm "čl. 6" (fun s => 1 ≤ s.difficulties)
      (.duty fun s c => s.difficulties ≤ 2 ∧ (s.assistant = false → (s.difficulties = 2 → c.val ≤ 17) ∧ (s.difficulties = 1 → c.val ≤ 19)))

/-- Compared with the whole article the decision is the narrower rule, and the earlier one: genuine although the two bylaws are equal. -/
theorem conflict_if_compared_whole : GenuineConflict (equalRank standard) wholeArticle := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by decide : 1 ≤ 2), Norm.applies_of_no_exceptions rfl (by decide : 1 ≤ 2 + 0), ?_⟩, ?_⟩
  · intro c h
    have h1 : 18 ≤ c.val := h.1.1
    have h2 : c.val ≤ 17 := (h.2.2 rfl).1 rfl
    omega
  · refine unsettled_specialis_posterior ⟨rfl, rfl, ?_, ⟨0, 1, false⟩, (by decide : 1 ≤ 0 + 1), (by decide : ¬ (1 ≤ 0))⟩
      ⟨rfl, rfl, (by decide : rulebookAct ≠ decisionAct), (by decide : 0 < 20021030), (by decide : 20021030 < 20210609)⟩
    intro t (ht : 1 ≤ t.lighter)
    exact Nat.le_trans ht (Nat.le_add_right _ _)

/-- Control: with one such pupil a class of 18 honours both. -/
theorem both_met_with_one (s : SchoolClass) : ¬ Collide standard rowOne s :=
  fun h => h.2.2 ⟨18⟩ ⟨⟨Nat.le_refl 18, (by decide : 18 ≤ 25)⟩, (by decide : 18 ≤ 19)⟩

/-- Control: where one of the two pupils has an assistant the row does not apply. -/
theorem apart_with_assistant (s : SchoolClass) (h : s.assistant = true) : ¬ Collide standard rowTwo s :=
  not_collide_of_defeated_right ⟨assistantException, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih4115
