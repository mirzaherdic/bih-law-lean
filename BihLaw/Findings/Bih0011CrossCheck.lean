import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0011, cross-check (MH-267)

Second formalization, written without reading `BihLaw.Findings.Bih0011` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
3/00 … 48/11 (prečišćeni tekst), 21/18, 23/19; the Assembly's unofficial consolidated text).

* čl. 247: "Ništavim se oglašava rješenje: … 4) na koje stranka nije naknadno izričito ili prećutno
  pristala;". The other three ZUPs in the corpus limit this ground to a decision issued without the
  party's request (state ZUP: "koje je donio organ bez prethodnog zahtjeva stranke (član 120.), a na
  koje stranka nije naknadno izričito ili prećutno pristala"; FBiH and RS alike). The Brčko text has
  only the second half, so read as written every decision the party has not later accepted is null,
  including one issued on the party's own request.
* čl. 248 st. 3: "Rješenje oglašava ništavim organ koji ga je donio ili Apelaciona komisija." (st. 1:
  "u svako doba … po službenoj dužnosti ili po predlogu stranke"). In an appeal, čl. 222 st. 1 says the
  same as a plain command: "Ako Apelaciona komisija utvrdi da je u prvostepenom postupku učinjena
  nepravilnost koja čini rješenje ništavim (član 247 ovog zakona), proglasiće takvo rješenje ništavim".
* čl. 221 st. 1: "Apelaciona komisija će odbiti žalbu kad utvrdi da je postupak koji je rješenju
  prethodio pravilno sproveden i da je rješenje pravilno i na zakonu zasnovano, a žalba neosnovana."

A party applies for something, the first-instance body refuses by a decision that is correct and
lawful, and the party appeals. The appeal is admissible but unfounded. The party has, by appealing,
not accepted the decision. čl. 221 st. 1 requires the Appeals Commission to dismiss the appeal (the
decision stands); čl. 247 tač. 4 with čl. 248 st. 3 requires it to declare the same decision null.
The two outcomes exclude each other (`conflict`).

**Reading of "pravilno i na zakonu zasnovano".** `decisionLawful` means the decision is correct and
lawful under every rule that governs its content and the procedure leading to it, and has none of the
nullity grounds of čl. 247 tač. 1-3 and 5, i.e. lawful apart from tač. 4. Tač. 4 is not a defect of
the decision or of its procedure but the party's later attitude to it. Read the other way (a decision
null under tač. 4 is never "na zakonu zasnovano"), the two articles never govern one case, but then
čl. 221 st. 1 could never apply to an appeal by the party the decision concerns, since an appealing
party has not accepted the decision: the same defect, shown as an article left without its core case
instead of as a collision.
-/

namespace BihLaw.Findings.Bih0011CrossCheck

open BihLaw

/-- An appeal against a first-instance decision that the Appeals Commission (Apelaciona komisija)
has taken up for decision (čl. 220 st. 2: it did not dismiss it as inadmissible, untimely or lodged
by an unauthorised person), in an administrative matter under this act (čl. 1, 1a).

* `issuedOnRequest`: the decision was issued on the party's request (not a condition of either
  article; it marks the case the other ZUPs exclude from the nullity ground).
* `procedureCorrect`: "postupak koji je rješenju prethodio pravilno sproveden".
* `decisionLawful`: "rješenje pravilno i na zakonu zasnovano", read as in the module doc (lawful
  apart from čl. 247 tač. 4).
* `appealUnfounded`: "žalba neosnovana".
* `partyAcceptedLater`: the party has later expressly or tacitly accepted the decision ("naknadno
  izričito ili prećutno pristala"). -/
structure Appeal where
  issuedOnRequest : Bool
  procedureCorrect : Bool
  decisionLawful : Bool
  appealUnfounded : Bool
  partyAcceptedLater : Bool
  deriving Repr, DecidableEq

/-- What the Appeals Commission does with the decision appealed (čl. 220 st. 3, čl. 222). -/
inductive Outcome where
  | dismissAppeal
  | annul
  | modify
  | declareNull
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 221 st. 1: "Apelaciona komisija će odbiti žalbu kad utvrdi da je postupak koji je rješenju
prethodio pravilno sproveden i da je rješenje pravilno i na zakonu zasnovano, a žalba neosnovana."
Conditions encoded: the procedure was correct, the decision correct and lawful, the appeal unfounded
(an appeal the Commission decides on the merits is the situation type). -/
def DismissScope (a : Appeal) : Prop :=
  a.procedureCorrect = true ∧ a.decisionLawful = true ∧ a.appealUnfounded = true

def dismiss : Norm Appeal Outcome :=
  { source := src "čl. 221 st. 1", scope := DismissScope,
    deontic := .duty fun _ o => o = .dismissAppeal }

/-- čl. 247 tač. 4 with čl. 248 st. 3: "Ništavim se oglašava rješenje: … 4) na koje stranka nije
naknadno izričito ili prećutno pristala;" and "Rješenje oglašava ništavim organ koji ga je donio ili
Apelaciona komisija." The only condition of tač. 4: the party has not later, expressly or tacitly,
accepted the decision. In an appeal čl. 222 st. 1 makes declaring it null the Commission's duty
("proglasiće takvo rješenje ništavim"). -/
def NullScope (a : Appeal) : Prop :=
  a.partyAcceptedLater = false

def declareNull : Norm Appeal Outcome :=
  { source := src "čl. 247 tač. 4, čl. 248 st. 3", scope := NullScope,
    deontic := .duty fun _ o => o = .declareNull }

/-- The witness: the party applied, was refused by a correct and lawful decision after a correct
procedure, and appealed; the appeal is unfounded; the party has not accepted the decision. -/
def witness : Appeal :=
  { issuedOnRequest := true, procedureCorrect := true, decisionLawful := true,
    appealUnfounded := true, partyAcceptedLater := false }

/-- An appeal where only čl. 221 st. 1 applies (the party accepted the decision after appealing, so
tač. 4 does not hold), and one where only tač. 4 applies (the decision was unlawful). -/
def onlyDismiss : Appeal := { witness with partyAcceptedLater := true }
def onlyNull : Appeal := { witness with decisionLawful := false }

/-- Neither article's conditions contain the other's, so *lex specialis* orders neither; both are in
one act (no *lex posterior*) and neither has a clause on priority. -/
theorem unsettled : ¬ Settled dismiss declareNull ∧ ¬ Settled declareNull dismiss := by
  constructor
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis =>
      have h : onlyDismiss.partyAcceptedLater = false := hp.2.2.1 onlyDismiss ⟨rfl, rfl, rfl⟩
      exact absurd h (by decide)
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => rcases hp with h | ⟨h, _⟩ <;> exact h
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis =>
      have h : DismissScope onlyNull := hp.2.2.1 onlyNull rfl
      exact absurd h.2.1 (by decide)
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => rcases hp with h | ⟨h, _⟩ <;> exact h

/-- In the witness both articles govern: čl. 221 st. 1 requires the appeal to be dismissed and the
decision to stand, čl. 247 tač. 4 with čl. 248 st. 3 (and čl. 222 st. 1) requires the decision to be
declared null. No outcome is both, and no priority rule settles it. -/
theorem conflict : GenuineConflict dismiss declareNull :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun o h => by
        have h₁ : o = .dismissAppeal := h.1
        have h₂ : o = .declareNull := h.2
        rw [h₁] at h₂
        cases h₂⟩,
    unsettled⟩

end BihLaw.Findings.Bih0011CrossCheck
