import BihLaw.Defeasible

/-!
# BIH-1651 (rejected): a height difference over 120 cm outdoors in Kanton 10: the lift compulsory (K10 Uredba 2/17 čl. 12 st. 1) and a ramp allowed (čl. 10 st. 5)

Examined in MH-1217. Uredba o osiguranju uvjeta i načina nesmetanog pristupa … (Narodne novine Hercegbosanske županije 2/17).
* čl. 10 st. 1: 'Rampa se koristi … za potrebe svladavanja visinske razlike do uključivo 120 cm, u unutarnjem ili vanjskom prostoru.'
* čl. 10 st. 5: 'Iznimno od stavka 1. ovoga članka, u vanjskom prostoru, kada za to postoje uvjeti, za potrebe svladavanja visinske razlike
  veće od 120 cm, može se koristiti rampa …'
* čl. 12 st. 1: 'Dizalo … obvezno se primjenjuje za svladavanje visinske razlike veće od 120 cm u unutarnjem ili vanjskom prostoru.'
* čl. 13 st. 1 and 14 st. 1: the platforms are used for a difference over 120 cm 'kada se isto ne rješava (pristupačnim) dizalom ili drugim
  elementom pristupačnosti propisanim ovom Uredbom'.

**Why rejected: čl. 10 st. 5 is the special rule.** Both govern a difference over 120 cm; st. 5 only one outdoors and where the conditions for a ramp
exist. Its conditions are strictly narrower, in the same act, so *lex specialis* settles the pair (`settled`). That its words except only st. 1 of its own
article does not change this: st. 1 is the rule that keeps a ramp to 120 cm, and an exception from it that still needed a lift for the
same difference would allow nothing that solves it. Čl. 7 st. 2 (the elements are chosen as the most favourable solution) and čl. 9 (they 'mogu se koristiti')
point the same way.

**The platforms** (čl. 13 and 14) are settled likewise (`settled_platform`): they are for the difference that is not solved by a lift or another
element, a narrower case of the differences over 120 cm. Were the lift compulsory without them, the two articles would never apply, since they start
where čl. 12 does. Čl. 39 st. 3 counts on a platform in the place of a lift.

This does not decide BIH-1643 (the federal decree): there the lift is compulsory from one storey indoors (čl. 12 st. 2) and the platform is for
any difference over 120 cm, indoors or outdoors, so the platform keeps a field of its own and the argument from its use is weaker.
-/

namespace BihLaw.Findings.Bih1651

open BihLaw

/-- A height difference at a building of the decree. -/
structure Difference where
  riseCm : Nat
  outdoor : Bool
  /-- 'kada se isto ne rješava … dizalom ili drugim elementom pristupačnosti' (čl. 13 st. 1, 14 st. 1) -/
  notSolvedOtherwise : Bool
  deriving DecidableEq, Repr

/-- The element by which it is overcome. -/
inductive Element where
  | lift
  | ramp
  | platform
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw,
    act := "Uredba o osiguranju uvjeta i načina nesmetanog pristupa, kretanja, boravka i rada osoba smanjenih tjelesnih mogućnosti i osobama smanjene pokretljivosti te uvjetima i načinu jednostavne prilagodbe građevina",
    gazette := "Narodne novine Hercegbosanske županije 2/17", article }

/-- Čl. 10 st. 5: 'kada za to postoje uvjeti'. -/
def conditionsExist : OpenTerm Difference :=
  { term := "kada za to postoje uvjeti"
    source := src "čl. 10 st. 5"
    decidedBy := "the designer and the reviewer of the design, and the body that issues the building permit"
    why := "the decree does not name the conditions" }

/-- Čl. 12 st. 1 (quoted above). Condition encoded: a difference over 120 cm, indoors or outdoors. Compliant: a lift. -/
def liftCompulsory : Norm Difference Element :=
  { source := src "čl. 12 st. 1", enacted := 20170308, scope := fun d => 120 < d.riseCm, deontic := .duty fun _ e => e = .lift }

/-- Čl. 10 st. 5 (quoted above). Conditions encoded: over 120 cm, outdoors, the conditions exist (open term). Allowed: a ramp. -/
def rampAllowed : Norm Difference Element :=
  { source := src "čl. 10 st. 5", enacted := 20170308,
    scope := fun d => 120 < d.riseCm ∧ d.outdoor = true ∧ conditionsExist.Holds d,
    deontic := .permission fun _ e => e = .ramp }

/-- Čl. 13 st. 1 and 14 st. 1 (quoted above). Conditions encoded: over 120 cm, not solved by a lift or another element. Allowed: a
platform. -/
def platformAllowed : Norm Difference Element :=
  { source := src "čl. 13 st. 1", enacted := 20170308,
    scope := fun d => 120 < d.riseCm ∧ d.notSolvedOtherwise = true,
    deontic := .permission fun _ e => e = .platform }

/-- 150 cm outdoors. -/
def outside : Difference := { riseCm := 150, outdoor := true, notSolvedOtherwise := true }

/-- 150 cm indoors, solved by a lift. -/
def inside : Difference := { riseCm := 150, outdoor := false, notSolvedOtherwise := false }

/-- The pair does collide where the conditions for a ramp exist: what removes the defect is the priority, not the texts. -/
theorem collide (h : conditionsExist.Holds outside) : Collide rampAllowed liftCompulsory outside :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, h⟩, Norm.applies_of_no_exceptions rfl (by decide : 120 < 150),
    .ramp, rfl, fun h => Element.noConfusion h⟩

/-- Čl. 10 st. 5 prevails as the special rule. -/
theorem settled : Settled rampAllowed liftCompulsory :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, inside, (by decide : 120 < 150), fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict rampAllowed liftCompulsory :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The platforms prevail over čl. 12 st. 1 in their case too. -/
theorem settled_platform : Settled platformAllowed liftCompulsory :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, inside, (by decide : 120 < 150), fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_platform : ¬ GenuineConflict platformAllowed liftCompulsory :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_platform) h

end BihLaw.Findings.Bih1651
