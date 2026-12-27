import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3504 (rejected): one deputy chair alone claims a vital interest in the Assembly of Zeničko-dobojski kanton (Ustav ZDK čl. 38a st. 2 vs Ustav Federacije BiH čl. V.7a tač. 2, 4)

Decided in MH-2426; compare BIH-3020 (Srednjobosanski kanton, rejected).

Ustav Zeničko-dobojskog kantona, čl. 38a:
* st. 2: 'Ako predsjedavajući Skupštine Kantona ili jedan od zamjenika predsjedavajućeg Skupštine **tvrde** da neki zakon, drugi propis ili akt spada u
  listu vitalnih interesa utvrđenih u stavu 1. ovog člana, za prihvatanje tog zakona, drugog propisa ili akta potrebna je većina glasova unutar svakog od
  klubova poslanika konstitutivnih naroda zastupljenih u Skupštini Kantona.'
* st. 4: 'Ako predsjedavajući Skupštine Kantona ili jedan od zamjenika predsjedavajućeg **tvrdi** da zakon, propis ili akt spada u listu vitalnih interesa,
  dvotrećinska većina odgovarajućeg kluba poslanika … može proglasiti da je riječ o pitanju sa liste vitalnih nacionalnih interesa.'
* čl. 38b st. 1: once two thirds of a club decide so, a majority in each club is needed.

Ustav Federacije BiH čl. V.7a tač. 2: 'Ako više od jednog predsjedavajućeg ili zamjenika predsjedavajućeg … tvrde …, za usvajanje takvog zakona potrebna je:
- većina glasova unutar svakog od klubova'. Tač. 4: 'Ako samo jedan predsjedavajući ili zamjenik predsjedavajućeg tvrdi …, dvotrećinska većina odgovarajućeg
kluba … može proglasiti …'. Čl. V.7b st. 1: as čl. 38b st. 1. Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.'

Text of the cantonal Constitution: no official consolidated text; the Assembly's own web copy of the text of 1995 with the amendments of the gazette
applied in the corpus.

**Čl. 38a st. 2 has two readings** (`Reading`).
* `severalClaim`, taken: the chair and the deputies claim it, more than one of the three. St. 2 and 4 name the same persons and differ in the verb:
  the plural 'tvrde' in st. 2, the singular 'tvrdi' in st. 4. So st. 4 is the claim of one alone and st. 2 the claim of more, the division of tač. 2 and 4
  of čl. V.7a, whose sentences čl. 38a takes over.
* `oneIsEnough`: any one of the three, as 'ili jedan od' says when read alone. The claim of one then already asks a majority in every club, and the
  declaration by two thirds of a club that st. 4 allows on the same claim changes nothing (`paragraph4_idle`).
The words alone do not exclude the second reading: 'ili' is not 'i', and a plural verb may follow it. The choice is an inference from the whole of
čl. 38a and from čl. V.4; `conflict_if_one_is_enough` shows what the other reading gives.
-/

namespace BihLaw.Findings.Bih3504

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

/-- Who claims the interest, and whether two thirds of a people's club declared the question a listed one (st. 4 and čl. 38b st. 1; tač. 4 and
čl. V.7b st. 1). -/
structure Claim where
  chair : Bool
  firstDeputy : Bool
  secondDeputy : Bool
  clubDeclares : Bool
  deriving Repr, DecidableEq

/-- How many of the three claim it. -/
def Claim.count (s : Claim) : Nat := s.chair.toNat + s.firstDeputy.toNat + s.secondDeputy.toNat

inductive Reading where
  | severalClaim
  | oneIsEnough
  deriving Repr, DecidableEq

/-- The claim of čl. 38a st. 2 on each reading. -/
def cantonOpens : Reading → Claim → Prop
  | .severalClaim, s => 1 < s.count
  | .oneIsEnough, s => 0 < s.count

/-- Which majority decides on the act. -/
inductive Vote where
  | byClubs
  | ordinary
  deriving Repr, DecidableEq

/-- Ustav ZDK čl. 38a st. 2, 4 with čl. 38b st. 1 (quoted above). Conditions encoded: none, every claim. Compliant: a majority in each club exactly when
the claim is one of st. 2 or a club declared the question by two thirds. -/
def cantonal38a (r : Reading) : Norm Claim Vote :=
  { source := cantonal "čl. 38a st. 2"
    scope := fun _ => True
    deontic := .duty fun s c => c = .byClubs ↔ (cantonOpens r s ∨ s.clubDeclares = true) }

/-- Ustav FBiH čl. V.7a tač. 2, 4 with čl. V.7b st. 1 (quoted above). Conditions encoded: none, every claim. Compliant: a majority in each club exactly
when more than one of the three claims the interest or a club declared the question by two thirds. That nothing more is asked otherwise is an inference
from tač. 2 and 4. Čl. V.4 is `outranks`. -/
def federal7a : Norm Claim Vote :=
  { source := federal "čl. V.7a tač. 2, 4"
    scope := fun _ => True
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun s c => c = .byClubs ↔ (1 < s.count ∨ s.clubDeclares = true) }

/-- On the reading taken the two texts ask the same, so nothing collides: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict (cantonal38a .severalClaim) federal7a := by
  rintro ⟨s, ⟨_, _, hc⟩, _⟩
  by_cases h : 1 < s.count ∨ s.clubDeclares = true
  · exact hc .byClubs ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩
  · exact hc .ordinary ⟨⟨fun e => (nomatch e), fun e => absurd e h⟩, ⟨fun e => (nomatch e), fun e => absurd e h⟩⟩

/-- Were one claim enough for st. 2, the declaration st. 4 allows on such a claim would never change the vote. -/
theorem paragraph4_idle (s : Claim) (h : 0 < s.count) :
    (cantonOpens .oneIsEnough s ∨ s.clubDeclares = true) ↔ cantonOpens .oneIsEnough s :=
  ⟨fun _ => h, .inl⟩

/-- On the reading taken it does: with one claim the club's declaration decides. -/
theorem paragraph4_used (s : Claim) (h : s.count = 1) :
    (cantonOpens .severalClaim s ∨ s.clubDeclares = true) ↔ s.clubDeclares = true := by
  constructor
  · rintro (h1 | h1)
    · have h2 : 1 < s.count := h1
      omega
    · exact h1
  · exact .inr

/-- One deputy claims the interest, nobody else does, and no club declares it. -/
def oneDeputy : Claim := { chair := false, firstDeputy := true, secondDeputy := false, clubDeclares := false }

/-- Control: if one claim were enough, the claim of one deputy would collide. -/
theorem conflict_if_one_is_enough : GenuineConflict (cantonal38a .oneIsEnough) federal7a := by
  refine ⟨oneDeputy, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by simp [cantonal38a, federal7a, cantonal, federal]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have hc : c = .byClubs := h1.2 (.inl (by show 0 < oneDeputy.count; decide))
  rcases h2.1 hc with h | h
  · exact absurd h (by decide)
  · exact absurd h (by decide)

end BihLaw.Findings.Bih3504
