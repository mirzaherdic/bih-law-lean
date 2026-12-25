import BihLaw.Defeasible

/-!
# BIH-1391, cross-check (MH-1337)

National composition of the employees of the bodies of Zapadnohercegovački kanton: by the last census (canton) against
by the 1991 census until Annex 7 is fully implemented (FBiH).

Written from the claim and the articles in `corpus/` alone, before the first module was opened.

The blind version (`conflict_of_base`): what collides is the census that is the measure of the composition, which each law fixes: the conduct is the census the
body, and the government that supervises it (čl. 4 st. 2 and st. 3), measure by. It is not claimed that a given staff
list breaks one of the laws: where the two censuses give nearly the same shares, one staff could satisfy both.

The Constitution of the Federation takes the federal side for the canton's ministries (čl. V.1 c): 'Takva
proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7.').

Extended after the comparison with the first module, as BIH-1389 was: 'okvirno odražava' is an open term, and where the
1991 share of a people roughly reflects the last census one composition meets both laws. `conflict` is therefore stated
for a people's share among the employees and takes that determination as a hypothesis; `conflict_constitution` is the
same against the Constitution, `no_collision_if_roughly` the other case. Scope, exception and the term on Annex 7 are
those of the blind version.

Whether Annex 7 is 'u potpunosti' implemented is an open term; the federal rule holds until it is.

Priority. ŽZH law čl. 62 says that on the canton's territory 'se prestaje primjenjivati' the federal law (49/05).
It is a clause of another legal order, so it settles nothing here (`Norm.overrides` works within one order); the
federal law does not yield to cantonal laws: its čl. 79 obliges the cantons to repeal ('staviti van snage') their
own laws on employees. Which law governs at all is a separate question and is not decided here.
-/

namespace BihLaw.Findings.Bih1391CrossCheck

open BihLaw

/-- The body the employee works in. ŽZH law čl. 1: 'tijelima državne uprave Županije Zapadnohercegovačke …,
grada i općina'; FBiH law čl. 1: 'organima državne uprave Federacije …, kantona, grada i općina'. Bodies of
another kind (courts, prosecutors, assemblies' services: ŽZH čl. 56, FBiH čl. 73) are `other`. -/
inductive Body where
  | federal | cantonal | city | municipal | other
  deriving DecidableEq

structure Situation where
  body : Body
  /-- the body belongs to Zapadnohercegovački kanton, its cities or municipalities -/
  inCanton : Bool
  /-- a municipality parts of which fell to the other entity or another municipality (FBiH law čl. 4 st. 2) -/
  splitMunicipality : Bool
  /-- the year of the last census of the population -/
  lastCensus : Nat
  /-- the body is a ministry of the canton (Constitution čl. V.1 c)) -/
  ministry : Bool
  /-- a people's share of the canton's population in the 1991 census, per mille -/
  share1991 : Nat
  /-- its share in the last census, per mille -/
  shareLast : Nat

/-- The census (its year) by which the national composition of the employees is measured. -/
abbrev Census := Nat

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

/-- 'dok se Aneks 7. u potpunosti ne provede': whether Annex 7 has been fully implemented. -/
def annex7Implemented : OpenTerm Situation where
  term := "dok se Aneks 7. u potpunosti ne provede"
  source := fedLaw "čl. 4 st. 2"
  decidedBy := "not named in the text; in a dispute the competent court"
  why := "the law sets no measure or date for the full implementation of Annex 7"

/-- ŽZH law čl. 4 st. 1: 'Struktura namještenika u tijelima državne službe u Županiji okvirno odražava nacionalnu
strukturu stanovništva Županije, prema posljednjem popisu stanovništva.' -/
def cantonLastCensus : Norm Situation Census where
  source := cantonLaw "čl. 4 st. 1"
  enacted := 20081118
  scope := InCantonScope
  deontic := .duty fun s c => c = s.lastCensus

/-- FBiH law čl. 4 st. 2: '… izuzev u organima državne službe općina čiji su pojedini dijelovi, prema Dejtonskom
sporazumu i prema odlukama Visokog predstavnika, pripali drugom entitetu ili drugoj općini.' -/
def splitException : Exception Situation where
  source := fedLaw "čl. 4 st. 2"
  holds := fun s => s.body = .municipal ∧ s.splitMunicipality = true

/-- FBiH law čl. 4 st. 1: 'U organima državne službe Federacije, kantona, grada i općine … bit će srazmjerno
zastupljeni.' St. 2: 'Kao ustavno načelo proporcionalna zastupljenost bazirat će se na popisu stanovništva iz
1991.godine dok se Aneks 7. u potpunosti ne provede'. -/
def federal1991 : Norm Situation Census where
  source := fedLaw "čl. 4 st. 2"
  enacted := 20050816
  scope := fun s => InFederalScope s ∧ ¬ annex7Implemented.Holds s
  exceptions := [splitException]
  deontic := .duty fun _ c => c = 1991

/-- A ministry of the canton; the last census is that of 2013. The shares are illustrative, not census figures. -/
def witness : Situation where
  body := .cantonal
  inCanton := true
  splitMunicipality := false
  lastCensus := 2013
  ministry := true
  share1991 := 300
  shareLast := 50

/-- Witness: a ministry of the canton, the last census being later than 1991, Annex 7 not determined to be fully
implemented (the hypothesis). The canton's law measures the employees' national composition by the last census, the
federal law by that of 1991. -/
theorem conflict_of_base (h : ¬ annex7Implemented.Holds witness) : GenuineConflict cantonLastCensus federal1991 := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · simp [Norm.applies, cantonLastCensus, InCantonScope, witness]
  · refine ⟨⟨by simp [InFederalScope, witness], h⟩, ?_⟩
    simp [federal1991, splitException, witness]
  · intro c ⟨h1, h2⟩
    have h3 : (2013 : Nat) = 1991 := h1.symm.trans h2
    exact absurd h3 (by decide)
  · exact unsettled_of_order_ne (by simp [cantonLastCensus, federal1991, cantonLaw, fedLaw])
      (fun h => h) (fun h => h)

/-! ## In shares (after the comparison) -/

/-- 'okvirno odražava': whether a people's share `t` (per mille) among the employees roughly reflects its share of the
population in the last census. -/
def roughly (_t : Nat) : OpenTerm Situation where
  term := "okvirno odražava"
  source := cantonLaw "čl. 4 st. 1"
  decidedBy := "the cantonal Government and the mayors, who supervise the composition (čl. 4 st. 2)"
  why := "the law sets no permitted departure from the census shares"

/-- `cantonLastCensus` in shares: the share among the employees roughly reflects the last census. -/
def cantonShare : Norm Situation Nat where
  source := cantonLastCensus.source
  enacted := cantonLastCensus.enacted
  scope := cantonLastCensus.scope
  deontic := .duty fun s t => (roughly t).Holds s

/-- `federal1991` in shares: the share among the employees is that of the 1991 census. -/
def federalShare : Norm Situation Nat where
  source := federal1991.source
  enacted := federal1991.enacted
  scope := federal1991.scope
  exceptions := federal1991.exceptions
  deontic := .duty fun s t => t = s.share1991

/-- Constitution of the Federation, čl. V.1 c): the canton will 'osigurati da konstitutivni narodi i pripadnici grupe
Ostalih budu proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa
popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7.' -/
def constitutionShare : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)", article := "čl. V.1 tač. c" }
  scope := fun s => s.inCanton = true ∧ s.body = .cantonal ∧ s.ministry = true ∧ ¬ annex7Implemented.Holds s
  deontic := .duty fun s t => t = s.share1991

theorem canton_share_applies : cantonShare.applies witness := by
  simp [Norm.applies, cantonShare, cantonLastCensus, InCantonScope, witness]

/-- Witness: a people with 300 per mille of the canton's population in 1991 and 50 in the last census, among the
employees of a cantonal ministry. If Annex 7 is not fully implemented and 300 does not roughly reflect the last census
(both open terms), no share meets both laws. -/
theorem conflict (h : ¬ annex7Implemented.Holds witness) (hr : ¬ (roughly witness.share1991).Holds witness) :
    GenuineConflict cantonShare federalShare := by
  refine ⟨witness, ⟨canton_share_applies, ⟨⟨by simp [InFederalScope, witness], h⟩, ?_⟩, ?_⟩, ?_⟩
  · simp [federalShare, federal1991, splitException, witness]
  · intro t ⟨h1, h2⟩
    have h2 : t = witness.share1991 := h2
    subst h2
    exact hr h1
  · exact unsettled_of_order_ne
      (by simp [cantonShare, federalShare, cantonLastCensus, federal1991, cantonLaw, fedLaw]) (fun h => h) (fun h => h)

/-- The same against the Constitution, whether or not the federal employees law binds the canton. -/
theorem conflict_constitution (h : ¬ annex7Implemented.Holds witness)
    (hr : ¬ (roughly witness.share1991).Holds witness) : GenuineConflict cantonShare constitutionShare := by
  refine ⟨witness, ⟨canton_share_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h⟩, ?_⟩, ?_⟩
  · intro t ⟨h1, h2⟩
    have h2 : t = witness.share1991 := h2
    subst h2
    exact hr h1
  · exact unsettled_of_order_ne (by simp [cantonShare, constitutionShare, cantonLastCensus, cantonLaw])
      (fun h => h) (fun h => h)

/-- Where the 1991 share roughly reflects the last census, that share meets both laws. -/
theorem no_collision_if_roughly (s : Situation) (h : (roughly s.share1991).Holds s) :
    ¬ Collide cantonShare federalShare s :=
  fun hc => hc.2.2 s.share1991 ⟨h, rfl⟩

end BihLaw.Findings.Bih1391CrossCheck
