import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1435 (rejected): 'jednaka plaća za rad jednake vrijednosti' (čl. 3 tač. a) and the seniority increase of the basic salary (čl. 6 st. 1): compatible

Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije (Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24; the
amendments applied in `corpus/`). Decided in MH-1021: **no conflict** on the reading the act itself gives, as for BIH-1305
(Zapadnohercegovački kanton) and BIH-0960 (the police of Kanton 10).

* Čl. 3 tač. a: 'Jednaka plaća za rad jednake vrijednosti: pod radom jednake vrijednosti podrazumijeva se rad koji zahtjeva isti
  stupanj stručne spreme, istu radnu sposobnost, odgovornost, fizički i intelektualni rad, vještine, uvjete rada i rezultate rada'.
* Čl. 6 st. 1: 'Osnovna plaća se utvrđuje množenjem osnovice za plaću iz članka 5. ovog Zakona i boda za obračun plaće s utvrđenim
  koeficijentom platnog razreda i tako utvrđeni iznos uvećava se za 0,5% za svaku započetu godinu radnog staža korisnika Proračuna iz
  članka 1. ovog Zakona, a najviše do 20%.'

**What must be equal.** Čl. 3 tač. a, unlike its twins, says 'plaća' and not 'osnovna plaća', and compares the *work*: everything it
lists (qualification, ability, responsibility, effort, skills, conditions, results) belongs to the work done. Čl. 6 st. 1 builds the
salary in two steps: a product that pays the work, by post, and an increase that depends on the person's years of service. The act
keeps the two apart:
* čl. 3 tač. b, the next point, has the 'pripadajuća osnovna neto plaća' published 'za oglašena radna mjesta', before anyone has applied;
* čl. 6 st. 3 has the basic salary given by the multiplication, st. 4 states it 'prema radnom mjestu i odgovarajućem platnom razredu';
* čl. 41 st. 2: the 'početna osnovna plaća' is the 'iznos plaće bez dijela plaće na temelju radnog staža'; čl. 25 st. 2, 27 st. 3 and
  42 st. 2 also take the 'dio plaće na temelju radnog staža' out.
So the pay for the work is the product, and the principle asks that it be equal. On the other reading the principle would forbid the
increase wherever two people with work of equal value differ in seniority, and the second step of čl. 6 st. 1, enacted with it on the
same day, would have almost no application. The reading that gives both provisions an effect is taken (`compatible`). `literal_genuine`
shows, for the reader, that the literal reading would collide.

The cantonal labour law (Zakon o radu, 10/22) čl. 77 has the same definition in a rule against unequal pay on a discriminatory ground;
years of service are not named there. The proof does not use it.

**Left out of the situations**, for both provisions alike: work of equal value placed in two pay grades (a question of the grades, not of
seniority); part-time work (čl. 6 st. 5) and the floor of 70 % (čl. 6 st. 2 and 3, a
minimum that is the same for all).
-/

namespace BihLaw.Findings.Bih1435

open BihLaw

/-- Two full-time budget users who do work of equal value (čl. 3 tač. a) in the same pay grade, whose salaries are set for the same
month. -/
structure EqualWorkPair where
  /-- base times point times the coefficient of the pay grade (čl. 6 st. 1): one amount, the pay grade being one -/
  product : Nat
  /-- started years of service of the first employee -/
  years₁ : Nat
  /-- started years of service of the second employee -/
  years₂ : Nat

/-- What the decisions on pay (čl. 43 st. 2) set for the two. -/
structure Pay where
  /-- the amount by post, before the increase -/
  postPart₁ : Nat
  postPart₂ : Nat
  /-- the amount after the increase, in thousandths of the unit of the post part, so that nothing is rounded -/
  total₁ : Nat
  total₂ : Nat

/-- What 'plaća' means in čl. 3 tač. a. -/
inductive Reading where
  /-- the amount that pays the work, by post, as in čl. 3 tač. b and 41 st. 2 (taken) -/
  | postAmount
  /-- the amount after the seniority increase, as in čl. 6 st. 1 -/
  | withSeniority

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24", article }

/-- The increase in thousandths: 0,5 % for each started year, at most 20 % (čl. 6 st. 1). -/
def increase (years : Nat) : Nat := min (5 * years) 200

/-- Čl. 3 tač. a (quoted above). Condition: work of equal value (the situation type). -/
def equalPay (r : Reading) : Norm EqualWorkPair Pay :=
  { source := src "čl. 3 tač. a"
    enacted := 20220722
    scope := fun _ => True
    deontic := .duty fun _ p => match r with
      | .postAmount => p.postPart₁ = p.postPart₂
      | .withSeniority => p.total₁ = p.total₂ }

/-- Čl. 6 st. 1 (quoted above). Condition: a budget user of čl. 1; both are. -/
def seniority : Norm EqualWorkPair Pay :=
  { source := src "čl. 6 st. 1"
    enacted := 20220722
    scope := fun _ => True
    deontic := .duty fun s p =>
      p.postPart₁ = s.product ∧ p.postPart₂ = s.product ∧
      p.total₁ = p.postPart₁ * (1000 + increase s.years₁) ∧
      p.total₂ = p.postPart₂ * (1000 + increase s.years₂) }

/-- The salaries as čl. 6 st. 1 computes them. -/
def computed (s : EqualWorkPair) : Pay :=
  { postPart₁ := s.product, postPart₂ := s.product,
    total₁ := s.product * (1000 + increase s.years₁), total₂ := s.product * (1000 + increase s.years₂) }

/-- **No conflict**: whatever the years of service, the salaries of čl. 6 st. 1 rest on one amount for the work, so
they honour čl. 3 tač. a as well. -/
theorem compatible (s : EqualWorkPair) : ¬ Collide (equalPay .postAmount) seniority s :=
  fun h => h.2.2 (computed s) ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict (equalPay .postAmount) seniority :=
  fun ⟨s, h⟩ => compatible s h.1

/-- Two expert associates (coefficient 3,70) with work of equal value, in the first and in the 21st started year of service. -/
def pair : EqualWorkPair := { product := 1000, years₁ := 1, years₂ := 21 }

/-- The reading not taken: were the amounts after the increase to be equal, increases of 0,5 % and 10,5 % would break the
principle, and nothing in the act would order the two provisions. -/
theorem literal_genuine : GenuineConflict (equalPay .withSeniority) seniority := by
  refine ⟨pair, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, ?_⟩
  · intro p ⟨h, h1, h2, h3, h4⟩
    have h : p.total₁ = p.total₂ := h
    have h1 : p.postPart₁ = 1000 := h1
    have h2 : p.postPart₂ = 1000 := h2
    have h3 : p.total₁ = p.postPart₁ * 1005 := h3
    have h4 : p.total₂ = p.postPart₂ * 1105 := h4
    omega
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1435
