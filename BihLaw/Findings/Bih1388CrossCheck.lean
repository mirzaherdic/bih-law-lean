import BihLaw.Defeasible

/-!
# BIH-1388, cross-check (MH-1337)

An employee in Zapadnohercegovački kanton absent to serve a prison sentence: employment ends only above six months
(canton) against above three months (FBiH).

Written from the claim and the articles in `corpus/` alone, before the first module was opened.

Both articles list the cases in which employment ends ('prestaje radni odnos … u sljedećim slučajevima i to:'). A
sentence of four months is no case of the canton's list, so by it employment goes on; other cases of that list
(agreement, disciplinary dismissal, end of a fixed term, …) are the field `otherGround`, false in the witness.
Čl. 2 of the canton's law leaves only what the law does not regulate to the labour rules; the end of employment it does.

Priority. ŽZH law čl. 62 says that on the canton's territory 'se prestaje primjenjivati' the federal law (49/05).
It is a clause of another legal order, so it settles nothing here (`Norm.overrides` works within one order); the
federal law does not yield to cantonal laws: its čl. 79 obliges the cantons to repeal ('staviti van snage') their
own laws on employees. Which law governs at all is a separate question and is not decided here.
-/

namespace BihLaw.Findings.Bih1388CrossCheck

open BihLaw

/-- The body the employee works in. ŽZH law čl. 1: 'tijelima državne uprave Županije Zapadnohercegovačke …,
grada i općina'; FBiH law čl. 1: 'organima državne uprave Federacije …, kantona, grada i općina'. Bodies of
another kind (courts, prosecutors, assemblies' services: ŽZH čl. 56, FBiH čl. 73) are `other`. -/
inductive Body where
  | federal | cantonal | city | municipal | other
  deriving DecidableEq

structure Situation where
  /-- the person is a namještenik (čl. 3 of both laws) -/
  employee : Bool
  body : Body
  /-- the body belongs to Zapadnohercegovački kanton, its cities or municipalities -/
  inCanton : Bool
  /-- convicted of a criminal offence ('osuđen za kazneno / krivično djelo') -/
  convicted : Bool
  /-- must be absent from work because of serving the prison sentence -/
  absentForSentence : Bool
  /-- length of that absence: whole months, and days beyond them -/
  months : Nat
  days : Nat
  /-- some other case of the canton's čl. 53 is met on that day -/
  otherGround : Bool

/-- The absence is longer than `n` months ('duže od n mjeseci'). -/
def LongerThan (n : Nat) (s : Situation) : Prop :=
  n < s.months ∨ (s.months = n ∧ 0 < s.days)

/-- What happens to the employment on the day the employee starts serving the sentence. -/
inductive Outcome where
  | ends | goesOn
  deriving DecidableEq

def fedLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 49/05, 103/21"
  article := article

def cantonLaw (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
  gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)"
  article := article

/-- ŽZH law čl. 1: the body is an administrative body of the canton, or of a city or municipality in it. -/
def InCantonScope (s : Situation) : Prop :=
  s.inCanton = true ∧ (s.body = .cantonal ∨ s.body = .city ∨ s.body = .municipal)

/-- FBiH law čl. 1: the body is an administrative body of the Federation, a canton, a city or a municipality. -/
def InFederalScope (s : Situation) : Prop :=
  s.body = .federal ∨ s.body = .cantonal ∨ s.body = .city ∨ s.body = .municipal

/-- ŽZH law čl. 53: 'Namješteniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima i to: … i) ako je
osuđen za kazneno djelo i zbog izdržavanja kazne zatvora mora biti odsutan s rada duže od šest mjeseci - na dan stupanja
na izvršenje kazne zatvora;'. The list is closed: employment ends on that day exactly if the absence is longer than six
months or another case of the list is met. -/
def cantonSixMonths : Norm Situation Outcome where
  source := cantonLaw "čl. 53 tač. i"
  scope := fun s => s.employee = true ∧ InCantonScope s ∧ s.convicted = true ∧ s.absentForSentence = true
  deontic := .duty fun s o => o = .ends ↔ (LongerThan 6 s ∨ s.otherGround = true)

/-- FBiH law čl. 70 st. 1 (as 103/21 worded it): 'Namješteniku prestaje radni odnos … 9) ako je osuđen za krivično djelo
i zbog izdržavanja kazne zatvora mora biti odsutan sa rada duže od tri mjeseca - na dan stupanja na izvršenje kazne
zatvora;'. -/
def federalThreeMonths : Norm Situation Outcome where
  source := fedLaw "čl. 70 st. 1 tač. 9"
  scope := fun s => s.employee = true ∧ InFederalScope s ∧ s.convicted = true ∧ s.absentForSentence = true ∧
    LongerThan 3 s
  deontic := .duty fun _ o => o = .ends

/-- An employee of a cantonal ministry who must serve four months; no other case of the list is met. -/
def witness : Situation where
  employee := true
  body := .cantonal
  inCanton := true
  convicted := true
  absentForSentence := true
  months := 4
  days := 0
  otherGround := false

/-- Witness: an employee of a ministry of the canton, convicted of a criminal offence, starts serving four months. By the
federal law employment ends that day (more than three months); by the canton's it does not (not more than six). -/
theorem conflict : GenuineConflict cantonSixMonths federalThreeMonths := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · simp [Norm.applies, cantonSixMonths, InCantonScope, witness]
  · simp [Norm.applies, federalThreeMonths, InFederalScope, LongerThan, witness]
  · intro o ⟨h1, h2⟩
    have h := h1.1 h2
    simp [LongerThan, witness] at h
  · exact unsettled_of_order_ne (by simp [cantonSixMonths, federalThreeMonths, cantonLaw, fedLaw])
      (fun h => h) (fun h => h)

/-- Above six months the two agree: employment ends under both. -/
theorem agree_above_six (s : Situation) (h : LongerThan 6 s) :
    ¬ Collide cantonSixMonths federalThreeMonths s :=
  fun hc => hc.2.2 .ends ⟨⟨fun _ => Or.inl h, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih1388CrossCheck
