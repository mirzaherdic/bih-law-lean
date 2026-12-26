import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2999: vote on an act of the Assembly of Kanton Sarajevo that concerns a vital interest: a majority also in the club of the Others (Ustav KS čl. 21a st. 2, 21b st. 1, 2) vs a majority in each constituent people's club (Ustav Federacije BiH čl. V.7a tač. 2, V.7b st. 1, 2)

Formalized in MH-2086.

Ustav Kantona Sarajevo:
* čl. 21b st. 1: 'U slučaju da dvotrećinska većina jednog od klubova konstitutivnih naroda i kluba Ostalih u Skupštini odluči da se neki zakon,
  propis ili akt odnosi na vitalni nacionalni interes, za usvajanje takvog zakona, propisa ili akta potrebna je većina glasova unutar svakog
  kluba konstitutivnih naroda i kluba Ostalih zastupljenih u Skupštini.' (čl. 21a st. 2: the same majority where more than one of the chair
  and deputy chairs claims the interest)
* čl. 21b st. 2: 'Ako se većina iz prethodnog stava ne može postići, pitanje se proslijeđuje Ustavnom sudu Federacije Bosne i Hercegovine, …'

Ustav Federacije Bosne i Hercegovine:
* čl. V.7a tač. 1: 'Klubovi iz člana IV. 5. 17. a. ovog ustava su u kantonima klubovi delegata formirani u skladu sa članom V.2.7. stav 2. ovog
  ustava.' (the clubs of the constituent peoples)
* čl. V.7a tač. 2: 'Ako više od jednog predsjedavajućeg ili zamjenika predsjedavajućeg … tvrde da neki zakon spada u listu vitalnih interesa …, za
  usvajanje takvog zakona potrebna je: - većina glasova unutar svakog od klubova konstitutivnih naroda zastupljenih u datoj skupštini kantona.'
* čl. V.7b st. 1: '… za usvajanje takvog zakona, propisa ili akta, potrebna je većina glasova unutar svakog kluba konstitutivnih naroda
  zastupljenih u zakonodavnom organu kantona.'
* čl. V.7b st. 2: 'Ako se većina iz stava 1. ovog člana ne može postići, pitanje se prosljeđuje Ustavnom sudu Federacije Bosne i Hercegovine koji
  donosi konačnu odluku o tome da li se dati zakon, propis ili akt odnosi na vitalni interes konstitutivnog naroda.'

Text of the cantonal Constitution: 'i kluba Ostalih' is of Amendments XLVII and XLVIII (6/13), read on the gazette page; the frame is of
Amendment XXVI (28/04), read in the retyped copy.

Modelling choices.
* Situation: an act on which the procedure is open under both texts (`declared`: more than one leader from the constituent peoples claims the
  interest, or two thirds of a constituent people's club together with those of the Others declare it), and the votes in each club. Every deputy
  is in one club. Conduct: the act counts as adopted, or the question goes to the Constitutional Court.
* Both norms also ask for the ordinary majority of all deputies (Ustav KS čl. 21 st. 2); without it an act fails for another reason.
* **St. 1 says which majority adopts the act, st. 2 what happens only when it is missed.** Once the majority of čl. V.7b st. 1 is reached there is
  nothing to send to the Court. The clubs are defined for the cantons in čl. V.7a tač. 1, the Court is asked only about the interest 'konstitutivnog
  naroda', and for the Federation's own House of Peoples the Constitution says that an act with the majority of each club 'smatrat će se da je
  usvojen' (čl. IV.A.18 st. 3, Amendment CXVIII). Read as a minimum to which a canton may add, both can be met (`no_collision_if_minimum`).
* Two legal orders, neither text yields; čl. V.4 is `outranks`.
-/

namespace BihLaw.Findings.Bih2999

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

/-- A club's deputies and those of them who vote for the act. -/
structure ClubVote where
  members : Nat
  inFavour : Nat
  deriving Repr, DecidableEq

/-- 'Većina glasova unutar svakog kluba … zastupljenog': a club without deputies is not represented and asks for nothing. -/
def ClubVote.Majority (v : ClubVote) : Prop := v.members = 0 ∨ v.members < 2 * v.inFavour

instance (v : ClubVote) : Decidable v.Majority := inferInstanceAs (Decidable (_ ∨ _))

/-- An act put to the vote of the Assembly. -/
structure Act where
  /-- Declared a matter of vital interest in a way both texts recognise. -/
  declared : Bool
  bosniak : ClubVote
  croat : ClubVote
  serb : ClubVote
  others : ClubVote
  deriving Repr, DecidableEq

/-- Ustav KS čl. 21 st. 2: 'većina od ukupnog broja izabranih poslanika'. -/
def Act.OrdinaryMajority (a : Act) : Prop :=
  a.bosniak.members + a.croat.members + a.serb.members + a.others.members <
    2 * (a.bosniak.inFavour + a.croat.inFavour + a.serb.inFavour + a.others.inFavour)

/-- A majority in the club of each constituent people. -/
def Act.PeoplesAgree (a : Act) : Prop := a.bosniak.Majority ∧ a.croat.Majority ∧ a.serb.Majority

inductive Outcome where
  | adopted
  | toConstitutionalCourt
  deriving Repr, DecidableEq

/-- Ustav KS čl. 21b st. 1, 2 with čl. 21a st. 2 (quoted above). Conditions encoded: the procedure is open, the ordinary majority is there.
Compliant: adopted exactly when each people's club and the club of the Others has a majority; otherwise to the Court. -/
def withOthers : Norm Act Outcome :=
  { source := cantonal "čl. 21b st. 1, 2"
    scope := fun a => a.declared = true ∧ a.OrdinaryMajority
    deontic := .duty fun a c => c = .adopted ↔ (a.PeoplesAgree ∧ a.others.Majority) }

/-- Ustav FBiH čl. V.7b st. 1, 2 with čl. V.7a tač. 1, 2 (quoted above). Conditions encoded: the same. Compliant: adopted exactly when
each constituent people's club has a majority; otherwise to the Court. -/
def peoplesOnly : Norm Act Outcome :=
  { source := federal "čl. V.7b st. 1, 2"
    scope := fun a => a.declared = true ∧ a.OrdinaryMajority
    outranks := overCantonal
    deontic := .duty fun a c => c = .adopted ↔ a.PeoplesAgree }

/-- Whenever the peoples' clubs agree and the club of the Others does not, the two collide. -/
theorem collide_others_against (a : Act) (hd : a.declared = true) (hm : a.OrdinaryMajority) (hp : a.PeoplesAgree)
    (ho : ¬ a.others.Majority) : Collide withOthers peoplesOnly a :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hd, hm⟩, Norm.applies_of_no_exceptions rfl ⟨hd, hm⟩,
    fun _ ⟨h1, h2⟩ => ho (h1.1 (h2.2 hp)).2⟩

theorem unsettled : ¬ Settled withOthers peoplesOnly ∧ ¬ Settled peoplesOnly withOthers :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness (illustrative numbers): 35 deputies. For the act: 20 of 22 Bosniaks, 3 of 4 Croats, 2 of 3 Serbs, none of the 6 Others. -/
def witness : Act :=
  { declared := true, bosniak := ⟨22, 20⟩, croat := ⟨4, 3⟩, serb := ⟨3, 2⟩, others := ⟨6, 0⟩ }

/-- Under the federal text the act is adopted; under the canton's it is not and the question goes to the Court. -/
theorem conflict : GenuineConflict withOthers peoplesOnly :=
  ⟨witness, collide_others_against witness rfl (by unfold Act.OrdinaryMajority; decide)
    ⟨by decide, by decide, by decide⟩ (by decide), unsettled⟩

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails : PrevailsBy .superior peoplesOnly withOthers :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- Control: where the club of the Others agrees, or has no deputies, nothing collides. -/
theorem no_collision_if_others_agree (a : Act) (h : a.others.Majority) : ¬ Collide withOthers peoplesOnly a := by
  intro ⟨_, _, hc⟩
  by_cases hp : a.PeoplesAgree
  · exact hc .adopted ⟨⟨fun _ => ⟨hp, h⟩, fun _ => rfl⟩, ⟨fun _ => hp, fun _ => rfl⟩⟩
  · exact hc .toConstitutionalCourt ⟨⟨fun e => (nomatch e), fun e => absurd e.1 hp⟩, ⟨fun e => (nomatch e), fun e => absurd e hp⟩⟩

/-- Čl. V.7b st. 1 read as a minimum: no adoption without the peoples' clubs, and a canton may ask for more. -/
def peoplesAtLeast : Norm Act Outcome :=
  { peoplesOnly with deontic := .duty fun a c => c = .adopted → a.PeoplesAgree }

/-- Control: on that reading following the canton's text meets both. -/
theorem no_collision_if_minimum (a : Act) : ¬ Collide withOthers peoplesAtLeast a := by
  intro ⟨_, _, hc⟩
  by_cases h : a.PeoplesAgree ∧ a.others.Majority
  · exact hc .adopted ⟨⟨fun _ => h, fun _ => rfl⟩, fun _ => h.1⟩
  · exact hc .toConstitutionalCourt ⟨⟨fun e => (nomatch e), fun e => absurd e h⟩, fun e => (nomatch e)⟩

end BihLaw.Findings.Bih2999
