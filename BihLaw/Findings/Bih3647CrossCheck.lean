import BihLaw.Defeasible

/-!
# BIH-3647, blind cross-check (MH-2720)

Independent second formalization, from the claim and the corpus text only. Čl. 245 and čl. 262 both punish the
representative of a company who by false data obtains a loan for it.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days (čl. 43 st. 1);
sentences are counted in full months and 30 days are written as one month. Mitigation (čl. 50, 51) lowers a minimum or gives a milder
kind of penalty; it never lifts a maximum.
-/

namespace BihLaw.Findings.Bih3647CrossCheck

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

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from two years to six months (c), from one year to three
months (d). Only these two minimums occur here. -/
def floor (mitigating : Bool) (m : Nat) : Nat :=
  if mitigating then (if 24 ≤ m then 6 else 3) else m

/-- One person and one deception. Amounts are in KM. -/
structure Situation where
  /-- 'kao zastupnik ili predstavnik pravnog lica' -/
  representative : Bool
  /-- 's ciljem pribavljanja protivpravne imovinske koristi tom ili drugom pravnom licu' -/
  aimsUnlawfulGainForEntity : Bool
  /-- 'dovede nekoga u zabludu ili ga održava u zabludi', by false cheques or orders or 'na drugi način' -/
  deceives : Bool
  /-- 'time ga navede da na štetu svoje ili tuđe imovine što učini ili ne učini' -/
  inducesToDetriment : Bool
  /-- 's ciljem da za sebe ili drugoga pribavi kredit, ulagačka sredstva, subvencije ili kakvu drugu pogodnost' -/
  aimsAtLoan : Bool
  /-- 'davaocu kredita ili licu nadležnom za odobravanje pogodnosti da neistinite ili nepotpune podatke …' -/
  falseDataToLender : Bool
  /-- 'pribavljena imovinska korist ili … prouzrokovana šteta' (čl. 245 st. 2 and 3), the higher of the two -/
  gainOrDamage : Nat
  /-- the value of the loan or benefit 'pribavljen' (čl. 262 st. 2 and 3), 0 if none -/
  loanValue : Nat
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 245 st. 1, the offence that st. 2 and 3 grade. -/
def BusinessFraud (s : Situation) : Prop :=
  s.representative = true ∧ s.aimsUnlawfulGainForEntity = true ∧ s.deceives = true ∧ s.inducesToDetriment = true

/-- Čl. 262 st. 1, the offence that st. 2 and 3 grade. -/
def LoanDeception (s : Situation) : Prop := s.aimsAtLoan = true ∧ s.falseDataToLender = true

/-- Čl. 245 st. 3: 'Ako je krivičnim djelom iz stava 1 … pribavljena imovinska korist ili je prouzrokovana šteta koja prelazi 50.000 KM,
učinilac će se kazniti kaznom zatvora od jedne do deset godina.' -/
def fraud50 : Norm Situation Sentence where
  source := kz "čl. 245 st. 3, čl. 245 st. 1, čl. 49 st. 1, čl. 51 st. 1"
  scope s := BusinessFraud s ∧ 50000 < s.gainOrDamage
  deontic := .permission fun s c => InRange False (floor s.mitigating 12) 120 c

/-- Čl. 262 st. 3: 'Ako je krivičnim djelom iz stava 1 … pribavljen kredit ili druge pogodnosti … u vrijednosti koja prelazi 50.000 KM,
učinilac će se kazniti kaznom zatvora od dvije do deset godina.' -/
def loan50 : Norm Situation Sentence where
  source := kz "čl. 262 st. 3, čl. 262 st. 1, čl. 49 st. 1, čl. 51 st. 1"
  scope s := LoanDeception s ∧ 50000 < s.loanValue
  deontic := .duty fun s c => InRange False (floor s.mitigating 24) 120 c

/-- Čl. 245 st. 2: over 10.000 KM, 'kaznom zatvora od jedne do osam godina'. St. 3 takes the cases over 50.000 KM. -/
def fraud10 : Norm Situation Sentence where
  source := kz "čl. 245 st. 2, čl. 245 st. 1, čl. 49 st. 1, čl. 51 st. 1"
  scope s := BusinessFraud s ∧ 10000 < s.gainOrDamage
  exceptions := [{ source := kz "čl. 245 st. 3", holds := fun s => 50000 < s.gainOrDamage }]
  deontic := .permission fun s c => InRange False (floor s.mitigating 12) 96 c

/-- Čl. 262 st. 2: over 10.000 KM, 'kaznom zatvora od jedne do pet godina'. St. 3 takes the cases over 50.000 KM. -/
def loan10 : Norm Situation Sentence where
  source := kz "čl. 262 st. 2, čl. 262 st. 1, čl. 49 st. 1, čl. 51 st. 1"
  scope s := LoanDeception s ∧ 10000 < s.loanValue
  exceptions := [{ source := kz "čl. 262 st. 3", holds := fun s => 50000 < s.loanValue }]
  deontic := .duty fun s c => InRange False (floor s.mitigating 12) 60 c

/-- A company's director shows a bank false balance sheets, and the bank lends the company `v` KM it will not get back. -/
def director (v : Nat) (mitigating : Bool) : Situation :=
  { representative := true, aimsUnlawfulGainForEntity := true, deceives := true, inducesToDetriment := true
    aimsAtLoan := true, falseDataToLender := true, gainOrDamage := v, loanValue := v, mitigating }

/-- Only čl. 245: the director deceives a buyer; no loan is sought. -/
def buyerDeceived (v : Nat) : Situation := { director v false with aimsAtLoan := false, falseDataToLender := false, loanValue := 0 }
/-- Only čl. 262: a person borrows for themselves. -/
def privateBorrower (v : Nat) : Situation := { director v false with representative := false, aimsUnlawfulGainForEntity := false }

theorem unsettled50 : ¬ Settled fraud50 loan50 ∧ ¬ Settled loan50 fraud50 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := buyerDeceived 60000) (by simp [fraud50, BusinessFraud, buyerDeceived, director]) (by simp [loan50, LoanDeception, buyerDeceived]))
    (not_moreSpecific_of (t := privateBorrower 60000) (by simp [loan50, LoanDeception, privateBorrower, director]) (by simp [fraud50, BusinessFraud, privateBorrower]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled10 : ¬ Settled fraud10 loan10 ∧ ¬ Settled loan10 fraud10 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := buyerDeceived 20000) (by simp [fraud10, BusinessFraud, buyerDeceived, director]) (by simp [loan10, LoanDeception, buyerDeceived]))
    (not_moreSpecific_of (t := privateBorrower 20000) (by simp [loan10, LoanDeception, privateBorrower, director]) (by simp [fraud10, BusinessFraud, privateBorrower]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director obtains 60.000 KM, with no particularly mitigating circumstances. One offence is described twice: the same person, false
data, loan and loss of the bank. Eighteen months are within čl. 245 st. 3 and below the minimum of čl. 262 st. 3. Only čl. 245 covers other
deceptions, only čl. 262 other borrowers, and no clause gives either priority. -/
theorem conflict : GenuineConflict fraud50 loan50 := by
  refine ⟨director 60000 false, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 18, ?_, ?_⟩, unsettled50⟩ <;>
    simp [fraud50, loan50, BusinessFraud, LoanDeception, director, InRange, floor]

/-- With 20.000 KM: six years are within čl. 245 st. 2 and above the maximum of čl. 262 st. 2, whether or not there are mitigating
circumstances. -/
theorem conflict_over_10000 (m : Bool) : GenuineConflictAt fraud10 loan10 (director 20000 m) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 72, ?_, ?_⟩, unsettled10⟩ <;> cases m <;>
    simp [fraud10, loan10, BusinessFraud, LoanDeception, director, InRange, floor]

/-- With mitigating circumstances the higher pair still differs: four months are allowed by čl. 245 st. 3 only. -/
theorem conflict_if_mitigated : GenuineConflictAt fraud50 loan50 (director 60000 true) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 4, ?_, ?_⟩, unsettled50⟩ <;>
    simp [fraud50, loan50, BusinessFraud, LoanDeception, director, InRange, floor]

/-- Čl. 245 st. 3 for loans only. -/
def loanFraud50 : Norm Situation Sentence :=
  { fraud50 with scope := fun s => fraud50.scope s ∧ LoanDeception s ∧ 50000 < s.loanValue }

/-- Control: if čl. 245 spoke of loans only, it would be the special rule. It covers every deception in business. -/
theorem settled_if_loans_only : Settled loanFraud50 loan50 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, privateBorrower 60000, by simp [loan50, LoanDeception, privateBorrower, director],
     by simp [loanFraud50, fraud50, BusinessFraud, privateBorrower]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange False 12 120 a ∧ InRange False 24 120 b := ⟨.prison 18, .prison 30, by simp [InRange]⟩

end BihLaw.Findings.Bih3647CrossCheck
