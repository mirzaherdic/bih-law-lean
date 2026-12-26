import BihLaw.Defeasible

/-!
# BIH-2248, blind cross-check (MH-1965)

Independent second formalization, from the claim and the corpus text only. Čl. 264 (use of another's firm name or mark) and čl. 265
st. 1 (deceiving buyers) both punish the seller who, to deceive buyers, puts goods on the market with a label naming another firm as
their maker: up to one year, and up to three years with a fine. The court must keep to the band of the offence (čl. 49 st. 1).
Mitigation (čl. 50, 51) only lowers a sentence; the witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2248CrossCheck

/-- The sentence for the one offence: prison in full months (at least 30 days, čl. 43 st. 1, written as one month) and whether a fine
is added. -/
structure Penalty where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One intentional act of one seller or service provider. -/
structure Situation where
  /-- 's ciljem obmane kupaca' / 'u cilju obmane kupca' -/
  aimDeceiveBuyers : Bool
  /-- 'u cilju obmane … korisnika usluga' -/
  aimDeceiveServiceUsers : Bool
  /-- 'posluži tuđom tvrtkom, žigom, zaštitnim znakom ili posebnom oznakom robe' -/
  usesAnothersNameOrMark : Bool
  /-- 'unese pojedina obilježja tuđe oznake u svoju tvrtku, žig, zaštitni znak ili posebnu oznaku robe' -/
  copiesFeaturesIntoOwnMark : Bool
  /-- 'stavi u promet proizvode' -/
  putsProductsOnMarket : Bool
  /-- the label holds data that do not match who made the product -/
  labelFalseOnMaker : Bool
  /-- the label holds data that do not match where the product was made -/
  labelFalseOnPlace : Bool
  /-- the label holds data that do not match 'sadržaju, vrsti … ili kakvoći proizvoda' -/
  labelFalseOnContentKindQuality : Bool
  /-- the products 'po svojoj težini ili kakvoći ne odgovaraju onome što se redovno pretpostavlja kod takvih proizvoda' -/
  belowUsualWeightOrQuality : Bool
  /-- 'bez oznake o sadržaju, vrsti, porijeklu ili kakvoći proizvoda kad je takva oznaka propisana' -/
  prescribedLabelMissing : Bool
  /-- the act is done 'iz koristoljublja' (čl. 41 st. 2) -/
  fromGreed : Bool

/-- Čl. 265 st. 1: 'kaznom zatvora do tri godine i novčanom kaznom'. -/
def DeceptionBand (p : Penalty) : Prop := 1 ≤ p.months ∧ p.months ≤ 36 ∧ p.fine = true

/-- Čl. 265 st. 1: 'Ko s ciljem obmane kupaca stavi u promet proizvode s oznakom u koju su uneseni podaci koji ne odgovaraju sadržaju,
vrsti, porijeklu ili kakvoći proizvoda, ili stavi u promet proizvode koji po svojoj težini ili kakvoći ne odgovaraju onome što se
redovno pretpostavlja kod takvih proizvoda, ili stavi u promet proizvode bez oznake … kad je takva oznaka propisana'. 'Porijeklo' is
not defined in the act; it is read as the maker or the place. The witness label is false on both, so it meets the narrower readings
too. -/
def buyerDeception : Norm Situation Penalty where
  source := kz "čl. 265 st. 1, čl. 49 st. 1"
  scope s := s.aimDeceiveBuyers = true ∧ s.putsProductsOnMarket = true ∧
    (s.labelFalseOnMaker = true ∨ s.labelFalseOnPlace = true ∨ s.labelFalseOnContentKindQuality = true ∨
      s.belowUsualWeightOrQuality = true ∨ s.prescribedLabelMissing = true)
  deontic := .permission fun _ p => DeceptionBand p

/-- Čl. 264: 'kaznom zatvora do jedne godine'. A fine is not laid down; čl. 41 st. 2 lets the court add one for an act done from greed. -/
def NameBand (s : Situation) (p : Penalty) : Prop :=
  1 ≤ p.months ∧ p.months ≤ 12 ∧ (p.fine = true → s.fromGreed = true)

/-- Čl. 264: 'Ko se u cilju obmane kupca ili korisnika usluga posluži tuđom tvrtkom, žigom, zaštitnim znakom ili posebnom oznakom robe
ili unese pojedina obilježja tuđe oznake u svoju tvrtku, žig, zaštitni znak ili posebnu oznaku robe'. -/
def anothersName : Norm Situation Penalty where
  source := kz "čl. 264, čl. 49 st. 1"
  scope s := (s.aimDeceiveBuyers = true ∨ s.aimDeceiveServiceUsers = true) ∧
    (s.usesAnothersNameOrMark = true ∨ s.copiesFeaturesIntoOwnMark = true)
  deontic := .duty NameBand

/-- To deceive buyers and earn more, a trader sells shoes with a label that names a known firm from another town as their maker. The
trader made them. -/
def witness : Situation :=
  { aimDeceiveBuyers := true, aimDeceiveServiceUsers := false, usesAnothersNameOrMark := true
    copiesFeaturesIntoOwnMark := false, putsProductsOnMarket := true, labelFalseOnMaker := true, labelFalseOnPlace := true
    labelFalseOnContentKindQuality := false, belowUsualWeightOrQuality := false, prescribedLabelMissing := false
    fromGreed := true }

/-- Only čl. 264: a repairer offers services under another firm's name; no product is sold. -/
def serviceUnderAnothersName : Situation :=
  { witness with aimDeceiveBuyers := false, aimDeceiveServiceUsers := true, putsProductsOnMarket := false
                 labelFalseOnMaker := false, labelFalseOnPlace := false }

/-- Only čl. 265 st. 1: goods under the trader's own name with a false place of origin. -/
def falsePlaceOnly : Situation := { witness with usesAnothersNameOrMark := false, labelFalseOnMaker := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled buyerDeception anothersName ∧ ¬ Settled anothersName buyerDeception :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := falsePlaceOnly)
      (by simp [buyerDeception, falsePlaceOnly, witness]) (by simp [anothersName, falsePlaceOnly, witness]))
    (not_moreSpecific_of (t := serviceUnderAnothersName)
      (by simp [anothersName, serviceUnderAnothersName, witness])
      (by simp [buyerDeception, serviceUnderAnothersName, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The trader puts products on the market with a label whose data do not match their origin (čl. 265 st. 1), and by that label uses
another's firm name to deceive buyers (čl. 264). Two years of prison with a fine lie in the band of čl. 265 st. 1 and above the
ceiling of čl. 264. -/
theorem conflict : GenuineConflict buyerDeception anothersName := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨24, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [buyerDeception, witness]
  · simp [buyerDeception]
  · simp [anothersName, witness]
  · simp [anothersName]
  · simp [DeceptionBand]
  · simp [NameBand]

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), for instance because čl. 264 also protects the firm
whose name is used, the court would fix a sentence for each in its own band. The finding rests on their being one offence described
twice: both descriptions rest on the same label and the same deception of buyers, and čl. 265 st. 1 names no harm that čl. 264
leaves out. -/
theorem no_collision_if_two : ∃ a b : Penalty, DeceptionBand a ∧ NameBand witness b :=
  ⟨⟨24, true⟩, ⟨6, false⟩, by simp [DeceptionBand], by simp [NameBand]⟩

end BihLaw.Findings.Bih2248CrossCheck
