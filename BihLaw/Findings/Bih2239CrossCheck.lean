import BihLaw.Defeasible

/-!
# BIH-2239, blind cross-check (MH-1948)

Independent second formalization, from the claim and the corpus text only. Čl. 251 st. 3 (fraud in business) and čl. 268 st. 3
(deception in obtaining a loan) both punish the representative of a legal person who deceives a bank and so obtains a loan of over
50.000 KM for it: from one, and from two, to ten years. The court must keep to the band of the offence (čl. 49 st. 1). The two
bands differ in the floor alone, so mitigation (čl. 50, 51) matters and is written as an exception.
-/

namespace BihLaw.Findings.Bih2239CrossCheck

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

/-- One deceit by one person towards one giver of money or other property. -/
structure Situation where
  /-- acts as 'zastupnik ili predstavnik pravne osobe' -/
  representative : Bool
  /-- 's ciljem pribavljanja protupravne imovinske koristi toj ili drugoj pravnoj osobi' -/
  aimGainForLegalPerson : Bool
  /-- brings someone into error, or keeps them in it, by orders or cheques without cover 'ili na drugi način' -/
  deceives : Bool
  /-- the deceived person therefore does or omits something 'na štetu svoje ili tuđe imovine' -/
  actsToDetriment : Bool
  /-- the unlawful gain, in KM -/
  gain : Nat
  /-- the damage, in KM -/
  damage : Nat
  /-- 's ciljem da za sebe ili drugog pribavi kredit, ulagačka sredstva, subvencije ili kakvu drugu pogodnost' -/
  aimLoanOrBenefit : Bool
  /-- gives the lender 'neistinite ili nepotpune podatke o imovinskom stanju ili druge podatke značajne za dobijanje kredita' -/
  falseDataToLender : Bool
  /-- the value of the loan or benefit obtained, in KM; 0 if none -/
  loanValue : Nat
  /-- the law allows a milder punishment, or the court finds 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigation : Bool

/-- Čl. 251 st. 3: 'kaznom zatvora od jedne do deset godina'. -/
def FraudBand : Penalty → Prop
  | .fine => False
  | .prison m => 12 ≤ m ∧ m ≤ 120

/-- Čl. 251 st. 1: 'Ko kao zastupnik ili predstavnik pravne osobe s ciljem pribavljanja protupravne imovinske koristi toj ili drugoj
pravnoj osobi, upotrebom nenaplativih akceptnih naloga, čekova … ili na drugi način dovede nekoga u zabludu ili ga održava u zabludi
i time ga navede da na štetu svoje ili tuđe imovine što učini ili ne učini'; st. 3: 'pribavljena imovinska korist ili je prouzrokovana
šteta koja prelazi 50.000 KM'. -/
def fraud : Norm Situation Penalty where
  source := kz "čl. 251 st. 3, čl. 251 st. 1, čl. 49 st. 1"
  scope s := s.representative = true ∧ s.aimGainForLegalPerson = true ∧ s.deceives = true ∧ s.actsToDetriment = true ∧
    (50000 < s.gain ∨ 50000 < s.damage)
  deontic := .permission fun _ p => FraudBand p

/-- Čl. 268 st. 3: 'kaznom zatvora od dvije do deset godina'. -/
def LoanBand : Penalty → Prop
  | .fine => False
  | .prison m => 24 ≤ m ∧ m ≤ 120

/-- Čl. 268 st. 1: 'Ko s ciljem da za sebe ili drugog pribavi kredit, ulagačka sredstva, subvencije ili kakvu drugu pogodnost,
davatelju kredita ili osobi nadležnoj za odobravanje pogodnosti dade neistinite ili nepotpune podatke …'; st. 3: obtained 'u
vrijednosti koja prelazi 50.000 KM'. Any person can be the offender, and no damage is asked for. Exception: čl. 50, by which the
court may go below the floor. -/
def loan : Norm Situation Penalty where
  source := kz "čl. 268 st. 3, čl. 268 st. 1, čl. 49 st. 1"
  scope s := s.aimLoanOrBenefit = true ∧ s.falseDataToLender = true ∧ 50000 < s.loanValue
  exceptions := [{ source := kz "čl. 50", holds := fun s => s.mitigation = true }]
  deontic := .duty fun _ p => LoanBand p

/-- The director of a company that cannot pay its debts shows a bank a false balance sheet, and the bank lends the company 60.000 KM it
would not have lent and does not get back. No mitigating circumstances. -/
def witness : Situation :=
  { representative := true, aimGainForLegalPerson := true, deceives := true, actsToDetriment := true, gain := 60000
    damage := 60000, aimLoanOrBenefit := true, falseDataToLender := true, loanValue := 60000, mitigation := false }

/-- Only čl. 251: a supplier, not a lender, is deceived into delivering goods without payment. -/
def supplierDeceived : Situation := { witness with aimLoanOrBenefit := false, falseDataToLender := false, loanValue := 0 }

/-- Only čl. 268: a natural person takes the loan for themselves. -/
def privateBorrower : Situation := { witness with representative := false, aimGainForLegalPerson := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled fraud loan ∧ ¬ Settled loan fraud :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := supplierDeceived)
      (by simp [fraud, supplierDeceived, witness]) (by simp [loan, supplierDeceived, witness]))
    (not_moreSpecific_of (t := privateBorrower)
      (by simp [loan, privateBorrower, witness]) (by simp [fraud, privateBorrower, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The false balance sheet deceives the bank, which parts with 60.000 KM to its detriment (čl. 251 st. 1 and 3), and is false data on
the borrower's property that obtained a loan of that value (čl. 268 st. 1 and 3). A sentence of 18 months lies in the band of
čl. 251 st. 3 and below the floor of čl. 268 st. 3. -/
theorem conflict : GenuineConflict fraud loan := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 18, ?_, ?_⟩, unsettled⟩
  · simp [fraud, witness]
  · simp [fraud, witness]
  · simp [loan, witness]
  · simp [loan, witness]
  · simp [FraudBand, LoanBand]
  · simp [FraudBand, LoanBand]

/-- Control: with mitigating circumstances of čl. 50 the floor of čl. 268 does not bind, and nothing collides. -/
theorem no_conflict_if_mitigated (s : Situation) (h : s.mitigation = true) : ¬ GenuineConflictAt fraud loan s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in
its own band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Penalty, FraudBand a ∧ LoanBand b :=
  ⟨.prison 18, .prison 24, by simp [FraudBand], by simp [LoanBand]⟩

end BihLaw.Findings.Bih2239CrossCheck
