import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0960: 'ista osnovna plaća za isti čin' (čl. 4 tač. a) and the seniority increase of the basic salary (čl. 6 st. 1): compatible

Zakon o plaćama i naknadama policijskih službenika Kantona 10 (Narodne novine Hercegbosanske županije 8/22, 1/24; the
amendments applied in `corpus/`). Decided in MH-901: **no conflict** on the reading the act itself gives.

* Čl. 4: "Pri određivanju iznosa plaća i naknada za policijske službenike, poštivat će se sljedeća načela: a) ista osnovna
  plaća za isti čin policijskog službenika, b) transparentnost: … prilikom raspisivanja javnih natječaja i oglasa za
  popunjavanje radnih mjesta policijskog službenika obavezno se objavljuje podatak o pripadajućoj osnovnoj neto plaći za
  oglašena radna mjesta".
* Čl. 6 st. 1: "Osnovna plaću policijskog službenika utvrđuje se množenjem osnovice za plaću … i boda za obračun plaće s
  utvrđenim koeficijentom platnog razreda iz članka 9. Zakona i tako utvrđeni iznos uvećava se za 0,5 % za svaku započetu
  godinu staža osiguranja, s tim da ukupno povećanje ne može biti veće od 20 % ."

**What must be equal.** Čl. 6 st. 1 builds the basic salary in two steps: a product that depends on the rank alone (the
coefficients of čl. 9 stand by rank), and an increase that depends on the person's years of insurance. The act uses 'osnovna
plaća' for both the product and the sum:

* the product: čl. 4 tač. b, the neighbour of the principle, has the basic salary "za oglašena radna mjesta" published before
  anyone has applied, when no years of insurance are known; čl. 6 st. 6 sets the basic salary of an officer assigned to a
  higher post as base times coefficient, with no increase; čl. 6 st. 4 ("množenje utvrđene osnovice i pripadajućeg
  koeficijenta osnovna plaća iznosi manje od …");
* the sum: čl. 6 st. 1, and čl. 17 st. 2 ("osnovne plaće iz članka 6. ovog Zakona, bez dijela plaće po osnovu staža
  osiguranja").

In a principle about the *rank*, in the article whose next point uses the word for the amount that belongs to a post, the
basic salary is the product. On the other reading čl. 4 would forbid the seniority increase wherever two officers of a rank
differ in seniority, that is, it would leave the second step of čl. 6 st. 1, which stood in the same law from the first day
(8/22), without application. The reading that gives both provisions an effect is taken (`compatible`). `literal_genuine`
shows, for the reader, that the literal reading would collide.

**Left out of the situations**, for both provisions alike: part-time work (čl. 6 st. 5), a temporary assignment (st. 6) and
the floor of 70 % (st. 3 and 4, a minimum that is the same for all officers).
-/

namespace BihLaw.Findings.Bih0960

open BihLaw

/-- Two full-time police officers of one rank, whose salaries are set for the same month. -/
structure SameRankPair where
  /-- base times point times the coefficient of the rank's pay grade (čl. 6 st. 1, 8, 9): one amount, the rank being one -/
  product : Nat
  /-- started years of insurance of the first officer -/
  years₁ : Nat
  /-- started years of insurance of the second officer -/
  years₂ : Nat

/-- What the minister's decisions (čl. 12 st. 2, 3) set for the two. -/
structure Pay where
  /-- the amount by rank, before the increase -/
  rankPart₁ : Nat
  rankPart₂ : Nat
  /-- the amount after the increase, in thousandths of the unit of the rank part, so that nothing is rounded -/
  total₁ : Nat
  total₂ : Nat

/-- What 'osnovna plaća' means in čl. 4 tač. a. -/
inductive Reading where
  /-- the amount that belongs to the rank, as in čl. 4 tač. b and čl. 6 st. 6 (taken) -/
  | rankAmount
  /-- the amount after the seniority increase, as in čl. 6 st. 1 -/
  | withSeniority

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 8/22, 1/24", article }

/-- The increase in thousandths: 0,5 % for each started year, at most 20 % (čl. 6 st. 1). -/
def increase (years : Nat) : Nat := min (5 * years) 200

/-- Čl. 4 tač. a (quoted above). Condition: two officers of the same rank (the situation type). -/
def equalBasic (r : Reading) : Norm SameRankPair Pay :=
  { source := src "čl. 4 tač. a",
    enacted := 20220722,
    scope := fun _ => True,
    deontic := .duty fun _ p => match r with
      | .rankAmount => p.rankPart₁ = p.rankPart₂
      | .withSeniority => p.total₁ = p.total₂ }

/-- Čl. 6 st. 1 (quoted above). Condition: a police officer; both are. -/
def seniority : Norm SameRankPair Pay :=
  { source := src "čl. 6 st. 1",
    enacted := 20240131,
    scope := fun _ => True,
    deontic := .duty fun s p =>
      p.rankPart₁ = s.product ∧ p.rankPart₂ = s.product ∧
      p.total₁ = p.rankPart₁ * (1000 + increase s.years₁) ∧
      p.total₂ = p.rankPart₂ * (1000 + increase s.years₂) }

/-- The salaries as čl. 6 st. 1 computes them. -/
def computed (s : SameRankPair) : Pay :=
  { rankPart₁ := s.product, rankPart₂ := s.product,
    total₁ := s.product * (1000 + increase s.years₁), total₂ := s.product * (1000 + increase s.years₂) }

/-- **No conflict**: whatever the officers' years of insurance, the salaries of čl. 6 st. 1 rest on one basic salary for the
rank, so they honour čl. 4 tač. a as well. -/
theorem compatible (s : SameRankPair) : ¬ Collide (equalBasic .rankAmount) seniority s :=
  fun h => h.2.2 (computed s) ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict (equalBasic .rankAmount) seniority :=
  fun ⟨s, h⟩ => compatible s h.1

/-- Two officers of one rank, in the first and in the 21st started year of insurance. -/
def pair : SameRankPair := { product := 1000, years₁ := 1, years₂ := 21 }

/-- The reading not taken: were the amounts after the increase to be equal, increases of 0,5 % and 10,5 % would break the
principle, and nothing in the act would order the two provisions. -/
theorem literal_genuine : GenuineConflict (equalBasic .withSeniority) seniority := by
  refine ⟨pair, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, ?_⟩
  · intro p ⟨h, h1, h2, h3, h4⟩
    have h : p.total₁ = p.total₂ := h
    have h1 : p.rankPart₁ = 1000 := h1
    have h2 : p.rankPart₂ = 1000 := h2
    have h3 : p.total₁ = p.rankPart₁ * 1005 := h3
    have h4 : p.total₂ = p.rankPart₂ * 1105 := h4
    omega
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0960
