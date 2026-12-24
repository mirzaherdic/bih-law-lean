import BihLaw.Defects

/-!
# BIH-1694 (rejected): the request to replace an identity card whose term runs out, due 15 days before the expiry

State Zakon o ličnoj karti državljana Bosne i Hercegovine (Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08,
18/12). Examined in MH-1249.

* čl. 15 st. 1: "U okolnostima predviđenim u članu 13. tačka 1. ovog zakona, imalac lične karte dužan je da podnese
  zahtjev za zamjenu lične karte najkasnije do 15 dana prije datuma isteka važnosti sadašnje lične karte."
* čl. 13 tač. 1: "Lična karta se mora zamijeniti: 1. ako je istekao rok njenog važenja"
* čl. 15 st. 5: "Ako imalac lične karte ne podnese zahtjev za zamjenu lične karte u roku predviđenom u ovom članu,
  sadašnja lična karta prestaje da važi, izuzimajući član 15. stav 1. Ako imalac lične karte ne podnese zahtjev za
  zamjenu lične karte u skladu sa članom 15. stav 1., lična karta prestaje da važi od datuma isteka."
* čl. 17: terms of ten years (over 18), two years (15 to 18) and permanent (over 60); čl. 29 st. 3: two years for a
  displaced person.

**The reading.** The candidate read the reference to čl. 13 tač. 1 as a condition that the term *has already* run out,
so that the duty would arise only after its last day. The article itself excludes that reading. St. 5 says what follows
when the holder does not apply "u skladu sa članom 15. stav 1.": the card stops being valid *from the date of expiry*.
The omission st. 5 speaks of therefore precedes the expiry, and st. 1 speaks of the 'sadašnja' card, whose validity is
still to end. The reference names which of the six grounds the time limit belongs to (the end of the term, not a move or
damage); the duty binds the holder of a card with a limited term while that term runs, and can be met on any day from
the issue to the fifteenth day before the expiry. Every limited term is at least two years, so there always is one.

A holder who lets the day pass has missed a deadline; that is no impossible duty. What the literal reading would give is
kept as `impossible_if_already_expired`.
-/

namespace BihLaw.Findings.Bih1694

open BihLaw

/-- An identity card and its holder; days are counted from any fixed day. -/
structure Card where
  /-- the card has a term (čl. 17 st. 1 and 2, čl. 29 st. 3), not the permanent one of čl. 17 st. 3 -/
  limitedTerm : Bool
  issued : Nat
  /-- the last day of the term -/
  expiry : Nat
  today : Nat
  deriving Repr

/-- What "u okolnostima predviđenim u članu 13. tačka 1" says. -/
inductive Reading where
  /-- the ground is the end of the term; the duty runs before it (čl. 15 st. 5) -/
  | termEnds
  /-- the term has already run out -/
  | alreadyExpired
  deriving Repr, DecidableEq

/-- The shortest term the law knows, two years (čl. 17 st. 2, čl. 29 st. 3), in days. -/
def shortestTerm : Nat := 730

/-- čl. 15 st. 1 with čl. 13 tač. 1 (quoted above). Conduct: the day of the request.

Conditions encoded: a card with a limited term, of a length the law knows; on `.termEnds` the card has been issued, on
`.alreadyExpired` the expiry is past. Compliant: a request at least 15 days before the expiry, made while the duty
exists: not before the card is issued, and on `.alreadyExpired` only after the expiry. -/
def replaceInTime (r : Reading) : Norm Card Nat :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12",
        article := "čl. 15 st. 1" }
    enacted := 20020127
    scope := fun s => s.limitedTerm = true ∧ s.issued + shortestTerm ≤ s.expiry ∧ s.issued ≤ s.today ∧
      (r = .alreadyExpired → s.expiry < s.today)
    deontic := .duty fun s d => s.issued ≤ d ∧ d + 15 ≤ s.expiry ∧ (r = .alreadyExpired → s.expiry < d) }

/-- The rejection: on the reading st. 5 of the same article fixes, every holder the duty binds can meet it (at the
latest 15 days before the expiry; the proof takes that last day). -/
theorem not_defect : ¬ ImpossibleDuty (replaceInTime .termEnds) :=
  not_impossibleDuty_of_meetable (n := replaceInTime .termEnds) rfl fun s ha => by
    have h : s.issued + 730 ≤ s.expiry := ha.1.2.1
    refine ⟨s.expiry - 15, ?_, ?_, fun h => nomatch h⟩ <;> omega

/-- What the candidate rested on: were the holder bound only once the term has run out, no day would do. -/
theorem impossible_if_already_expired : ImpossibleDuty (replaceInTime .alreadyExpired) := by
  refine (impossibleDuty_iff (n := replaceInTime .alreadyExpired) rfl).2
    ⟨⟨true, 0, 3650, 3651⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, fun _ => by decide⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  have h3 := h2 rfl
  have h1' : d + 15 ≤ 3650 := h1
  have h3' : 3650 < d := h3
  omega

end BihLaw.Findings.Bih1694
