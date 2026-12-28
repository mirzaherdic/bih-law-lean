import BihLaw.Defeasible

/-!
# BIH-3657, blind cross-check (MH-2718)

Independent second formalization, from the claim and the corpus text only. Čl. 267a punishes whoever makes a declared tax uncollectable by moving
property; čl. 269 punishes the person liable for a company's taxes who approves the use of its funds for other purposes, so that it cannot pay in time.

Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days
to 20 years (čl. 43 st. 1). Under čl. 50 the court may go below a minimum, to the limits of čl. 51 st. 1. Sentences are counted in full months;
30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3657CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for one offence: months of prison (0: none), and whether a fine is imposed. -/
structure Sentence where
  prison : Nat
  fine : Bool

/-- 'novčanom kaznom ili kaznom zatvora do …': a fine alone, or prison up to `hi` months. A fine beside prison is possible only for an offence
'iz koristoljublja' (čl. 41 st. 5). -/
def FineOrPrison (forGain : Bool) (hi : Nat) (c : Sentence) : Prop :=
  (c.prison = 0 ∧ c.fine = true) ∨ (1 ≤ c.prison ∧ c.prison ≤ hi ∧ (c.fine = true → forGain = true))

/-- 'kaznom zatvora od … do …': prison from `lo` (`low` where čl. 50 is met) to `hi` months. A fine alone is never enough: čl. 51 st. 1 allows it only
where no minimum is laid down (f). -/
def PrisonFrom (mitigating forGain : Bool) (lo low hi : Nat) (c : Sentence) : Prop :=
  (if mitigating then low else lo) ≤ c.prison ∧ 1 ≤ c.prison ∧ c.prison ≤ hi ∧ (c.fine = true → forGain = true)

/-- What a person did with property from which a tax was to be paid. -/
structure Situation where
  /-- 'Odgovorno lice u pravnom licu' (čl. 2 st. 5) -/
  responsiblePerson : Bool
  /-- 'po poreznom zakonodavstvu … lično odgovorno za porezne obaveze pravnog lica' (Zakon o Poreznoj upravi čl. 32: who lets the funds be spent
  otherwise after receipt of a tax act) -/
  personallyLiable : Bool
  /-- 'odobrilo izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje porezne obaveze' -/
  approvesOtherUse : Bool
  /-- 'time prouzrokovana nesposobnost pravnog lica za pravovremeno podmirenje porezne obaveze' -/
  cannotPayInTime : Bool
  /-- 'prenosom ili otuđenjem imovine, gašenjem privrednog subjekta ili na drugi način' -/
  movesAssetsOrOther : Bool
  /-- 'onemogući naplatu' -/
  collectionPrevented : Bool
  /-- 'prijavljenog poreza' -/
  declared : Bool
  /-- the tax whose payment is avoided, in KM -/
  amount : Nat
  /-- 'iz koristoljublja' (čl. 41 st. 5) -/
  forGain : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 269: 'Odgovorno lice u pravnom licu koje je po poreznom zakonodavstvu u Brčko distriktu lično odgovorno za porezne obaveze pravnog lica, a koje je odobrilo
izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje porezne obaveze pravnog lica, pa je time prouzrokovana nesposobnost pravnog lica za
pravovremeno podmirenje porezne obaveze, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' No amount and no declaration is asked for. -/
def divertingFunds : Norm Situation Sentence where
  source := kz "čl. 269, čl. 49 st. 1"
  scope s := s.responsiblePerson = true ∧ s.personallyLiable = true ∧ s.approvesOtherUse = true ∧ s.cannotPayInTime = true
  deontic := .permission fun s c => FineOrPrison s.forGain 36 c

/-- Čl. 267a st. 3: 'Ko izvrši djelo iz stava 1 ovog člana, a iznos poreza čije se plaćanje izbjegava prelazi 200.000 KM, kaznit će se kaznom zatvora najmanje tri
godine'; st. 1: 'Ko prenosom ili otuđenjem imovine, gašenjem privrednog subjekta ili na drugi način onemogući naplatu prijavljenog poreza propisanog poreznim
zakonodavstvom Brčko distrikta'. The most is 20 years (čl. 43 st. 1). St. 2 (one to ten years, over '100.0000 KM', a slip in the text) gives way to st. 3
above 200.000 KM. St. 4 (the tax paid) only lets the court waive the penalty; the tax is unpaid in the witness. -/
def taxMadeUncollectable : Norm Situation Sentence where
  source := kz "čl. 267a st. 3, st. 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.movesAssetsOrOther = true ∧ s.collectionPrevented = true ∧ s.declared = true ∧ 200000 < s.amount
  deontic := .duty fun s c => PrisonFrom s.mitigating s.forGain 36 12 240 c

/-- A company declares 300.000 KM of tax. After it gets the order to pay, its director, who then answers for the tax, approves the transfer of all its money and
machines to another firm for that firm's needs. The company can pay nothing when the tax falls due, and the Tax Administration finds nothing to collect from. -/
def witness : Situation :=
  { responsiblePerson := true, personallyLiable := true, approvesOtherUse := true, cannotPayInTime := true, movesAssetsOrOther := true
    collectionPrevented := true, declared := true, amount := 300000, forGain := false, mitigating := false }

/-- Only čl. 269: the same with a tax of 20.000 KM, which is paid late and can still be collected. -/
def late : Situation := { witness with collectionPrevented := false, amount := 20000 }

/-- Only čl. 267a: a trader gives away their own property to escape their own tax. -/
def trader : Situation :=
  { witness with responsiblePerson := false, personallyLiable := false, approvesOtherUse := false, cannotPayInTime := false }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled divertingFunds taxMadeUncollectable ∧ ¬ Settled taxMadeUncollectable divertingFunds :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := late) (by simp [divertingFunds, late, witness]) (by simp [taxMadeUncollectable, late, witness]))
    (not_moreSpecific_of (t := trader) (by simp [taxMadeUncollectable, trader, witness]) (by simp [divertingFunds, trader, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director who empties the company. One sentence has to be prison of at least three years (čl. 267a st. 3), and may be a fine alone (čl. 269). -/
theorem conflict : GenuineConflict divertingFunds taxMadeUncollectable := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨0, true⟩, ?_, ?_⟩⟩, unsettled⟩
  · simp [divertingFunds, witness]
  · simp [divertingFunds, witness]
  · simp [taxMadeUncollectable, witness]
  · simp [taxMadeUncollectable, witness]
  · simp [FineOrPrison, PrisonFrom, witness]
  · simp [FineOrPrison, PrisonFrom, witness]

/-- Čl. 269 for taxes over 200.000 KM alone: the comparison amount by amount. -/
def divertingLarge : Norm Situation Sentence :=
  { divertingFunds with scope := fun s => divertingFunds.scope s ∧ 200000 < s.amount }

/-- Only čl. 269, over 200.000 KM: a tax the authority assessed itself, not declared. -/
def assessed : Situation := { witness with declared := false }

/-- Control: the conditions cross also for taxes over 200.000 KM alone. -/
theorem unsettled_large : ¬ Settled divertingLarge taxMadeUncollectable ∧ ¬ Settled taxMadeUncollectable divertingLarge :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := assessed) (by simp [divertingLarge, divertingFunds, assessed, witness]) (by simp [taxMadeUncollectable, assessed, witness]))
    (not_moreSpecific_of (t := trader) (by simp [taxMadeUncollectable, trader, witness]) (by simp [divertingLarge, divertingFunds, trader, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the ranges touch at exactly three years, the one length of prison both allow. The clash is that čl. 269 allows a fine and any shorter prison. -/
theorem three_years_fit_both :
    FineOrPrison false 36 ⟨36, false⟩ ∧ PrisonFrom false false 36 12 240 ⟨36, false⟩ := by simp [FineOrPrison, PrisonFrom]

/-- Control: the clash does not depend on the absence of mitigating circumstances. Čl. 51 st. 1 lowers the prison sentence and gives no fine in its place,
whatever the case. -/
theorem fine_never_enough (m g h : Bool) :
    FineOrPrison g 36 ⟨0, true⟩ ∧ ¬ PrisonFrom m h 36 12 240 ⟨0, true⟩ := by
  simp [FineOrPrison, PrisonFrom]

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ x y, FineOrPrison false 36 x ∧ PrisonFrom false false 36 12 240 y :=
  ⟨⟨0, true⟩, ⟨48, false⟩, by simp [FineOrPrison], by simp [PrisonFrom]⟩

end BihLaw.Findings.Bih3657CrossCheck
