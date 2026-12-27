import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3507: a person against whom proceedings for war crimes have been started, not convicted: cannot be elected to a public office in Zeničko-dobojski kanton (Ustav ZDK čl. 99) vs has the right to be elected (Izborni zakon BiH čl. 1.4 st. 1; Ustav Federacije BiH čl. V.5 st. 5)

Formalized in MH-2426.

* Ustav Zeničko-dobojskog kantona čl. 99: 'Na javne dužnosti u Kantonu ne mogu se birati osobe osuđene za ratne zločine ili one protiv kojih je pokrenut
  sudski postupak zbog ratnih zločina, odnosno za djela koja ih čine moralno nepodobnim za vršenje tih dužnosti.'
* Izborni zakon Bosne i Hercegovine čl. 1.4 st. 1: 'Svaki državljanin Bosne i Hercegovine sa navršenih osamnaest (18) godina života ima pravo da glasa i da
  bude biran (u daljnjem tekstu: biračko pravo), u skladu s odredbama ovog zakona.' St. 2: he or she must be on the Central Voters' Register.
  Its own bars for war crimes: čl. 1.6 st. 1, 1.7 and 1.7a (whoever is serving a sentence, or did not obey an order to appear before the court) and čl. 1.7b
  (whoever was convicted). Čl. 1.8 st. 1: holders of certain posts must resign first.
* Ustav Federacije Bosne i Hercegovine čl. V.5 st. 5: 'Svaki birač može biti biran za kantonalnog poslanika.' Čl. IX.4 st. 3 bars whoever serves a sentence of
  the Tribunal in The Hague, or was indicted by it and does not appear.

Text of the cantonal Constitution: no official consolidated text; the Assembly's own web copy of the text of 1995 with the amendments of the gazette
applied in the corpus.

**What čl. 99 covers** (`Reading`).
* `standing`, taken: every election to a public office in the canton, at any time. It names no period and no body in transition, unlike čl. 90 to 98,
  which speak of 'prijelazni period' or of the first sessions. That it stands in the last chapter, with the transitional provisions, decides nothing: the
  chapter also has standing rules (čl. 100), and the federal Constitution has its own standing bar for war crimes in its last chapter too (čl. IX.4 st. 3).
  The canton's Constitution uses 'birati' for the election by the voters (čl. 28, 29, 30, 74, 80) and 'dužnosti' for the work of a deputy (čl. 36).
* `transitionOnly`: only until the first Assembly met. Then nothing collides today (`no_conflict_if_transitional`).
* `officesOfBodies`: only offices that the canton's own bodies fill. The state law gives a right to stand at the voters' elections, so nothing collides
  (`no_conflict_if_bodies_only`).

Modelling choices.
* **The right of čl. 1.4 st. 1 is a permission with the law's own limits only**: 'u skladu s odredbama ovog zakona'. A bar of a canton is none of them. Each of
  the law's bars is an `Exception`.
* A person convicted is barred by both texts: nothing collides (`no_collision_if_convicted`). The conflict is about the person only accused.
* 'Odnosno za djela koja ih čine moralno nepodobnim' is a further ground of čl. 99, a judgment; the witness does not need it, so it is left out.
* The proceedings are before a court and running (an indictment confirmed); when exactly they are 'pokrenut' does not matter to the witness.
* Within the canton's Constitution čl. 30 st. 1 ('Svaki birač može biti biran za poslanika') gives way to čl. 99, the narrower rule of the same act.
* Two legal orders, neither text yields. Čl. 28 ('u skladu sa Ustavom Federacije i Zakonom') speaks of how the voters elect the deputies.
-/

namespace BihLaw.Findings.Bih3507

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution,
    act := "Ustav Zeničko-dobojskog kantona",
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04 (amandmani i ispravka)",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22, 80/22",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- A person who stands for, or is to be chosen for, a public office in the canton. -/
structure Candidate where
  citizen : Bool
  age : Nat
  /-- On the Central Voters' Register (čl. 1.4 st. 2). -/
  registered : Bool
  /-- The office is that of a deputy of the Assembly, filled by the voters; otherwise one that a body of the canton fills. -/
  deputyByVoters : Bool
  /-- The choice falls in the canton's transitional period, before the first Assembly met. -/
  inTransition : Bool
  /-- Court proceedings for war crimes were started against the person. -/
  proceedingsStarted : Bool
  /-- Convicted of war crimes by a court. -/
  convicted : Bool
  /-- Serving a sentence of a court named in čl. 1.6, 1.7 or 1.7a. -/
  servingSentence : Bool
  /-- Did not obey an order to appear before such a court. -/
  disobeyedOrder : Bool
  /-- Holds a post of čl. 1.8 st. 1 and has not resigned or acted as its law asks. -/
  incompatiblePost : Bool
  deriving Repr, DecidableEq

inductive Reading where
  | standing
  | transitionOnly
  | officesOfBodies
  deriving Repr, DecidableEq

/-- The choices čl. 99 covers on each reading. -/
def Covered : Reading → Candidate → Prop
  | .standing, _ => True
  | .transitionOnly, s => s.inTransition = true
  | .officesOfBodies, s => s.deputyByVoters = false

/-- Ustav ZDK čl. 99 (quoted above). Conditions encoded: a choice the article covers; the person was convicted of war crimes or proceedings for them were
started. Conduct: whether the person is elected. Compliant: not elected. -/
def barred (r : Reading) : Norm Candidate Bool :=
  { source := cantonal "čl. 99"
    scope := fun s => Covered r s ∧ (s.convicted = true ∨ s.proceedingsStarted = true)
    deontic := .duty fun _ elected => elected = false }

/-- Izborni zakon čl. 1.4 st. 1, 2 (quoted above). Conditions encoded: a citizen of at least 18 on the register, at an election by the voters after the
transitional period (the law is of 2001). Its own bars are exceptions. Allowed: to be elected. -/
def rightToBeElected : Norm Candidate Bool :=
  { source := election "čl. 1.4 st. 1"
    scope := fun s => s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.deputyByVoters = true ∧ s.inTransition = false
    exceptions :=
      [{ source := election "čl. 1.6 st. 1, 1.7, 1.7a", holds := fun s => s.servingSentence = true ∨ s.disobeyedOrder = true },
       { source := election "čl. 1.7b", holds := fun s => s.convicted = true },
       { source := election "čl. 1.8 st. 1", holds := fun s => s.incompatiblePost = true }]
    deontic := .permission fun _ elected => elected = true }

/-- Ustav FBiH čl. V.5 st. 5 (quoted above). Condition encoded: a voter (citizen of age, on the register) and the office of a deputy, filled by the voters.
Čl. IX.4 st. 3 is an exception, here with every court and not only the Tribunal, which can only remove cases. Čl. V.4 is `outranks`. -/
def everyVoter : Norm Candidate Bool :=
  { source := federal "čl. V.5 st. 5"
    scope := fun s => s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.deputyByVoters = true
    exceptions := [{ source := federal "čl. IX.4 st. 3", holds := fun s => s.servingSentence = true ∨ s.disobeyedOrder = true }]
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a voter of forty, on trial for a war crime before a court in Bosnia and Herzegovina, who comes to every hearing and is not convicted, stands
for the Assembly of the canton. -/
def accused : Candidate :=
  { citizen := true, age := 40, registered := true, deputyByVoters := true, inTransition := false, proceedingsStarted := true, convicted := false,
    servingSentence := false, disobeyedOrder := false, incompatiblePost := false }

theorem right_applies : rightToBeElected.applies accused := by
  refine ⟨⟨rfl, by decide, rfl, rfl, rfl⟩, ?_⟩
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
theorem conflict : GenuineConflict rightToBeElected (barred .standing) :=
  ⟨accused, ⟨right_applies, Norm.applies_of_no_exceptions rfl ⟨trivial, .inr rfl⟩, true, rfl, fun h => nomatch (show true = false from h)⟩,
    unsettled_of_order_ne (by simp [rightToBeElected, barred, election, cantonal]) (fun h => h) (fun h => h)⟩

/-- So does the Constitution of the Federation, with which the canton's must conform (čl. V.4). -/
theorem conflict_federal : GenuineConflict everyVoter (barred .standing) :=
  ⟨accused, ⟨voter_applies, Norm.applies_of_no_exceptions rfl ⟨trivial, .inr rfl⟩, true, rfl, fun h => nomatch (show true = false from h)⟩,
    unsettled_of_order_ne (by simp [everyVoter, barred, federal, cantonal]) (fun h => h) (fun h => h)⟩

/-- Control: a person convicted has no right to be elected under the state law either. -/
theorem no_collision_if_convicted (r : Reading) (s : Candidate) (h : s.convicted = true) : ¬ Collide rightToBeElected (barred r) s :=
  not_collide_of_defeated_left ⟨_, .tail _ (.head _), h⟩

/-- Control: if čl. 99 ended with the transitional period, nothing collides. -/
theorem no_conflict_if_transitional : ¬ GenuineConflict rightToBeElected (barred .transitionOnly) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.inTransition = false := ha.1.2.2.2.2
  have h2 : s.inTransition = true := hb.1.1
  rw [h1] at h2
  exact nomatch h2

/-- Control: if čl. 99 reached only offices that the canton's bodies fill, nothing collides. -/
theorem no_conflict_if_bodies_only : ¬ GenuineConflict rightToBeElected (barred .officesOfBodies) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.deputyByVoters = true := ha.1.2.2.2.1
  have h2 : s.deputyByVoters = false := hb.1.1
  rw [h1] at h2
  exact nomatch h2

end BihLaw.Findings.Bih3507
