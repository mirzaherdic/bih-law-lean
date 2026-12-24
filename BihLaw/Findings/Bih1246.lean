import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1246 (rejected): No appeal for those who took part in a school's competition an education inspector annuls in Kanton 10 (Zakon o prosvjetnoj inspekciji čl. 28 st. 2) vs a party's right of appeal (FBiH Zakon o upravnom postupku čl. 11 st. 1)

Formalized in MH-964. Cantonal law ("INS"): Narodne novine Hercegbosanske županije 9/14 with 10/26 (in force 26 August 2026) applied.
Federal laws: Zakon o upravnom postupku ("ZUP", Službene novine Federacije BiH 2/98, 48/99, 61/22) and Zakon o upravnim sporovima ("ZUS",
9/05).

* INS čl. 28 st. 2: 'Osobe koje su sudjelovale u natječajnom postupku nemaju pravo žalbe, a poništenje natječaja ne smatra se mjerom kojom
  se odlučuje o njihovim pravima ili obvezama niti zabranom rada!' The annulment: čl. 15 st. 1 tač. c.
* ZUP čl. 11 st. 1: 'Protiv rješenja donesenog u prvom stupnju stranka ima pravo žalbe. Samo zakonom može se propisati da u pojedinim
  upravnim stvarima žalba nije dopuštena, i to ako se na drugi način osigura zaštita prava i zakonitosti.'

**Why there is no collision.** The second sentence of ZUP čl. 11 st. 1 is an exception to the first, with two conditions.
1. *A law excludes the appeal.* INS is one: the right of appeal against decisions of cantonal bodies under cantonal laws 'uređuje se
   zakonom kantona' (ZUP čl. 222 st. 2), and the annulment is a measure of INS itself. ZUP čl. 2, which leaves departures from the ZUP to
   federal laws, is therefore not in play: the ZUP itself hands this question to the canton.
2. *Rights are protected otherwise.* Federal law does so directly. ZUP čl. 222 st. 6: 'Ako protiv prvostepenih rješenja iz ovog člana žalba
   nije dopuštena, neposredno se može pokrenuti upravni spor kod nadležnog suda.' ZUS čl. 9 st. 2: the dispute lies 'i protiv
   prvostepenog upravnog akta, ako zakonom nije dopuštena žalba na taj akt'. ZUS čl. 2 st. 1 gives it to whoever 'smatra da mu je upravnim
   aktom povrijeđeno neko pravo ili neposredni lični interes zasnovan na zakonu', those who took part in the procedure included. That INS
   names no other protection does not matter: čl. 11 does not ask that the excluding law itself provide it.

So a participant whose right is at stake has the court, and one whose right is not has nothing left to protect (`protected_`,
`compatible`). A participant who is no party (ZUP čl. 48) has no appeal under the ZUP to begin with (`apart_if_no_party`).

**The reading not taken** (`Standing.closedByCanton`): the cantonal sentence that the annulment decides on nobody's rights binds the court
too, so that ZUS čl. 2 gives no action. Then nothing protects a selected candidate and the pair collides (`collide_if_court_closed`). But who
may sue is settled by the federal ZUS, which asks for the claimant's right or interest, not for what a cantonal law calls the measure; the
sentence stands in the article on appeals and says nothing on the court.

Left aside: ZUP čl. 222 st. 3, by which an appeal 'može isključiti samo iz naročito opravdanih razloga', speaks to the one who writes the law
and leaves its reasons to that legislator ('treba voditi računa'); it gives the Ministry no duty towards a single appeal. The
constitutional right to an effective remedy was not compared.
-/

namespace BihLaw.Findings.Bih1246

/-- Who may bring the administrative dispute after INS čl. 28 st. 2. -/
inductive Standing where
  | federal
  | closedByCanton
  deriving DecidableEq, Repr

/-- A person who lodges an appeal with the Ministry against an education inspector's decision. -/
structure Appellant where
  /-- The decision annuls a school's competition (INS čl. 15 st. 1 tač. c). -/
  annulsCompetition : Bool
  /-- The person took part in the competition ('sudjelovale u natječajnom postupku'). -/
  tookPart : Bool
  /-- The person is a party (ZUP čl. 48). -/
  party : Bool
  /-- The decision touches the person's right or direct legal interest (ZUS čl. 2 st. 1). -/
  rightAtStake : Bool
  deriving Repr

/-- What the Ministry does with the appeal. -/
inductive Handling where
  | decidesOnMerits
  | rejectsAsInadmissible
  deriving DecidableEq, Repr

/-- INS čl. 28 st. 2 excludes the person's appeal. -/
def Excluded (p : Appellant) : Prop := p.annulsCompetition = true ∧ p.tookPart = true

/-- ZUP čl. 222 st. 6 with ZUS čl. 2 st. 1 and 9 st. 2: the court is open at once to one whose right is at stake and whose appeal a law
excludes; on the reading not taken the cantonal sentence closes it. -/
def CourtOpen (r : Standing) (p : Appellant) : Prop := Excluded p ∧ p.rightAtStake = true ∧ r = .federal

/-- 'ako se na drugi način osigura zaštita prava': a right that is at stake can be defended before the court. -/
def ProtectedOtherwise (r : Standing) (p : Appellant) : Prop := p.rightAtStake = true → CourtOpen r p

def insSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Hercegbosanske županije 9/14, 10/26", article := "čl. 28 st. 2" }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 11 st. 1" }

/-- INS čl. 28 st. 2 (quoted above). Conditions: the decision annuls a competition and the appellant took part in it. Compliant: the
Ministry rejects the appeal as inadmissible. -/
def noAppeal : Norm Appellant Handling :=
  { source := insSource
    scope := Excluded
    deontic := .duty fun _ h => h = .rejectsAsInadmissible }

/-- ZUP čl. 11 st. 1, second sentence (quoted above). -/
def excludedByLaw (r : Standing) : Exception Appellant :=
  { source := zupSource
    holds := fun p => Excluded p ∧ ProtectedOtherwise r p }

/-- ZUP čl. 11 st. 1, first sentence (quoted above). Condition: the appellant is a party. Compliant: the Ministry decides the appeal. -/
def partyMayAppeal (r : Standing) : Norm Appellant Handling :=
  { source := zupSource
    scope := fun p => p.party = true
    exceptions := [excludedByLaw r]
    deontic := .duty fun _ h => h = .decidesOnMerits }

/-- Whoever INS shuts out of the appeal has the protection ZUP čl. 11 st. 1 asks for. -/
theorem protected_ (p : Appellant) (h : Excluded p) : ProtectedOtherwise .federal p :=
  fun hr => ⟨h, hr, rfl⟩

/-- Wherever INS excludes the appeal, the ZUP's own exception holds: nothing collides. -/
theorem compatible (p : Appellant) : ¬ Collide noAppeal (partyMayAppeal .federal) p := fun h =>
  not_collide_of_defeated_right ⟨excludedByLaw .federal, List.mem_cons_self .., h.1.1, protected_ p h.1.1⟩ h

theorem not_genuine : ¬ GenuineConflict noAppeal (partyMayAppeal .federal) :=
  fun ⟨p, h⟩ => compatible p h.1

/-- One who is no party has no appeal under the ZUP, on either reading. -/
theorem apart_if_no_party (r : Standing) (p : Appellant) (h : p.party = false) :
    ¬ Collide noAppeal (partyMayAppeal r) p :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1)

/-- A teacher selected in a competition in Livno that the inspector annuls. -/
def selected : Appellant := { annulsCompetition := true, tookPart := true, party := true, rightAtStake := true }

/-- The reading not taken: with the court closed too, the selected teacher's appeal must be both decided and rejected. -/
theorem collide_if_court_closed : Collide noAppeal (partyMayAppeal .closedByCanton) selected := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, ?_⟩, fun _ ⟨h1, h2⟩ => Handling.noConfusion (h1.symm.trans h2)⟩
  intro e he hh
  have he' : e = excludedByLaw .closedByCanton := by simpa [partyMayAppeal] using he
  subst he'
  exact Standing.noConfusion (hh.2 rfl).2.2

end BihLaw.Findings.Bih1246
