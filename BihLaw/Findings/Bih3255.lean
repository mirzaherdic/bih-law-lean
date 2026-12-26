import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3255 (rejected): an act of the Assembly of Kanton 10 declared a matter of vital national interest: a majority of the deputies (Constitution of the canton čl. 28) and a majority in every club of the constituent peoples (FBiH Constitution čl. V.7b)

Decided in MH-2261: the general majority rule leaves room for the federal condition.

Ustav Hercegbosanske županije:
* čl. 27: two thirds for the Constitution, the transfer of powers and the dismissal of the župan
* čl. 28: 'Ostale odluke iz svog djelokruga Skupština donosi natpolovičnom većinom glasova zastupnika u Skupštini.'

Ustav Federacije Bosne i Hercegovine, čl. V.7b:
* st. 1: 'U slučaju da dvotrećinska većina jednog od klubova konstitutivnih naroda u skupštini kantona odluči da se neki zakon, propis ili akt
  odnosi na vitalni nacionalni interes, za usvajanje takvog zakona, propisa ili akta, potrebna je većina glasova unutar svakog kluba …'
* st. 2: 'Ako se većina iz stava 1. ovog člana ne može postići, pitanje se prosljeđuje Ustavnom sudu Federacije …'
* st. 4: 'Ako Sud odluči da se radi o vitalnom interesu, zakon, propis ili akt se smatra neusvojenim …'
* st. 5: 'U slučaju da Ustavni sud odluči da se ne radi o vitalnom interesu, zakon, propis ili akt se smatra usvojenim/usvaja se prostom
  većinom glasova.'

Why čl. 28 leaves room (an inference from the texts, no clause):
* It answers one question, how many of all deputies must vote for a decision, and 'ostale' sets it off from čl. 27 only. It does not say that
  nothing else can be asked of an act.
* Čl. V.7b does not replace that majority but adds to it: st. 5 falls back on 'prosta većina', which chapter V itself fixes for no law. The federal
  mechanism presupposes a cantonal rule like čl. 28.
* The Constitution of the Posavina canton has čl. 28 in the same words beside its own čl. 54c, which repeats čl. V.7b, without either naming the
  other: there the two stand together as a rule and a further condition.
* Čl. V.4 asks for a reading in accord with the federal Constitution where the words allow one.
What is left is a gap: this Constitution has no clubs and no such procedure. The federal one then applies directly; silence is no collision.

Read as saying that the majority is always enough, čl. 28 would collide (`genuine_if_majority_suffices`).
-/

namespace BihLaw.Findings.Bih3255

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- An act on which the Assembly of 25 deputies (čl. 19) has voted. -/
structure Act where
  /-- One of the matters of čl. 27. -/
  needsTwoThirds : Bool
  /-- Deputies who voted for it. -/
  inFavour : Nat
  /-- Two thirds of one people's club declared it a matter of vital interest. -/
  declared : Bool
  /-- Every club represented has a majority for it. -/
  everyClubAgrees : Bool
  /-- The Constitutional Court, asked under st. 2, found no vital interest. -/
  courtFoundNoInterest : Bool
  deriving Repr, DecidableEq

/-- 'Natpolovična većina glasova zastupnika u Skupštini'. -/
def Act.Majority (a : Act) : Prop := 25 < 2 * a.inFavour

/-- Whether the act counts as adopted. -/
inductive Outcome where
  | adopted
  | notAdopted
  deriving Repr, DecidableEq

/-- Čl. 28 (quoted above). Condition encoded: not a matter of čl. 27. Compliant: no decision without the majority of the deputies. -/
def ordinaryMajority : Norm Act Outcome :=
  { source := cantonal "čl. 28"
    scope := fun a => a.needsTwoThirds = false
    deontic := .duty fun a c => c = .adopted → a.Majority }

/-- Čl. V.7b st. 1, 2, 4, 5 (quoted above). Condition encoded: a club has declared a vital interest. Compliant: adopted exactly when the act has
the ordinary majority and either every club agrees or the Court found no vital interest. -/
def vitalInterest : Norm Act Outcome :=
  { source := federal "čl. V.7b st. 1"
    scope := fun a => a.declared = true
    deontic := .duty fun a c => c = .adopted ↔ a.Majority ∧ (a.everyClubAgrees = true ∨ a.courtFoundNoInterest = true) }

/-- Whatever meets the federal rule also meets čl. 28. -/
theorem federal_meets_both (a : Act) (c : Outcome) (h : c = .adopted ↔ a.Majority ∧ (a.everyClubAgrees = true ∨ a.courtFoundNoInterest = true)) :
    c = .adopted → a.Majority :=
  fun hc => (h.1 hc).1

/-- The two never collide. -/
theorem no_collision (a : Act) : ¬ Collide ordinaryMajority vitalInterest a := by
  intro ⟨_, _, hc⟩
  by_cases h : a.Majority ∧ (a.everyClubAgrees = true ∨ a.courtFoundNoInterest = true)
  · exact hc .adopted ⟨fun _ => h.1, ⟨fun _ => h, fun _ => rfl⟩⟩
  · exact hc .notAdopted ⟨fun e => (nomatch e), ⟨fun e => (nomatch e), fun e => absurd e h⟩⟩

theorem not_genuine : ¬ GenuineConflict ordinaryMajority vitalInterest :=
  fun ⟨a, h, _⟩ => no_collision a h

/-- The reading not taken: the majority is always enough, so the act is adopted exactly when it has it. -/
def majoritySuffices : Norm Act Outcome :=
  { ordinaryMajority with deontic := .duty fun a c => c = .adopted ↔ a.Majority }

/-- 15 of 25 deputies vote for an act that a club declared a matter of vital interest and voted against; the Court has not found otherwise. -/
def blocked : Act :=
  { needsTwoThirds := false, inFavour := 15, declared := true, everyClubAgrees := false, courtFoundNoInterest := false }

/-- Control: on that reading the pair would be a genuine conflict. -/
theorem genuine_if_majority_suffices : GenuineConflict majoritySuffices vitalInterest :=
  ⟨blocked, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => by
      have hm : blocked.Majority := by unfold Act.Majority blocked; decide
      rcases (h2.1 (h1.2 hm)).2 with h | h <;> exact nomatch h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3255
