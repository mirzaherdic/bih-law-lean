import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1194, cross-check (MH-1242)

Second formalization, written from the claim and the text in `corpus/` without reading `BihLaw.Findings.Bih1194` or the
finding's explanation (`docs/method/cross-check.md`).

**Cantonal law.** Zakon o obrazovanju odraslih (Narodne novine Županije Zapadnohercegovačke 17/15):

* čl. 23 st. 1: "Uvjete za polaganje pomoćničkih ispita, majstorskih ispita i ispita o stručnoj osposobljenosti za
  obavljanje vezanih obrta propisuje ministar." The minister is the canton's (čl. 6 st. 2).
* čl. 23 st. 3: "Naziv, sadržaj i oblik isprave koja se stječe polaganjem ispita iz stavka (1) ovoga članka propisuje
  ministar posebnim propisom."
* čl. 23 st. 4: the exam is organised by an institution approved for it.

**Federal law.** Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (75/21):

* čl. 43 st. 4: "Nakon uspješno položenog majstorskog ispita majstoru se izdaje diploma o majstorskom zvanju."
* čl. 43 st. 6: "Ministar pravilnikom propisuje način polaganja majstorskog ispita, te sadržaj i oblik diplome iz stava (4)
  ovog člana." The minister is the federal one (čl. 4 st. 4).
* čl. 43 st. 1 (before whose commission) and čl. 42 st. 1 (for which crafts); čl. 83 (procedures begun earlier).

**One document.** What a person acquires by passing the master's exam ('isprava koja se stječe polaganjem ispita') is what is
issued after the exam is passed ('diploma o majstorskom zvanju'). The federal law speaks of no second document.

**The conduct** is whose regulation prescribes the content and the form. The name is left out: st. 6 does not give it to the
federal minister (st. 4 fixes it in the law). `regulations_collide` adds the case that does not depend on reading the powers
as exclusive: once the two regulations prescribe different contents or forms, no document follows both.
-/

namespace BihLaw.Findings.Bih1194CrossCheck

open BihLaw

inductive Exam where
  /-- 'pomoćnički ispit' -/
  | assistant
  /-- 'majstorski ispit' -/
  | master
  /-- 'ispit o stručnoj osposobljenosti za obavljanje vezanih obrta' -/
  | tiedCraft
  deriving Repr, DecidableEq

/-- A document to be issued for a passed exam. -/
structure Situation where
  exam : Exam
  /-- the exam was passed -/
  passed : Bool
  /-- held in Županija Zapadnohercegovačka under its law on adult education (čl. 23) -/
  heldUnderZzhLaw : Bool
  /-- for a craft for which the master's exam is provided as a further qualification (federal čl. 42 st. 1, čl. 4 st. 4) -/
  craftWithMasterExam : Bool
  /-- before a commission founded by a verified secondary vocational school or an institution for adult education (federal
  čl. 43 st. 1) -/
  commissionOfArt43 : Bool
  /-- the procedure began before the federal law entered into force (federal čl. 83) -/
  begunBeforeFederalLaw : Bool
  deriving Repr, DecidableEq

/-- Whose regulation prescribes the content and form of the document. -/
inductive PrescribedBy where
  | cantonalMinister
  | federalMinister
  | anotherBody
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article := "čl. 23 st. 3" }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article := article }

/-- All three exams of čl. 23 st. 1. -/
def cantonalScope (s : Situation) : Prop :=
  (s.exam = .assistant ∨ s.exam = .master ∨ s.exam = .tiedCraft) ∧ s.passed = true ∧ s.heldUnderZzhLaw = true

/-- The master's exam only. -/
def federalScope (s : Situation) : Prop :=
  s.exam = .master ∧ s.passed = true ∧ s.craftWithMasterExam = true ∧ s.commissionOfArt43 = true

/-- Federal čl. 83: "Postupci započeti po propisima koji su važili do dana stupanja na snagu ovog zakona okončat će se po
tim propisima." -/
def begunEarlier : Exception Situation :=
  { source := federal "čl. 83", holds := fun s => s.begunBeforeFederalLaw = true }

/-- Cantonal čl. 23 st. 3: "Naziv, sadržaj i oblik isprave koja se stječe polaganjem ispita iz stavka (1) ovoga članka
propisuje ministar posebnim propisom." Čl. 40 st. 2 ("U slučaju sukoba odredbi ovoga zakona i drugog zakona, primijenit će
se odredbe ovog zakona") is `overrides`; a cantonal law cannot order a federal one with it. In force on the eighth day
after 16 July 2015 (čl. 41). -/
def cantonPrescribes : Norm Situation PrescribedBy :=
  { source := cantonalSource
    enacted := 20150724
    scope := cantonalScope
    overrides := fun src => src.rank = .law
    deontic := .duty fun _ c => c = .cantonalMinister }

/-- Federal čl. 43 st. 6: "Ministar pravilnikom propisuje … sadržaj i oblik diplome iz stava (4) ovog člana." Conditions: the
exam of čl. 42 and 43, passed (st. 4). In force on the eighth day after 22 September 2021 (čl. 88). -/
def federationPrescribes : Norm Situation PrescribedBy :=
  { source := federal "čl. 43 st. 6"
    enacted := 20210930
    scope := federalScope
    exceptions := [begunEarlier]
    deontic := .duty fun _ c => c = .federalMinister }

/-- The witness: a master's exam for a listed craft, begun under the present law and passed before the commission of an
institution for adult education in the canton. -/
def witness : Situation :=
  { exam := .master, passed := true, heldUnderZzhLaw := true, craftWithMasterExam := true, commissionOfArt43 := true,
    begunBeforeFederalLaw := false }

theorem witness_cantonal : cantonalScope witness := ⟨Or.inr (Or.inl rfl), rfl, rfl⟩

theorem witness_federal : federalScope witness := ⟨rfl, rfl, rfl, rfl⟩

theorem witness_no_exception : ∀ e ∈ [begunEarlier], ¬ e.holds witness := by
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h => cases h

/-- A craftsman passes the master's exam before the commission of an institution for adult education in the canton. Cantonal
čl. 23 st. 3 has the cantonal minister prescribe the content and form of the document; federal čl. 43 st. 6 has the federal
minister prescribe them. Different legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict cantonPrescribes federationPrescribes :=
  ⟨witness,
    ⟨⟨witness_cantonal, by intro e he; cases he⟩, ⟨witness_federal, witness_no_exception⟩,
      fun _ h => PrescribedBy.noConfusion (Eq.trans (Eq.symm h.1) h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same two provisions seen by the document issued, when the regulations prescribe the contents and forms `v` and `w`:
if these differ, no document follows both. -/
theorem regulations_collide {Design : Type} {v w : Design} (h : v ≠ w) :
    DutyConflict (fixes cantonalSource cantonalScope v)
      (fixes (federal "čl. 43 st. 6") (fun s => federalScope s ∧ s.begunBeforeFederalLaw = false) w) :=
  fixes_conflict witness witness_cantonal ⟨witness_federal, rfl⟩ h

/-- The limit of the conflict: the other two exams of cantonal čl. 23 st. 1 are outside the federal norm. -/
theorem other_exams_outside {s : Situation} (h : s.exam ≠ .master) : ¬ federationPrescribes.applies s :=
  fun ⟨hs, _⟩ => h hs.1

end BihLaw.Findings.Bih1194CrossCheck
