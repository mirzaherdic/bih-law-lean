import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2278: a budget under arbitration and under review at once, executed (FBiH 49/06 čl. 19 st. 4) and not executed (čl. 20 st. 2)

Formalized in MH-1704; narrowed there to the review of an unlawful decision (čl. 20).

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09):
* čl. 13 st. 2 alineja 2, 18 st. 1: the council adopts the budget; čl. 15 st. 1 alineja 5: the mayor executes it; čl. 18 st. 4: 'Budžet stupa
  na snagu nakon objavljivanja …'
* čl. 19 st. 1: 'Ukoliko načelnik/ca, vijeće ili jedna trećina vijećnika smatraju da usvojeni budžet u određenoj poziciji može ugroziti
  funkcioniranje jedinice lokalne samouprave, mogu u roku od sedam dana tražiti arbitražu.' St. 4: 'Do donošenja arbitražne odluke budžet se
  izvršava.'
* čl. 20 st. 1: 'Vijeće, odnosno, načelnik/ca može u roku od tri dana nakon donošenja odluke zatražiti da vijeće, odnosno načelnik/ca preispita
  odluku ili akt koji smatra neustavnim ili nezakonitim.' St. 2: '… nadležni organ dužan je preispitati svoju odluku, odnosno akt u roku od 30
  dana i obavijestiti vijeće, odnosno načelnika o svojoj odluci do kada se taj akt neće izvršiti.'
* čl. 21 st. 1: the same request for a decision 'koji smatra štetnim po jednicu lokalne samouprave, a čije izvršenje može proizvesti nepopravljivu
  štetu'; st. 2: 'Organ koji je donio odluku preispitat će je nakon 15 dana do kada se ona ne primjenjuje.'

**Čl. 20: no special rule.** Čl. 19 st. 4 needs a request for arbitration, čl. 20 st. 2 a request for review; neither lies within the other
(`crossing`). The remedies differ too: the arbitral body judges whether a position endangers the unit, not whether the budget is lawful, so
čl. 19 does not stand in for čl. 20.

**Čl. 21: left out.** Its conditions cross those of čl. 19 st. 4 as well (`collide_harm`). But čl. 19 is the act's own remedy for a budget held
to be harmful, as čl. 21 is for any harmful decision, and can be read as taking the budget out of čl. 21 (`no_conflict_harm_if_special`). The
finding does not rest on it.

**The other reading of čl. 19 st. 4**: it says only that the arbitration does not stop the budget, and a review may (`no_collision_if_not_suspensive`).
The sentence is not so limited ('budžet se izvršava'), and čl. 20 has no exception for the budget.
-/

namespace BihLaw.Findings.Bih2278

open BihLaw

/-- Why the review was asked for. -/
inductive Ground where
  /-- 'neustavnim ili nezakonitim' (čl. 20) -/
  | unlawful
  /-- 'štetnim … nepopravljivu štetu' (čl. 21) -/
  | harmful
  deriving Repr, DecidableEq

/-- A decision of the council on some day. The grounds are what the asking organ holds ('smatra'), not what is true. -/
structure Decision where
  isBudget : Bool
  /-- čl. 18 st. 4 -/
  published : Bool
  /-- days from the adoption to the request for arbitration (čl. 19 st. 1), if one was made -/
  arbitrationAsked : Option Nat
  arbitralDecision : Bool
  /-- days from the adoption to the mayor's request for a review, and its ground, if one was made -/
  reviewAsked : Option (Nat × Ground)
  /-- the council has reviewed the decision and informed the mayor -/
  reviewed : Bool
  deriving Repr

inductive Conduct where
  | executes
  | stopsForReview
  | stopsForArbitration
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- Čl. 19 st. 4 (quoted above). Conditions: an adopted and published budget, arbitration asked for within seven days, no arbitral decision. -/
def executeBudget : Norm Decision Conduct :=
  { source := src "čl. 19 st. 4"
    enacted := 20060907
    scope := fun d => d.isBudget = true ∧ d.published = true ∧ (∃ n, d.arbitrationAsked = some n ∧ n ≤ 7) ∧ d.arbitralDecision = false
    deontic := .duty fun _ c => c = .executes }

/-- Čl. 20 st. 2 with st. 1 (quoted above). Conditions: any decision, a review asked for within three days because it is held to be
unconstitutional or unlawful, and not yet done. -/
def barUnlawful : Norm Decision Conduct :=
  { source := src "čl. 20 st. 2"
    enacted := 20060907
    scope := fun d => (∃ n, d.reviewAsked = some (n, .unlawful) ∧ n ≤ 3) ∧ d.reviewed = false
    deontic := .duty fun _ c => c ≠ .executes }

/-- Čl. 21 st. 2 with st. 1 (quoted above): the same for a decision held to be harmful. -/
def barHarmful : Norm Decision Conduct :=
  { barUnlawful with
    source := src "čl. 21 st. 2"
    scope := fun d => (∃ n, d.reviewAsked = some (n, .harmful) ∧ n ≤ 3) ∧ d.reviewed = false }

/-- The witness: the budget is adopted and published on 10 February. On 12 February the mayor asks for a review, holding one appropriation to
be unlawful; on 14 February a third of the councillors ask for arbitration on another position. On 20 February neither has ended. -/
def budget : Decision :=
  { isBudget := true, published := true, arbitrationAsked := some 4, arbitralDecision := false,
    reviewAsked := some (2, .unlawful), reviewed := false }

theorem collide : Collide executeBudget barUnlawful budget :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨4, rfl, by decide⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨2, rfl, by decide⟩, rfl⟩, fun _ h => h.2 h.1⟩

/-- A budget under arbitration alone falls only under čl. 19 st. 4, another decision under review only under čl. 20 st. 2. -/
theorem crossing : ¬ MoreSpecific executeBudget barUnlawful ∧ ¬ MoreSpecific barUnlawful executeBudget :=
  ⟨not_moreSpecific_of (t := { budget with reviewAsked := none }) ⟨rfl, rfl, ⟨4, rfl, by decide⟩, rfl⟩
      (fun h => by obtain ⟨⟨_, h, _⟩, _⟩ := h; cases h),
    not_moreSpecific_of (t := { budget with isBudget := false }) ⟨⟨2, rfl, by decide⟩, rfl⟩ (fun h => by cases h.1)⟩

/-- On 20 February the mayor must execute the budget (čl. 19 st. 4) and must not (čl. 20 st. 2). One act, crossing conditions, no clause on
priority. -/
theorem conflict : GenuineConflict executeBudget barUnlawful :=
  ⟨budget, collide, unsettled_within_act_of_incomparable rfl crossing.1 crossing.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Read literally, čl. 21 st. 2 collides in the same way. -/
theorem collide_harm : Collide executeBudget barHarmful { budget with reviewAsked := some (2, .harmful) } := by
  exact ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨4, rfl, by decide⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨2, rfl, by decide⟩, rfl⟩, fun _ h => h.2 h.1⟩

/-- Čl. 21 if čl. 19 is the special remedy for a harmful budget. -/
def barHarmfulNotBudget : Norm Decision Conduct :=
  { barHarmful with exceptions := [{ source := src "čl. 19", holds := fun d => d.isBudget = true }] }

theorem no_conflict_harm_if_special : ¬ GenuineConflict executeBudget barHarmfulNotBudget := by
  intro ⟨_, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, hg.1.1.1.1⟩) hg

/-- The reading not taken: čl. 19 st. 4 says only that the arbitration itself does not stop the budget. -/
def notStoppedByArbitration : Norm Decision Conduct :=
  { executeBudget with deontic := .duty fun _ c => c ≠ .stopsForArbitration }

theorem no_collision_if_not_suspensive (d : Decision) : ¬ Collide notStoppedByArbitration barUnlawful d :=
  fun h => h.2.2 .stopsForReview ⟨(fun e => by cases e), (fun e => by cases e)⟩

end BihLaw.Findings.Bih2278
