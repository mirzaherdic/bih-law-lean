import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2998: leadership of the Assembly of Kanton Sarajevo: four confirmed candidates, one of the club of the Others (Ustav KS čl. 18a st. 1, 2, 5) vs three, one of each constituent people's club (Ustav Federacije BiH čl. V.7 st. 3, 5)

Formalized in MH-2086. The counterpart of BIH-1819 with one office more instead of one less.

Ustav Kantona Sarajevo:
* čl. 18a st. 1: 'Skupština ima predsjedavajućeg i tri zamjenika predsjedavajućeg, koji se biraju iz reda konstitutivnih naroda i Ostalih.'
* st. 2: 'Svaki klub delegata konstitutivnih naroda i Ostalih predlažu po jednog kandidata iz reda svojih članova za izbor na mjesto
  predsjedavajućeg ili zamjenika predsjedavajućeg Skupštine.'
* st. 4: 'Ako jedan konstitutivni narod i Ostali nije zastupljen u Skupštini, jedno od mjesta zamjenika predsjedavajućeg ostaje upražnjeno.'
* st. 5: 'Četiri kandidata koje potvrdi Skupština odlučuju između sebe ko će biti predsjedavajući Skupštine.'
* čl. 17 st. 5, 6: a club is formed where there is at least one deputy of the people, or of the Others.

Ustav Federacije Bosne i Hercegovine, čl. V.7:
* st. 2: 'Klub delegata konstitutivnog naroda formira se uz uslov da postoji najmanje jedan delegat tog konstitutivnog naroda u
  zakonodavnom organu kantona.'
* st. 3: 'Svaki klub delegata predlaže jednog kandidata iz reda svojih članova za izbor na mjesto predsjedavajućeg ili zamjenika
  predsjedavajućeg, koje potvrđuje zakonodavni organ kantona.'
* st. 4: '… Ako jedan konstitutivni narod nije zastupljen u zakonodavnom organu, jedno od mjesta zamjenika predsjedavajućeg ostaje upražnjeno.'
* st. 5: 'Tri kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući.'

Text of the cantonal Constitution: the numbers and the words on the Others are of Amendment XLV (6/13), read on the gazette page; the rest of
čl. 18a is of Amendment XXII (28/04), read in the retyped copy.

Modelling choices.
* Situation: the deputies of each people and of the Others. Conduct: the confirmed candidates who decide among themselves who presides, by
  the club that proposed each.
* **'Tri kandidata' is three, not at least three.** The federal text counts the candidates, and each comes from a club of st. 2, which knows only
  clubs of constituent peoples. Read as a minimum a canton may widen for the Others, both can be met (`no_collision_if_minimum`).
* 'Svaki klub delegata' (st. 3) stretched to a club of the Others would not help: st. 5 would still have three decide.
* The numbers hold where every club exists; that is the scope of each norm. Without the Others čl. 18a st. 4 leaves a place empty and the two
  agree in number (`cantonal_silent_without_others`).
* Two legal orders, neither text yields (`unsettled_of_order_ne`); čl. V.4 is `outranks`: it names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih2998

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution,
    act := "Ustav Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' -/
def overCantonal (src : Source) : Prop := (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution

/-- The clubs a candidate can come from. -/
inductive Club where
  | bosniak
  | croat
  | serb
  | others
  deriving Repr, DecidableEq

/-- An Assembly by the number of its deputies from each constituent people and from the Others. -/
structure Assembly where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat
  deriving Repr, DecidableEq

/-- Deputies of all three constituent peoples: the three clubs of čl. V.7 st. 2 exist. -/
def Assembly.ThreeClubs (a : Assembly) : Prop := 1 ≤ a.bosniaks ∧ 1 ≤ a.croats ∧ 1 ≤ a.serbs

/-- The confirmed candidates, by club. -/
abbrev Candidates := List Club

/-- Ustav KS čl. 18a st. 1, 2, 5 (quoted above). Conditions encoded: all four clubs exist (st. 4 leaves a place empty otherwise).
Compliant: four candidates decide, one from each club. -/
def fourDecide : Norm Assembly Candidates :=
  { source := cantonal "čl. 18a st. 1, 2, 5"
    scope := fun a => a.ThreeClubs ∧ 1 ≤ a.others
    deontic := .duty fun _ c => c.length = 4 ∧ .bosniak ∈ c ∧ .croat ∈ c ∧ .serb ∈ c ∧ .others ∈ c }

/-- Ustav FBiH čl. V.7 st. 3, 5 (quoted above). Conditions encoded: the clubs of all three constituent peoples exist (st. 4 leaves a place
empty otherwise). Compliant: three candidates decide, one from each of those clubs. -/
def threeDecide : Norm Assembly Candidates :=
  { source := federal "čl. V.7 st. 3, 5"
    scope := Assembly.ThreeClubs
    outranks := overCantonal
    deontic := .duty fun _ c => c.length = 3 ∧ .bosniak ∈ c ∧ .croat ∈ c ∧ .serb ∈ c }

/-- Every Assembly with all four clubs is a collision. -/
theorem collide_four_clubs (a : Assembly) (h : a.ThreeClubs) (ho : 1 ≤ a.others) : Collide fourDecide threeDecide a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h, ho⟩, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨⟨h4, _⟩, ⟨h3, _⟩⟩
  omega

theorem unsettled : ¬ Settled fourDecide threeDecide ∧ ¬ Settled threeDecide fourDecide :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness (illustrative numbers): 35 deputies, 22 Bosniak, 4 Croat, 3 Serb and 6 of the Others. -/
def witness : Assembly := { bosniaks := 22, croats := 4, serbs := 3, others := 6 }

/-- All four clubs exist: under the canton's text four confirmed candidates decide who presides, under the federal one three. -/
theorem conflict : GenuineConflict fourDecide threeDecide :=
  ⟨witness, collide_four_clubs witness ⟨by decide, by decide, by decide⟩ (by decide), unsettled⟩

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails : PrevailsBy .superior threeDecide fourDecide :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- Control: without deputies of the Others the canton's four do not apply. -/
theorem cantonal_silent_without_others (a : Assembly) (h : a.others = 0) : ¬ Collide fourDecide threeDecide a := by
  intro ⟨⟨⟨_, ho⟩, _⟩, _⟩
  omega

/-- Čl. V.7 st. 5 read as a least number. -/
def atLeastThreeDecide : Norm Assembly Candidates :=
  { threeDecide with deontic := .duty fun _ c => 3 ≤ c.length ∧ .bosniak ∈ c ∧ .croat ∈ c ∧ .serb ∈ c }

/-- Control: on that reading one candidate from each of the four clubs meets both. -/
theorem no_collision_if_minimum (a : Assembly) : ¬ Collide fourDecide atLeastThreeDecide a :=
  fun ⟨_, _, h⟩ => h [.bosniak, .croat, .serb, .others]
    ⟨⟨rfl, by decide, by decide, by decide, by decide⟩, ⟨by decide, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2998
