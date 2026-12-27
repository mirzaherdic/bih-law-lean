import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih3470

/-!
# BIH-3471: a person indicted for a grave breach of humanitarian law who appears before the court and is not convicted: may not stand in Tuzlanski kanton (Ustav TK čl. 91) vs has the right to be elected (Izborni zakon BiH čl. 1.4 st. 1; Ustav Federacije BiH čl. V.5 st. 5)

Formalized in MH-2504, with the sources of `Bih3470.lean`, where the state and federal provisions are quoted and the common choices explained.

* Ustav Tuzlanskog kantona čl. 91: 'Nijedna osoba koja izdržava kaznu izrečenu od strane suda, za teško kršenje međunarodnog humanitarnog prava, i nijedna osoba koja je optužena
  od strane suda, za teško kršenje međunarodnog humanitarnog prava, ne može se kandidovati ili vršiti bilo koju izbornu ili drugu javnu funkciju.'

**Where the two bars differ.** For persons serving a sentence they agree. For the indicted the state law (čl. 1.6 st. 1, 1.7, 1.7a) and the federal Constitution (čl. IX.4 st. 3) bar only
whoever did not obey the order to appear; čl. 91 has no such condition.

Modelling choices.
* 'Od strane suda' names no court. The witness is on trial before a court in Bosnia and Herzegovina; the Tribunal would do as well.
* 'Optužena od strane suda': the prosecutor indicts and a court confirms, so it is read as a confirmed indictment, the case being open.
* **A standing rule**: čl. 91 names no period, unlike čl. 92 of the same chapter ('Prijelazne odredbe'), which holds 'dok se Aneks 7. u potpunosti ne provede'; the federal Constitution keeps its
  like bar in such a chapter too (čl. IX.4 st. 3). The other reading: `no_conflict_if_transitional`.
* The right of čl. 1.4 st. 1 has the election law's own limits only; the other reading: `no_conflict_if_cantons_may_add`.
* Within the canton's Constitution čl. 18 st. 2 ('Svaki birač može biti biran za poslanika') gives way to čl. 91, the narrower rule of the same act.
-/

namespace BihLaw.Findings.Bih3471

open Bih3470 (federal election Office)

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .constitution,
    act := "Ustav Tuzlanskog kantona",
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04",
    article }

/-- A person who stands for, or is to be chosen for, a public office. -/
structure Candidate where
  citizen : Bool
  age : Nat
  /-- On the Central Voters' Register (čl. 1.4 st. 2). -/
  registered : Bool
  office : Office
  /-- The choice falls in the canton's transitional period. -/
  inTransition : Bool
  /-- Under a confirmed indictment for a grave breach of international humanitarian law. -/
  indicted : Bool
  /-- Convicted by any court of genocide, crimes against humanity or war crimes (čl. 1.7b). -/
  convictedOfWarCrime : Bool
  /-- Serving a sentence of a court for such a breach. -/
  servingSentence : Bool
  /-- Did not obey an order to appear before the court. -/
  disobeyedOrder : Bool
  /-- Holds a post of čl. 1.8 st. 1 and has not resigned or acted as its law asks. -/
  incompatiblePost : Bool
  deriving Repr, DecidableEq

/-- Ustav TK čl. 91 (quoted above). Condition encoded: serving a sentence, or indicted, for a grave breach. Conduct: whether the person stands and is elected. Compliant: not. -/
def barred : Norm Candidate Bool :=
  { source := cantonal "čl. 91"
    scope := fun s => s.servingSentence = true ∨ s.indicted = true
    deontic := .duty fun _ elected => elected = false }

/-- Izborni zakon čl. 1.4 st. 1, 2. Conditions encoded: a citizen of at least 18 on the register, at an election by the voters after the transitional period. Its own bars are
exceptions; čl. 1.7 and 1.7a also ask that the Tribunal reviewed the file, left out here, which can only remove cases. Allowed: to be elected. -/
def rightToBeElected : Norm Candidate Bool :=
  { source := election "čl. 1.4 st. 1"
    scope := fun s => s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.office ≠ .appointed ∧ s.inTransition = false
    exceptions :=
      [{ source := election "čl. 1.6 st. 1, 1.7, 1.7a", holds := fun s => s.servingSentence = true ∨ s.disobeyedOrder = true },
       { source := election "čl. 1.7b", holds := fun s => s.convictedOfWarCrime = true },
       { source := election "čl. 1.8 st. 1", holds := fun s => s.incompatiblePost = true }]
    deontic := .permission fun _ elected => elected = true }

/-- Ustav FBiH čl. V.5 st. 5. Conditions encoded: a voter and the office of a cantonal deputy. Čl. IX.4 st. 3 is an exception, here with every court. Čl. V.4 is `outranks`. -/
def everyVoter : Norm Candidate Bool :=
  { source := federal "čl. V.5 st. 5"
    scope := fun s => s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.office = .deputy
    exceptions := [{ source := federal "čl. IX.4 st. 3", holds := fun s => s.servingSentence = true ∨ s.disobeyedOrder = true }]
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a voter of fifty, on trial for a war crime before a court in Bosnia and Herzegovina, comes to every hearing, is not convicted and stands for the Assembly of the canton. -/
def accused : Candidate :=
  { citizen := true, age := 50, registered := true, office := .deputy, inTransition := false, indicted := true, convictedOfWarCrime := false,
    servingSentence := false, disobeyedOrder := false, incompatiblePost := false }

theorem right_applies : rightToBeElected.applies accused := by
  refine ⟨⟨rfl, by decide, rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [rightToBeElected, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [accused]

theorem voter_applies : everyVoter.applies accused := by
  refine ⟨⟨rfl, by decide, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [everyVoter, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [accused]

/-- The state law lets the accused be elected, the canton's Constitution forbids it. -/
theorem conflict : GenuineConflict rightToBeElected barred :=
  ⟨accused, ⟨right_applies, Norm.applies_of_no_exceptions rfl (.inr rfl), true, rfl, fun h => nomatch (show true = false from h)⟩,
    unsettled_of_order_ne (by simp [rightToBeElected, barred, election, cantonal]) (fun h => h) (fun h => h)⟩

/-- So does the Constitution of the Federation, with which the canton's must conform (čl. V.4). -/
theorem conflict_federal : GenuineConflict everyVoter barred :=
  ⟨accused, ⟨voter_applies, Norm.applies_of_no_exceptions rfl (.inr rfl), true, rfl, fun h => nomatch (show true = false from h)⟩,
    unsettled_of_order_ne (by simp [everyVoter, barred, federal, cantonal]) (fun h => h) (fun h => h)⟩

/-- Control: for a person serving a sentence, or who did not obey the court, the texts agree. -/
theorem no_collision_if_state_bar (s : Candidate) (h : s.servingSentence = true ∨ s.disobeyedOrder = true) : ¬ Collide rightToBeElected barred s :=
  not_collide_of_defeated_left ⟨_, .head _, h⟩

/-- Control: for an appointed office the state law grants no right. -/
theorem no_collision_if_appointed (s : Candidate) (h : s.office = .appointed) : ¬ Collide rightToBeElected barred s :=
  fun hc => hc.1.1.2.2.2.1 h

/-- The reading not taken: čl. 91 only for the transitional period. -/
def barredInTransition : Norm Candidate Bool :=
  { barred with scope := fun s => s.inTransition = true ∧ barred.scope s }

/-- Control: on that reading nothing collides with the election law. -/
theorem no_conflict_if_transitional : ¬ GenuineConflict rightToBeElected barredInTransition := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.inTransition = false := ha.1.2.2.2.2
  have h2 : s.inTransition = true := hb.1.1
  rw [h1] at h2
  exact nomatch h2

/-- The other reading not taken: a canton's constitution may add bars to those of the election law. -/
def rightUnlessCantonBars : Norm Candidate Bool :=
  { rightToBeElected with exceptions := { source := cantonal "čl. 91", holds := barred.scope } :: rightToBeElected.exceptions }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_cantons_may_add : ¬ GenuineConflict rightUnlessCantonBars barred :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.2 _ (.head _) hb.1

end BihLaw.Findings.Bih3471
