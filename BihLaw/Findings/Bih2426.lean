import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2426: retirement severance of a Posavski police officer: three salaries (Uredba čl. 16 st. 1) vs five (KU čl. 48 st. 1)

Formalized in MH-1834. The sources and the priority of the decree over the agreement written here are also used by BIH-2425, 2427 and 2428.

Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske (Narodne novine Županije Posavske 11/14, 7/15, 8/15, 16/19, 4/22, 8/23;
"decree"; the amendments applied in `corpus/`, no official consolidation), čl. 16 st. 1: 'Policijski službenik ima pravo na otpremninu prilikom odlaska u
mirovinu u iznosu od tri njegove plaće isplaćene u prethodna tri mjeseca ili tri prosječne mjesečne plaće isplaćene u Federaciji prema posljednjem
objavljenom podatku federalnog Zavoda za statistiku, ako je to za njega povoljnije.'

Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske (Narodne novine Županije Posavske 7/25; "KU"):
* čl. 48 st. 1: 'Prilikom odlaska u mirovinu uposleniku pripada pravo na otpremninu u visini njegovih pet ostvarenih prosječnih neto plaća isplaćenih u
  prethodnih pet mjeseci, ili u visini pet prosječnih plaća isplaćenih u Federaciji …, ukoliko je to za uposlenika povoljnije.'
* čl. 2 st. 1: 'Općim aktom Ministarstva ili drugim pravnim propisima ne mogu se utvrditi manja prava policijskih službenika … od prava utvrđenih ovim
  Ugovorom.' St. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno Zakonom o radu ili drugim propisima koji definiraju radno-pravne odnose, ugovorom
  ili drugim pojedinačnim aktima, primjenjuje se za uposlenike najpovoljnije pravo.'
* čl. 78: in force on signing (30. 5. 2025), applied from 1. 6. 2025; čl. 74: for 36 months.

Zakon o policijskim službenicima Županije Posavske (Narodne novine Županije Posavske 17/25, in force 28. 12. 2025; "law"): čl. 101 st. 1 tač. g gives
officers 'otpremnina'; čl. 102: 'Vlada podzakonskim aktom iz članka 93. Stavak (5) ovog Zakona utvrđuje i kriterije, uvjete i iznose naknada iz Odjeljka C.
Poglavlja VI. ovog Zakona.' Čl. 139 st. 1 ended only the bylaws contrary to the law; no new bylaw is in the issues up to 15/26.

**Decree or agreement, decided once for BIH-2425 to 2429.**
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1, applied to officers by čl. 104 of the law). The
  sentence puts it below 'drugi propisi' in the same words that put it below a law (`docs/method/conflicts.md`, "A collective agreement against a law").
  `Rank` has one level for both, so the priority is given as the decree norm's `outranks`. It is an inference from that sentence: the agreement is not issued
  under the decree.
* KU čl. 2 stands in the lower act and cannot lift that sentence. It is encoded as `overrides`; with *lex posterior* it points to the agreement, *lex
  superior* to the decree, so nothing settles the pair.
* The other reading: the Government itself signed the later agreement, and a more favourable right is still 'in accordance' with a decree that does not
  forbid it. Then the two are equal and the pair is settled for the agreement (`settled_if_equal`).

Modelling choices.
* 'Plaća isplaćena' is what was paid out, so net, as KU says in words. One federal average is used for both texts.
* 'U iznosu od' is an exact amount. Read as a minimum, nothing collides (`no_collision_if_minimum`).
* 'Otpremnina' in čl. 101 is read as also covering retirement: the decree, to which čl. 102 sends, regulates both kinds under that name.
-/

namespace BihLaw.Findings.Bih2426

open BihLaw BihLaw.Patterns

def decreeAct : String := "Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske"

def agreementAct : String := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske"

def decreeSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw, act := decreeAct,
    gazette := "Narodne novine Županije Posavske 11/14, 7/15, 8/15, 16/19, 4/22, 8/23", article }

def agreementSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Posavske 7/25", article }

/-- A norm of the decree: in force 1. 1. 2015 (čl. 21), above the agreement by FBiH Zakon o radu čl. 141 st. 1 ('u skladu sa zakonom i drugim propisima'). -/
def decreeNorm {S C : Type} (article : String) (scope : S → Prop) (deontic : Deontic S C) : Norm S C :=
  { source := decreeSrc article, enacted := 20150101, scope := scope, outranks := fun src => src.act = agreementAct, deontic := deontic }

/-- A norm of the agreement: in force 30. 5. 2025 (čl. 78), with its clause for the most favourable right (čl. 2) against the decree. -/
def agreementNorm {S C : Type} (article : String) (scope : S → Prop) (deontic : Deontic S C) : Norm S C :=
  { source := agreementSrc article, enacted := 20250530, scope := scope, overrides := fun src => src.act = decreeAct, deontic := deontic }

/-- The decree norm on the reading not taken: no priority over the agreement. -/
def equalRank {S C : Type} (d : Norm S C) : Norm S C := { d with outranks := fun _ => False }

section Shared

variable {S C : Type} {x y : String} {p q : S → Prop} {d e : Deontic S C}

/-- Unless the decree's rule is strictly narrower, nothing settles a rule of the agreement and one of the decree. -/
theorem unsettled_shared (h : ¬ MoreSpecific (decreeNorm x p d) (agreementNorm y q e)) :
    ¬ Settled (agreementNorm y q e) (decreeNorm x p d) ∧ ¬ Settled (decreeNorm x p d) (agreementNorm y q e) :=
  (unsettled_of_outranks (a := decreeNorm x p d) (b := agreementNorm y q e) rfl (fun h => h)
    (show 20150101 ≤ 20250530 by decide) h (fun h => h) (fun h => h)).symm

/-- On the reading not taken the later agreement, with its clause, prevails. -/
theorem settled_shared (h : ¬ MoreSpecific (decreeNorm x p d) (agreementNorm y q e)) :
    Settled (agreementNorm y q e) (equalRank (decreeNorm x p d)) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide : agreementAct ≠ decreeAct), (by decide : 0 < 20150101), (by decide : 20150101 < 20250530)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact h hp.2.2
  | posterior => exact absurd (show 20250530 < 20150101 from hp.2.2.2.2) (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨hj, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases hj
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end Shared

/-- An officer of the canton's Uprava policije who retires. Amounts in fening. -/
structure Retirement where
  /-- Net salaries paid in the last three months, together. -/
  lastThree : Nat
  /-- Net salaries paid in the two months before those, together. -/
  twoBefore : Nat
  /-- The average net salary in the Federation, as last published. -/
  federalAverage : Nat
  deriving Repr

/-- Decree čl. 16 st. 1 (quoted above). Conditions: a police officer retires (the situation type). Compliant: the officer's last three salaries, or three
federal averages if that is more. -/
def decree : Norm Retirement (Qty .fening) :=
  decreeNorm "čl. 16 st. 1" (fun _ => True) (exactly fun r => ⟨max r.lastThree (3 * r.federalAverage)⟩)

/-- KU čl. 48 st. 1 (quoted above). Conditions: a police officer retires (the situation type). Compliant: five times the average of the last five salaries,
which is their sum, or five federal averages if that is more. -/
def agreement : Norm Retirement (Qty .fening) :=
  agreementNorm "čl. 48 st. 1" (fun _ => True) (exactly fun r => ⟨max (r.lastThree + r.twoBefore) (5 * r.federalAverage)⟩)

/-- 2.000 KM net in each of the last five months; a federal average of 1.600 KM (illustrative figures). -/
def witness : Retirement := { lastThree := 600000, twoBefore := 400000, federalAverage := 160000 }

theorem not_narrower : ¬ MoreSpecific decree agreement := fun h => h.2.elim fun _ ht => ht.2 trivial

theorem unsettled : ¬ Settled agreement decree ∧ ¬ Settled decree agreement := unsettled_shared not_narrower

/-- Wherever a salary was paid in the two earlier months and there is a federal average, the amounts differ. -/
theorem collide_always (r : Retirement) (h₁ : 0 < r.twoBefore) (h₂ : 0 < r.federalAverage) : Collide agreement decree r := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show max (r.lastThree + r.twoBefore) (5 * r.federalAverage) ≠ max r.lastThree (3 * r.federalAverage)
  omega

/-- An officer retires after five months at 2.000 KM net: the agreement gives 10.000 KM, the decree 6.000 KM. One severance is paid. The agreement must
accord with the decree, while its clause and later date point to itself: no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement decree :=
  ⟨witness, collide_always witness (by decide) (by decide), unsettled⟩

/-- Control, the other reading of Zakon o radu čl. 141 st. 1: decree and agreement stand equal, and the agreement prevails. -/
theorem settled_if_equal : Settled agreement (equalRank decree) := settled_shared not_narrower

/-- Control: the decree's amount read as a minimum. -/
def decreeMinimum : Norm Retirement (Qty .fening) :=
  { decree with deontic := atLeast fun r => ⟨max r.lastThree (3 * r.federalAverage)⟩ }

theorem no_collision_if_minimum (r : Retirement) : ¬ Collide agreement decreeMinimum r := by
  intro ⟨_, _, hc⟩
  refine hc ⟨max (r.lastThree + r.twoBefore) (5 * r.federalAverage)⟩ ⟨rfl, ?_⟩
  show max r.lastThree (3 * r.federalAverage) ≤ max (r.lastThree + r.twoBefore) (5 * r.federalAverage)
  omega

end BihLaw.Findings.Bih2426
