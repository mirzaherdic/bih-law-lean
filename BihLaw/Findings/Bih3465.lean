import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3465: vital national interests in the Assembly of Unsko-sanski kanton: also any other question that two thirds of a people's club considers such (Constitution of the canton čl. V.A.14) vs a list identical to that of the FBiH Constitution (čl. V.7a tač. 1), from which that clause was deleted in 2022 (Amendment CXVI)

Formalized in MH-2505, on the model of its twin BIH-3272 (Posavina), with the canton's own reference to the federal list as a second question of reading.

Ustav Unsko-sanskog kantona (official consolidated text, 1/04, with 11/04):
* čl. V.A.14: 'Lista vitalnih nacionalnih interesa koji se štite u Kantonu identična je listi sadržanoj u članu IV.5. 17a. Ustava Fedracije i definisana je na
  sljedeći način:' seven named interests 'i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa, ukoliko tako smatra 2/3 jednog
  od klubova delegata konstitutivnih naroda u Skupštini Kantona.'
* čl. V.A.15 st. 1: 'listu vitalnih nacionalnih interesa utvrđenih u članu 14. ovog Ustava'; st. 2: 'listu iz člana 14. ovog Ustava'.
* čl. V.A.16 st. 1, 2: a majority in each club once two thirds of a club so decide; failing it the Constitutional Court of the Federation 'donosi konačnu odluku o tome
  da li se dati zakon, propis ili akt odnosi na vitalni interes konstitutivnog naroda'. St. 4: if it does, the act 'se smatra neusvojenim'. St. 5, as printed:
  'odluči da se radi o vitalnom interesu', the act 'se smatra usvojenim'.

Ustav Federacije Bosne i Hercegovine:
* čl. V.7a tač. 1: 'Lista vitalnih nacionalnih interesa koji se štite u kantonima identična je listi sadržanoj u članu IV.5.17.a. ovog ustava.'
* čl. IV.A.17a, until 2022: eight named interests 'i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa, ukoliko tako
  smatra 2/3 jednog od klubova delegata konstitutivnih naroda u Domu naroda'. Amendment CXVI (79/22): that text 'briše se'.
* čl. V.7b st. 1, 2, 4, 5: a majority in each club once two thirds of a club so decide; failing it the Constitutional Court of the Federation decides finally;
  if the act concerns a vital interest it fails, if not it is adopted.

**The federal reference follows the list as amended** (`Reading.asItStands`), as decided for the twins BIH-3019 and BIH-3272: tač. 1 refers to an article 'ovog
ustava' in the present tense and without a date, and Amendments CXXVI and CXVIII send the cantonal procedure to a čl. IV.A.18 that speaks of the interest
'definiran članom IV.A.17a ovog Ustava'. With the list fixed at its old text nothing collides (`no_conflict_if_fixed`).

**Does the canton's article keep its own last item?** (`CantonReading`)
* `ownWords`, taken. The list is 'definisana … na sljedeći način', with the clause fitted to the canton ('u Skupštini Kantona'), and čl. V.A.15 sends to the list
  'utvrđenih u članu 14. ovog Ustava', not to the federal one. The first words then say what the list was when it was written; the deletion of 2022 changed the
  federal Constitution only, and the canton's text was not amended. An inference, not a clause.
* `federalToday`: 'identična je' is itself a reference to the federal list as it reads today, as the like words of čl. V.7a are read here. Then the club's clause is gone in the
  canton too and nothing collides (`no_conflict_if_reference`). For it speak those like words and the duty of conformity (čl. IX.1 of the canton's
  Constitution). Against it: the item would have to be struck out against its express words. The text does not exclude it.

Modelling choices.
* **Čl. V.A.16 st. 5 is read 'da se ne radi'**, as decided for BIH-3461. The witness needs only st. 4 (`conflict_by_st4_alone`).
* **'Organizacija organa javne vlasti'** is missing in the canton's list. Nothing turns on it: in every act so referred the club's clause alone puts the question on
  the canton's list, and the witness touches none of the eight federal interests.
* **The article number.** 'član IV.5.17.a.' is read as čl. IV.A.17a: the Constitution has no other article on a list of vital interests.
* **Where the texts part.** Not at the vote in the Assembly, for which both ask a majority in each club once two thirds of a club 'odluči' (`same_vote`), but at the
  final decision of the Constitutional Court: on the canton's list the club's view itself makes the question a listed one; on the federal list one of
  the eight named interests is needed.
* Situation: an act so referred, with the ordinary majority of all deputies behind it. Conduct: the act counts as adopted, or not.
* **Whether an act touches a named interest** is for the Court to say: an open term. The theorem takes as hypothesis that it does not.
* Two legal orders, neither text yields; čl. V.4 ('Ustavi kantona moraju biti u skladu sa ovim ustavom') is `outranks`: it names the norm to apply.
-/

namespace BihLaw.Findings.Bih3465

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
    act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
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
  /-- More than half of all deputies voted for it (čl. V.A.13, V.A.16 st. 5). -/
  ordinaryMajority : Bool
  deriving Repr, DecidableEq

/-- The act concerns one of the eight interests the federal list names. -/
def named : OpenTerm Act :=
  { term := "da li se dati zakon, propis ili akt odnosi na vitalni interes konstitutivnog naroda", source := cantonal "čl. V.A.16 st. 2",
    decidedBy := "the Constitutional Court of the Federation of BiH",
    why := "whether an act touches an interest as wide as 'identitet jednog konstitutivnog naroda' is weighed in each case" }

inductive Reading where
  | asItStands
  | asBefore2022
  deriving Repr, DecidableEq

/-- The canton's list, čl. V.A.14. -/
def OnCantonList (a : Act) : Prop := named.Holds a ∨ a.clubDeclares = true

/-- The list of čl. IV.A.17a that čl. V.7a tač. 1 refers to, on each reading. -/
def OnFederalList : Reading → Act → Prop
  | .asItStands, a => named.Holds a
  | .asBefore2022, a => named.Holds a ∨ a.clubDeclares = true

/-- Čl. V.A.16 st. 1, 2 and čl. V.7b st. 1, 2: two thirds of a club declared the interest, the majority in each club was not reached, and the question is before
the Constitutional Court. An act without the ordinary majority fails anyway. -/
def Referred (a : Act) : Prop := a.clubDeclares = true ∧ a.eachClubAgrees = false ∧ a.ordinaryMajority = true

inductive Outcome where
  | adopted
  | notAdopted
  deriving Repr, DecidableEq

/-- Ustav Unsko-sanskog kantona čl. V.A.14 with čl. V.A.16 st. 2, 4, 5 (quoted above). Conditions encoded: the question is before the Court. Compliant: the act fails exactly
when its question is on the canton's list. -/
def cantonList : Norm Act Outcome :=
  { source := cantonal "čl. V.A.14"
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
adopted under the federal list as it stands since 2022. Rests on the readings `asItStands` and `ownWords`. -/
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

/-! ## The canton's article read otherwise -/

inductive CantonReading where
  | ownWords
  | federalToday
  deriving Repr, DecidableEq

/-- What is on the canton's list, on each reading of 'identična je listi … i definisana je na sljedeći način'. -/
def OnCantonListRead : CantonReading → Act → Prop
  | .ownWords, a => OnCantonList a
  | .federalToday, a => OnFederalList .asItStands a

def cantonListRead (r : CantonReading) : Norm Act Outcome :=
  { cantonList with deontic := .duty fun a c => c = .notAdopted ↔ OnCantonListRead r a }

/-- The reading taken is the norm of `conflict`. -/
theorem read_ownWords : cantonListRead .ownWords = cantonList := rfl

/-- Control, the reading not taken: if the canton's article follows the federal list of today, the two lists are one and nothing collides. -/
theorem no_conflict_if_reference : ¬ GenuineConflict (cantonListRead .federalToday) (federalList .asItStands) := by
  rintro ⟨a, ⟨_, _, hc⟩, _⟩
  by_cases h : named.Holds a
  · exact hc .notAdopted ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩
  · exact hc .adopted ⟨⟨fun e => Outcome.noConfusion e, fun x => absurd x h⟩, ⟨fun e => Outcome.noConfusion e, fun x => absurd x h⟩⟩

/-- Čl. V.A.16 st. 4 alone: an act whose question is on the canton's list fails. Says nothing of the other case. -/
def cantonSt4 : Norm Act Outcome :=
  { cantonList with
    source := cantonal "čl. V.A.14, V.A.16 st. 4"
    deontic := .duty fun a c => OnCantonList a → c = .notAdopted }

/-- The conflict does not depend on how the misprinted st. 5 is read. -/
theorem conflict_by_st4_alone (h : ¬ named.Holds witness) : GenuineConflict cantonSt4 (federalList .asItStands) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => h (h2.1 (h1 (.inr rfl)))⟩,
    unsettled_of_order_ne (by simp [cantonSt4, cantonList, federalList, cantonal, federal]) (fun h => h) (fun h => h)⟩

/-! ## The vote in the Assembly -/

inductive Vote where
  | byClubs
  | ordinary
  deriving Repr, DecidableEq

/-- Čl. V.A.16 st. 1 and čl. V.7b st. 1 in the same words: once two thirds of a club so decide, a majority in each club is needed. -/
def voteOnDeclaration (src : Source) : Norm Act Vote :=
  { source := src
    scope := fun a => a.clubDeclares = true
    deontic := .duty fun _ c => c = .byClubs }

/-- Control: at the vote both texts ask the same; the club's declaration is enough for either. -/
theorem same_vote (a : Act) :
    ¬ Collide (voteOnDeclaration (cantonal "čl. V.A.16 st. 1")) (voteOnDeclaration (federal "čl. V.7b st. 1")) a :=
  fun ⟨_, _, hc⟩ => hc .byClubs ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3465
