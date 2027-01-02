import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2514: salary base of ministers and other officials after a late budget: the 2024 base (pay law čl. 7c) vs the base of the current year (čl. 7 st. 6)

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine, the Parliamentary Assembly's unofficial consolidation to
30/25 with 41/26 applied in `corpus/`. Formalized in MH-1878. **Rejected**: čl. 7c opens with an express exception to čl. 7.

The provisions.
* Čl. 7 st. 1: the Council of Ministers sets the base 'do 30. juna tekuće godine za narednu godinu'.
* Čl. 7 st. 6 (41/26, applied from 1 January 2026): st. 5 does not apply to the listed posts, 'te će se u tom slučaju osnovica
  za obračun plaće utvrđena u skladu s odredbama stava (1) ovog člana primjenjivati tek od narednog mjeseca od dana usvajanja
  budžeta ako budžet za narednu fiskalnu godinu ne bude usvojen do 31. decembra tekuće godine'.
* Čl. 7c (20/25, applied from the month after the 2025 budget, published on 21 November 2025): 'Izuzetno od člana 7. ovog
  zakona, za obračun plaća budžetskih korisnika, i to za radna mjesta: …, ministar i zamjenik ministra, koristit će se
  osnovica iz 2024. godine.' No end date, unlike čl. 7a and 7b.

Reading. 'Izuzetno od člana 7.' has no limit to a paragraph or a version of čl. 7, and 41/26 rewrote čl. 7 and left čl. 7c
standing. It is written as an `Exception` of st. 6 for the posts čl. 7c lists. St. 6 keeps cases: the advisers and heads of
cabinet, whom čl. 7c does not name (`st6_keeps_adviser`). Reading not taken: the later st. 6, which names the same posts one
by one, ended čl. 7c for them; then only one base is left too (`no_collision_if_7c_ended`). The two bases collide only if
both paragraphs are applied side by side and the words 'Izuzetno od člana 7.' are left out (`conflict_without_clause`).
-/

namespace BihLaw.Findings.Bih2514

open BihLaw

/-- The posts of čl. 7 st. 6, in groups of its own words. -/
inductive Post where
  | presidingHouse | adviserPresidingHouse | presidingCommitteeOrClub | memberOfParliament | memberOfPresidency
  | chairOfCouncil | deputyChairOfCouncil | minister | deputyMinister
  | headOfCabinet | adviserExecutive
  /-- Any other post in the institutions. -/
  | other
  deriving DecidableEq, Repr

/-- The posts čl. 7 st. 6 lists. -/
def Post.inSt6 : Post → Bool
  | .other => false
  | _ => true

/-- The posts čl. 7c lists: those of st. 6 without the advisers and heads of cabinet. -/
def Post.in7c : Post → Bool
  | .other | .adviserPresidingHouse | .headOfCabinet | .adviserExecutive => false
  | _ => true

/-- One monthly salary. Months are written YYYYMM. -/
structure Salary where
  post : Post
  month : Nat
  /-- The month in which the budget of the salary's year was adopted. -/
  budgetAdopted : Nat
  deriving Repr

/-- The year of the salary. -/
def Salary.year (s : Salary) : Nat := s.month / 100

/-- The year whose base the institution uses. -/
abbrev BaseYear := Nat

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Čl. 7 st. 6 with st. 1, its own words. Conditions: a listed post; a salary from January 2026 on (41/26); the year's budget
not adopted by 31 December of the year before; a month after the month of adoption. Compliant: the base set for that year. -/
def st6Alone : Norm Salary BaseYear :=
  { source := payLaw "čl. 7 st. 6, st. 1"
    scope := fun s => s.post.inSt6 = true ∧ 202601 ≤ s.month ∧ s.year * 100 < s.budgetAdopted ∧ s.budgetAdopted < s.month
    deontic := .duty fun s b => b = s.year }

/-- Čl. 7c. Conditions: a post it lists; a salary from December 2025 on (20/25). Compliant: the base of 2024. -/
def art7c : Norm Salary BaseYear :=
  { source := payLaw "čl. 7c"
    scope := fun s => s.post.in7c = true ∧ 202512 ≤ s.month
    deontic := .duty fun _ b => b = 2024 }

/-- 'Izuzetno od člana 7. ovog zakona': čl. 7c takes its posts out of the whole of čl. 7. -/
def clause7c : Exception Salary :=
  { source := payLaw "čl. 7c, 'Izuzetno od člana 7. ovog zakona'"
    holds := art7c.scope }

/-- Čl. 7 st. 6 as it applies beside čl. 7c. -/
def st6 : Norm Salary BaseYear := { st6Alone with exceptions := [clause7c] }

/-- No genuine conflict: wherever čl. 7c governs, its opening words take the case out of čl. 7. -/
theorem not_genuine : ¬ GenuineConflict art7c st6 :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inr ⟨clause7c, List.mem_singleton.mpr rfl, hg.1.1.1⟩) hg

/-- A minister's salary for September 2026; the 2026 budget was adopted in July 2026. -/
def witness : Salary := { post := .minister, month := 202609, budgetAdopted := 202607 }

/-- In the finding's own case čl. 7 st. 6 does not govern. -/
theorem displaced_in_witness : st6.Defeated witness :=
  ⟨clause7c, List.mem_singleton.mpr rfl, rfl, by decide⟩

/-- St. 6 is not emptied: it governs the salary of a minister's adviser in the same month. -/
theorem st6_keeps_adviser : st6.applies { witness with post := .adviserExecutive } := by
  refine ⟨⟨rfl, by decide, by decide, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.mp he] at h
  exact Bool.noConfusion h.1

/-- The reading not taken: 41/26 ended čl. 7c for the cases of st. 6. Then only st. 6 governs and nothing collides either. -/
def art7cEnded : Norm Salary BaseYear :=
  { art7c with exceptions := [{ source := payLaw "čl. 7 st. 6 (41/26), read as ending čl. 7c", holds := st6Alone.scope }] }

theorem no_collision_if_7c_ended : ¬ GenuineConflict art7cEnded st6Alone :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.mpr rfl, hg.1.2.1.1⟩) hg

/-- Control: without the words 'Izuzetno od člana 7.' the two bases collide in the witness and no rule orders them. The
conditions cross: st. 6 covers advisers, čl. 7c also the years with a budget in time. -/
theorem conflict_without_clause : GenuineConflict art7c st6Alone := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, by decide⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h1' : c = 2024 := h1
    have h2' : c = 2026 := h2
    exact absurd (h1'.symm.trans h2') (by decide)
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      have := (h.1 { post := .minister, month := 202609, budgetAdopted := 202512 } ⟨rfl, by decide⟩).2.2.1
      exact absurd this (by decide)
    · intro h
      have := (h.1 { witness with post := .adviserExecutive } ⟨rfl, by decide, by decide, by decide⟩).1
      exact Bool.noConfusion this

end BihLaw.Findings.Bih2514
