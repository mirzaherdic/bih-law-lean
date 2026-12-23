import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0762 (rejected): the personal coefficient of an SBK police officer: from the five most favourable annual salaries (SBK Zakon o policijskim službenicima čl. 104a st. 2) vs the sum of all annual coefficients divided by the period they cover (FBiH Zakon o penzijskom i invalidskom osiguranju čl. 45 st. 1, 46 st. 1)

Formalized in MH-777; the Srednjobosanski counterpart of BIH-0688 (Tuzlanski) and BIH-0713 (Zeničko-dobojski), decided
the same way.

Zakon o policijskim službenicima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09,
9/18, 7/24), čl. 104a (inserted by 9/18) st. 1: 'Policijski službenik je osoba definirana člankom 2. Zakona o mirovinskom i invalidskom
osiguranju („Službene novine Federacije Bosne i Hercegovine“, broj 13/18), te pravo na mirovinu ostvaruje pod uvjetima
utvrđenim tim Zakonom o mirovinskom i invalidskom osiguranju i ovim Zakonom, pod uvjetom: a) da je imao neprekidno
najmanje 15 godina staža osiguranja u svojstvu policijskoga službenika; b) da u vrijeme stjecanja prava na mirovinu ima
svojstvo policijskoga službenika.' st. 2: 'Policijskome službeniku iz stavka (1) ovoga članka osobni koeficijent za
ostvarivanje prava na mirovinu utvrdit će se na temelju pet godišnjih plaća ostvarenih u svojstvu policijskoga službenika
koje su za policijskoga službenika najpovoljnije.' st. 3 extends st. 2 to an officer declared an invalid of the first
category after an injury at work caused by the direct performance of duty.

Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26),
čl. 45 st. 1: 'Lični koeficijent osiguranika utvrđuje se tako što se zbir godišnjih ličnih koeficijenata podijeli sa
periodom za koji su obračunati.' čl. 46 st. 1: an annual coefficient for each calendar year from 1 January 1970 (1992 to
1995 and the year of the pension left out).

**Why the finding is rejected.** The computations differ and collide (`collide`), but the federal law itself refers the
police officer's pension rights to his special law. Čl. 2 tač. k: 'Policijski službenik, u smislu ovog zakona, je lice
koje je kao takvo definisano posebnim zakonom **na osnovu kojeg prava iz penzijskog i invalidskog osiguranja ostvaruje
kod nosioca osiguranja**, kao i posebnim zakonom Bosne i Hercegovine, a koje ima prebivalište na teritoriji Federacije
Bosne i Hercegovine'. This is read as an express clause giving way to the special law on the officer's pension:
* The words say that he exercises pension rights with the insurer on the basis of the special law, not only that he is
  defined there.
* 'Policijski službenik' occurs nowhere else in the federal law: the definition does nothing unless it lets the special
  law's pension rules in.
* The federal legislature used it so in the same gazette issue: 13/18 inserted into the Zakon o policijskim službenicima
  Federacije Bosne i Hercegovine čl. 104a, whose st. 1 refers to the same definition and whose st. 2 has the same
  coefficient. SBK čl. 104a (9/18, in force on 21 August 2018) is the same text in Croatian, under the same article number,
  and names 13/18.
* The federal law counts on more favourable special rules: čl. 129 st. 1 tač. a, 'posebnih propisa o povoljnijem
  penzionisanju'.
* The special law of a cantonal officer is the cantonal one: the cantons establish the police forces (Ustav Federacije
  čl. III.4 tač. a), the federal police law applies only to the officers of the federal bodies (its čl. 2), and tač. k
  names no legal order for the first 'posebnim zakonom'.

What the rejection rests on is shown: without the clause the pair would be genuine (`genuine_without_clause`).

Modelling choices.
* Coefficients are in hundredths; the average is taken in whole hundredths. The cantonal text gives the salaries used and
  no formula: it is read as the average of the five annual coefficients.
* The definition of čl. 2 tač. k requires residence in the Federation; čl. 104a st. 1 takes it over, so it is a condition
  of the cantonal rule (`resident`).
* Conduct: the coefficient the Federal Institute fixes in its decision.
-/

namespace BihLaw.Findings.Bih0762

/-- An insured person whose old-age or invalidity pension the Federal Institute determines. -/
structure Insured where
  /-- A police officer of the Srednjobosanski Police Administration (SBK čl. 2), so defined by its special law. -/
  sbkOfficer : Bool
  /-- He resides on the territory of the Federation (ZPIO čl. 2 tač. k, to which SBK čl. 104a st. 1 refers). -/
  resident : Bool
  /-- Uninterrupted years of insurance service as a police officer (SBK čl. 104a st. 1 first condition). -/
  policeYears : Nat
  /-- He is a police officer when he acquires the right (second condition). -/
  officerAtPension : Bool
  /-- Declared an invalid of the first category after an injury in the direct performance of duty (SBK čl. 104a st. 3). -/
  dutyInvalid : Bool
  /-- Sum of all annual personal coefficients, in hundredths (ZPIO čl. 46 st. 1). -/
  sumAll : Nat
  /-- The period for which they were computed, in years (ZPIO čl. 45). -/
  yearsAll : Nat
  /-- Sum of the annual coefficients of the five most favourable years as a police officer, in hundredths. -/
  sumBestFive : Nat
  deriving Repr

def sbkAct : String := "Zakon o policijskim službenicima Kantona Središnja Bosna"

def sbkSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := sbkAct,
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24",
    article := "čl. 104a st. 2" }

def zpioSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26",
    article := "čl. 45 st. 1" }

/-- SBK čl. 104a st. 2 (quoted above). Conditions encoded: a police officer of the canton
as defined by ZPIO čl. 2 tač. k (so resident in the Federation), with at least 15 uninterrupted
years of service as one and that status when he acquires the right (st. 1), or an invalid of st. 3. Compliant: the
coefficient of the five most favourable years. -/
def bestFive : Norm Insured Nat :=
  { source := sbkSource
    scope := fun s => s.sbkOfficer = true ∧ s.resident = true ∧
      ((15 ≤ s.policeYears ∧ s.officerAtPension = true) ∨ s.dutyInvalid = true)
    deontic := .duty fun s c => c = s.sumBestFive / 5 }

/-- ZPIO čl. 45 st. 1 with čl. 46 st. 1 (quoted above). Conditions encoded: every insured person with a computed
period. Compliant: the average over the whole period.

`yields`: čl. 2 tač. k, 'lice koje je kao takvo definisano posebnim zakonom na osnovu kojeg prava iz penzijskog i
invalidskog osiguranja ostvaruje kod nosioca osiguranja': to the law that defines the police officer. -/
def allYears : Norm Insured Nat :=
  { source := zpioSource
    scope := fun s => 0 < s.yearsAll
    yields := fun src => src.rank = .law ∧ src.act = sbkAct
    deontic := .duty fun s c => c = s.sumAll / s.yearsAll }

/-- An officer retires with 40 years of insurance, 25 of them as a police officer. His annual coefficients average 1,10
over all years and 1,60 in the best five. -/
def witness : Insured :=
  { sbkOfficer := true, resident := true, policeYears := 25, officerAtPension := true, dutyInvalid := false,
    sumAll := 4400, yearsAll := 40, sumBestFive := 800 }

/-- Both norms cover the witness and fix different coefficients (1,60 and 1,10). -/
theorem collide : Collide bestFive allYears witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨by decide, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl (show 0 < 40 by decide),
    fun c ⟨h1, h2⟩ => by
      have h1' : c = 160 := h1
      have h2' : c = 110 := h2
      omega⟩

/-- The federal law gives way to the officer's special law on his pension rights (čl. 2 tač. k), and no rule points the
other way: the cantonal rule is settled over the general one. -/
theorem settled : Settled bestFive allYears := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, bestFive, allYears, sbkSource, zpioSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, bestFive, allYears, sbkSource, zpioSource])
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, bestFive, allYears, sbkSource, zpioSource])
    · exact absurd h (by simp [allYears, zpioSource])
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- So no situation is a genuine conflict between them: the rejection of BIH-0762. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt bestFive allYears s :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-- What the rejection rests on: if čl. 2 tač. k were only a definition and gave way to nothing, the collision would be
genuine (different legal orders). -/
theorem genuine_without_clause :
    GenuineConflict bestFive { allYears with yields := fun _ => False } :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0762
