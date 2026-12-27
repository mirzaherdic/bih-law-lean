import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3272: vital national interests in the Assembly of the Posavina canton: also any other question that two thirds of a people's club considers such (Ustav Županije Posavske čl. 54a) vs a list identical to that of the FBiH Constitution (čl. V.7a tač. 1), from which that clause was deleted in 2022 (Amendment CXVI)

Formalized in MH-2265, on the model of its twin BIH-3019 (Srednjobosanski kanton).

Ustav Županije Posavske (official consolidated text, 15/23):
* čl. 54a: 'Vitalni nacionalni interesi konstitutivnih naroda se odnose na:' eight named interests 'i - druga pitanja koja bi se tretirala kao pitanja od
  vitalnog nacionalnog interesa ukoliko tako smatra 2/3 jednog od klubova zastupnika konstitutivnih naroda u Skupštini.'
* čl. 54c st. 1, 2: where two thirds of a club decide that an act concerns a vital interest, it needs a majority in each club; 'Ako se većina iz stava 1.
  ovog članka ne može postići, pitanje se prosljeđuje Ustavnom sudu Federacije koji donosi konačnu odluku o tome odnosi li se dati zakon, propis ili akt na
  vitalni interes konstitutivnog naroda.' St. 3: if it does, the act 'se smatra neusvojenim'. St. 4: if not, it 'se smatra usvojenim odnosno usvaja se
  jednostavnom većinom glasova'.

Ustav Federacije Bosne i Hercegovine:
* čl. V.7a tač. 1: 'Lista vitalnih nacionalnih interesa koji se štite u kantonima identična je listi sadržanoj u članu IV.5.17.a. ovog ustava.'
* čl. IV.A.17a, until 2022: the same eight interests 'i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa, ukoliko tako
  smatra 2/3 jednog od klubova delegata konstitutivnih naroda u Domu naroda'. Amendment CXVI (79/22): that text 'briše se'.
* čl. V.7b st. 1, 2, 4, 5: the same procedure as čl. 54c st. 1 to 4.

**The reading that decides: does 'identična je listi sadržanoj u članu …' follow the list as amended?** (`Reading`)
* `asItStands`, taken. Tač. 1 refers to an article 'ovog ustava' in the present tense and gives no date; the canton's list is to be identical to the
  one that article holds. The same Constitution knew how to fix a text: čl. IV.A.18 tač. 1, until 2022, spoke of the interests 'definisana u Amandmanu XXXVII'. A list
  kept as it was in 2002 would not be identical to the one čl. IV.A.17a holds.
* `asBefore2022`: the list as it stood when tač. 1 was adopted. Then the two lists agree: `no_conflict_if_fixed`.

Modelling choices.
* **The article number.** 'član IV.5.17.a.' is read as čl. IV.A.17a: the Constitution has no other article on a list of vital interests.
* **Where the texts part.** Not at the vote in the Assembly: čl. V.7b st. 1 asks a majority in each club once two thirds of a club 'odluči' that the act
  concerns a vital interest, whatever the act, as čl. 54c st. 1 does (`same_vote`). They part when a club withholds its majority and the Constitutional
  Court of the Federation gives the final decision: under čl. 54a the club's view itself makes the question a listed one, so the act fails;
  under the federal list the Court must find one of the eight named interests, and without it the act is adopted.
* Situation: an act so referred, with the ordinary majority of all deputies behind it. Conduct: the act counts as adopted, or not.
* **The eight named interests are taken as the same in both lists.** The federal words add 'adekvatno' (representation) and 'jednaka' (rights in decision
  making); nothing here turns on them.
* **Whether an act touches a named interest** ('identitet jednog konstitutivnog naroda', 'organizaciju tijela javne vlasti') is for the Court to say: an
  open term. The theorem takes as hypothesis that it does not.
* The canton's list cannot be read as an addition the federal text allows: that says 'identična', not 'najmanje'.
* Two legal orders, neither text yields; čl. V.4 ('Ustavi kantona moraju biti u skladu sa ovim ustavom') is `outranks`: it names the norm to apply.
-/

namespace BihLaw.Findings.Bih3272

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution,
    act := "Ustav Županije Posavske",
    gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22, 80/22",
    article }

/-- An act put to the vote of the Assembly. -/
structure Act where
  /-- Two thirds of the club of some constituent people consider the act a matter of vital interest and so declare. -/
  clubDeclares : Bool
  /-- A majority in the club of each constituent people voted for it. -/
  eachClubAgrees : Bool
  /-- More than half of all deputies voted for it (čl. 28 for decisions; čl. 54c st. 4). -/
  ordinaryMajority : Bool
  deriving Repr, DecidableEq

/-- The act concerns one of the eight interests both lists name. -/
def named : OpenTerm Act :=
  { term := "odnosi li se dati zakon, propis ili akt na vitalni interes konstitutivnog naroda", source := cantonal "čl. 54c st. 2",
    decidedBy := "the Constitutional Court of the Federation of BiH",
    why := "whether an act touches an interest as wide as 'identitet jednog konstitutivnog naroda' is weighed in each case" }

inductive Reading where
  | asItStands
  | asBefore2022
  deriving Repr, DecidableEq

/-- The canton's list, čl. 54a. -/
def OnCantonList (a : Act) : Prop := named.Holds a ∨ a.clubDeclares = true

/-- The list of čl. IV.A.17a that čl. V.7a tač. 1 refers to, on each reading. -/
def OnFederalList : Reading → Act → Prop
  | .asItStands, a => named.Holds a
  | .asBefore2022, a => named.Holds a ∨ a.clubDeclares = true

/-- Čl. 54c st. 1, 2 and čl. V.7b st. 1, 2: two thirds of a club declared the interest, the majority in each club was not reached, and the question is before
the Constitutional Court. An act without the ordinary majority fails anyway. -/
def Referred (a : Act) : Prop := a.clubDeclares = true ∧ a.eachClubAgrees = false ∧ a.ordinaryMajority = true

inductive Outcome where
  | adopted
  | notAdopted
  deriving Repr, DecidableEq

/-- Ustav Županije Posavske čl. 54a with čl. 54c st. 2, 3, 4 (quoted above). Conditions encoded: the question is before the Court. Compliant: the act fails exactly
when its question is on the canton's list. -/
def cantonList : Norm Act Outcome :=
  { source := cantonal "čl. 54a"
    scope := Referred
    deontic := .duty fun a c => c = .notAdopted ↔ OnCantonList a }

/-- Ustav FBiH čl. V.7a tač. 1 with čl. IV.A.17a and V.7b st. 2, 4, 5 (quoted above). Conditions encoded: the same. Compliant: the act fails exactly when
its question is on the federal list. -/
def federalList (r : Reading) : Norm Act Outcome :=
  { source := federal "čl. V.7a tač. 1"
    scope := Referred
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun a c => c = .notAdopted ↔ OnFederalList r a }

theorem unsettled (r : Reading) : ¬ Settled cantonList (federalList r) ∧ ¬ Settled (federalList r) cantonList :=
  unsettled_of_order_ne (by simp [cantonList, federalList, cantonal, federal]) (fun h => h) (fun h => h)

/-- Witness: a cantonal law on communal services has the majority of all deputies; two thirds of one people's club declare it a vital interest and that
club votes against. -/
def witness : Act := { clubDeclares := true, eachClubAgrees := false, ordinaryMajority := true }

/-- If the Court finds that the law touches none of the eight named interests, it fails under the canton's list, because the club considers it vital, and is
adopted under the federal list as it stands since 2022. Rests on the reading `asItStands`. -/
theorem conflict (h : ¬ named.Holds witness) : GenuineConflict cantonList (federalList .asItStands) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => h (h2.1 (h1.2 (.inr rfl)))⟩, unsettled _⟩

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails (r : Reading) : PrevailsBy .superior (federalList r) cantonList :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- Control: if čl. V.7a tač. 1 kept the list of 2002, the lists are the same and nothing collides. -/
theorem no_conflict_if_fixed : ¬ GenuineConflict cantonList (federalList .asBefore2022) := by
  rintro ⟨a, ⟨ha, _, hc⟩, _⟩
  have hl : OnCantonList a := .inr ha.1.1
  exact hc .notAdopted ⟨⟨fun _ => hl, fun _ => rfl⟩, ⟨fun _ => hl, fun _ => rfl⟩⟩

/-- Control: an act that touches a named interest fails under both lists. -/
theorem no_collision_if_named (r : Reading) (a : Act) (h : named.Holds a) : ¬ Collide cantonList (federalList r) a := by
  intro ⟨_, _, hc⟩
  have hf : OnFederalList r a := by cases r with
    | asItStands => exact h
    | asBefore2022 => exact .inl h
  exact hc .notAdopted ⟨⟨fun _ => .inl h, fun _ => rfl⟩, ⟨fun _ => hf, fun _ => rfl⟩⟩

/-! ## The vote in the Assembly -/

inductive Vote where
  | byClubs
  | ordinary
  deriving Repr, DecidableEq

/-- Čl. 54c st. 1 and čl. V.7b st. 1 in the same words: once two thirds of a club so decide, a majority in each club is needed. -/
def voteOnDeclaration (src : Source) : Norm Act Vote :=
  { source := src
    scope := fun a => a.clubDeclares = true
    deontic := .duty fun _ c => c = .byClubs }

/-- Control: at the vote both texts ask the same; the club's declaration is enough for either. -/
theorem same_vote (a : Act) :
    ¬ Collide (voteOnDeclaration (cantonal "čl. 54c st. 1")) (voteOnDeclaration (federal "čl. V.7b st. 1")) a :=
  fun ⟨_, _, hc⟩ => hc .byClubs ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3272
