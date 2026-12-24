import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1193, cross-check (MH-1242)

Second formalization, written from the claim and the text in `corpus/` without reading `BihLaw.Findings.Bih1193` or the
finding's explanation (`docs/method/cross-check.md`).

**Cantonal law.** Zakon o obrazovanju odraslih (Narodne novine Županije Zapadnohercegovačke 17/15), čl. 23:

* st. 4: "Polaganje majstorskog ispita organizira ustanova koja ima odobrenje za te poslove sukladno važećim propisima."
* st. 6: the participant or the employer bears the costs of the exam.
* st. 7: "Visinu troškova polaganja majstorskog ispita utvrđuje ustanova koja organizira polaganje, uz suglasnost
  Ministarstva."

**Federal law.** Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (75/21):

* čl. 42 st. 1: the crafts "za koje je majstorski ispit predviđen kao dalja kvalifikacija"; čl. 4 st. 4: the list of crafts.
* čl. 43 st. 1: the exam is taken before a commission founded by a verified secondary vocational school or an institution for
  adult education.
* čl. 44 st. 1: "Troškove majstorskog ispita snosi polaznik." St. 2: "Ministar rješenjem na prijedlog Komore utvrđuje cijenu
  polaganja majstorskog ispita." The minister is the federal one (čl. 4 st. 4).
* čl. 83: procedures begun under the earlier rules end under them.

**One exam.** The canton's exam is the federal one: the same name, the same organisers (schools and institutions for adult
education approved under the rules on education), and the program of the federal exam is the canton's to adopt (čl. 42 st. 1).
'Visina troškova polaganja' and 'cijena polaganja' are the same amount, what is paid for taking the exam (čl. 23 st. 6
beside čl. 44 st. 1).

**The conduct** is by whose decision the price is set. Each provision gives the decision to one body, by its own procedure,
and names no part for the other. That could be answered by the institution copying the federal price, so `amounts_collide`
adds the case that does not depend on this: once the two decisions name different amounts, no price charged honours both.
-/

namespace BihLaw.Findings.Bih1193CrossCheck

open BihLaw

/-- An exam for which a price is to be set. -/
structure Situation where
  /-- a master craftsman's exam ('majstorski ispit'), not an assistant's exam or one of competence for a tied craft -/
  masterExam : Bool
  /-- organised in Županija Zapadnohercegovačka by an institution approved for it (cantonal čl. 23 st. 4) -/
  approvedInstitutionZzh : Bool
  /-- for a craft for which the exam is provided as a further qualification (federal čl. 42 st. 1, čl. 4 st. 4) -/
  craftWithMasterExam : Bool
  /-- before a commission founded by a verified secondary vocational school or an institution for adult education (federal
  čl. 43 st. 1) -/
  commissionOfArt43 : Bool
  /-- the procedure began before the federal law entered into force (federal čl. 83) -/
  begunBeforeFederalLaw : Bool
  deriving Repr, DecidableEq

/-- By whose decision the price is set. -/
inductive PriceSetBy where
  | institutionWithConsent
  | institutionWithoutConsent
  | federalMinisterOnProposal
  | federalMinisterWithoutProposal
  | anotherBody
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article := "čl. 23 st. 7" }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article := article }

def cantonalScope (s : Situation) : Prop := s.masterExam = true ∧ s.approvedInstitutionZzh = true

def federalScope (s : Situation) : Prop :=
  s.masterExam = true ∧ s.craftWithMasterExam = true ∧ s.commissionOfArt43 = true

/-- Federal čl. 83: "Postupci započeti po propisima koji su važili do dana stupanja na snagu ovog zakona okončat će se po
tim propisima." -/
def begunEarlier : Exception Situation :=
  { source := federal "čl. 83", holds := fun s => s.begunBeforeFederalLaw = true }

/-- Cantonal čl. 23 st. 7: "Visinu troškova polaganja majstorskog ispita utvrđuje ustanova koja organizira polaganje, uz
suglasnost Ministarstva." Conditions: a master's exam organised by the approved institution (st. 4). Čl. 40 st. 2 ("U
slučaju sukoba odredbi ovoga zakona i drugog zakona, primijenit će se odredbe ovog zakona") is `overrides`; a cantonal law
cannot order a federal one with it. In force on the eighth day after 16 July 2015 (čl. 41). -/
def institutionSets : Norm Situation PriceSetBy :=
  { source := cantonalSource
    enacted := 20150724
    scope := cantonalScope
    overrides := fun src => src.rank = .law
    deontic := .duty fun _ c => c = .institutionWithConsent }

/-- Federal čl. 44 st. 2: "Ministar rješenjem na prijedlog Komore utvrđuje cijenu polaganja majstorskog ispita." Conditions:
the exam of čl. 42 and 43. No clause reserves cantonal rules on the price. In force on the eighth day after 22 September
2021 (čl. 88). -/
def ministerSets : Norm Situation PriceSetBy :=
  { source := federal "čl. 44 st. 2"
    enacted := 20210930
    scope := federalScope
    exceptions := [begunEarlier]
    deontic := .duty fun _ c => c = .federalMinisterOnProposal }

/-- The witness: a master's exam for a listed craft, begun under the present law, organised by an approved institution for
adult education in the canton. -/
def witness : Situation :=
  { masterExam := true, approvedInstitutionZzh := true, craftWithMasterExam := true, commissionOfArt43 := true,
    begunBeforeFederalLaw := false }

theorem witness_cantonal : cantonalScope witness := ⟨rfl, rfl⟩

theorem witness_federal : federalScope witness := ⟨rfl, rfl, rfl⟩

theorem witness_no_exception : ∀ e ∈ [begunEarlier], ¬ e.holds witness := by
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h => cases h

/-- An institution for adult education in the canton, approved for it, organises a master's exam for a listed craft. Cantonal
čl. 23 st. 7 has the institution set the price with the cantonal Ministry's consent; federal čl. 44 st. 2 has the federal
minister set it on the Chamber's proposal. Different legal orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict institutionSets ministerSets :=
  ⟨witness,
    ⟨⟨witness_cantonal, by intro e he; cases he⟩, ⟨witness_federal, witness_no_exception⟩,
      fun _ h => PriceSetBy.noConfusion (Eq.trans (Eq.symm h.1) h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same two provisions seen by what is charged (in fening), when the institution has set `v` and the minister `w`:
different amounts cannot both be charged as the price. -/
theorem amounts_collide {v w : Nat} (h : v ≠ w) :
    DutyConflict (fixes cantonalSource cantonalScope v)
      (fixes (federal "čl. 44 st. 2") (fun s => federalScope s ∧ s.begunBeforeFederalLaw = false) w) :=
  fixes_conflict witness witness_cantonal ⟨witness_federal, rfl⟩ h

end BihLaw.Findings.Bih1193CrossCheck
