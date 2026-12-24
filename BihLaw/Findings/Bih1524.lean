import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1524 (rejected): 'ista temeljna plaća' for the same post (čl. 4 tač. a) and the seniority increase of the basic salary (čl. 6 st. 1, 7 st. 2): compatible

Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (Narodne novine Županije Posavske 9/23, 2/25). Decided in MH-1058:
**no conflict** on the reading the act itself gives, as for its twins BIH-1305 (Zapadnohercegovački kanton) and BIH-0960 (Kanton 10).

* Čl. 4 tač. a: 'ista plaća za isto radno mjesto: prema ovom načelu zaposlenici u tijelu državne službe koji obavljaju poslove istog radnog
  mjesta odnosno iste ili slične poslove imaju pravo na istu temeljnu plaću po vrsti i stupnju stručne spreme'.
* Čl. 6 st. 1: 'Temeljnu plaću zaposlenika određuje osnovica iz članka 8. ovog Zakona pomnožena sa koeficijentom platnog razreda i iznos
  uvećanja ostvaren na temelju radnog staža iz članka 7. (2) ovog Zakona.'
* Čl. 7 st. 2: the salary of these persons 'povećava se za 0,50 % za svaku započetu godinu mirovinskog staža, s tim da ukupno povećanje ne može
  biti veće od 20 %'.

**What must be equal.** Čl. 6 st. 1 names two parts: a product that depends on the post alone, and an increase that depends on the person's
years of service. The act uses 'temeljna plaća' for both the product and the sum.

* The product: čl. 4 tač. b, the next point of the same article, has the 'pripadajuća temeljna neto plaća' published for an advertised post
  before anyone has applied; čl. 6 st. 4 states the basic salary 'prema radnom mjestu i odgovarajućem platnom razredu'.
* The sum: čl. 6 st. 1; čl. 25 st. 2 and 26 st. 2 ('temeljnu plaću bez dijela plaće na temelju radnog staža', '… mirovinskog staža').

Čl. 4 tač. a is headed 'ista plaća za isto radno mjesto' and measures the salary 'po vrsti i stupnju stručne spreme': by post and
qualification. On the other reading it would forbid the increase wherever two employees on one post differ in seniority, and the increase of
čl. 6 st. 1 and 7 st. 2, enacted with it on the same day, would have almost no application. The reading that gives the provisions an effect is
taken (`compatible`). `literal_genuine` shows, for the reader, that the literal reading would collide: čl. 6 st. 1 says in so many words that
the increase is a part of the basic salary, more plainly than the texts of the twins do.

**Left out of the situations**, for both provisions alike: part-time work (čl. 6 st. 5) and the floor of 60 % (čl. 6 st. 2 and 3, a minimum
that is the same for all).
-/

namespace BihLaw.Findings.Bih1524

open BihLaw

/-- Two full-time employees of a civil service body on the same post with the same qualification, whose salaries are set for the same
month. -/
structure SamePostPair where
  /-- the base times the coefficient of the pay grade (čl. 6 st. 1): one amount, the post being one -/
  product : Nat
  /-- started years of service of the first employee -/
  years₁ : Nat
  /-- started years of service of the second employee -/
  years₂ : Nat

/-- What the decisions on pay (čl. 24 st. 2) set for the two. -/
structure Pay where
  /-- the amount by post, before the increase -/
  postPart₁ : Nat
  postPart₂ : Nat
  /-- the amount after the increase, in thousandths of the unit of the post part, so that nothing is rounded -/
  total₁ : Nat
  total₂ : Nat

/-- What 'temeljna plaća' means in čl. 4 tač. a. -/
inductive Reading where
  /-- the amount that belongs to the post, as in čl. 4 tač. b (taken) -/
  | postAmount
  /-- the amount with the seniority increase, as in čl. 6 st. 1 -/
  | withSeniority

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article }

/-- The increase in thousandths: 0,50 % for each started year, at most 20 % (čl. 7 st. 2). -/
def increase (years : Nat) : Nat := min (5 * years) 200

/-- Čl. 4 tač. a (quoted above). Conditions: the same post and the same kind and level of qualification (the situation type). -/
def equalBasic (r : Reading) : Norm SamePostPair Pay :=
  { source := src "čl. 4 tač. a"
    enacted := 20230722
    scope := fun _ => True
    deontic := .duty fun _ p => match r with
      | .postAmount => p.postPart₁ = p.postPart₂
      | .withSeniority => p.total₁ = p.total₂ }

/-- Čl. 6 st. 1 with čl. 7 st. 2 (quoted above). Condition: civil servants or employees; both are. -/
def seniority : Norm SamePostPair Pay :=
  { source := src "čl. 6 st. 1, čl. 7 st. 2"
    enacted := 20230722
    scope := fun _ => True
    deontic := .duty fun s p =>
      p.postPart₁ = s.product ∧ p.postPart₂ = s.product ∧
      p.total₁ = p.postPart₁ * (1000 + increase s.years₁) ∧
      p.total₂ = p.postPart₂ * (1000 + increase s.years₂) }

/-- The salaries as čl. 6 st. 1 computes them. -/
def computed (s : SamePostPair) : Pay :=
  { postPart₁ := s.product, postPart₂ := s.product,
    total₁ := s.product * (1000 + increase s.years₁), total₂ := s.product * (1000 + increase s.years₂) }

/-- **No conflict**: whatever the years of service, the salaries of čl. 6 st. 1 rest on one basic salary for the post, so they honour
čl. 4 tač. a as well. -/
theorem compatible (s : SamePostPair) : ¬ Collide (equalBasic .postAmount) seniority s :=
  fun h => h.2.2 (computed s) ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict (equalBasic .postAmount) seniority :=
  fun ⟨s, h⟩ => compatible s h.1

/-- Two employees on one post, in the first and in the 21st started year of service. -/
def pair : SamePostPair := { product := 1000, years₁ := 1, years₂ := 21 }

/-- The reading not taken: were the amounts after the increase to be equal, increases of 0,5 % and 10,5 % would break the principle, and
nothing in the act would order the provisions. -/
theorem literal_genuine : GenuineConflict (equalBasic .withSeniority) seniority := by
  refine ⟨pair, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, ?_⟩
  · intro p ⟨h, h1, h2, h3, h4⟩
    have h : p.total₁ = p.total₂ := h
    have h1 : p.postPart₁ = 1000 := h1
    have h2 : p.postPart₂ = 1000 := h2
    have h3 : p.total₁ = p.postPart₁ * 1005 := h3
    have h4 : p.total₂ = p.postPart₂ * 1105 := h4
    omega
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1524
