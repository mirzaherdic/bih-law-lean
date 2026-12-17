import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0193, cross-check (MH-453)

Second formalization, written without reading `BihLaw.Findings.Bih0193` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim (the finding's `defect`) in
MH-453 and the text in `corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/` (134/11 with the
later laws and decisions applied by the corpus scripts; no official consolidated text).

**The texts.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24):

* čl. 79 st. 1: "Porodična penzija poslije smrti osiguranika se određuje od invalidske penzije koja
  bi mu pripadala na dan smrti, a u procentu koji se utvrđuje prema broju članova porodice …";
  st. 2: after the death of a "korisnik starosne ili invalidske penzije", from the pension that
  belonged to him.
* čl. 69 (as 111/21 replaced it): "Pravo na porodičnu penziju imaju članovi porodice umrlog
  osiguranika koji je na dan smrti ispunjavao uslove za starosnu ili invalidsku penziju i članovi
  porodice umrlog korisnika starosne ili invalidske penzije."
* čl. 41: "Pravo na starosnu penziju ima osiguranik kada navrši 65 godina života i najmanje 15
  godina staža osiguranja." (čl. 42: earlier ages with 40 years of penzijski staž, 58 and 35 years
  for a woman, the police at 40 years; čl. 43 lowers the age for staž with increased duration.)
* čl. 60 (st. 1 as 103/15 čl. 8 amended it): st. 1 "Pravo na invalidsku penziju ima osiguranik kod
  koga je gubitak sposobnosti za rad prouzrokovan povredom van rada ili bolešću, nastao prije
  ispunjenja uslova za starosnu penziju u pogledu godina života iz člana 41. ovog zakona, pod uslovom
  da do nastanka invalidnosti ima pet godina staža osiguranja ili deset godina penzijskog staža.";
  st. 2: reduced capacity established after 58 (five / ten years); st. 3: loss caused by an injury
  at work or an occupational disease, whatever the staž; st. 4: before 35, two years of staž.
* čl. 61: "Invalidska penzija se određuje na isti način kao i starosna penzija."
* čl. 49 st. 3 (loss of capacity), čl. 50–53 (injury at work, occupational disease; čl. 52 treats a
  war injury alike), čl. 70 and 71 (family members; a widow aged 50 on the day of death, čl. 71 st. 1
  tač. a), čl. 87 (st. 2: insured persons of čl. 12–14 take the old-age pension without ending
  insurance), čl. 12 tač. a (a craftsman is a self-employed insured person).

**The impossible duty.** A self-employed craftsman (čl. 12 tač. a), aged 67 with 30 years of staž
osiguranja and no staž with increased duration, is insured and has not claimed his old-age pension.
He dies of a heart attack. On the day of death he met čl. 41, so his widow (62, čl. 71 st. 1 tač. a)
has the right (čl. 69). He was not a pensioner, so čl. 79 st. 1 governs the amount: the Fund must
determine it from "invalidske penzije koja bi mu pripadala na dan smrti". None would belong to him:
his loss of capacity came from illness after 65, so čl. 60 st. 1 does not give it ("nastao prije
ispunjenja uslova … u pogledu godina života"), st. 3 needs an injury at work or occupational disease,
st. 4 an age below 35, and st. 2 a reduced, not lost, capacity. No determination complies (`defect`).
The same holds for every insured person who dies, not a pensioner, of an illness or an injury outside
work that arose at 65 or later, whoever survives him (`impossible_of_late_illness`).

**Readings.**

* *"invalidske penzije koja bi mu pripadala na dan smrti" is the invalidity pension the deceased
  would be entitled to under čl. 60 on the day of death* (the claim's reading). The conditional
  ("bi … pripadala") supposes his invalidity on that day, since he was never assessed; it does not
  suppose away the conditions of čl. 60. Compliance is encoded so: the determination takes the
  invalidity pension as its base, **and** that pension would belong to him (`InvalidityDue`).
  *The other reading:* "invalidska penzija" names only the method of computation (čl. 61: as an
  old-age pension, with čl. 62–63's minimum staž), whatever the entitlement; on that reading the
  Fund can always comply (`meetable_on_computation_reading`). This module proves the defect on the
  claim's reading only; which reading the act takes is discussed in the finding's explanation.
* *The loss of capacity in the hypothesis arises when it happened in fact* (here, at death, of
  illness). Its cause is the actual cause (illness, not an injury at work).
* *čl. 60 st. 2* (reduced capacity "sa pravom na prekvalifikaciju ili dokvalifikaciju") is encoded
  without the retraining condition, which only widens it; it still needs a reduced, not a lost,
  capacity, and a death is a loss.
* *Old-age conditions* (čl. 41, čl. 42 st. 1–3) enter the scope through čl. 69; čl. 43 lowers the age
  only for staž with increased duration, which the situation type leaves out (insured persons without
  it: the claim's witness is one; with it, čl. 60 st. 1's age is lower still and nothing changes).
* *The family member's own conditions* (čl. 70–75) are one `Bool`; in the witness a widow of 62
  (čl. 71 st. 1 tač. a). čl. 94 (a member convicted for the death) is not the case.
* *No exception* in the act takes čl. 79 st. 1 away for a deceased who met the old-age conditions;
  st. 2 covers only a deceased "korisnik" of a pension.
-/

namespace BihLaw.Findings.Bih0193CrossCheck

open BihLaw

/-- The cause of the deceased's loss of capacity (čl. 49 st. 4, čl. 50–53). -/
inductive Cause where
  /-- an injury outside work or an illness ("povreda van rada ili bolest") -/
  | outsideWork
  /-- an injury at work or an occupational disease (čl. 50–53; čl. 52 treats a war injury alike) -/
  | atWork
  deriving Repr, DecidableEq

/-- The degree of incapacity (čl. 49 st. 2–3). -/
inductive Capacity where
  | reduced
  | lost
  deriving Repr, DecidableEq

/-- The death of an insured person whose family claims a family pension. The situation type covers
insured persons without staž with increased duration (čl. 43 does not apply). -/
structure Death where
  /-- the deceased was an "osiguranik" on the day of death -/
  insured : Bool
  /-- the deceased was a "korisnik starosne ili invalidske penzije" (čl. 79 st. 2) -/
  pensioner : Bool
  /-- the deceased was a woman (čl. 42 st. 2) -/
  female : Bool
  /-- the deceased was a police officer of čl. 42 st. 3 -/
  police : Bool
  /-- age on the day of death, in years -/
  ageAtDeath : Nat
  /-- years of staž osiguranja -/
  insuranceYears : Nat
  /-- years of penzijski staž -/
  pensionYears : Nat
  /-- the cause of the incapacity on the day of death -/
  cause : Cause
  /-- the degree of incapacity on the day of death -/
  capacity : Capacity
  /-- the age at which the incapacity arose, in years -/
  onsetAge : Nat
  /-- a family member (čl. 70) meets his or her own conditions (čl. 71–75) -/
  memberQualifies : Bool
  deriving Repr, DecidableEq

/-- How the Fund determines the family pension: whether its base is the invalidity pension that
would belong to the deceased. -/
structure Determination where
  fromInvalidityPension : Bool
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- The old-age conditions on the day of death: čl. 41 (65 years of age and 15 of staž osiguranja),
čl. 42 st. 1 (60 and 40 of penzijski staž), st. 2 (a woman, 58 and 35 of staž osiguranja), st. 3
(the police, 40 of penzijski staž). -/
def OldAgeMet (d : Death) : Prop :=
  (65 ≤ d.ageAtDeath ∧ 15 ≤ d.insuranceYears) ∨ (60 ≤ d.ageAtDeath ∧ 40 ≤ d.pensionYears) ∨
    (d.female = true ∧ 58 ≤ d.ageAtDeath ∧ 35 ≤ d.insuranceYears) ∨
    (d.police = true ∧ 40 ≤ d.pensionYears)

/-- An invalidity pension would belong to the deceased on the day of death (čl. 60): st. 1, a loss
from an injury outside work or illness, arisen before 65, with five years of staž osiguranja or ten
of penzijski staž; st. 4, the same before 35 with two years of staž osiguranja; st. 3, a loss from an
injury at work or occupational disease; st. 2, a reduced capacity established after 58, with five or
ten years. -/
def InvalidityDue (d : Death) : Prop :=
  (d.capacity = .lost ∧ d.cause = .outsideWork ∧ d.onsetAge < 65 ∧
      (5 ≤ d.insuranceYears ∨ 10 ≤ d.pensionYears)) ∨
    (d.capacity = .lost ∧ d.cause = .outsideWork ∧ d.onsetAge < 35 ∧ 2 ≤ d.insuranceYears) ∨
    (d.capacity = .lost ∧ d.cause = .atWork) ∨
    (d.capacity = .reduced ∧ 58 < d.onsetAge ∧ (5 ≤ d.insuranceYears ∨ 10 ≤ d.pensionYears))

/-- The determination complies with čl. 79 st. 1: it takes as base the invalidity pension, and an
invalidity pension would belong to the deceased on the day of death. -/
def Compliant (d : Death) (c : Determination) : Prop :=
  c.fromInvalidityPension = true ∧ InvalidityDue d

/-- čl. 79 st. 1 with čl. 69 and čl. 70–75. Conditions: the death of an "osiguranik" who was not a
pensioner (st. 2 covers those), who "na dan smrti ispunjavao uslove za starosnu ili invalidsku
penziju" (čl. 69), and a family member who qualifies. Duty: the Fund determines the family pension
"od invalidske penzije koja bi mu pripadala na dan smrti". -/
def familyPensionSt1 : Norm Death Determination :=
  { source := zpio "čl. 79 st. 1; čl. 69"
    scope := fun d => d.insured = true ∧ d.pensioner = false ∧ (OldAgeMet d ∨ InvalidityDue d) ∧
      d.memberQualifies = true
    deontic := .duty Compliant }

/-- The witness: a self-employed craftsman, 67, with 30 years of staž osiguranja, insured and not a
pensioner, dies of a heart attack (illness, loss of capacity arisen at 67); his widow qualifies. -/
def witness : Death :=
  { insured := true, pensioner := false, female := false, police := false, ageAtDeath := 67,
    insuranceYears := 30, pensionYears := 30, cause := .outsideWork, capacity := .lost,
    onsetAge := 67, memberQualifies := true }

theorem not_invalidityDue_witness : ¬ InvalidityDue witness := by
  simp [InvalidityDue, witness]

/-- An insured craftsman of 67 who met the old-age conditions dies of a heart attack: čl. 79 st. 1
governs his widow's family pension, and no determination complies, since no invalidity pension would
belong to him on the day of death (čl. 60). -/
theorem defect : ImpossibleDuty familyPensionSt1 :=
  (impossibleDuty_iff (n := familyPensionSt1) rfl).2
    ⟨witness,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inl ⟨by decide, by decide⟩), rfl⟩,
      fun _ ⟨_, h⟩ => not_invalidityDue_witness h⟩

/-- The same for every insured person, not a pensioner, who met the old-age conditions and whose
loss of capacity from illness or an injury outside work arose at 65 or later. -/
theorem impossible_of_late_illness (d : Death) (hi : d.insured = true) (hp : d.pensioner = false)
    (ho : OldAgeMet d) (hm : d.memberQualifies = true) (hc : d.cause = .outsideWork)
    (hl : d.capacity = .lost) (ha : 65 ≤ d.onsetAge) :
    ImpossibleDutyAt familyPensionSt1 d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi, hp, Or.inl ho, hm⟩, fun c ⟨_, h⟩ => ?_⟩
  rcases h with ⟨_, _, h, _⟩ | ⟨_, _, h, _⟩ | ⟨_, h⟩ | ⟨h, _⟩
  · omega
  · omega
  · rw [hc] at h; cases h
  · rw [hl] at h; cases h

/-- Control: had the loss arisen before 65 (a heart attack at 64), the Fund could comply. -/
theorem possible_before_65 : Compliant { witness with ageAtDeath := 64, onsetAge := 64 } ⟨true⟩ :=
  ⟨rfl, Or.inl ⟨rfl, rfl, by decide, Or.inl (by decide)⟩⟩

/-- Control: the death of a pensioner is outside čl. 79 st. 1 (st. 2 governs it). -/
theorem pensioner_outside (d : Death) (h : d.pensioner = true) : ¬ familyPensionSt1.applies d :=
  fun ⟨⟨_, hp, _⟩, _⟩ => by rw [h] at hp; cases hp

/-- The other reading: if "invalidska penzija" only names the method of computation (čl. 61), a
determination from it always complies, and there is no defect. -/
theorem meetable_on_computation_reading :
    ¬ ImpossibleDuty { familyPensionSt1 with
        deontic := .duty fun (_ : Death) (c : Determination) => c.fromInvalidityPension = true } :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨true⟩, rfl⟩

end BihLaw.Findings.Bih0193CrossCheck
