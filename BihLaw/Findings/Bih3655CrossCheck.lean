import BihLaw.Defeasible

/-!
# BIH-3655, blind cross-check (MH-2718)

Independent second formalization, from the claim and the corpus text only. Čl. 258 punishes whoever uses another's firm or mark to
deceive a buyer; čl. 259 st. 1 punishes whoever puts goods on the market with a label that is false on their origin.

Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days
to 20 years (čl. 43 st. 1). Under čl. 50 the court may go below a minimum, to the limits of čl. 51 st. 1. Sentences are counted in full months;
30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3655CrossCheck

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

/-- Čl. 258: 'kaznom zatvora do jedne godine'. A fine beside it is possible only for an offence 'iz koristoljublja' (čl. 41 st. 5); a fine in its place only where
čl. 50 is met (čl. 51 st. 1 tač. f). -/
def UpToOneYear (mitigating forGain : Bool) (c : Sentence) : Prop :=
  (1 ≤ c.prison ∧ c.prison ≤ 12 ∧ (c.fine = true → forGain = true)) ∨ (mitigating = true ∧ c.prison = 0 ∧ c.fine = true)

/-- Čl. 259 st. 1: 'kaznom zatvora do tri godine i novčanom kaznom', both together; čl. 51 st. 1 tač. f lets a fine take the place of the prison. -/
def UpToThreeYearsAndFine (mitigating : Bool) (c : Sentence) : Prop :=
  c.fine = true ∧ c.prison ≤ 36 ∧ (1 ≤ c.prison ∨ mitigating = true)

/-- What the false data on the label concern. -/
structure Label where
  /-- 'sadržaju, vrsti … ili kvalitetu' do not match -/
  falseContent : Bool
  /-- 'porijeklu' does not match: the goods were made elsewhere -/
  falsePlace : Bool
  /-- the goods were made by another maker than the one named -/
  falseMaker : Bool

/-- One seller's dealing with goods or services. -/
structure Situation where
  /-- 'u cilju obmane kupca ili korisnika usluga' -/
  deceivesBuyerOrUser : Bool
  /-- 's ciljem obmane kupaca' -/
  deceivesBuyers : Bool
  /-- 'posluži tuđom firmom, žigom, zaštitnim znakom ili posebnom oznakom robe' -/
  usesAnothersFirmOrMark : Bool
  /-- 'unese pojedina obilježja tuđe oznake u svoju firmu, žig, zaštitni znak ili posebnu oznaku robe' -/
  copiesFeatures : Bool
  /-- 'stavi u promet proizvode' -/
  marketsProducts : Bool
  label : Label
  /-- weight or quality below what is usual for such products -/
  belowUsual : Bool
  /-- no label though one is prescribed -/
  prescribedLabelMissing : Bool
  /-- 'iz koristoljublja' (čl. 41 st. 5) -/
  forGain : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 259 st. 1: 'Ko s ciljem obmane kupaca stavi u promet proizvode s oznakom u koju su uneseni podaci koji ne odgovaraju sadržaju, vrsti, porijeklu ili kvalitetu
proizvoda, ili stavi u promet proizvode koji po svojoj težini ili kvalitetu ne odgovaraju onome što se redovno pretpostavlja kod takvih proizvoda, ili stavi u
promet proizvode bez oznake …, kaznit će se kaznom zatvora do tri godine i novčanom kaznom.' 'Porijeklo' is read here narrowly, as the place; `makerAsOrigin`
below reads it as the maker too. -/
def deceivingBuyers : Norm Situation Sentence where
  source := kz "čl. 259 st. 1, čl. 49 st. 1"
  scope s := s.deceivesBuyers = true ∧ s.marketsProducts = true ∧
    ((s.label.falseContent = true ∨ s.label.falsePlace = true) ∨ s.belowUsual = true ∨ s.prescribedLabelMissing = true)
  deontic := .permission fun s c => UpToThreeYearsAndFine s.mitigating c

/-- Čl. 258: 'Ko se u cilju obmane kupca ili korisnika usluga posluži tuđom firmom, žigom, zaštitnim znakom ili posebnom oznakom robe ili unese pojedina obilježja
tuđe oznake u svoju firmu, žig, zaštitni znak ili posebnu oznaku robe, kaznit će se kaznom zatvora do jedne godine.' -/
def usingAnothersFirm : Norm Situation Sentence where
  source := kz "čl. 258, čl. 49 st. 1"
  scope s := s.deceivesBuyerOrUser = true ∧ (s.usesAnothersFirmOrMark = true ∨ s.copiesFeatures = true)
  deontic := .duty fun s c => UpToOneYear s.mitigating s.forGain c

/-- A trader sells jam with a label 'made by' a known firm in another town, giving its name and seat. The jam was made in the trader's own workshop in Brčko. The
buyers are to believe that it comes from that firm. The label is false on the maker and on the place. -/
def witness : Situation :=
  { deceivesBuyerOrUser := true, deceivesBuyers := true, usesAnothersFirmOrMark := true, copiesFeatures := false, marketsProducts := true
    label := ⟨false, true, true⟩, belowUsual := false, prescribedLabelMissing := false, forGain := true, mitigating := false }

/-- Only čl. 259: a label with the trader's own firm and a false country of origin. -/
def falseCountry : Situation := { witness with usesAnothersFirmOrMark := false, label := ⟨false, true, false⟩ }

/-- Only čl. 258: a repair shop uses another's firm to win customers for its services. -/
def services : Situation :=
  { witness with deceivesBuyers := false, marketsProducts := false, label := ⟨false, false, false⟩ }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled deceivingBuyers usingAnothersFirm ∧ ¬ Settled usingAnothersFirm deceivingBuyers :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := falseCountry) (by simp [deceivingBuyers, falseCountry, witness]) (by simp [usingAnothersFirm, falseCountry, witness]))
    (not_moreSpecific_of (t := services) (by simp [usingAnothersFirm, services, witness]) (by simp [deceivingBuyers, services, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The trader who sells jam under the name of another firm. Two years of prison and a fine are within čl. 259 st. 1; čl. 258 allows at most one year. -/
theorem conflict : GenuineConflict deceivingBuyers usingAnothersFirm := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨24, true⟩, ?_, ?_⟩⟩, unsettled⟩
  · simp [deceivingBuyers, witness]
  · simp [deceivingBuyers, witness]
  · simp [usingAnothersFirm, witness]
  · simp [usingAnothersFirm, witness]
  · simp [UpToThreeYearsAndFine, UpToOneYear, witness]
  · simp [UpToThreeYearsAndFine, UpToOneYear, witness]

/-- Čl. 259 st. 1 with a false maker as false 'porijeklo'. -/
def makerAsOrigin : Norm Situation Sentence :=
  { deceivingBuyers with
    scope := fun s => s.deceivesBuyers = true ∧ s.marketsProducts = true ∧
      ((s.label.falseContent = true ∨ s.label.falsePlace = true ∨ s.label.falseMaker = true) ∨ s.belowUsual = true ∨
        s.prescribedLabelMissing = true) }

/-- Control: on that reading the conflict holds also where the place on the label is true and only the maker is false. -/
theorem conflict_maker_as_origin :
    GenuineConflictAt makerAsOrigin usingAnothersFirm { witness with label := ⟨false, false, true⟩ } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨24, true⟩, ?_, ?_⟩⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := falseCountry) (by simp [makerAsOrigin, falseCountry, witness]) (by simp [usingAnothersFirm, falseCountry, witness]))
    (not_moreSpecific_of (t := services) (by simp [usingAnothersFirm, services, witness]) (by simp [makerAsOrigin, services, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [makerAsOrigin, witness]
  · simp [makerAsOrigin, deceivingBuyers, witness]
  · simp [usingAnothersFirm, witness]
  · simp [usingAnothersFirm, witness]
  · simp [makerAsOrigin, deceivingBuyers, UpToThreeYearsAndFine]
  · simp [usingAnothersFirm, UpToOneYear]

/-- Control: on the narrow reading of 'porijeklo' a label false on the maker alone is no case of čl. 259 st. 1, so nothing collides there. -/
theorem no_collision_if_place_only :
    ¬ Collide deceivingBuyers usingAnothersFirm { witness with label := ⟨false, false, true⟩ } := by
  intro h
  have := h.1.1
  simp [deceivingBuyers, witness] at this

/-- Control: the ceiling binds also with mitigating circumstances and for an offence for gain. -/
theorem two_years_never_under_258 (m g : Bool) :
    UpToThreeYearsAndFine m ⟨24, true⟩ ∧ ¬ UpToOneYear m g ⟨24, true⟩ := by
  simp [UpToThreeYearsAndFine, UpToOneYear]

/-- Control: some sentences honour both, as six months and a fine for an offence for gain (čl. 41 st. 5). The clash is what one article allows and the other
forbids, not that no sentence fits. -/
theorem some_sentence_fits_both : UpToThreeYearsAndFine false ⟨6, true⟩ ∧ UpToOneYear false true ⟨6, true⟩ := by
  simp [UpToThreeYearsAndFine, UpToOneYear]

/-- Control: were the one act two offences (čl. 54 st. 1), for the firm whose name is used and for the buyers, each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ x y, UpToThreeYearsAndFine false x ∧ UpToOneYear false false y :=
  ⟨⟨24, true⟩, ⟨6, false⟩, by simp [UpToThreeYearsAndFine], by simp [UpToOneYear]⟩

end BihLaw.Findings.Bih3655CrossCheck
