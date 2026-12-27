import BihLaw.Defeasible

/-!
# BIH-3576, blind cross-check (MH-2537)

Independent second formalization, from the claim and the corpus text only. Čl. 210 (tax evasion) and čl. 216 (customs fraud) both
punish the importer who keeps VAT due at import from being paid with a forged document. The court must keep to the range of the offence
(čl. 48 st. 1: 'u granicama koje su zakonom propisane za to krivično djelo'). Each article is written whole, with its amounts. The
sentences used lie above a ceiling, so mitigation (čl. 49, 50), which lowers floors only, does not matter.
-/

namespace BihLaw.Findings.Bih3576CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The main punishment for the one offence (čl. 40, čl. 41 st. 3). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison without a fine in its place, in months. Where the article names no maximum it is the general one of čl. 42 st. 1,
twenty years: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def FineOrPrison (hi : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- One act of one person about one charge owed to Bosnia and Herzegovina. -/
structure Situation where
  /-- the charge is one of the 'davanja propisana poreznim zakonodavstvom Bosne i Hercegovine' -/
  taxLawCharge : Bool
  /-- the charge is 'carina' or one of the 'druge dadžbine koje se plaćaju pri uvozu robe' -/
  dueAtImport : Bool
  /-- 'nepružanjem zahtijevanih podataka ili pružanjem lažnih podataka' on facts that bear on the amount owed -/
  falseOrMissingData : Bool
  /-- payment is in fact avoided ('izbjegne da plati') -/
  evaded : Bool
  /-- 'u namjeri da on ili ko drugi izbjegne plaćanje' -/
  intentToEvade : Bool
  /-- 'načini ili podnese carinskom organu krivotvorenu carinsku ispravu, uvjerenje ili drugi dokument koji je lažan' -/
  forgedDocument : Bool
  /-- the amount of the charge, in KM -/
  amount : Nat

/-- The ranges of čl. 210: st. 1 'od šest mjeseci do pet godina'; st. 3, over 50.000 KM, 'od jedne do deset godina'; st. 4, over
200.000 KM, 'od najmanje tri godine'. -/
def EvasionRange (amount : Nat) : Penalty → Prop :=
  if 200000 < amount then Prison 36 240 else if 50000 < amount then Prison 12 120 else Prison 6 60

/-- The ranges of čl. 216: st. 1 'novčanom kaznom ili kaznom zatvora do tri godine'; st. 2, over 20.000 KM, 'od jedne do deset godina';
st. 3, over 80.000 KM, 'najmanje tri godine'. -/
def CustomsRange (amount : Nat) : Penalty → Prop :=
  if 80000 < amount then Prison 36 240 else if 20000 < amount then Prison 12 120 else FineOrPrison 36

/-- Čl. 210 st. 1: 'Ko izbjegne da plati davanja propisana poreznim zakonodavstvom Bosne i Hercegovine nepružanjem zahtijevanih podataka
ili pružanjem lažnih podataka o svojim stečenim oporezivim prihodima ili o drugim činjenicama koje su od uticaja na utvrđivanje iznosa
obaveza, a iznos poreza čije se plaćanje izbjegava prelazi iznos od 10.000 KM'. St. 2 (a false claim for a refund) is another act and
left out. -/
def taxEvasion : Norm Situation Penalty where
  source := kz "čl. 210 st. 1, 3 i 4, čl. 48 st. 1"
  scope s := s.taxLawCharge = true ∧ s.falseOrMissingData = true ∧ s.evaded = true ∧ 10000 < s.amount
  deontic := .duty fun s p => EvasionRange s.amount p

/-- Čl. 216 st. 1: 'Ko u namjeri da on ili ko drugi izbjegne plaćanje carine ili drugih dadžbina koje se plaćaju pri uvozu robe, a čiji
iznos prelazi 5.000 KM, načini ili podnese carinskom organu krivotvorenu carinsku ispravu, uvjerenje ili drugi dokument koji je lažan'. -/
def customsFraud : Norm Situation Penalty where
  source := kz "čl. 216 st. 1, 2 i 3, čl. 48 st. 1"
  scope s := s.dueAtImport = true ∧ s.intentToEvade = true ∧ s.forgedDocument = true ∧ 5000 < s.amount
  deontic := .permission fun s p => CustomsRange s.amount p

/-- An importer hands the customs office a forged invoice with a lower price, and VAT of 30.000 KM on the import is not paid. VAT is laid
down by the Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 and later) also for 'uvoz dobara' (čl. 3 tač. 2, čl. 11). -/
def witness : Situation :=
  { taxLawCharge := true, dueAtImport := true, falseOrMissingData := true, evaded := true, intentToEvade := true
    forgedDocument := true, amount := 30000 }

/-- The same with 90.000 KM of VAT. -/
def witnessLarge : Situation := { witness with amount := 90000 }

/-- Only čl. 210: VAT on sales inside the country. -/
def domesticTax : Situation := { witness with dueAtImport := false, forgedDocument := false }

/-- Only čl. 216: the customs office sees through the forged invoice and the charge is paid. -/
def fraudFailed : Situation := { witness with evaded := false }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled customsFraud taxEvasion ∧ ¬ Settled taxEvasion customsFraud :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := fraudFailed)
      (by simp [customsFraud, fraudFailed, witness]) (by simp [taxEvasion, fraudFailed, witness]))
    (not_moreSpecific_of (t := domesticTax)
      (by simp [taxEvasion, domesticTax, witness]) (by simp [customsFraud, domesticTax, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The importer of `witness` meets both articles: false data avoided a tax over 10.000 KM, and a forged document was handed in to avoid a
charge due at import of over 20.000 KM. Seven years of prison lie in the range of čl. 216 st. 2 and above that of čl. 210 st. 1. -/
theorem conflict : GenuineConflict customsFraud taxEvasion := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 84, ?_, ?_⟩, unsettled⟩
  · simp [customsFraud, witness]
  · simp [taxEvasion, witness]
  · simp [CustomsRange, witness, Prison]
  · simp [EvasionRange, witness, Prison]

/-- The second pair of the claim: at 90.000 KM twelve years lie in the range of čl. 216 st. 3 and above that of čl. 210 st. 3. -/
theorem conflict_large : GenuineConflictAt customsFraud taxEvasion witnessLarge := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 144, ?_, ?_⟩, unsettled⟩
  · simp [customsFraud, witnessLarge, witness]
  · simp [taxEvasion, witnessLarge, witness]
  · simp [CustomsRange, witnessLarge, witness, Prison]
  · simp [EvasionRange, witnessLarge, witness, Prison]

/-- Control: over 200.000 KM the two ranges are the same. -/
theorem same_range_above (n : Nat) (h : 200000 < n) : CustomsRange n = EvasionRange n := by
  have h' : 80000 < n := by omega
  simp [CustomsRange, EvasionRange, h, h']

/-- Control: were the act two offences (čl. 53 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
debt and the same loss to the public purse. -/
theorem no_collision_if_two : ∃ a b : Penalty, CustomsRange 30000 a ∧ EvasionRange 30000 b :=
  ⟨.prison 84, .prison 60, by simp [CustomsRange, Prison], by simp [EvasionRange, Prison]⟩

end BihLaw.Findings.Bih3576CrossCheck
