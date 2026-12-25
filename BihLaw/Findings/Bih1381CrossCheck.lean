import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1381, cross-check (MH-1324)

Second formalization, written without reading `BihLaw.Findings.Bih1381` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1324 and the texts in
`corpus/canton-unsko-sanski/zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu/` (USK law) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (FBiH law).

**The texts.** USK čl. 63 st. 1: "Za vrijeme preventivne suspenzije državnom službeniku pripada naknada plaće u iznosu od 50 %
plaće isplaćene u mjesecu koji je prethodio preventivnoj suspenziji." FBiH čl. 67 st. 1 tač. 1, on the rights "u slučaju
preventivne suspenzije iz čl. 65. i 66.": "namještenik koji je suspendovan prima puni iznos svoje plaće".

**When.** USK čl. 62 st. 1: the head "dužan je … odmah suspendirati" when a) criminal proceedings (or proceedings for a severe
breach with the elements of a crime) are begun for an act in the performance of duty, b) for one with elements of corruption,
c) criminal proceedings for a crime punishable by at least five years, d) detention or a prohibition measure, e) proceedings for a
severe breach that may end in dismissal. FBiH čl. 65 (must): criminal proceedings under čl. 64 st. 1 ("na osnovu istih činjenica
koje su predviđene za disciplinsku odgovornost") and 1) a crime in the performance of duty or 2) detention; čl. 66 (may): under
the same proceedings, 1) a crime punishable by at least five years, 2) being caught in one, 3) evidence of a crime.

**Who.** The USK law governs "radno-pravni status državnih službenika i namještenika u organima uprave i upravnim
organizacijama Unsko-sanskog kantona" (čl. 1); the FBiH law the status of namještenici "u organima državne uprave
Federacije Bosne i Hercegovine …, kantona, grada i općina" (čl. 1). Both mean by namještenik a person doing the
supplementary or auxiliary work of the body (USK čl. 2 st. 2, 67; FBiH čl. 3, 6). USK čl. 93 extends that law to
municipal and other bodies "ako posebnim zakonom nije drugačije propisano"; those bodies are left out of the USK norm.

**The extension.** USK čl. 84 st. 1: "Odredbe ovog Zakona o državnim službenicima koje se odnose na … krivični postupak, suspenziju …
primjenjuju se i na namještenike u organima državne službe, ako ovim Zakonom nije drugačije propisano." Part III of the
law (čl. 67 to 84) has no other rule on this for namještenici.

**Later repayment.** USK čl. 63 st. 3 returns the withheld part if the suspension proves unfounded, the proceedings are
stopped or the person is acquitted. It does not give full pay during the suspension, which is what the federal law gives, nor
anything to a person convicted.

**Is the federal rule still applied?** The Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10) čl. 69
ended the application of "odredbi Zakona o namještenicima … koje se odnose na plaće i naknade namještenika". It names no
articles. Čl. 67 tač. 1 stands in the chapter on discipline and fixes a right of the suspended person, not the amount or elements of
pay; 45/10 has no rule on suspension that would take its place (no article mentions it). It is read as still applied. On the wider reading the
federal norm is gone: `endedBy45_10` is written as an exception and `no_collision_if_ended` shows the result.

**Priority.** The norms are of different legal orders, so *specialis* and *posterior* do not order them, and neither has a
clause giving way to the other (USK čl. 84 st. 1 speaks only of "ovim Zakonom"; FBiH čl. 2 gives way to nothing). FBiH
čl. 79 told the cantons to repeal their own laws on namještenici.
-/

namespace BihLaw.Findings.Bih1381CrossCheck

open BihLaw

/-- The level of the body that employs the namještenik. -/
inductive Level where
  | federal
  | canton
  | cityOrMunicipality
  deriving DecidableEq, Repr

/-- A person employed in a body of the civil service, suspended while criminal proceedings run. Amounts in fening. -/
structure Situation where
  level : Level
  /-- the person is a namještenik, not a civil servant -/
  namjestenik : Bool
  /-- a preventive suspension is in force -/
  suspended : Bool
  criminalProceedings : Bool
  /-- on the facts of a breach of duty under FBiH čl. 53 (čl. 64 st. 1) -/
  sameFactsAsBreach : Bool
  /-- the crime was committed in the performance of duty -/
  inPerformanceOfDuty : Bool
  /-- the crime has elements of corruption -/
  corruption : Bool
  /-- the longest prison sentence for the crime, in years -/
  maxPrisonYears : Nat
  detained : Bool
  /-- the person was caught committing the crime -/
  caught : Bool
  /-- there is evidence of a crime -/
  evidence : Bool
  /-- the full monthly pay -/
  pay : Nat
  /-- the pay paid in the month before the suspension -/
  payMonthBefore : Nat
  /-- reading: 45/10 čl. 69 also ended FBiH čl. 67 tač. 1 (see above) -/
  ended45_10 : Bool
  deriving DecidableEq, Repr

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- USK čl. 62 st. 1 a) to d), as far as criminal proceedings are concerned. Point e) and the disciplinary halves of a)
and b), and the prohibition measures of d), are outside the claim. -/
def CantonGround (s : Situation) : Prop :=
  (s.criminalProceedings = true ∧ (s.inPerformanceOfDuty = true ∨ s.corruption = true ∨ 5 ≤ s.maxPrisonYears)) ∨
    s.detained = true

/-- FBiH čl. 65 and 66 with čl. 64 st. 1. -/
def FederalGround (s : Situation) : Prop :=
  s.criminalProceedings = true ∧ s.sameFactsAsBreach = true ∧
    (s.inPerformanceOfDuty = true ∨ s.detained = true ∨ 5 ≤ s.maxPrisonYears ∨ s.evidence = true ∨
      (s.caught = true ∧ 5 ≤ s.maxPrisonYears))

/-- 45/10 čl. 69 al. 3, on the wider reading. -/
def endedBy45_10 : Exception Situation :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 69" }
    holds := fun s => s.ended45_10 = true }

/-- USK čl. 63 st. 1, 62 st. 1, 84 st. 1: half the pay of the month before. The conduct is the monthly amount paid. -/
def cantonHalf : Norm Situation Nat :=
  { source := usk "čl. 63 st. 1, čl. 84 st. 1"
    enacted := 20170816
    scope := fun s => s.level = .canton ∧ s.namjestenik = true ∧ s.suspended = true ∧ CantonGround s
    deontic := .duty fun s c => 2 * c = s.payMonthBefore }

/-- FBiH čl. 67 st. 1 tač. 1, 65, 66, 1: not less than the full pay. -/
def federalFull : Norm Situation Nat :=
  { source := fbih "čl. 67 st. 1 tač. 1"
    enacted := 20050816
    scope := fun s => s.namjestenik = true ∧ s.suspended = true ∧ FederalGround s
    exceptions := [endedBy45_10]
    deontic := .duty fun s c => s.pay ≤ c }

/-- A namještenik of a cantonal ministry with a pay of 1000 KM, suspended because criminal proceedings were begun for a crime
in the performance of duty that is also a breach of duty. -/
def witness : Situation :=
  { level := .canton, namjestenik := true, suspended := true, criminalProceedings := true, sameFactsAsBreach := true
    inPerformanceOfDuty := true, corruption := false, maxPrisonYears := 3, detained := false, caught := false
    evidence := true, pay := 100000, payMonthBefore := 100000, ended45_10 := false }

theorem federal_applies : federalFull.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  intro h
  exact absurd (show false = true from h) (by decide)

theorem unsettled : ¬ Settled cantonHalf federalFull ∧ ¬ Settled federalFull cantonHalf :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the head must suspend under both laws (USK čl. 62 st. 1 a), FBiH čl. 65 tač. 1). The canton's law gives
500 KM a month, the federal law the full 1000 KM. -/
theorem conflict : GenuineConflict cantonHalf federalFull := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩, federal_applies, ?_⟩,
    unsettled⟩
  intro c ⟨h, h'⟩
  have h : 2 * c = 100000 := h
  have h' : 100000 ≤ c := h'
  omega

/-- Control: if 45/10 čl. 69 ended the federal rule, nothing collides. -/
theorem no_collision_if_ended (s : Situation) (h : s.ended45_10 = true) : ¬ Collide cantonHalf federalFull s :=
  not_collide_of_defeated_right ⟨endedBy45_10, List.mem_singleton.mpr rfl, h⟩

/-- Control: after the suspension ends ("od dana vraćanja na rad", USK čl. 63 st. 2) neither rule applies. -/
theorem no_collision_after : ¬ Collide cantonHalf federalFull { witness with suspended := false } :=
  fun h => absurd h.1.1.2.2.1 (by decide)

end BihLaw.Findings.Bih1381CrossCheck
