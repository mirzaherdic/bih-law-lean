import BihLaw.Defeasible

/-!
# BIH-3536, blind cross-check (MH-2551)

Independent second formalization, from the claim and the corpus text only. Čl. 272a st. 1 (fraud in business) and čl. 274 st. 1
(deceit in obtaining a loan) both punish the representative of a company who by false data gets a loan for it: one to five years, and up to
three years, each with a fine. The court keeps to the limits laid down for the offence (čl. 52 st. 1).
-/

namespace BihLaw.Findings.Bih3536CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence: prison in full months (`none`: no prison) and whether a fine is imposed. -/
structure Sentence where
  prison : Option Nat
  fine : Bool

/-- Prison of `lo` to `hi` months is part of the sentence. -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := ∃ m, p.prison = some m ∧ lo ≤ m ∧ m ≤ hi

/-- One dealing of one person with one lender or other partner. -/
structure Situation where
  /-- 'u privrednom poslovanju' -/
  inBusiness : Bool
  /-- 'u namjeri pribavljanja protivpravne imovinske koristi pravnom licu koje zastupa ili nekom drugom pravnom licu' -/
  aimUnlawfulGainForLegalPerson : Bool
  /-- 'lažnim prikazivanjem ili prikrivanjem činjenica, dovede nekoga u zabludu ili ga održava u zabludi' -/
  deceives : Bool
  /-- 'i time ga navede da na štetu svoje ili tuđe imovine nešto učini ili ne učini' -/
  ledToDetriment : Bool
  /-- 'u namjeri da za sebe ili drugog dobije kredit, investiciona sredstva, subvencije ili neku drugu pogodnost' -/
  aimLoanOrBenefit : Bool
  /-- 'davaocu kredita ili subjektu nadležnom za odobravanje pogodnosti, da neistinite ili nepotpune podatke o imovinskom stanju ili druge
  podatke značajne za dobijanje kredita' -/
  falseDataToLender : Bool
  /-- 'sredstva' obtained by it, in KM (čl. 274 st. 3) -/
  obtained : Nat
  /-- čl. 274 st. 4: the offender freely prevented the decision on aid or a subsidy -/
  preventedDecision : Bool

/-- 'Velika imovinska korist' or 'znatna šteta' (čl. 272a st. 2). The code gives no amount. -/
def large : OpenTerm Situation :=
  { term := "velika imovinska korist … ili … znatna šteta"
    source := kz "čl. 272a st. 2"
    decidedBy := "the criminal court"
    why := "the code gives no amount for it in this article" }

/-- Čl. 272a: st. 1 'od jedne do pet godina i novčanom kaznom'; st. 2, with a large gain or considerable harm, 'od dvije do deset godina i
novčanom kaznom'. -/
def FraudBand (s : Situation) (p : Sentence) : Prop :=
  p.fine = true ∧ (¬ large.Holds s → Prison 12 60 p) ∧ (large.Holds s → Prison 24 120 p)

/-- Čl. 272a st. 1, with st. 2 in its band, so that the result does not hang on what is large. -/
def fraud : Norm Situation Sentence where
  source := kz "čl. 272a st. 1, čl. 52 st. 1"
  scope s := s.inBusiness = true ∧ s.aimUnlawfulGainForLegalPerson = true ∧ s.deceives = true ∧ s.ledToDetriment = true
  deontic := .permission FraudBand

/-- Čl. 274 st. 1: 'kaznom zatvora do tri godine i novčanom kaznom'; the least prison is three months (čl. 46 st. 1). -/
def LoanBand (p : Sentence) : Prop := p.fine = true ∧ Prison 3 36 p

/-- Čl. 274 st. 1. Over 10.000 KM obtained, st. 3 has its own bands; st. 4 allows the penalty to be remitted. -/
def loan : Norm Situation Sentence where
  source := kz "čl. 274 st. 1, čl. 52 st. 1"
  scope s := s.aimLoanOrBenefit = true ∧ s.falseDataToLender = true
  exceptions := [{ source := kz "čl. 274 st. 3", holds := fun s => 10000 < s.obtained },
    { source := kz "čl. 274 st. 4", holds := fun s => s.preventedDecision = true }]
  deontic := .duty fun _ p => LoanBand p

/-- The director of a company that cannot repay shows a bank false accounts; the bank believes them and lends it 8.000 KM. -/
def witness : Situation :=
  { inBusiness := true, aimUnlawfulGainForLegalPerson := true, deceives := true, ledToDetriment := true
    aimLoanOrBenefit := true, falseDataToLender := true, obtained := 8000, preventedDecision := false }

/-- Only čl. 272a: a supplier, not a lender, is deceived into delivering goods. -/
def supplierDeceived : Situation := { witness with aimLoanOrBenefit := false, falseDataToLender := false }

/-- Only čl. 274: a private person gives false data for a loan; the bank sees through them. -/
def privateBorrower : Situation :=
  { witness with inBusiness := false, aimUnlawfulGainForLegalPerson := false, deceives := false, ledToDetriment := false, obtained := 0 }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled fraud loan ∧ ¬ Settled loan fraud :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := supplierDeceived)
      (by simp [fraud, supplierDeceived, witness]) (by simp [loan, supplierDeceived, witness]))
    (not_moreSpecific_of (t := privateBorrower)
      (by simp [loan, privateBorrower, witness]) (by simp [fraud, privateBorrower, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both articles cover the witness. Four years with a fine lie in the band of čl. 272a, whether or not the court calls the gain large, and
above the ceiling of čl. 274 st. 1, which mitigation never lifts. -/
theorem conflict : GenuineConflict fraud loan := by
  refine ⟨witness, ⟨⟨by simp [fraud, witness], by simp [fraud]⟩, ⟨by simp [loan, witness], by simp [loan, witness]⟩,
    ⟨some 48, true⟩, ?_, ?_⟩, unsettled⟩
  · exact ⟨rfl, fun _ => ⟨48, rfl, by decide, by decide⟩, fun _ => ⟨48, rfl, by decide, by decide⟩⟩
  · simp [LoanBand, Prison]

/-- Control: were the act two offences (čl. 56 st. 1), a sentence would be fixed for each in its own band and nothing would collide.
Here the person, the act, the loan and the lender's property are the same, so it is read as one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Sentence, FraudBand witness a ∧ LoanBand b :=
  ⟨⟨some 48, true⟩, ⟨some 24, true⟩,
    ⟨rfl, fun _ => ⟨48, rfl, by decide, by decide⟩, fun _ => ⟨48, rfl, by decide, by decide⟩⟩, by simp [LoanBand, Prison]⟩

end BihLaw.Findings.Bih3536CrossCheck
