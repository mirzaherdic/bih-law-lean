import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3000: who can declare an act of the Assembly of Kanton Sarajevo a matter of vital interest: two thirds of a constituent people's club 'i kluba Ostalih' (Ustav KS čl. 21a st. 4, 21b st. 1) vs two thirds of one constituent people's club (Ustav Federacije BiH čl. V.7a tač. 4, V.7b st. 1)

Formalized in MH-2086.

Ustav Kantona Sarajevo:
* čl. 21a st. 2: more than one of the chair and deputy chairs claims the interest: the vote is by clubs.
* čl. 21a st. 4: 'Ako samo jedan predsjedavajući ili zamjenik predsjedavajućeg tvrdi da zakon, propis ili akt potpada pod listu vitalnih
  interesa, dvotrećinska većina odgovarajućeg kluba jednog od konstitutivnih naroda i kluba Ostalih Skupštine može proglasiti da je riječ o pitanju
  sa liste vitalnih nacionalnih interesa.'
* čl. 21b st. 1: 'U slučaju da dvotrećinska većina jednog od klubova konstitutivnih naroda i kluba Ostalih u Skupštini odluči da se neki zakon,
  propis ili akt odnosi na vitalni nacionalni interes, za usvajanje takvog zakona, propisa ili akta potrebna je većina glasova unutar svakog kluba …'

Ustav Federacije Bosne i Hercegovine:
* čl. V.7a tač. 1: 'Klubovi iz člana IV. 5. 17. a. ovog ustava su u kantonima klubovi delegata formirani u skladu sa članom V.2.7. stav 2. ovog
  ustava.' (the clubs of the constituent peoples)
* čl. V.7a tač. 2: the same as čl. 21a st. 2.
* čl. V.7a tač. 4: '… dvotrećinska većina odgovarajućeg kluba jednog od konstitutivnih naroda datog zakonodavnog organa može proglasiti da je
  riječ o pitanju sa liste vitalnih nacionalnih interesa.'
* čl. V.7b st. 1: 'U slučaju da dvotrećinska većina jednog od klubova konstitutivnih naroda u skupštini kantona odluči da se neki zakon, propis ili
  akt odnosi na vitalni nacionalni interes, za usvajanje takvog zakona, propisa ili akta, potrebna je većina glasova unutar svakog kluba …'

Text of the cantonal Constitution: 'i kluba Ostalih' is of Amendments XLVII and XLVIII (6/13), read on the gazette page; the frame is of
Amendment XXVI (28/04), read in the retyped copy.

Modelling choices.
* Situation: how many leaders claim the interest and which clubs reached two thirds for declaring it. Conduct: the act is voted on by clubs or
  in the ordinary way. What majority the vote by clubs then needs is BIH-2999.
* **The reading of 'jednog od klubova konstitutivnih naroda i kluba Ostalih'.** Taken: any one of these clubs, that of the Others included
  (`CantonReading.anyClub`). 'Odgovarajućeg kluba' in čl. 21a st. 4 is the club of the one leader who claims the interest, and that leader can be the one
  of the Others (čl. 18a st. 1), who would otherwise have no club to turn to; the clubs of čl. 21a st. 1 are those of 'član 17'
  with the club of the Others among them. The other reading, a people's club together with that of the Others (`CantonReading.jointly`), collides too, on
  another witness (`conflict_jointly`): the finding does not depend on the choice.
* **The federal list of who can declare is complete**: čl. V.7a tač. 1 says which clubs these are in the cantons, and V.7b st. 1 opens the vote by
  clubs only 'u slučaju da' one of them so decides. Read as open to additions by a canton, the first reading collides with nothing
  (`no_collision_if_open_list`); the second still does (`conflict_jointly_open_list`), as it withholds the vote by clubs the federal text orders.
* Two legal orders, neither text yields; čl. V.4 is `outranks`.
-/

namespace BihLaw.Findings.Bih3000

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

/-- An act before the Assembly for which a vital interest is claimed. -/
structure Claim where
  /-- How many of the chair and deputy chairs from the constituent peoples claim it. -/
  peoplesLeaders : Nat
  /-- Whether the leader from the Others claims it. -/
  othersLeader : Bool
  /-- Whether two thirds of the club of some constituent people declare it. -/
  peoplesClub : Bool
  /-- Whether two thirds of the club of the Others declare it. -/
  othersClub : Bool
  deriving Repr, DecidableEq

inductive Vote where
  | byClubs
  | ordinary
  deriving Repr, DecidableEq

/-- The two readings of 'jednog od klubova konstitutivnih naroda i kluba Ostalih'. -/
inductive CantonReading where
  | anyClub
  | jointly
  deriving Repr, DecidableEq

/-- Two thirds of the clubs the canton's text asks for, on each reading. -/
def ClubsDeclare : CantonReading → Claim → Prop
  | .anyClub, s => s.peoplesClub = true ∨ s.othersClub = true
  | .jointly, s => s.peoplesClub = true ∧ s.othersClub = true

/-- The procedure is open under the canton's text: more than one of its four leaders (čl. 21a st. 2), or the clubs. -/
def CantonOpens (r : CantonReading) (s : Claim) : Prop :=
  2 ≤ s.peoplesLeaders + s.othersLeader.toNat ∨ ClubsDeclare r s

/-- The procedure is open under the federal text: more than one of its three leaders (čl. V.7a tač. 2), or a people's club. -/
def FederalOpens (s : Claim) : Prop := 2 ≤ s.peoplesLeaders ∨ s.peoplesClub = true

/-- Ustav KS čl. 21a st. 2, 4, 21b st. 1 (quoted above). Conditions encoded: none, every act for which the interest is claimed. Compliant: a
vote by clubs exactly when the procedure is open. -/
def cantonal21b (r : CantonReading) : Norm Claim Vote :=
  { source := cantonal "čl. 21a st. 4, 21b st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = .byClubs ↔ CantonOpens r s }

/-- Ustav FBiH čl. V.7a tač. 1, 2, 4, V.7b st. 1 (quoted above). Conditions encoded: none, the same. Compliant: a vote by clubs exactly when
the procedure is open. -/
def federalV7b : Norm Claim Vote :=
  { source := federal "čl. V.7a tač. 4, V.7b st. 1"
    scope := fun _ => True
    outranks := overCantonal
    deontic := .duty fun s c => c = .byClubs ↔ FederalOpens s }

theorem unsettled (r : CantonReading) : ¬ Settled (cantonal21b r) federalV7b ∧ ¬ Settled federalV7b (cantonal21b r) :=
  unsettled_of_order_ne (by simp [cantonal21b, federalV7b, cantonal, federal]) (fun h => h) (fun h => h)

/-- The two agree exactly where one is open when the other is. -/
theorem collide_iff (r : CantonReading) (s : Claim) :
    Collide (cantonal21b r) federalV7b s ↔ ¬ (CantonOpens r s ↔ FederalOpens s) := by
  constructor
  · intro ⟨_, _, hc⟩ h
    by_cases hf : FederalOpens s
    · exact hc .byClubs ⟨⟨fun _ => h.2 hf, fun _ => rfl⟩, ⟨fun _ => hf, fun _ => rfl⟩⟩
    · exact hc .ordinary ⟨⟨fun e => (nomatch e), fun e => absurd (h.1 e) hf⟩, ⟨fun e => (nomatch e), fun e => absurd e hf⟩⟩
  · intro h
    exact ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h1, h2⟩ => h ⟨fun e => h2.1 (h1.2 e), fun e => h1.1 (h2.2 e)⟩⟩

/-- Witness: the deputy chair from the Others claims the interest and the whole club of the Others declares it; nobody else does. -/
def othersAlone : Claim := { peoplesLeaders := 0, othersLeader := true, peoplesClub := false, othersClub := true }

/-- The canton's text puts the act to a vote by clubs; the federal one does not open the procedure. -/
theorem conflict : GenuineConflict (cantonal21b .anyClub) federalV7b := by
  refine ⟨othersAlone, (collide_iff _ _).2 ?_, unsettled _⟩
  simp [CantonOpens, FederalOpens, ClubsDeclare, othersAlone]

/-- Witness for the other reading: the deputy chair and two thirds of the club of one constituent people, and nobody else. -/
def oneClubAlone : Claim := { peoplesLeaders := 1, othersLeader := false, peoplesClub := true, othersClub := false }

/-- On the other reading the federal text orders the vote by clubs and the canton's does not. -/
theorem conflict_jointly : GenuineConflict (cantonal21b .jointly) federalV7b := by
  refine ⟨oneClubAlone, (collide_iff _ _).2 ?_, unsettled _⟩
  simp [CantonOpens, FederalOpens, ClubsDeclare, oneClubAlone]

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails (r : CantonReading) : PrevailsBy .superior federalV7b (cantonal21b r) :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- Control: a people's club and the club of the Others both reach two thirds: nothing collides on either reading. -/
theorem no_collision_if_both_clubs (r : CantonReading) (s : Claim) (hp : s.peoplesClub = true) (ho : s.othersClub = true) :
    ¬ Collide (cantonal21b r) federalV7b s := by
  intro h
  refine (collide_iff r s).1 h ⟨fun _ => .inr hp, fun _ => .inr ?_⟩
  cases r with
  | anyClub => exact .inl hp
  | jointly => exact ⟨hp, ho⟩

/-- The federal text read as naming who can in any case declare the interest, open to additions. -/
def openList : Norm Claim Vote :=
  { federalV7b with deontic := .duty fun s c => FederalOpens s → c = .byClubs }

/-- Control: on that reading the canton may add the club of the Others. -/
theorem no_collision_if_open_list (s : Claim) : ¬ Collide (cantonal21b .anyClub) openList s := by
  intro ⟨_, _, hc⟩
  by_cases h : CantonOpens .anyClub s
  · exact hc .byClubs ⟨⟨fun _ => h, fun _ => rfl⟩, fun _ => rfl⟩
  · refine hc .ordinary ⟨⟨fun e => (nomatch e), fun e => absurd e h⟩, fun hf => absurd ?_ h⟩
    rcases hf with hf | hf
    · exact .inl (Nat.le_trans hf (Nat.le_add_right _ _))
    · exact .inr (.inl hf)

/-- The joint reading collides even then. -/
theorem conflict_jointly_open_list : GenuineConflict (cantonal21b .jointly) openList := by
  refine ⟨oneClubAlone, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have := h1.1 (h2 (.inr rfl))
  simp [CantonOpens, ClubsDeclare, oneClubAlone] at this

end BihLaw.Findings.Bih3000
