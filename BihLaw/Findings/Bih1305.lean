import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1305 (rejected): 'ista osnovna plaća' for the same post (čl. 3 tač. a) and the seniority increase of the basic salary (čl. 6 st. 1): compatible

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke
14/26). Decided in MH-990: **no conflict** on the reading the act itself gives, as for its Kanton 10 twin BIH-0960.

* Čl. 3 tač. a: 'Jednaka plaća za isto radno mjesto: … zaposleni … koji obavljaju poslove istog radnog mjesta, odnosno iste
  ili slične poslove imaju pravu na istu osnovnu plaću po vrsti i stupnju stručne spreme'.
* Čl. 6 st. 1: 'Osnovna plaća utvrđuje se množenjem osnovice za plaću iz članka 5. ovoga Zakona i boda za obračun plaće s
  utvrđenim koeficijentom platnog razreda i tako utvrđeni iznos uvećava se za 0,5% za svaku započetu godinu radnog staža
  korisnika proračuna iz članka 1. ovoga Zakona, a najviše do 20%.'

**What must be equal.** Čl. 6 st. 1 builds the basic salary in two steps: a product that depends on the post alone, and an
increase that depends on the person's years of service. The act uses 'osnovna plaća' for both.

* The product: čl. 3 tač. b, the next point of the same article, has the 'pripadajuća osnovna neto plaća' published 'za
  oglašena radna mjesta', before anyone has applied; čl. 6 st. 3 has the basic salary given 'množenjem utvrđene osnovice i
  boda … i pripadajućeg koeficijenta'; čl. 6 st. 4 states it 'prema radnom mjestu i odgovarajućem platnom razredu'; čl. 40
  st. 1 speaks of the 'osnovne plaće radnog mjesta', a post that may be vacant.
* The sum: čl. 6 st. 1; čl. 26 st. 2 and 27 st. 3 ('osnovnu plaću bez dijela plaće na temelju radnog staža'); čl. 43 st. 2.
  Čl. 42 calls the amount without seniority the 'početna osnovna plaća'.

Čl. 3 tač. a is headed 'Jednaka plaća za isto radno mjesto' and measures the salary 'po vrsti i stupnju stručne spreme':
by post and qualification, both of which fix the product. On the other reading it would forbid the increase wherever two
employees on one post differ in seniority, and the second step of čl. 6 st. 1, enacted with it on the same day, would have
almost no application. The reading that gives both provisions an effect is taken (`compatible`). `literal_genuine` shows, for
the reader, that the literal reading would collide.

**Left out of the situations**, for both provisions alike: part-time work (čl. 6 st. 5) and the floor of 70 % (čl. 6 st. 2
and 3, a minimum that is the same for all).
-/

namespace BihLaw.Findings.Bih1305

open BihLaw

/-- Two full-time employees of cantonal bodies or schools on the same post with the same qualification, whose salaries are
set for the same month. -/
structure SamePostPair where
  /-- base times point times the coefficient of the pay grade (čl. 6 st. 1): one amount, the post being one -/
  product : Nat
  /-- started years of service of the first employee -/
  years₁ : Nat
  /-- started years of service of the second employee -/
  years₂ : Nat

/-- What the decisions on pay (čl. 44 st. 2, 50 st. 2) set for the two. -/
structure Pay where
  /-- the amount by post, before the increase -/
  postPart₁ : Nat
  postPart₂ : Nat
  /-- the amount after the increase, in thousandths of the unit of the post part, so that nothing is rounded -/
  total₁ : Nat
  total₂ : Nat

/-- What 'osnovna plaća' means in čl. 3 tač. a. -/
inductive Reading where
  /-- the amount that belongs to the post, as in čl. 3 tač. b and 40 st. 1 (taken) -/
  | postAmount
  /-- the amount after the seniority increase, as in čl. 6 st. 1 -/
  | withSeniority

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- The increase in thousandths: 0,5 % for each started year, at most 20 % (čl. 6 st. 1). -/
def increase (years : Nat) : Nat := min (5 * years) 200

/-- Čl. 3 tač. a (quoted above). Conditions: the same post and the same kind and level of qualification (the situation
type). -/
def equalBasic (r : Reading) : Norm SamePostPair Pay :=
  { source := src "čl. 3 tač. a"
    enacted := 20260618
    scope := fun _ => True
    deontic := .duty fun _ p => match r with
      | .postAmount => p.postPart₁ = p.postPart₂
      | .withSeniority => p.total₁ = p.total₂ }

/-- Čl. 6 st. 1 (quoted above). Condition: a budget user of čl. 1; both are. -/
def seniority : Norm SamePostPair Pay :=
  { source := src "čl. 6 st. 1"
    enacted := 20260618
    scope := fun _ => True
    deontic := .duty fun s p =>
      p.postPart₁ = s.product ∧ p.postPart₂ = s.product ∧
      p.total₁ = p.postPart₁ * (1000 + increase s.years₁) ∧
      p.total₂ = p.postPart₂ * (1000 + increase s.years₂) }

/-- The salaries as čl. 6 st. 1 computes them. -/
def computed (s : SamePostPair) : Pay :=
  { postPart₁ := s.product, postPart₂ := s.product,
    total₁ := s.product * (1000 + increase s.years₁), total₂ := s.product * (1000 + increase s.years₂) }

/-- **No conflict**: whatever the years of service, the salaries of čl. 6 st. 1 rest on one basic salary for the post, so
they honour čl. 3 tač. a as well. -/
theorem compatible (s : SamePostPair) : ¬ Collide (equalBasic .postAmount) seniority s :=
  fun h => h.2.2 (computed s) ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict (equalBasic .postAmount) seniority :=
  fun ⟨s, h⟩ => compatible s h.1

/-- Two employees on one post, in the first and in the 21st started year of service. -/
def pair : SamePostPair := { product := 1000, years₁ := 1, years₂ := 21 }

/-- The reading not taken: were the amounts after the increase to be equal, increases of 0,5 % and 10,5 % would break the
principle, and nothing in the act would order the two provisions. -/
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

end BihLaw.Findings.Bih1305
