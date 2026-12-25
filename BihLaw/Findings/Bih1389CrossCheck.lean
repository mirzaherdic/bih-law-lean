import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1389, cross-check (MH-1324)

Second formalization, written without reading `BihLaw.Findings.Bih1389` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1324 and the texts in
`corpus/canton-unsko-sanski/zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu/` (USK law) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (FBiH law).

The constitutional provisions were read in `corpus/fbih/ustav-federacije-bosne-i-hercegovine/`.

**The texts.** USK čl. 4 st. 1: "Struktura državnih službenika i namještenika u organima državne službe okvirno odražava nacionalnu
strukturu stanovništva prema posljednjem popisu stanovništva." FBiH čl. 4 st. 1 and 2: "U organima državne službe Federacije,
kantona, grada i općine Bošnjaci, Hrvati i Srbi … bit će srazmjerno zastupljeni. Kao ustavno načelo proporcionalna zastupljenost
bazirat će se na popisu stanovništva iz 1991.godine dok se Aneks 7. u potpunosti ne provede, izuzev u organima državne službe
općina čiji su pojedini dijelovi … pripali drugom entitetu ili drugoj općini." Ustav FBiH čl. IX.11a and čl. V.1 tač. c) say the
same of cantonal ministries.

**The conduct** is the census by which the representation of the peoples among the namještenici of a body is measured. The cantonal
government supervises it under both laws (USK čl. 4 st. 2, FBiH čl. 4 st. 3) and has one composition of staff to judge. 'Okvirno'
(roughly) loosens how closely the staff must follow the census, not which census. A staff that happens to match both censuses
breaks neither law, but the measure each prescribes stays a different one.

**Changed after the comparison.** The blind version (commit c96966bb6) had only the measure as conduct: its `conflict` is now
`conflict_of_base`, unchanged. The first module takes a people's share among the namještenici as conduct and 'okvirno odražava' as an
open term. That shows a case the measure alone hides: where the share of 1991 is close enough to that of the last census, one staff
satisfies both laws. `conflict` now states the clash in shares, with that term as a hypothesis, and
`no_collision_if_roughly` the other case. The scope, the exception and the term on Annex 7 are those of the blind version.

**Both groups.** USK čl. 4 st. 1 names civil servants and namještenici together. It is read as measuring each group. In a ministry,
the witness, a balance between the groups would not help: the Constitution holds the whole ministry to 1991.

**The last census** is named by its year; the canton's law of 2017 came after the census of 2013. Were the 1991 census still the last,
the two would agree (`no_collision_if_1991_last`).

**Who.** The USK law governs "radno-pravni status državnih službenika i namještenika u organima uprave i upravnim
organizacijama Unsko-sanskog kantona" (čl. 1); the FBiH law the status of namještenici "u organima državne uprave
Federacije Bosne i Hercegovine …, kantona, grada i općina" (čl. 1). Both mean by namještenik a person doing the
supplementary or auxiliary work of the body (USK čl. 2 st. 2, 67; FBiH čl. 3, 6). USK čl. 93 extends that law to
municipal and other bodies "ako posebnim zakonom nije drugačije propisano"; those bodies are left out of the USK norm.

**Priority.** The norms are of different legal orders, so *specialis* and *posterior* do not order them, and neither has a
clause giving way to the other (USK čl. 84 st. 1 speaks only of "ovim Zakonom"; FBiH čl. 2 gives way to nothing). FBiH
čl. 79 told the cantons to repeal their own laws on namještenici.
-/

namespace BihLaw.Findings.Bih1389CrossCheck

open BihLaw

/-- The level of the body that employs the namještenik. -/
inductive Level where
  | federal
  | canton
  | cityOrMunicipality
  deriving DecidableEq, Repr

/-- A body of the civil service whose staff's national composition is measured. -/
structure Situation where
  level : Level
  /-- the staff measured includes namještenici -/
  namjestenici : Bool
  /-- a ministry of its government (Ustav čl. V.1 tač. c, IX.11a) -/
  ministry : Bool
  /-- a municipality of which parts fell to the other entity or to another municipality -/
  dividedMunicipality : Bool
  /-- the year of the last census -/
  lastCensus : Nat
  /-- one people's share of the canton's population in the census of 1991, per mille -/
  share1991 : Nat
  /-- its share in the last census, per mille -/
  shareLast : Nat
  deriving DecidableEq, Repr

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- "dok se Aneks 7. u potpunosti ne provede": met as long as Annex 7 is not fully implemented. -/
def annex7Pending : OpenTerm Situation :=
  { term := "dok se Aneks 7. u potpunosti ne provede", source := fbih "čl. 4 st. 2"
    decidedBy := "no body is named; the authorities applying the rule, under review by the courts"
    why := "neither the law nor the Constitution says when the implementation of Annex 7 is complete or who declares it" }

/-- USK čl. 4 st. 1: the last census. -/
def lastCensusRule : Norm Situation Nat :=
  { source := usk "čl. 4 st. 1"
    enacted := 20170816
    scope := fun s => s.level = .canton ∧ s.namjestenici = true
    deontic := .duty fun s c => c = s.lastCensus }

/-- FBiH čl. 4 st. 2, "izuzev u organima državne službe općina čiji su pojedini dijelovi … pripali …". -/
def dividedMunicipalities : Exception Situation :=
  { source := fbih "čl. 4 st. 2", holds := fun s => s.level = .cityOrMunicipality ∧ s.dividedMunicipality = true }

/-- FBiH čl. 4 st. 1 and 2, čl. 1: the census of 1991 until Annex 7 is fully implemented. -/
def census1991Rule : Norm Situation Nat :=
  { source := fbih "čl. 4 st. 2"
    enacted := 20050816
    scope := fun s => s.namjestenici = true ∧ annex7Pending.Holds s
    exceptions := [dividedMunicipalities]
    deontic := .duty fun _ c => c = 1991 }

/-- Ustav FBiH čl. V.1 tač. c) and IX.11a: "proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna
zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7." -/
def constitutionalRule : Norm Situation Nat :=
  { source := ustav "čl. V.1 tač. c, čl. IX.11a"
    scope := fun s => s.level = .canton ∧ s.ministry = true ∧ annex7Pending.Holds s
    deontic := .duty fun _ c => c = 1991 }

/-- A ministry of the canton with namještenici, after the census of 2013. The shares of the one people looked at are illustrative, not
census figures. -/
def witness : Situation :=
  { level := .canton, namjestenici := true, ministry := true, dividedMunicipality := false, lastCensus := 2013
    share1991 := 300, shareLast := 50 }

theorem unsettled : ¬ Settled lastCensusRule census1991Rule ∧ ¬ Settled census1991Rule lastCensusRule :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem federal_applies (h : Determined [annex7Pending] witness) : census1991Rule.applies witness := by
  refine ⟨⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  intro hd
  exact absurd hd.1 (by decide)

/-- The witness: the namještenici of a cantonal ministry, Annex 7 not yet fully implemented (the open term). The canton's law
measures their national composition by the census of 2013, the federal law by that of 1991. -/
theorem conflict_of_base (h : Determined [annex7Pending] witness) : GenuineConflict lastCensusRule census1991Rule :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, federal_applies h,
    fun _ hc => absurd (hc.1.symm.trans hc.2) (by decide)⟩, unsettled⟩

/-- The same clash of measures with the Constitution of the Federation, for a cantonal ministry. -/
theorem conflict_constitution (h : Determined [annex7Pending] witness) :
    GenuineConflict lastCensusRule constitutionalRule :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    fun _ hc => absurd (hc.1.symm.trans hc.2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the census of 1991 were the last, both name the same one. -/
theorem no_collision_if_1991_last (s : Situation) (h : s.lastCensus = 1991) :
    ¬ Collide lastCensusRule census1991Rule s :=
  fun hc => hc.2.2 1991 ⟨h.symm, rfl⟩

/-! ## In shares (added after the comparison) -/

/-- A people's share in the staff beside its share in the census the staff should reflect, per mille. -/
structure Composition where
  staff : Nat
  census : Nat
  deriving DecidableEq, Repr

/-- USK čl. 4 st. 1: "okvirno odražava". -/
def roughly : OpenTerm Composition :=
  { term := "okvirno odražava", source := usk "čl. 4 st. 1"
    decidedBy := "the cantonal Government and the other bodies that supervise the composition (USK čl. 4 st. 2)"
    why := "the law does not say how far the staff may depart from the census" }

/-- USK čl. 4 st. 1. The conduct is the people's share among the namještenici, per mille. -/
def lastCensusShare : Norm Situation Nat :=
  { lastCensusRule with deontic := .duty fun s c => roughly.Holds ⟨c, s.shareLast⟩ }

/-- FBiH čl. 4 st. 1 and 2: the share of 1991. -/
def census1991Share : Norm Situation Nat :=
  { census1991Rule with deontic := .duty fun s c => c = s.share1991 }

/-- The witness: a cantonal ministry, Annex 7 not fully implemented, and a people whose share of 1991 is held not to reflect the last
census even roughly (both open terms). No share among the namještenici meets both laws. -/
theorem conflict (h : Determined [annex7Pending] witness) (hr : ¬ roughly.Holds ⟨300, 50⟩) :
    GenuineConflict lastCensusShare census1991Share := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, federal_applies h, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : roughly.Holds ⟨c, 50⟩ := h₁
  have h₂ : c = 300 := h₂
  exact hr (h₂ ▸ h₁)

/-- Control: where the share of 1991 does roughly reflect the last census, it meets both laws. -/
theorem no_collision_if_roughly (s : Situation) (hr : roughly.Holds ⟨s.share1991, s.shareLast⟩) :
    ¬ Collide lastCensusShare census1991Share s :=
  fun hc => hc.2.2 s.share1991 ⟨hr, rfl⟩

end BihLaw.Findings.Bih1389CrossCheck
