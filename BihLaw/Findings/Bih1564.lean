import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1564: president of the Assembly of Zapadnohercegovački kanton: elected by the majority of the deputies (Ustav ŽZH čl. 22 st. 2) vs chosen among themselves by the three confirmed candidates of the peoples' clubs (Ustav Federacije BiH čl. V.7 st. 5)

Formalized in MH-1084.

Ustav Županije Zapadnohercegovačke, čl. 22 (Amendment XLIX, 17/11):
* st. 2: 'Skupština bira predsjednika većinom glasova zastupnika u Skupštini.'
* st. 3: 'Dopredsjednike iz reda konstitutivnih naroda biraju između sebe klubovi naroda a Skupština ih potvrđuje većinom glasova
  zastupnika u Skupštini.'

Ustav Federacije Bosne i Hercegovine, čl. V.7:
* st. 3: 'Svaki klub delegata predlaže jednog kandidata iz reda svojih članova za izbor na mjesto predsjedavajućeg ili zamjenika
  predsjedavajućeg, koje potvrđuje zakonodavni organ kantona.'
* st. 4: 'Zakonodavni organ kantona potvrđuje kandidate u skladu sa svojim poslovnikom. Ako jedan konstitutivni narod nije zastupljen
  u zakonodavnom organu, jedno od mjesta zamjenika predsjedavajućeg ostaje upražnjeno.'
* st. 5: 'Tri kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući.'

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: the deputies' votes for each of the three clubs' candidates, the number of deputies, whether the Assembly has confirmed
  the three, and which of them the three chose. Conduct: the candidate who takes the president's seat.
* **'Bira' in čl. 22 st. 2** is read as an election, not as the confirmation of čl. V.7 st. 4: the next paragraph has 'potvrđuje' for the
  vice-presidents, so the text tells the two apart. Read as a confirmation, both can be met (`no_collision_if_confirmation`).
* The collision needs a case in which the majority and the three want different persons; where they coincide nothing collides
  (`no_collision_if_same`). Each text gives the decision to someone else and is indifferent to the other's choice.
* The witness has a candidate from every constituent people. With fewer clubs čl. V.7 st. 4 leaves a deputy's seat vacant; that case is
  outside the model (st. 5 speaks of three).
* Two legal orders, neither text yields (`unsettled_of_order_ne`); that cantonal constitutions must accord with the federal one (čl. V.4)
  names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih1564

/-- The candidates of the three clubs of deputies. -/
inductive Candidate where
  | bosniak
  | croat
  | serb
  deriving Repr, DecidableEq

/-- The filling of the president's seat. -/
structure Filling where
  /-- Number of deputies of the Assembly. -/
  deputies : Nat
  /-- Deputies voting for each candidate as president. -/
  votes : Candidate → Nat
  /-- The Assembly has confirmed the three candidates (čl. V.7 st. 3, 4). -/
  confirmed : Bool
  /-- The one the three chose among themselves. -/
  choiceOfThree : Candidate

/-- `c` has the votes of a majority of the deputies. -/
def Majority (f : Filling) (c : Candidate) : Prop := f.deputies < 2 * f.votes c

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav ŽZH čl. 22 st. 2 (quoted above). Condition encoded: some candidate has the majority. Compliant: the president is one elected
by the majority. -/
def electedByMajority : Norm Filling Candidate :=
  { source := cantonal "čl. 22 st. 2"
    scope := fun f => ∃ c, Majority f c
    deontic := .duty fun f p => Majority f p }

/-- Ustav FBiH čl. V.7 st. 5 with st. 3, 4 (quoted above). Condition encoded: the Assembly has confirmed the three candidates.
Compliant: the president is the one the three chose. -/
def chosenByThree : Norm Filling Candidate :=
  { source := federal "čl. V.7 st. 5"
    scope := fun f => f.confirmed = true
    deontic := .duty fun f p => p = f.choiceOfThree }

/-- Witness: 23 deputies confirm the three; 15 vote for the Croat candidate as president, the three choose the Bosniak one. -/
def split : Filling :=
  { deputies := 23
    votes := fun | .croat => 15 | .bosniak => 5 | .serb => 3
    confirmed := true
    choiceOfThree := .bosniak }

/-- Čl. 22 st. 2 seats the candidate of the majority, čl. V.7 st. 5 the one the three chose: two different persons. -/
theorem conflict : GenuineConflict electedByMajority chosenByThree :=
  ⟨split, ⟨Norm.applies_of_no_exceptions rfl ⟨.croat, by unfold Majority split; decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun p ⟨ha, hb⟩ => by
      have hp : p = .bosniak := hb
      subst hp
      exact absurd ha (by unfold Majority split; decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: when the majority elects the one the three chose, both are met. -/
theorem no_collision_if_same (f : Filling) (h : Majority f f.choiceOfThree) : ¬ Collide electedByMajority chosenByThree f :=
  fun ⟨_, _, hc⟩ => hc f.choiceOfThree ⟨h, rfl⟩

/-- Čl. 22 st. 2 read as a confirmation of the person the three chose. -/
def confirmationOnly : Norm Filling Candidate :=
  { electedByMajority with
    scope := fun f => f.confirmed = true
    deontic := .duty fun f p => p = f.choiceOfThree }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_confirmation (f : Filling) : ¬ Collide confirmationOnly chosenByThree f :=
  fun ⟨_, _, hc⟩ => hc f.choiceOfThree ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1564
