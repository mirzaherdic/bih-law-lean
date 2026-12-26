import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3020 (rejected): two deputy chairs, without the chair, claim a vital interest in the Assembly of Srednjobosanski kanton (Ustav SBK čl. 38 st. 2 vs Ustav Federacije BiH čl. V.7a tač. 2)

Formalized in MH-2101.

* Ustav Srednjobosanskog kantona čl. 38 st. 2: 'Ako predsjedavajući Skupštine Kantona i zamjenik predsjedavajućeg Skupštine Kantona, odnosno zamjenici
  predsjedavajućeg Skupštine Kantona tvrde da prijedlog zakona, drugog propisa ili akta spada u listu vitalnih nacionalnih interesa …, za prihvaćanje
  toga zakona, drugog propisa ili akta potrebna je prosta većina glasova unutar svakog od klubova konstitutivnih naroda zastupljenih u Skupštini
  Kantona.'
* St. 4: 'Ako predsjedavajući Skupštine Kantona ili jedan od zamjenika predsjedavajućeg Skupštine Kantona tvrdi …, dvotrećinska većina glasova
  odgovarajućeg kluba … može proglasiti da je riječ o pitanju s liste vitalnih nacionalnih interesa.'
* Ustav Federacije BiH čl. V.7a tač. 2: 'Ako više od jednog predsjedavajućeg ili zamjenika predsjedavajućeg zakonodavnog organa kantona tvrde da neki
  zakon spada u listu vitalnih interesa …, za usvajanje takvog zakona potrebna je: - većina glasova unutar svakog od klubova konstitutivnih naroda …'
  Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.'

**'Odnosno zamjenici' has three readings** (`Reading`).
* `ownCase`, taken: the chair and a deputy, or the deputies. St. 2 then covers every claim by more than one of the three, and st. 4 the claim of one alone
  ('ili jedan od zamjenika'): the two paragraphs divide the cases as tač. 2 and tač. 4 of čl. V.7a do, which Amendment XXIX of 2003 carried over.
* `anyDeputyWithChair`: the chair, with a deputy or with the deputies. The chair and one deputy being enough, 'odnosno zamjenici' would add nothing.
* `everyDeputyWithChair`: the chair with the deputy, if there is one, with both, if there are two. Two of three claims would then never do, and st. 4,
  written for one, would have to take them in.
The last two leave two deputies without the rule the federal text orders, against čl. V.4. The words alone do not exclude them (the Croatian edition has
no comma: 'i zamjenik predsjedatelja Sabora Kantona odnosno zamjenici predsjedatelja'), so the choice is an inference from the system of čl. 38.

Vote by clubs through a club's own declaration (st. 4, čl. V.7a tač. 4) is the same in both texts and left out.
-/

namespace BihLaw.Findings.Bih3020

/-- Who claims the interest; both deputy chairs are in office (čl. 32 st. 2, 5). No club has declared it. -/
structure Claim where
  chair : Bool
  firstDeputy : Bool
  secondDeputy : Bool
  deriving Repr, DecidableEq

inductive Reading where
  | ownCase
  | anyDeputyWithChair
  | everyDeputyWithChair
  deriving Repr, DecidableEq

/-- The claim of čl. 38 st. 2 on each reading. -/
def cantonOpens : Reading → Claim → Bool
  | .ownCase, s => (s.chair && (s.firstDeputy || s.secondDeputy)) || (s.firstDeputy && s.secondDeputy)
  | .anyDeputyWithChair, s => s.chair && (s.firstDeputy || s.secondDeputy)
  | .everyDeputyWithChair, s => s.chair && s.firstDeputy && s.secondDeputy

/-- 'Više od jednog predsjedavajućeg ili zamjenika predsjedavajućeg'. -/
def federalOpens (s : Claim) : Bool :=
  decide (1 < s.chair.toNat + s.firstDeputy.toNat + s.secondDeputy.toNat)

/-- Which majority decides on the act. -/
inductive Vote where
  | byClubs
  | ordinary
  deriving Repr, DecidableEq

/-- Ustav SBK čl. 38 st. 2 with čl. 37 (quoted above; čl. 37: the ordinary majority 'ukoliko nije drugačije utvrđeno'). Conditions encoded: none, every
claim. Compliant: a majority in each club exactly when the claim is one of st. 2. -/
def cantonal (r : Reading) : Norm Claim Vote :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .constitution,
        act := "Ustav Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
        article := "čl. 38 st. 2" }
    scope := fun _ => True
    deontic := .duty fun s c => c = .byClubs ↔ cantonOpens r s = true }

/-- Ustav FBiH čl. V.7a tač. 2 (quoted above). Conditions encoded: none, every claim. Compliant: a majority in each club exactly when more than one of
the three claims the interest. Čl. V.4 is `outranks`. -/
def federal : Norm Claim Vote :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution,
        act := "Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
        article := "čl. V.7a tač. 2" }
    scope := fun _ => True
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun s c => c = .byClubs ↔ federalOpens s = true }

/-- On the reading taken the two texts open the vote by clubs in the same cases. -/
theorem same_cases (s : Claim) : cantonOpens .ownCase s = federalOpens s := by
  obtain ⟨a, b, c⟩ := s
  cases a <;> cases b <;> cases c <;> rfl

/-- So nothing collides: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict (cantonal .ownCase) federal := by
  rintro ⟨s, ⟨_, _, hc⟩, _⟩
  by_cases h : federalOpens s = true
  · exact hc .byClubs ⟨⟨fun _ => (same_cases s).trans h, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩
  · exact hc .ordinary ⟨⟨fun e => (nomatch e), fun e => absurd ((same_cases s).symm.trans e) h⟩, ⟨fun e => (nomatch e), fun e => absurd e h⟩⟩

/-- Both deputies claim the interest, the chair does not. -/
def deputiesAlone : Claim := { chair := false, firstDeputy := true, secondDeputy := true }

/-- Control: on either of the other readings the two deputies' claim collides. -/
theorem conflict_on_other_readings (r : Reading) (h : r ≠ .ownCase) : GenuineConflict (cantonal r) federal := by
  have hr : cantonOpens r deputiesAlone = false := by cases r <;> first | exact absurd rfl h | rfl
  refine ⟨deputiesAlone, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by simp [cantonal, federal]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h3 := h1.1 (h2.2 rfl)
  rw [hr] at h3
  cases h3

end BihLaw.Findings.Bih3020
