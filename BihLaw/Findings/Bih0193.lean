import BihLaw.Defects

/-!
# BIH-0193: the family pension after an insured person who died past 65 must be determined from 'the invalidity pension that would have belonged to him' (RS ZPIO čl. 79 st. 1), and none can belong to him (čl. 60 st. 1, 103/15)

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation). Čl. 69 as replaced by 111/21 čl. 1; čl. 60 st. 1 as
amended by 103/15; čl. 41, 42, 70, 71 and 79 the 134/11 text, unchanged. Formalized in MH-134.

The duty. 'Porodična penzija poslije smrti osiguranika se određuje od invalidske penzije koja bi mu pripadala na dan
smrti, a u procentu koji se utvrđuje prema broju članova porodice koji imaju pravo na penziju' (čl. 79 st. 1). The
Fund decides on family pensions and determines them (čl. 122). St. 2 covers the death of a pensioner ('korisnika
starosne ili invalidske penzije'), not of an insured person.

Who has the right. 'Pravo na porodičnu penziju imaju članovi porodice umrlog osiguranika koji je na dan smrti
ispunjavao uslove za starosnu ili invalidsku penziju …' (čl. 69, 111/21). The old-age conditions: 65 years of age and
15 years of staž osiguranja (čl. 41), or before 65 the conditions of čl. 42 st. 1–2.

What makes it impossible. 'Pravo na invalidsku penziju ima osiguranik kod koga je gubitak sposobnosti za rad
prouzrokovan povredom van rada ili bolešću, nastao prije ispunjenja uslova za starosnu penziju u pogledu godina života
iz člana 41. ovog zakona, pod uslovom da do nastanka invalidnosti ima pet godina staža osiguranja ili deset godina
penzijskog staža' (čl. 60 st. 1); st. 2 gives it for reduced capacity (not loss) established after 58 with a right to
retraining; st. 3 for a loss caused by an injury at work or a professional disease, whatever the staž; st. 4 lowers
st. 1's staž to two years up to the age of 35.

Modelling choices.
* Situation: the deceased (insured at death, or a pensioner), his age at death, staž osiguranja and penzijski staž
  in whole years, sex, the cause of death, whether he already met the conditions of an invalidity pension before he
  died (an invalidity established and čl. 60 met), and whether a family member (čl. 70) meets the conditions of the
  right (čl. 71–75). Left out of the situation type, as in every norm alike: staž with increased duration (čl. 43
  lowers the age limit of čl. 41; whether čl. 60 st. 1 then means the lowered limit is open) and the police officers
  of čl. 42 st. 3.
* 'Koja bi mu pripadala na dan smrti' is read as the act reads it: the invalidity pension the deceased would have had
  if the loss of working capacity had arisen on the day of death, from the cause of death (the counterfactual the
  words already make, since a dead person does not become an invalid), or the one he already had a right to. It
  belongs only if čl. 60 gives it: st. 1 (or st. 4) for illness or an injury outside work before 65, st. 3 for an
  injury at work or a professional disease. St. 2 is for reduced capacity, not loss, and the fiction is a loss.
* Conduct: the pension the Fund takes as the base of the family pension. Compliance is what čl. 79 st. 1 asks and
  what the act makes possible: the base is the invalidity pension, and an invalidity pension would belong to the
  deceased (`WouldBelong`, from čl. 60).
* The reading is the finding's: a reader who takes 'koja bi mu pripadala' as a way of computing the amount only
  (čl. 61: 'Invalidska penzija se određuje na isti način kao i starosna penzija'), ignoring čl. 60's entitlement
  conditions, makes the duty meetable. Against that reading: 'pripadala' names an entitlement, and čl. 60 st. 1 (as
  narrowed by 103/15) excludes exactly this case.
* No exception: čl. 79 has no 'izuzetno' or 'osim', and no provision sends the death of an insured person to st. 2.
-/

namespace BihLaw.Findings.Bih0193

open BihLaw

/-- The cause of the deceased's death (čl. 49 st. 4 lists the causes of invalidity). -/
inductive Cause where
  | illness
  | injuryOutsideWork
  | injuryAtWork
  | professionalDisease
  deriving DecidableEq, Repr

/-- The death of an insured person or pensioner, as the Fund sees it when a family pension is claimed. -/
structure Death where
  /-- The deceased was an insured person ('osiguranik') on the day of death, not a pensioner. -/
  insured : Bool
  /-- Age at death, in completed years. -/
  age : Nat
  /-- Staž osiguranja, in completed years. -/
  stazOsiguranja : Nat
  /-- Penzijski staž, in completed years. -/
  penzijskiStaz : Nat
  /-- The deceased was a woman (čl. 42 st. 2). -/
  woman : Bool
  cause : Cause
  /-- Before death an invalidity had been established and the conditions of čl. 60 for an invalidity pension were
  met. -/
  invalidityPensionConditionsMet : Bool
  /-- A family member (čl. 70) meets the conditions of the right to a family pension (čl. 71–75). -/
  memberEntitled : Bool
  deriving Repr

/-- The base the Fund takes for the family pension. -/
inductive Base where
  | invalidityPension
  | oldAgePension
  | other
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- The conditions of an old-age pension on the day of death. čl. 41: "Pravo na starosnu penziju ima osiguranik kada
navrši 65 godina života i najmanje 15 godina staža osiguranja."; čl. 42 st. 1: "… kada navrši 60 godina života i 40
godina penzijskog staža."; st. 2: "Osiguranik žena koja nema navršenih 65 godina života ima pravo na starosnu penziju
kada navrši 58 godina života i 35 godina staža osiguranja." -/
def OldAgeConditions (d : Death) : Prop :=
  (65 ≤ d.age ∧ 15 ≤ d.stazOsiguranja) ∨ (60 ≤ d.age ∧ 40 ≤ d.penzijskiStaz) ∨
    (d.woman = true ∧ 58 ≤ d.age ∧ 35 ≤ d.stazOsiguranja)

/-- An invalidity pension would belong to the deceased on the day of death: he already met its conditions, or a loss
of working capacity arising that day from the cause of death would give him one under čl. 60. st. 1: illness or an
injury outside work, the loss "nastao prije ispunjenja uslova za starosnu penziju u pogledu godina života iz člana
41. ovog zakona" (before 65), with five years of staž osiguranja or ten of penzijski staž; st. 4: up to 35, two years
of staž osiguranja; st. 3: "Osiguranik kod koga je gubitak sposobnosti za rad prouzrokovan povredom na radu ili
profesionalnom bolešću ima pravo na invalidsku penziju bez obzira na dužinu penzijskog staža." -/
def WouldBelong (d : Death) : Prop :=
  d.invalidityPensionConditionsMet = true ∨
  ((d.cause = .illness ∨ d.cause = .injuryOutsideWork) ∧ d.age < 65 ∧
    (5 ≤ d.stazOsiguranja ∨ 10 ≤ d.penzijskiStaz ∨ (d.age < 35 ∧ 2 ≤ d.stazOsiguranja))) ∨
  (d.cause = .injuryAtWork ∨ d.cause = .professionalDisease)

/-- čl. 79 st. 1: "Porodična penzija poslije smrti osiguranika se određuje od invalidske penzije koja bi mu pripadala
na dan smrti, a u procentu koji se utvrđuje prema broju članova porodice koji imaju pravo na penziju."

Conditions encoded: the deceased was an insured person (not a pensioner: st. 2); on the day of death he met the
conditions for an old-age or an invalidity pension (čl. 69, 111/21: 'koji je na dan smrti ispunjavao uslove za
starosnu ili invalidsku penziju'); a family member has the right. Compliant: the Fund determines the family pension
from the invalidity pension, and one would belong to the deceased. -/
def familyPensionBase : Norm Death Base :=
  { source := src "čl. 79 st. 1"
    enacted := 20120101
    scope := fun d => d.insured = true ∧ (OldAgeConditions d ∨ d.invalidityPensionConditionsMet = true) ∧
      d.memberEntitled = true
    deontic := .duty fun d b => b = .invalidityPension ∧ WouldBelong d }

/-- Witness: a self-employed craftsman (čl. 10 st. 1 tač. b, čl. 12 tač. a), aged 67, with 30 years of staž
osiguranja, still insured and not retired (čl. 87 st. 2 lets such insured persons take an old-age pension without
ending insurance), dies of a heart attack. His widow, aged 62, has the right (čl. 71 st. 1 tač. a). -/
def witness : Death :=
  { insured := true, age := 67, stazOsiguranja := 30, penzijskiStaz := 30, woman := false, cause := .illness,
    invalidityPensionConditionsMet := false, memberEntitled := true }

/-- The witness in words: on the day of death the craftsman met the old-age conditions of čl. 41 (67 years, 30 of
staž), so under čl. 69 his widow has the right to a family pension, and čl. 79 st. 1 requires the Fund to determine it
from the invalidity pension that would have belonged to him that day. None would: he had no invalidity before death,
and a loss of capacity from illness arising at 67 arises after the age of čl. 41, which čl. 60 st. 1 (103/15) requires
it to precede; st. 3 needs an injury at work or a professional disease, st. 2 a reduced capacity. No base the Fund can
take complies with čl. 79 st. 1. -/
theorem defect : ImpossibleDuty familyPensionBase :=
  ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Or.inl ⟨by decide, by decide⟩), rfl⟩,
    fun _ ⟨_, hw⟩ => by
      rcases hw with h | ⟨_, h, _⟩ | h
      · exact Bool.noConfusion h
      · exact absurd h (by decide)
      · rcases h with h | h <;> exact Cause.noConfusion h⟩

/-- Control: had the same craftsman died at 64, with the same staž, of the same illness, the invalidity pension
would belong to him under čl. 60 st. 1, and the Fund complies by taking it as the base. -/
theorem meetable_before_65 : WouldBelong { witness with age := 64 } :=
  Or.inr (Or.inl ⟨Or.inl rfl, by decide, Or.inl (by decide)⟩)

/-- Control: had he died at 67 of an injury at work, čl. 60 st. 3 would give the invalidity pension whatever his
age, and the duty would be meetable. -/
theorem meetable_injury_at_work : WouldBelong { witness with cause := .injuryAtWork } :=
  Or.inr (Or.inr (Or.inl rfl))

/-- The defect is confined to deaths at 65 or later from illness or an injury outside work, of an insured person who
had not already met the conditions of an invalidity pension: everywhere else the duty can be met. -/
theorem impossible_only_past_65 (d : Death) (h : familyPensionBase.applies d)
    (hn : ∀ b, ¬ (b = Base.invalidityPension ∧ WouldBelong d)) :
    65 ≤ d.age ∧ (d.cause = .illness ∨ d.cause = .injuryOutsideWork) ∧
      d.invalidityPensionConditionsMet = false := by
  have hw : ¬ WouldBelong d := fun hw => hn .invalidityPension ⟨rfl, hw⟩
  have hinv : d.invalidityPensionConditionsMet = false := by
    cases e : d.invalidityPensionConditionsMet
    · rfl
    · exact absurd (Or.inl e) hw
  have hcause : d.cause = .illness ∨ d.cause = .injuryOutsideWork := by
    cases e : d.cause with
    | illness => exact Or.inl rfl
    | injuryOutsideWork => exact Or.inr rfl
    | injuryAtWork => exact absurd (Or.inr (Or.inr (Or.inl e))) hw
    | professionalDisease => exact absurd (Or.inr (Or.inr (Or.inr e))) hw
  refine ⟨?_, hcause, hinv⟩
  obtain ⟨⟨_, hold, _⟩, _⟩ := h
  rcases hold with (⟨h65, _⟩ | ⟨h60, h40⟩ | ⟨_, h58, h35⟩) | hm
  · exact h65
  · apply Classical.byContradiction
    intro hlt
    exact hw (Or.inr (Or.inl ⟨hcause, by omega, Or.inr (Or.inl (by omega))⟩))
  · apply Classical.byContradiction
    intro hlt
    exact hw (Or.inr (Or.inl ⟨hcause, by omega, Or.inl (by omega)⟩))
  · rw [hinv] at hm; exact Bool.noConfusion hm

end BihLaw.Findings.Bih0193
