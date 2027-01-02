import BihLaw.Defeasible

/-!
# BIH-4452, cross-check (MH-3965): the surviving spouse's age and unfitness to earn

Written from the articles, before the first module was opened.

* Cantonal law čl. 140 st. 1 tač. 1: 'udovica – kad navrši 55 godina života ili udovac - kad navrši 65 godina života, ako su nesposobni za privređivanje'. The comma and the plural 'su'
  put the unfitness on both, beside the age. St. 2: with a child who has the right, the spouse shares it without these conditions. St. 3: nor do they bind the spouse of a user of the care allowance, under its own conditions.
* Federal law čl. 34 tač. a: 'udovica - kad navrši 50 godina života ili udovac - kad navrši 60 godina života, a i prije navršenih 50 godina, odnosno 60 godina života, ako su nesposobni za
  privređivanje'. Tač. c: the sharing spouse. Tač. e with čl. 33 tač. e: the unmarried partner alike.
* Federal law čl. 31: the family disability allowance belongs to the family of a person killed or missing in the circumstances of čl. 10 st. 1 tač. a, 'pod uslovom da je u momentu pogibije ili
  nestanka bila civil'; čl. 11 st. 2: this right is exercised 'po ovom zakonu' and paid 70 % from the federal and 30 % from the cantonal budgets. The time limit of čl. 20 is for damage to the body, not for the family.

**No clause orders the two laws.** They are of two legal orders. The protection is a shared competence (federal čl. 3); the cantons 'utvrđuju, osiguravaju i proširuju obim prava
utvrđenih ovim zakonom' (čl. 4), which lets them add, and had six months to align their rules (čl. 56), an order to align and no priority clause. The cantonal law has no
clause giving way to federal law.

**The weak point** is whether both laws speak of one right. For it: the same names, the same first-instance body (the centre for social work, cantonal čl. 148, federal čl. 38), and federal
čl. 4, by which the cantons act on the rights of the federal law. Against it: the cantonal law speaks of rights 'utvrđena ovim Zakonom' (čl. 8, 132), its čl. 8 st. 1 takes them from
whoever uses such a right 'po drugim propisima', and federal čl. 6 st. 1 does the same. If the cantonal conditions bind only the grant of a separate cantonal right, a
decision under the federal law honours both; `honoured_if_separate_rights` proves it.

Federal čl. 11 st. 2 ('ostvaruju se po ovom zakonu') cuts both ways: the federal law alone should govern the right, so a cantonal law cannot narrow it; or the federal
right stands by itself and the cantonal law says nothing about it. Its words that the cantonal budgets pay 30 % of the same right speak for one right.
-/

namespace BihLaw.Findings.Bih4452CrossCheck

def cantonalSource (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
  gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
  article := article

def federalSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 60/23"
  article := article

/-- Why the family has a right at all. -/
inductive Basis where
  /-- Killed or missing in the circumstances both laws name (federal čl. 31; cantonal čl. 128 st. 3, 139 st. 1). -/
  | killedOrMissing
  /-- A disabled victim of groups I to IV who used the care allowance until death (federal čl. 32; cantonal čl. 139 st. 2). -/
  | careUserDied
  | none
  deriving DecidableEq

/-- What čl. 6, 12, 13 and 14 of the federal law and čl. 132 of the cantonal one ask about the applicant. -/
structure Applicant where
  bihCitizen : Bool
  /-- Residence in the canton, so also in the Federation. -/
  residesInCanton : Bool
  /-- Federal čl. 12 st. 2: whole months of residence in the Federation before the request. -/
  monthsInFederation : Nat
  /-- Federal čl. 13 st. 1 (cantonal čl. 133, 165): a final conviction for the offences named there. -/
  barredByConviction : Bool
  /-- Federal čl. 14 st. 1: serving a prison sentence of six months or more. -/
  servingSixMonths : Bool
  /-- Federal čl. 6 st. 1: uses or can use the same right under other rules. -/
  sameRightElsewhere : Bool

structure Case where
  person : Applicant
  basis : Basis
  victimCivilian : Bool
  /-- Widow (or female partner); otherwise widower. -/
  woman : Bool
  /-- Married, or a partner with a common child and a year in one household (federal čl. 33 tač. e; cantonal čl. 131 st. 2). -/
  spouseOrPartner : Bool
  age : Nat
  unfitToEarn : Bool
  /-- A child of the victim has the right at the same time. -/
  childWithRight : Bool
  /-- Cantonal čl. 140 st. 3: five years of marriage and common household before the death, and no job, business or pension. -/
  lastFiveYearsAndNoIncome : Bool

/-- The decision on the request; `cantonalRight` tells a right granted under the cantonal law from one under the federal law (used by the control only). -/
structure Decision where
  granted : Bool
  cantonalRight : Bool

def cantonalAge (s : Case) : Nat := if s.woman then 55 else 65
def federalAge (s : Case) : Nat := if s.woman then 50 else 60

/-- Cantonal čl. 140 st. 1 tač. 1: the age and the unfitness. -/
def meetsCantonal (s : Case) : Prop := cantonalAge s ≤ s.age ∧ s.unfitToEarn = true

instance (s : Case) : Decidable (meetsCantonal s) := inferInstanceAs (Decidable (_ ∧ _))

/-- Federal čl. 34 tač. a: the age or the unfitness. -/
def meetsFederal (s : Case) : Prop := federalAge s ≤ s.age ∨ s.unfitToEarn = true

/-- Federal čl. 6 st. 1: 'ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa'; čl. 13 st. 1; čl. 14 st. 1. -/
def federalExceptions : List (Exception Case) :=
  [{ source := federalSource "čl. 6 st. 1"
     holds := fun s => s.person.sameRightElsewhere = true },
   { source := federalSource "čl. 13 st. 1"
     holds := fun s => s.person.barredByConviction = true },
   { source := federalSource "čl. 14 st. 1"
     holds := fun s => s.person.servingSixMonths = true }]

/-- Federal čl. 12 st. 1 and 2: a citizen of BiH with residence in the Federation, for at least six months before the request. -/
def federalApplicant (p : Applicant) : Prop :=
  p.bihCitizen = true ∧ p.residesInCanton = true ∧ 6 ≤ p.monthsInFederation

/-- Federal čl. 31 to 33 and 34 tač. a (tač. e for the partner), with čl. 12. -/
def federal : Norm Case Decision where
  source := federalSource "čl. 11 st. 2; čl. 34 tač. a"
  scope := fun s => federalApplicant s.person ∧ s.basis ≠ .none ∧ s.victimCivilian = true ∧ s.spouseOrPartner = true ∧ meetsFederal s
  exceptions := federalExceptions
  deontic := .permission fun _ d => d.granted = true

/-- Cantonal čl. 139 and 140 st. 1 tač. 1, for a surviving spouse resident in the canton: granted only under the conditions. St. 2 and 3 are exceptions. -/
def cantonal : Norm Case Decision where
  source := cantonalSource "čl. 140 st. 1 tač. 1"
  scope := fun s => s.person.bihCitizen = true ∧ s.person.residesInCanton = true ∧ s.basis ≠ .none ∧ s.spouseOrPartner = true
  exceptions :=
    [{ source := cantonalSource "čl. 140 st. 2"
       holds := fun s => s.childWithRight = true },
     { source := cantonalSource "čl. 140 st. 3"
       holds := fun s => s.basis = .careUserDied ∧ s.lastFiveYearsAndNoIncome = true }]
  deontic := .duty fun s d => d.granted = true → meetsCantonal s

/-- A citizen of BiH long resident in the canton, with no bar. -/
def person : Applicant :=
  { bihCitizen := true, residesInCanton := true, monthsInFederation := 120, barredByConviction := false, servingSixMonths := false
    sameRightElsewhere := false }

/-- The widow of a civilian killed by a shell, aged 52, able to earn, with no child who has the right. -/
def witness : Case :=
  { person := person, basis := .killedOrMissing, victimCivilian := true, woman := true, spouseOrPartner := true, age := 52, unfitToEarn := false
    childWithRight := false, lastFiveYearsAndNoIncome := false }

/-- A widow of 45, unfit to earn. -/
def witnessUnfit : Case := { witness with age := 45, unfitToEarn := true }

theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by simp [federal, cantonal, federalSource, cantonalSource]) (fun h => h) (fun h => h)

/-- **BIH-4452.** The widow of 52 has the right from 50 on; the cantonal law asks for 55 and unfitness to earn. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨true, false⟩, rfl, ?_⟩, unsettled⟩
  · simp [federal, federalApplicant, meetsFederal, federalAge, witness, person]
  · simp [federal, federalExceptions, witness, person]
  · simp [cantonal, witness, person]
  · simp [cantonal, witness, person]
  · intro h
    exact absurd (h rfl) (by decide)

/-- The widow of 45, unfit to earn: a right before 50 against none before 55. This witness does not depend on how the comma of tač. 1 is read. -/
theorem conflict_unfit : GenuineConflictAt federal cantonal witnessUnfit := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨true, false⟩, rfl, ?_⟩, unsettled⟩
  · simp [federal, federalApplicant, meetsFederal, federalAge, witnessUnfit, witness, person]
  · simp [federal, federalExceptions, witnessUnfit, witness, person]
  · simp [cantonal, witnessUnfit, witness, person]
  · simp [cantonal, witnessUnfit, witness, person]
  · intro h
    exact absurd (h rfl) (by decide)

/-- Control: were the cantonal age enough without the unfitness, the widow of 52 would still be refused. -/
theorem too_young_alone : ¬ cantonalAge witness ≤ witness.age := by decide

/-- Control: the cantonal conditions read as binding only the grant of a separate cantonal right. -/
def cantonalOwnRight : Norm Case Decision :=
  { cantonal with deontic := .duty fun s d => d.granted = true → d.cantonalRight = true → meetsCantonal s }

/-- Control: the federal permission read as a grant under the federal law only. -/
def federalOwnRight : Norm Case Decision :=
  { federal with deontic := .permission fun _ d => d.granted = true ∧ d.cantonalRight = false }

/-- Control: on that reading nothing collides, in any case. -/
theorem honoured_if_separate_rights (s : Case) : ¬ Collide federalOwnRight cantonalOwnRight s := by
  intro ⟨_, _, d, hd, hn⟩
  exact hn fun _ hc => by simp [hd.2] at hc

/-- Control: whoever meets the cantonal conditions is refused by neither law. -/
theorem honoured_if_cantonal_conditions_met (s : Case) (h : meetsCantonal s) : ¬ Collide federal cantonal s := by
  intro ⟨_, _, d, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih4452CrossCheck
