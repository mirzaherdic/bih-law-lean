import BihLaw.Defeasible

/-!
# BIH-3590, second formalization (MH-2539)

Written from the claim and the articles alone. The norms are read as the court meets them when it fixes the sentence: it 'će učiniocu krivičnog djela odmjeriti kaznu u granicama
koje su zakonom propisane za to krivično djelo' (state čl. 48 st. 1; FBiH čl. 49 st. 1; RS čl. 52 st. 1, the same words). Each range is
therefore a permission (any length inside it may be chosen) and a duty (none outside it). 
State čl. 209 st. 1 asks where the offence that brought the money was committed (tač. a: 'na teritoriji dva entiteta') or which law
prescribes it (tač. b). The entity articles ask only that a law in the Federation (FBiH čl. 272 st. 1) or of Republika Srpska (RS čl. 263
st. 1) prescribes it, wherever it was committed. A fraud committed in both entities is prescribed by both, so its proceeds fall under the
state article and under that of the entity where they are laundered (state čl. 8 st. 1; FBiH čl. 12 st. 1; RS čl. 10 st. 1).

`conflict` is the pair with the FBiH code at the lower end, `conflict_fbih_upper` at the upper end, `conflict_rs` and `conflict_rs_fine`
the pair with the RS code (its maximum and its obligatory fine). The FBiH article leaves money 'velike vrijednosti' to st. 3 and gives no
amount: an open term, which the FBiH theorems assume not met.
-/

namespace BihLaw.Findings.Bih3590CrossCheck

structure Situation where
  /-- 'za koje zna da su pribavljeni počinjenjem krivičnog djela'. -/
  knowsOrigin : Bool
  /-- Receives, exchanges, holds, disposes of, uses in business, converts, transfers or conceals (the same list in the three codes). -/
  launders : Bool
  /-- The offence that brought the money was committed abroad, in all of BiH, in two entities, or in an entity and Brčko
  District (state tač. a). -/
  predicateCrossBorder : Bool
  /-- It is prescribed by a law at state level (state tač. b). -/
  predicateStateLaw : Bool
  /-- It is 'propisano zakonom u Federaciji'. -/
  predicateFbihLaw : Bool
  /-- It is 'propisanog zakonima Republike Srpske'. -/
  predicateRsLaw : Bool
  /-- The launderer also took part in that offence (st. 2 of each article). -/
  alsoPredicateOffender : Bool
  /-- The value in fening. -/
  valueFening : Nat
  /-- Several people joined to launder money, or it was done to finance terrorism (FBiH st. 4, RS st. 4). -/
  joinedGroup : Bool
  /-- 'iz koristoljublja': a fine may be added though not prescribed (state čl. 41 st. 4). -/
  forGain : Bool
  /-- Where the laundering is done. -/
  inBiH : Bool
  inFbih : Bool
  inRs : Bool
  /-- An adult, of sound mind, acting with intent, for whom no special rule on juveniles or young adults applies. -/
  ordinaryOffender : Bool
  /-- The offence was completed (not an attempt). -/
  completed : Bool
  /-- The court found a ground to go below the range (a statutory ground or 'osobito olakšavajuće okolnosti'). -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The sentence: prison in months, and whether a fine is added. -/
structure Sentence where
  months : Nat
  fine : Bool
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := article }

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- FBiH čl. 272 st. 3: 'Ako je novac ili imovinska korist iz stava (1) ovog člana velike vrijednosti'. -/
def greatValue : OpenTerm Situation :=
  { term := "velike vrijednosti"
    source := fbihSrc "čl. 272 st. 3"
    decidedBy := "the criminal court that tries the offence"
    why := "The FBiH code gives no amount for money or property gain of great value." }

/-- What the three articles have in common. -/
def Basic (s : Situation) : Prop :=
  s.knowsOrigin = true ∧ s.launders = true ∧ s.ordinaryOffender = true ∧ s.completed = true

/-- State čl. 209 st. 1: "Ko novac ili drugu imovinu za koje zna da su pribavljeni počinjenjem krivičnog djela primi, zamijeni, drži,
raspolaže njima, … a takav novac ili imovinska korist su pribavljeni počinjenjem krivičnog djela: a) u inozemstvu ili na teritoriji
cijele Bosne i Hercegovine ili na teritoriji dva entiteta ili na teritoriji jednog entiteta i Brčko Distrikta Bosne i Hercegovine ili
b) koje je propisano Krivičnim zakonom Bosne i Hercegovine ili drugim zakonom na državnom nivou, kaznit će se kaznom zatvora u
trajanju od jedne do osam godina." -/
def stateScope (s : Situation) : Prop :=
  s.inBiH = true ∧ Basic s ∧ (s.predicateCrossBorder = true ∨ s.predicateStateLaw = true)

/-- St. 2 (also the offender of the first offence), st. 3 (over 200.000 KM) and mitigation (čl. 49). -/
def stateExceptions : List (Exception Situation) :=
  [⟨stateSrc "čl. 209 st. 2", fun s => s.alsoPredicateOffender = true⟩,
    ⟨stateSrc "čl. 209 st. 3", fun s => 20000000 < s.valueFening⟩,
    ⟨stateSrc "čl. 49", fun s => s.mitigated = true⟩]

/-- The state range. A fine beside prison only for an offence for gain (čl. 41 st. 4). -/
def StateRange (s : Situation) (p : Sentence) : Prop :=
  12 ≤ p.months ∧ p.months ≤ 96 ∧ (p.fine = true → s.forGain = true)

def stateDuty : Norm Situation Sentence :=
  { source := stateSrc "čl. 209 st. 1", scope := stateScope, exceptions := stateExceptions, deontic := .duty StateRange }

def stateMay : Norm Situation Sentence :=
  { stateDuty with deontic := .permission StateRange }

/-- FBiH čl. 272 st. 1: "Ko novac ili drugu imovinu za koje zna da su pribavljeni učinjenjem krivičnog djela direktno ili indirektno
primi, … a takav novac ili imovinska korist su pribavljeni učinjenjem krivičnog djela koje je propisano zakonom u Federaciji, bit će
kažnjen kaznom zatvora od šest mjeseci do pet godina." -/
def fbihScope (s : Situation) : Prop :=
  s.inFbih = true ∧ Basic s ∧ s.predicateFbihLaw = true

/-- St. 2, st. 3 (great value), st. 4 (several who joined) and mitigation (čl. 50). -/
def fbihExceptions : List (Exception Situation) :=
  [⟨fbihSrc "čl. 272 st. 2", fun s => s.alsoPredicateOffender = true⟩,
    ⟨fbihSrc "čl. 272 st. 3", fun s => greatValue.Holds s⟩,
    ⟨fbihSrc "čl. 272 st. 4", fun s => s.joinedGroup = true⟩,
    ⟨fbihSrc "čl. 50", fun s => s.mitigated = true⟩]

/-- The FBiH range; a fine beside prison only for an offence for gain (čl. 41 st. 2). -/
def FbihRange (s : Situation) (p : Sentence) : Prop :=
  6 ≤ p.months ∧ p.months ≤ 60 ∧ (p.fine = true → s.forGain = true)

def fbihMay : Norm Situation Sentence :=
  { source := fbihSrc "čl. 272 st. 1", scope := fbihScope, exceptions := fbihExceptions, deontic := .permission FbihRange }

def fbihDuty : Norm Situation Sentence :=
  { fbihMay with deontic := .duty FbihRange }

/-- RS čl. 263 st. 1: "Ko novac ili drugu imovinu za koje zna da su pribavljeni izvršenjem krivičnog djela propisanog zakonima
Republike Srpske primi, zamijeni, drži, raspolaže njima, …, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom."
St. 2, st. 3 (over 200.000 KM), st. 4 and mitigation (čl. 53) are exceptions. -/
def rsDuty : Norm Situation Sentence :=
  { source := rsSrc "čl. 263 st. 1"
    scope := fun s => s.inRs = true ∧ Basic s ∧ s.predicateRsLaw = true
    exceptions := [⟨rsSrc "čl. 263 st. 2", fun s => s.alsoPredicateOffender = true⟩,
      ⟨rsSrc "čl. 263 st. 3", fun s => 20000000 < s.valueFening⟩,
      ⟨rsSrc "čl. 263 st. 4", fun s => s.joinedGroup = true⟩,
      ⟨rsSrc "čl. 53", fun s => s.mitigated = true⟩]
    deontic := .duty fun _ p => 12 ≤ p.months ∧ p.months ≤ 60 ∧ p.fine = true }

/-- A fraud was committed partly in each entity; both entity codes prescribe it. Someone who took no part in it knowingly receives
10.000 KM of its proceeds in the Federation. -/
def inFederation : Situation :=
  { knowsOrigin := true, launders := true, predicateCrossBorder := true, predicateStateLaw := false, predicateFbihLaw := true
    predicateRsLaw := true, alsoPredicateOffender := false, valueFening := 1000000, joinedGroup := false, forGain := false
    inBiH := true, inFbih := true, inRs := false
    ordinaryOffender := true, completed := true, mitigated := false }

/-- The same, with the money received in Republika Srpska. -/
def inSrpska : Situation := { inFederation with inFbih := false, inRs := true }

theorem state_applies : stateDuty.applies inFederation ∧ stateDuty.applies inSrpska := by
  constructor <;> constructor <;> simp [stateDuty, stateScope, stateExceptions, Basic, inSrpska, inFederation]

theorem fbih_applies (hv : ¬ greatValue.Holds inFederation) : fbihMay.applies inFederation := by
  refine ⟨by simp [fbihMay, fbihScope, Basic, inFederation], ?_⟩
  intro e he
  simp only [fbihMay, fbihExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact fun h => Bool.noConfusion h
  · exact hv
  · exact fun h => Bool.noConfusion h
  · exact fun h => Bool.noConfusion h

theorem rs_applies : rsDuty.applies inSrpska := by
  constructor <;> simp [rsDuty, Basic, inSrpska, inFederation]

/-- **BIH-3590**, Federation: six months are within the FBiH range and below the state minimum of one year. Different legal orders, and
neither yields. -/
theorem conflict (hv : ¬ greatValue.Holds inFederation) : GenuineConflict fbihMay stateDuty :=
  ⟨inFederation, ⟨fbih_applies hv, state_applies.1, ⟨6, false⟩, ⟨by decide, by decide, fun h => Bool.noConfusion h⟩,
      fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other end: eight years are within the state range and above the FBiH maximum of five. -/
theorem conflict_fbih_upper (hv : ¬ greatValue.Holds inFederation) : GenuineConflict stateMay fbihDuty :=
  ⟨inFederation, ⟨state_applies.1, fbih_applies hv, ⟨96, false⟩, ⟨by decide, by decide, fun h => Bool.noConfusion h⟩,
      fun hc => absurd hc.2.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **BIH-3590**, Republika Srpska: eight years are within the state range and above the RS maximum of five. No open term. -/
theorem conflict_rs : GenuineConflict stateMay rsDuty :=
  ⟨inSrpska, ⟨state_applies.2, rs_applies, ⟨96, false⟩, ⟨by decide, by decide, fun h => Bool.noConfusion h⟩,
      fun hc => absurd hc.2.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The fine: whoever did not act for gain may get no fine under the state code and must get one under the RS code. No sentence meets
both, whatever its length: a clash of two duties. -/
theorem conflict_rs_fine : GenuineConflict stateDuty rsDuty :=
  ⟨inSrpska, ⟨state_applies.2, rs_applies, fun _ hc => Bool.noConfusion (hc.1.2.2 hc.2.2.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3590CrossCheck
