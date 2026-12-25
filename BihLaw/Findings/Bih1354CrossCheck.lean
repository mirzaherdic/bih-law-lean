import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1354, cross-check (MH-1322)

Second formalization, written without reading `BihLaw.Findings.Bih1354` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1322 and the texts in `corpus/`.

**The texts.**

* USK čl. 28 st. 4: against the decision of st. 2 (by the head of the body, on rights and duties from employment) the civil servant may
  appeal "u roku od osam dana od dana prijema rješenja … Odboru državne službe za žalbe …, ako za pojedina pitanja ovim Zakonom nije
  određen drugi rok."
* USK čl. 84 st. 1: the provisions on civil servants "koje se odnose na dužnosti i prava, …" (čl. 28 stands in the chapter 'Dužnosti i
  prava državnih službenika') "primjenjuju se i na namještenike …, ako ovim Zakonom nije drugačije propisano."
* FBiH čl. 15 st. 1 and 2: the head decides by a 'rješenje' on the rights, duties and responsibilities of employees; čl. 16 st. 1: the employee
  may appeal "u roku od 15 dana od dana prijema rješenja … Odboru državne službe za žalbe …, ako ovim Zakonom nije drugačije određeno."

**Readings.**

* The law fixes the period; the body that decides whether an appeal is in time applies one length. An appeal on the tenth day is late
  under one law and in time under the other.
* Matters with a period of their own are exceptions. USK: suspension (čl. 62 st. 3, three days), serious breaches (čl. 60 st. 5,
  15 days), minor ones (čl. 60 st. 6, another body), end of employment (čl. 53 st. 2, 15 days), damage (čl. 65 st. 4, 15 days), admission
  (čl. 74 st. 4). FBiH: admission (čl. 22 st. 4, čl. 26 st. 1, eight days), disciplinary decisions (čl. 59, another body), suspension (čl.
  68 st. 2), end of employment (čl. 71 st. 3), damage (čl. 69 st. 2, by the rules for civil servants).

**Priority.** Two legal orders (canton and Federation), both laws; no clause of either yields to the other: USK čl. 84 st. 1 and
FBiH čl. 16 st. 1 speak of 'ovim Zakonom', and USK čl. 95 st. 1 (contrary regulations cease to apply) cannot reach a law of the
Federation. FBiH čl. 79 told the cantons to repeal their own laws on these employees; that does not settle a later cantonal law.
-/

namespace BihLaw.Findings.Bih1354CrossCheck

open BihLaw BihLaw.Patterns

/-- The canton's law. In force since 16. 8. 2017 (čl. 99; published 8. 8. 2017). -/
def usk (clan : String) : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .law
  act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
  gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25"
  article := clan

/-- The Federation's law. -/
def fbih (clan : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 49/05, 103/21"
  article := clan

/-- Where the employee works. -/
inductive Organ where
  /-- an administrative body or organization of Unsko-sanski kanton -/
  | kantonalnaUprava
  /-- an administrative body of a city or municipality of the canton (USK čl. 93, 'ako posebnim zakonom nije drugačije
  propisano'; FBiH čl. 1) -/
  | opcinskaUprava
  /-- another body: courts, prosecutors, services of the assemblies (USK čl. 93, FBiH čl. 73: 'ako posebnim zakonom nije
  drugačije' determined) -/
  | drugiOrgan
  deriving Repr, DecidableEq

/-- Bodies both laws govern of their own terms. USK čl. 1: "organima uprave i upravnim organizacijama Unsko-sanskog
kantona"; čl. 93 adds "gradskim i općinskim organima uprave". FBiH čl. 1: "organima državne uprave Federacije Bosne i
Hercegovine …, kantona, grada i općina". The bodies reached only by an extension clause that a special law may displace are left
out of both norms alike. -/
def Organ.uprava : Organ → Prop
  | .drugiOrgan => False
  | _ => True

/-- What the decision is about. -/
inductive Predmet where
  /-- any right or duty from employment with no rule of its own on appeals: assignment, leave, pay, appraisal, … -/
  | ostalaPravaIDuznosti
  | prijem
  | suspenzija
  | teskaPovreda
  | lakaPovreda
  | prestanakRadnogOdnosa
  | materijalnaSteta
  deriving Repr, DecidableEq

structure Situation where
  organ : Organ
  /-- the addressee is an employee ('namještenik') of the body -/
  namjestenik : Bool
  /-- a 'rješenje' of the head of the body -/
  rjesenjeRukovodioca : Bool
  predmet : Predmet
  deriving Repr, DecidableEq

/-- The conditions of both rules: a decision of the head on an employee's rights and duties from employment. -/
def Situation.rjesenjeOPravima (s : Situation) : Prop :=
  s.organ.uprava ∧ s.namjestenik = true ∧ s.rjesenjeRukovodioca = true

/-- USK čl. 28 st. 4 with čl. 84 st. 1: eight days from receipt. -/
def zalbaUsk : Norm Situation (Qty .calendarDay) where
  source := usk "čl. 28 st. 4; čl. 84 st. 1"
  enacted := 20170816
  scope := Situation.rjesenjeOPravima
  exceptions :=
    [ { source := usk "čl. 62 st. 3", holds := fun s => s.predmet = .suspenzija },
      { source := usk "čl. 60 st. 5", holds := fun s => s.predmet = .teskaPovreda },
      { source := usk "čl. 60 st. 6", holds := fun s => s.predmet = .lakaPovreda },
      { source := usk "čl. 53 st. 2", holds := fun s => s.predmet = .prestanakRadnogOdnosa },
      { source := usk "čl. 65 st. 4", holds := fun s => s.predmet = .materijalnaSteta },
      { source := usk "čl. 74 st. 4", holds := fun s => s.predmet = .prijem } ]
  deontic := exactly fun _ => days 8

/-- FBiH čl. 16 st. 1: 15 days from receipt. -/
def zalbaFbih : Norm Situation (Qty .calendarDay) where
  source := fbih "čl. 16 st. 1"
  scope := Situation.rjesenjeOPravima
  exceptions :=
    [ { source := fbih "čl. 26 st. 1", holds := fun s => s.predmet = .prijem },
      { source := fbih "čl. 59 st. 1 i 2", holds := fun s => s.predmet = .teskaPovreda ∨ s.predmet = .lakaPovreda },
      { source := fbih "čl. 68 st. 2", holds := fun s => s.predmet = .suspenzija },
      { source := fbih "čl. 71 st. 3", holds := fun s => s.predmet = .prestanakRadnogOdnosa },
      { source := fbih "čl. 69 st. 2", holds := fun s => s.predmet = .materijalnaSteta } ]
  deontic := exactly fun _ => days 15

/-- An employee of a cantonal ministry receives the head's decision on annual leave. -/
def witness : Situation := ⟨.kantonalnaUprava, true, true, .ostalaPravaIDuznosti⟩

theorem usk_applies : zalbaUsk.applies witness := by
  refine ⟨⟨trivial, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zalbaUsk, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl <;> (intro h; cases h)

theorem fbih_applies : zalbaFbih.applies witness := by
  refine ⟨⟨trivial, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zalbaFbih, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · intro h; cases h
  · intro h; rcases h with h | h <;> cases h
  · intro h; cases h
  · intro h; cases h
  · intro h; cases h

/-- In the witness neither law has a special period, so the same appeal has eight days under one and 15 under the other. -/
theorem conflict : GenuineConflict zalbaUsk zalbaFbih :=
  ⟨witness, ⟨usk_applies, fbih_applies, clash_exactly (by decide)⟩, unsettled_of_order_ne (by decide) id id⟩

end BihLaw.Findings.Bih1354CrossCheck
