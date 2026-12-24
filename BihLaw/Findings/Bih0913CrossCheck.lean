import BihLaw.Patterns.Numeric

/-!
# BIH-0913, cross-check (MH-1174)

Second formalization, written without reading `BihLaw.Findings.Bih0913` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1174 and the text in
`corpus/canton-hercegovacko-neretvanski/zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona/`.

**The text** (čl. 92, 'Prava u slučaju viška policijskih službenika').

* St. 1: "U slučaju otpusta zbog viška policijskih službenika u skladu sa odredbama ovog Zakona, otpušteni policijski službenik
  ima pravo na otpremninu koja odgovara iznosu neto plaće koju je primao u vrijeme kada je proglašen viškom, obračunate za
  razdoblje od šest mjeseci."
* St. 2: "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9 mjesečnih neto plaća."
* St. 3: "Otpremnina iz stavka 1. ovog članka iznosi 12 mjesečnih neto plaća za policijske službenike koji imaju najmanje 15
  godina radnog staža."
* Čl. 68 st. 5: the police body dismisses an officer declared surplus when neither a transfer nor early retirement is possible.

**Reading.** '10-15 godina' is a range that names 15 as its last value, so it takes 15 in; 'najmanje 15' takes it in beyond
doubt. St. 2 does not repeat the condition of dismissal as surplus, but the article's heading and st. 1 give it, and st. 2 only
changes the amount; the condition is encoded in both norms. A reader could cure the overlap by taking 15 out of st. 2, but no
word of st. 2 does so.

**The amount is fixed**, not a minimum: 'u iznosu od 9', 'iznosi 12'. (If st. 2 were only a floor, twelve would meet both; the
article writes no 'najmanje' before either amount, though it does so before the years in st. 3.)

**What was looked for and not found.** No clause of the law gives the more favourable of two of its own provisions. Čl. 97 brings
in the federal Labour Act only where this law does not provide otherwise, and that Act's rule of the most favourable right chooses
between a law, a collective agreement, a rulebook and a contract, not between two paragraphs of one article.

**Unit.** Length of service is counted in full months; fifteen years are 180.
-/

namespace BihLaw.Findings.Bih0913CrossCheck

open BihLaw BihLaw.Patterns

structure Situation where
  /-- a police officer employed in the canton's police administration (čl. 2 st. 1 and 2) -/
  officer : Bool
  /-- dismissed because of surplus under čl. 68 st. 5 -/
  dismissedAsSurplus : Bool
  /-- 'radni staž', in full months -/
  service : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25"
    article }

/-- Who gets a severance under čl. 92. -/
def Entitled (s : Situation) : Prop := s.officer = true ∧ s.dismissedAsSurplus = true

/-- Čl. 92 st. 2: '10-15 godina radnog staža', nine net monthly salaries. -/
def nineSalaries : ClassRule Situation .month .count where
  source := src "čl. 92 st. 2"
  enacted := 20071122
  conditions := Entitled
  measure s := ⟨s.service⟩
  band := { lower := .atLeast ⟨120⟩, upper := .atMost ⟨180⟩ }
  outcome := ⟨9⟩

/-- Čl. 92 st. 3: 'najmanje 15 godina radnog staža', twelve net monthly salaries. -/
def twelveSalaries : ClassRule Situation .month .count where
  source := src "čl. 92 st. 3"
  enacted := 20071122
  conditions := Entitled
  measure s := ⟨s.service⟩
  band := { lower := .atLeast ⟨180⟩ }
  outcome := ⟨12⟩

/-- An officer declared surplus and dismissed with exactly fifteen years (180 months) of service has '10-15' years, so nine
salaries, and 'najmanje 15', so twelve. The two classes cross (twelve years are only in st. 2, twenty only in st. 3), both are
of one article and no clause orders them. -/
theorem conflict : GenuineConflict nineSalaries.toNorm twelveSalaries.toNorm :=
  genuine_of_one_act (s := ⟨true, true, 180⟩) (t₁ := ⟨true, true, 144⟩) (t₂ := ⟨true, true, 240⟩)
    (ClassRule.collide
      (ClassRule.applies_of ⟨rfl, rfl⟩ (by decide) (fun _ he => by cases he))
      (ClassRule.applies_of ⟨rfl, rfl⟩ (by decide) (fun _ he => by cases he))
      (by decide))
    rfl
    ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0913CrossCheck
