import BihLaw.Defects

/-!
# BIH-2929 (rejected): semi-automatic long weapon of category A1 that holds at most three rounds (Kanton Sarajevo čl. 6 st. 1 tač. c item 6, tač. b item 2): no dead rule

Formalized in MH-2047. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26.

**The text.**
* čl. 6 st. 1 tač. c (category B) item 6: 'poluautomatsko dugocijevno vatreno oružje navedeno u stavu (1) tačka b) alineja 2) ovog člana, kod kojeg spremnik i ležište metka ne mogu
  zajedno primiti više od tri metka, pri čemu se spremnik može odvojiti odnosno nije sigurno da se uobičajenim alatom ne može prepraviti u oružje kod kojeg spremnik i ležište metka
  zajedno primaju više od tri metka'.
* tač. b (category A1), lead-in: 'poluautomatskog vatrenog oružja sa centralnom udarnom iglom'. Item 2: 'dugo vatreno oružje koje omogućuje ispaljivanje više od 11 metaka bez ponovnog
  punjenja, ako je spremnik kapaciteta većeg od 10 metaka dio tog vatrenog oružja ili se u njega umeće odvojivi spremnik kapaciteta većeg od 10 metaka'.
* tač. c item 4: semi-automatic long weapons for more than three rounds (centre-fire: fewer than 12).

**Why the rule has cases.** Item 2 describes some weapons by a magazine that is put in and taken out ('se u njega umeće odvojivi spremnik'). Item 6 is about a weapon whose magazine
'se može odvojiti', and asks what magazine and chamber hold together. One rifle that takes removable magazines of both sizes is listed in item 2 by the large one and holds three
rounds with the small one. So the two numbers are about two magazines and the conditions can hold together (`not_dead`). An inference: no words say which magazine counts. Two things support it:
the removable magazine and the possible conversion, which item 6 names itself, are of interest only for a weapon that could hold more; and the other reading leaves the item without any object.

**Also not dead** if 'navedeno u' takes over only the kind of weapon (`not_dead_if_kind_only`): semi-automatic, long, centre-fire. Against that reading: items 5 and 10 use
'navedeno' for the whole description, its capacity included.

**The reading not taken** (`dead_if_same_magazine`): both numbers measured on the magazine in the weapon at one moment. Then no weapon meets the item.

The laws of Unsko-sanski (čl. 6 tač. b item 6), Tuzlanski, Posavski and Srednjobosanski kanton and of Kanton 10 have the same item with the same reference: the same answer, no finding there.
-/

namespace BihLaw.Findings.Bih2929

/-- A firearm with the magazine it has now. Numbers are rounds. -/
structure Weapon where
  semiAutomatic : Bool
  long : Bool
  centreFire : Bool
  /-- 'spremnik se može odvojiti' -/
  removable : Bool
  /-- ordinary tools may turn it into a weapon for more than three rounds -/
  convertible : Bool
  /-- what the magazine now in the weapon holds -/
  fitted : Nat
  /-- what the largest removable magazine made to be put into it holds (0: none) -/
  largest : Nat
  /-- what the chamber holds -/
  chamber : Nat
  deriving DecidableEq, Repr

/-- What item 6 takes over from category A1 item 2 by 'navedeno u'. -/
inductive Reading where
  /-- taken: the weapon as item 2 lists it, by any magazine that is part of it or goes into it -/
  | anyMagazine
  /-- the weapon as item 2 lists it, by the magazine now in it -/
  | fittedMagazine
  /-- the kind of weapon only -/
  | kindOnly

/-- čl. 6 st. 1 tač. b item 2: a magazine of `m` rounds makes the weapon one of category A1. -/
def LargeMagazine (w : Weapon) (m : Nat) : Prop := 10 < m ∧ 11 < m + w.chamber

/-- 'navedeno u stavu (1) tačka b) alineja 2)'. -/
def Listed (r : Reading) (w : Weapon) : Prop :=
  w.semiAutomatic = true ∧ w.long = true ∧ w.centreFire = true ∧
    match r with
    | .anyMagazine => LargeMagazine w w.fitted ∨ (w.removable = true ∧ LargeMagazine w w.largest)
    | .fittedMagazine => LargeMagazine w w.fitted
    | .kindOnly => True

/-- čl. 6 st. 1 tač. c item 6 (quoted above). Conditions: a weapon listed in tač. b item 2; magazine and chamber together hold at most three rounds; the magazine can be
removed, or a conversion is not excluded. The conduct is whether the police department places it in category B. -/
def item6 (r : Reading) : Norm Weapon Bool :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
                gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 6 st. 1 tač. c item 6" }
    scope := fun w => Listed r w ∧ w.fitted + w.chamber ≤ 3 ∧ (w.removable = true ∨ w.convertible = true)
    deontic := .duty fun _ categoryB => categoryB = true }

/-- A semi-automatic hunting rifle with a removable magazine for two rounds, which also takes one for twenty. -/
def huntingRifle : Weapon :=
  { semiAutomatic := true, long := true, centreFire := true, removable := true, convertible := false, fitted := 2, largest := 20, chamber := 1 }

/-- The rule has a case: the rifle that takes magazines of both sizes, with the small one. -/
theorem not_dead : ¬ DeadRule (item6 .anyMagazine) :=
  not_deadRule_of_scope (s := huntingRifle) ⟨⟨rfl, rfl, rfl, Or.inr ⟨rfl, by decide, by decide⟩⟩, by decide, Or.inl rfl⟩

/-! ## Controls -/

/-- The rule also has cases if the reference takes over the kind of weapon only. -/
theorem not_dead_if_kind_only : ¬ DeadRule (item6 .kindOnly) :=
  not_deadRule_of_scope (s := huntingRifle) ⟨⟨rfl, rfl, rfl, trivial⟩, by decide, Or.inl rfl⟩

/-- The claim of the finding, on the reading not taken: if both numbers are about the magazine now in the weapon, no weapon meets the item. -/
theorem dead_if_same_magazine : DeadRule (item6 .fittedMagazine) := by
  intro w ⟨⟨_, _, _, h10, _⟩, h3, _⟩
  omega

end BihLaw.Findings.Bih2929
