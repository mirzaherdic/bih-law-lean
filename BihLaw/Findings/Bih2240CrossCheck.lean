import BihLaw.Defeasible

/-!
# BIH-2240, blind cross-check (MH-1948)

Independent second formalization, from the claim and the corpus text only. Čl. 247 st. 1 tač. c (abuse of powers in business) and
čl. 273 st. 2 (tax evasion) both punish the responsible person of a company who by false data keeps its tax from being paid: up to
five, and up to ten years. The court must keep to the band of the offence (čl. 49 st. 1). Mitigation (čl. 50, 51) lowers floors
only and is not needed: the witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2240CrossCheck

/-- The sentence for the one offence. A fine added as 'sporedna kazna' (čl. 41 st. 2) changes neither band. -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One public charge of one payer that one person keeps from being paid. -/
structure Situation where
  /-- 'odgovorna osoba u pravnoj osobi' (čl. 2 st. 6: entrusted with applying the law or with managing the property) -/
  responsiblePerson : Bool
  /-- 's ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu' -/
  aimGainForCompany : Bool
  /-- the charge is laid down by law ('utvrđenih zakonom') -/
  chargeLaidDownByLaw : Bool
  /-- it is one 'propisanih poreznim zakonodavstvom u Federaciji', or a social insurance contribution prescribed there -/
  federationTaxOrContribution : Bool
  /-- the due charge is not paid, by the person's intent -/
  withheld : Bool
  /-- 'ne dajući zahtjevane podatke ili dajući lažne podatke' that bear on the amount of the charge -/
  falseOrMissingData : Bool
  /-- the amount whose payment is avoided, in KM -/
  amount : Nat
  /-- the gain obtained, in KM -/
  gain : Nat

/-- Čl. 247 st. 1: 'kaznom zatvora od šest mjeseci do pet godina'. -/
def AbuseBand : Penalty → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 247 st. 1 tač. c: 'Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu
… uskrati plaćanje poreznih i drugih fiskalnih obaveza utvrđenih zakonom'. No lowest amount and no particular way of withholding.
A gain over 200.000 KM falls under st. 2, with its own band. -/
def abuse : Norm Situation Penalty where
  source := kz "čl. 247 st. 1 tač. c, čl. 49 st. 1"
  scope s := s.responsiblePerson = true ∧ s.aimGainForCompany = true ∧ s.withheld = true ∧ s.chargeLaidDownByLaw = true
  exceptions := [{ source := kz "čl. 247 st. 2", holds := fun s => 200000 < s.gain }]
  deontic := .duty fun _ p => AbuseBand p

/-- Čl. 273 st. 2: 'kaznom zatvora od jedne do deset godina'. -/
def EvasionBand : Penalty → Prop
  | .fine => False
  | .prison m => 12 ≤ m ∧ m ≤ 120

/-- Čl. 273 st. 1: 'Ko za sebe ili drugog izbjegne plaćanje davanja propisanih poreznim zakonodavstvom u Federaciji ili doprinosa
socijalnog osiguranja propisanih u Federaciji, ne dajući zahtjevane podatke ili dajući lažne podatke …'; st. 2: 'a iznos obaveze čije se
plaćanje izbjegava prelazi 50.000 KM'. Any person, for themselves or another; no aim of gain is named. Above 200.000 KM st. 3
applies. -/
def evasion : Norm Situation Penalty where
  source := kz "čl. 273 st. 2, čl. 273 st. 1, čl. 49 st. 1"
  scope s := s.withheld = true ∧ s.federationTaxOrContribution = true ∧ s.falseOrMissingData = true ∧ 50000 < s.amount
  exceptions := [{ source := kz "čl. 273 st. 3", holds := fun s => 200000 < s.amount }]
  deontic := .permission fun _ p => EvasionBand p

/-- The director of a company, so that it keeps the money, declares too low a profit, and 60.000 KM of the profit tax laid down by the
Federation's law stays unpaid. -/
def witness : Situation :=
  { responsiblePerson := true, aimGainForCompany := true, chargeLaidDownByLaw := true, federationTaxOrContribution := true
    withheld := true, falseOrMissingData := true, amount := 60000, gain := 60000 }

/-- Only čl. 247: the tax is declared truly and simply not paid. -/
def declaredButUnpaid : Situation := { witness with falseOrMissingData := false }

/-- Only čl. 273: a natural person hides their own income. -/
def privateTaxpayer : Situation := { witness with responsiblePerson := false, aimGainForCompany := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled abuse evasion ∧ ¬ Settled evasion abuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := declaredButUnpaid)
      (by simp [abuse, declaredButUnpaid, witness]) (by simp [evasion, declaredButUnpaid, witness]))
    (not_moreSpecific_of (t := privateTaxpayer)
      (by simp [evasion, privateTaxpayer, witness]) (by simp [abuse, privateTaxpayer, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director is a responsible person who, for the company's unlawful gain, withholds a tax laid down by law (čl. 247 st. 1 tač. c),
and avoids it for another by false data, over 50.000 and not over 200.000 KM (čl. 273 st. 2). A sentence of seven years lies in the
band of čl. 273 st. 2 and above the ceiling of čl. 247 st. 1. -/
theorem conflict : GenuineConflict abuse evasion := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 84, ?_, ?_⟩, unsettled⟩
  · simp [abuse, witness]
  · simp [abuse, witness]
  · simp [evasion, witness]
  · simp [evasion, witness]
  · simp [AbuseBand, EvasionBand]
  · simp [AbuseBand, EvasionBand]

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in
its own band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Penalty, AbuseBand a ∧ EvasionBand b :=
  ⟨.prison 48, .prison 84, by simp [AbuseBand], by simp [EvasionBand]⟩

end BihLaw.Findings.Bih2240CrossCheck
