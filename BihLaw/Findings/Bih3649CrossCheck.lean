import BihLaw.Defeasible

/-!
# BIH-3649, blind cross-check (MH-2720)

Independent second formalization, from the claim and the corpus text only. Čl. 241 st. 1 c and čl. 269 both punish the
responsible person who lets the company's money go elsewhere, so that its tax is not paid.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days (čl. 43 st. 1);
sentences are counted in full months and 30 days are written as one month. Mitigation (čl. 50, 51) lowers a minimum or gives a milder
kind of penalty; it never lifts a maximum.
-/

namespace BihLaw.Findings.Bih3649CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for the act: a fine, or prison in months. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, and a fine instead where `fineToo`. -/
def InRange (fineToo : Prop) (lo hi : Nat) : Sentence → Prop
  | .fine => fineToo
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- One responsible person of a legal person and one tax or other public debt of it. -/
structure Situation where
  /-- 'odgovorno lice u pravnom licu' (čl. 2 st. 5), in both articles -/
  responsiblePerson : Bool
  /-- 'po poreznom zakonodavstvu u Brčko distriktu lično odgovorno za porezne obaveze pravnog lica'. Zakon o Poreznoj upravi čl. 32 st. 1 makes
  the responsible person liable who after receiving the tax act allowed spending 'u bilo koje druge svrhe osim u svrhu plaćanja poreznih obaveza' -/
  personallyLiableForTax : Bool
  /-- 's ciljem pribavljanja protivpravne imovinske koristi za to pravno lice' -/
  aimsUnlawfulGainForEntity : Bool
  /-- 'uskrati plaćanje' of the debt -/
  withholdsPayment : Bool
  /-- the debt is a tax, not another 'fiskalna obaveza' -/
  isTax : Bool
  /-- 'odobrilo izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje porezne obaveze' -/
  approvesOtherSpending : Bool
  /-- 'time prouzrokovana nesposobnost pravnog lica za pravovremeno podmirenje porezne obaveze' -/
  causesInability : Bool
  /-- the unlawful gain in KM (čl. 241 st. 2) -/
  gain : Nat

/-- Čl. 241 st. 1 tač. c: 'Odgovorno lice u pravnom licu koje s ciljem pribavljanja protivpravne imovinske koristi za to pravno lice: … c)
uskrati plaćanje poreznih i drugih fiskalnih obaveza utvrđenih zakonom; … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' St. 2
takes the cases with a gain over 200.000 KM. A minimum of six months may be mitigated to 30 days, not to a fine (čl. 51 st. 1 e). -/
def abuseOfPowers : Norm Situation Sentence where
  source := kz "čl. 241 st. 1 tač. c, čl. 2 st. 5, čl. 49 st. 1"
  scope s := s.responsiblePerson = true ∧ s.aimsUnlawfulGainForEntity = true ∧ s.withholdsPayment = true
  exceptions := [{ source := kz "čl. 241 st. 2", holds := fun s => 200000 < s.gain }]
  deontic := .permission fun _ c => InRange False 6 60 c

/-- Čl. 269: 'Odgovorno lice u pravnom licu koje je po poreznom zakonodavstvu u Brčko distriktu lično odgovorno za porezne obaveze pravnog lica, a
koje je odobrilo izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje porezne obaveze pravnog lica, pa je time prouzrokovana
nesposobnost pravnog lica za pravovremeno podmirenje porezne obaveze, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' -/
def improperAllocation : Norm Situation Sentence where
  source := kz "čl. 269, čl. 2 st. 5, čl. 49 st. 1"
  scope s := s.responsiblePerson = true ∧ s.personallyLiableForTax = true ∧ s.approvesOtherSpending = true ∧
    s.isTax = true ∧ s.causesInability = true
  deontic := .duty fun _ c => InRange True 1 36 c

/-- A director who answers personally for the company's taxes approves spending its money on new stock, so that the company cannot and does
not pay 50.000 KM of tax. The aim is that the company keeps what it owes. -/
def witness : Situation :=
  { responsiblePerson := true, personallyLiableForTax := true, aimsUnlawfulGainForEntity := true, withholdsPayment := true
    isTax := true, approvesOtherSpending := true, causesInability := true, gain := 50000 }

/-- Only čl. 241: the money is there, and the director simply does not pay. -/
def refusal : Situation := { witness with approvesOtherSpending := false, causesInability := false }
/-- Only čl. 269: the spending serves somebody else, not a gain of the company. -/
def noGain : Situation := { witness with aimsUnlawfulGainForEntity := false, gain := 0 }

theorem unsettled : ¬ Settled abuseOfPowers improperAllocation ∧ ¬ Settled improperAllocation abuseOfPowers :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := refusal) (by simp [abuseOfPowers, refusal, witness]) (by simp [improperAllocation, refusal]))
    (not_moreSpecific_of (t := noGain) (by simp [improperAllocation, noGain, witness]) (by simp [abuseOfPowers, noGain]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director's one decision. One offence is described twice: the same person, decision, tax debt and loss of the public purse; the aim
and the personal liability are only something one description adds. Four years of prison are within čl. 241 st. 1 and above the maximum of
čl. 269. The conditions cross, and no clause gives either priority. -/
theorem conflict : GenuineConflict abuseOfPowers improperAllocation := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled⟩ <;>
    simp [abuseOfPowers, improperAllocation, witness, InRange]

/-- The other way round: a fine is within čl. 269 and not within čl. 241 st. 1. -/
theorem fine_only_in_269 : InRange True 1 36 .fine ∧ ¬ InRange False 6 60 .fine := by simp [InRange]

/-- Čl. 269 where the spending serves a gain of the company and the tax stays unpaid. -/
def allocationForGain : Norm Situation Sentence :=
  { improperAllocation with scope := fun s => improperAllocation.scope s ∧ s.aimsUnlawfulGainForEntity = true ∧ s.withholdsPayment = true }

/-- Control: if čl. 269 always implied that aim, it would be the special rule and prevail. Its words name no aim. -/
theorem settled_if_aim_implied : Settled allocationForGain abuseOfPowers :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, refusal, by simp [abuseOfPowers, refusal, witness],
     by simp [allocationForGain, improperAllocation, refusal]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange False 6 60 a ∧ InRange True 1 36 b := ⟨.prison 48, .prison 24, by simp [InRange]⟩

end BihLaw.Findings.Bih3649CrossCheck
