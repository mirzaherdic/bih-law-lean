import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1811: deputy ministers in Hercegovačko-neretvanski kanton: appointed by the governor (Ustav HNK čl. 49 st. 1) vs 'Ministri nemaju zamjenike' (Ustav Federacije BiH čl. V.8 st. 2; Zakon o Vladi HNK čl. 7 st. 3)

Formalized in MH-1334.

* Ustav HNK čl. 49 st. 1: 'Vladu Kantona i zamjenike ministara imenuje guverner Kantona, uz saglasnost zamjenika guvernera Kantona, a
  potvrđuje Skupština dvotrećinskom većinom glasova.' St. 2: 'Svako upražnjeno mjesto popunjava se istim postupkom.'
* Ustav HNK čl. 48 st. 2: 'resorni ministri i njihovi zamjenici ne mogu biti iz istog konstitutivnog naroda'; čl. 50 st. 2: the governor
  dismisses 'ministra i zamjenike ministara'; čl. 27 st. 2 and 53 name the office too.
* Ustav FBiH čl. V.8 st. 2 and Zakon o Vladi HNK čl. 7 st. 3: 'Ministri nemaju zamjenike.'

Text of the cantonal Constitution: the Assembly's retyped copy with the amendments applied in the corpus (no official consolidated text).

Modelling choices.
* **Čl. 49 st. 1 is a permission here**: the least it says is that the governor may appoint deputy ministers. That is enough for a collision,
  and it leaves open whether the governor must. Read as a duty it collides too (`collide_as_duty`).
* **Not a rule for the case that some other text creates the office.** On that reading (who appoints, if there are any) nothing collides
  (`no_collision_if_conditional`). It is rejected: čl. 49 st. 1 names deputy ministers beside the Government itself, st. 2 has every vacant
  place filled, and no other act of the canton creates the office.
* Čl. 48 st. 2 alone does not collide: with no deputy ministers it is met (`no_collision_peoples`). That fits the judgment of the Constitutional
  Court of FBiH U-48/17 (56/18), which found čl. 48 st. 1 and 2 in conformity with the federal Constitution. Čl. 49 was not before the Court.
* The confirmation by two thirds is part of the scope: without it the appointment has no effect under čl. 49 st. 1.
* Priority: the orders differ (`conflict`), or the ranks (`conflict_law`), and no text yields.
-/

namespace BihLaw.Findings.Bih1811

/-- The filling of the offices in the canton's executive. -/
structure Forming where
  /-- The deputy governor agrees to the appointments. -/
  deputyGovernorAgrees : Bool
  /-- Number of deputies of the Assembly. -/
  deputies : Nat
  /-- Deputies voting to confirm. -/
  votesFor : Nat
  deriving Repr, DecidableEq

/-- What is done about deputy ministers. -/
structure Appointment where
  /-- A minister is given a deputy. -/
  deputyMinister : Bool
  /-- The governor made the appointment. -/
  byGovernor : Bool
  /-- Minister and deputy belong to one constituent people. -/
  samePeople : Bool
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04", article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- A provision of the canton's law on its Government. -/
def lawOnGovernment (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o Vladi Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 3/07, 5/09", article }

/-- The conditions of čl. 49 st. 1: consent of the deputy governor, confirmation by two thirds. -/
def procedureMet (f : Forming) : Prop := f.deputyGovernorAgrees = true ∧ 2 * f.deputies ≤ 3 * f.votesFor

/-- Ustav HNK čl. 49 st. 1 (quoted above). Conditions encoded: consent and confirmation. Allows: that the governor gives a minister a deputy,
of another constituent people (čl. 48 st. 2). -/
def governorMayAppoint : Norm Forming Appointment :=
  { source := cantonal "čl. 49 st. 1"
    scope := procedureMet
    deontic := .permission fun _ a => a.deputyMinister = true ∧ a.byGovernor = true ∧ a.samePeople = false }

/-- Ustav FBiH čl. V.8 st. 2 (quoted above). No condition. Compliant: no minister has a deputy. -/
def noDeputies : Norm Forming Appointment :=
  { source := federal "čl. V.8 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ a => a.deputyMinister = false }

/-- Zakon o Vladi HNK čl. 7 st. 3 (quoted above): the same words. -/
def noDeputiesLaw : Norm Forming Appointment :=
  { noDeputies with source := lawOnGovernment "čl. 7 st. 3" }

/-- Whenever the procedure of čl. 49 st. 1 is met, the two collide. -/
theorem collide (f : Forming) (h : procedureMet f) : Collide governorMayAppoint noDeputies f :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- Witness: the deputy governor agrees and 20 of the 30 deputies (čl. 22) confirm. -/
def confirmed : Forming := { deputyGovernorAgrees := true, deputies := 30, votesFor := 20 }

/-- Čl. 49 st. 1 lets the governor give a minister a deputy; čl. V.8 st. 2 says that ministers have none. -/
theorem conflict : GenuineConflict governorMayAppoint noDeputies :=
  ⟨confirmed, collide confirmed ⟨rfl, by decide⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The canton's own law collides with its Constitution in the same case. -/
theorem conflict_law : GenuineConflict governorMayAppoint noDeputiesLaw :=
  ⟨confirmed, collide confirmed ⟨rfl, by decide⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The stronger reading: the governor must appoint deputy ministers. -/
def governorMustAppoint : Norm Forming Appointment :=
  { governorMayAppoint with deontic := .duty fun _ a => a.deputyMinister = true ∧ a.byGovernor = true ∧ a.samePeople = false }

theorem collide_as_duty (f : Forming) (h : procedureMet f) : Collide governorMustAppoint noDeputies f :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.1.symm.trans hb)⟩

/-- The rejected reading: if a minister has a deputy, the governor is the one who appoints. -/
def onlyWhoAppoints : Norm Forming Appointment :=
  { governorMayAppoint with deontic := .duty fun _ a => a.deputyMinister = true → a.byGovernor = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_conditional (f : Forming) : ¬ Collide onlyWhoAppoints noDeputies f :=
  fun ⟨_, _, hc⟩ => hc ⟨false, false, false⟩ ⟨fun h => Bool.noConfusion h, rfl⟩

/-- Ustav HNK čl. 48 st. 2 (quoted above): a minister and the deputy are not of one constituent people. -/
def differentPeoples : Norm Forming Appointment :=
  { source := cantonal "čl. 48 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ a => a.deputyMinister = true → a.samePeople = false }

/-- Control: čl. 48 st. 2 alone is met where there are no deputy ministers. -/
theorem no_collision_peoples (f : Forming) : ¬ Collide differentPeoples noDeputies f :=
  fun ⟨_, _, hc⟩ => hc ⟨false, false, false⟩ ⟨fun h => Bool.noConfusion h, rfl⟩

end BihLaw.Findings.Bih1811
