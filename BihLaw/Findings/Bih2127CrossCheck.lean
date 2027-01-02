import BihLaw.Defeasible

/-!
# BIH-2127, cross-check (MH-3084)

A second formalization, written from the claim and the articles alone.

The federal law gives the permanent allowance under three conditions: incapacity for work, too little income, nobody able
to maintain. Kanton Sarajevo refuses it whenever the person or a household member owns a company or has a registered craft,
whatever it earns.
-/

namespace BihLaw.Findings.Bih2127CrossCheck

open BihLaw

def ksAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
def ksGazette : String :=
  "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
def fbihAct : String :=
  "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
def fbihGazette : String :=
  "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23"

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := ksAct, gazette := ksGazette, article }
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := fbihAct, gazette := fbihGazette, article }

/-- The facts the federal law asks about, for the applicant (and the household the applicant lives in). -/
structure Applicant where
  /-- čl. 7 st. 4: 'nisu državljani Bosne i Hercegovine' have no right. -/
  citizenOfBiH : Bool
  /-- čl. 7 st. 1: finally convicted of an offence against the constitutional order, humanity or international law. -/
  convictedArt7 : Bool
  /-- čl. 7 st. 2: 'isto pravo koristi ili može koristiti prema drugim propisima'. -/
  sameRightElsewhere : Bool
  /-- čl. 22 st. 2: 'na čijem području lice i porodica imaju prebivalište': residence in a municipality of the canton. -/
  residesInKanton : Bool
  /-- čl. 11 st. 2, čl. 12 st. 1: a state of social need, in one of the nine groups of čl. 12. -/
  inSocialNeed : Bool
  /-- čl. 15: 'ne može osigurati sredstva za život po nekom drugom osnovu'. Asked only of the sixth group of čl. 12;
  asked here of everyone, which can only make the federal right narrower. -/
  canSecureMeansOtherwise : Bool
  /-- Age in completed years (čl. 23 item 2: 'lice starije od 65 godina života'). -/
  age : Nat
  /-- čl. 23 items 1 and 3 to 7: wholly incapable of work, pregnancy, care of an infant, a child, lasting impairment,
  care of a disabled member. -/
  otherGroundArt23 : Bool
  /-- čl. 22 st. 1 item 2: income enough for subsistence (KS čl. 9 to 12, 18 say what counts and how much). -/
  sufficientIncome : Bool
  /-- čl. 22 st. 1 item 3: a family member obliged to maintain and able to (KS čl. 20 says who is able). -/
  relativeAbleToMaintain : Bool
  deriving Repr, DecidableEq

/-- The federal conditions of the right to the permanent allowance: čl. 22 st. 1 items 1 to 3 with čl. 23, the group of
beneficiaries (čl. 11, 12, 15), the bars of čl. 7, and the residence of čl. 22 st. 2. -/
def FederalConditions (p : Applicant) : Prop :=
  p.citizenOfBiH = true ∧ p.convictedArt7 = false ∧ p.sameRightElsewhere = false ∧
  p.residesInKanton = true ∧
  p.inSocialNeed = true ∧ p.canSecureMeansOtherwise = false ∧
  (65 < p.age ∨ p.otherGroundArt23 = true) ∧
  p.sufficientIncome = false ∧ p.relativeAbleToMaintain = false

/-- Whether the applicant receives the permanent allowance ('stalna novčana pomoć'). -/
inductive Outcome where
  | receives
  | doesNotReceive
  deriving Repr, DecidableEq

/-- A person of 70 without income, relatives or other means, resident in Sarajevo. -/
def oldPerson : Applicant :=
  { citizenOfBiH := true, convictedArt7 := false, sameRightElsewhere := false, residesInKanton := true,
    inSocialNeed := true, canSecureMeansOtherwise := false, age := 70, otherGroundArt23 := false,
    sufficientIncome := false, relativeAbleToMaintain := false }

structure Case where
  person : Applicant
  /-- The person or a household member owns a company ('vlasnik privrednog društva'). -/
  companyInHousehold : Bool
  /-- That company is in bankruptcy or liquidation. -/
  companyInBankruptcyOrLiquidation : Bool
  /-- The person or a household member has a registered craft or related activity ('registrovanu obrtničku ili srodnu
  djelatnost'). -/
  craftInHousehold : Bool
  deriving Repr, DecidableEq

/-- FBiH čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim
uvjetima: 1) da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za
izdržavanje, 3) da nemaju članova porodice koji su po zakonu obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu
u mogućnosti …'; st. 2: claimed 'kod nadležnog organa općine na čijem području lice i porodica imaju prebivalište'.

Čl. 19 st. 2 leaves to the canton 'uvjeti i postupak za sticanje tih prava …, ukoliko to nije uređeno ovim zakonom'.
The conditions of this right are laid down by čl. 22 itself, so the federal norm does not yield here (`yields` keeps its
default); `settled_if_canton_may_add` shows the other reading. -/
def federalRight : Norm Case Outcome :=
  { source := fbih "čl. 22 st. 1, 2; čl. 19 st. 2"
    scope := fun s => FederalConditions s.person
    deontic := .permission fun _ c => c = .receives }

/-- KS čl. 22, the end: 'osim ako je privredno društvo u postupku stečaja ili likvidacije'. It speaks of the company only, so
a craft beside it keeps the bar. -/
def insolventCompany : Exception Case :=
  { source := ks "čl. 22"
    holds := fun s => s.craftInHousehold = false ∧ s.companyInBankruptcyOrLiquidation = true }

/-- KS čl. 22: 'Pravo na stalnu novčanu pomoć ne mogu ostvariti osobe i domaćinstva ako je osoba ili jedan ili više članova
domaćinstva vlasnik privrednog društva ili ima registrovanu obrtničku ili srodnu djelatnost, osim ako …'. -/
def businessBar : Norm Case Outcome :=
  { source := ks "čl. 22"
    scope := fun s => s.companyInHousehold = true ∨ s.craftInHousehold = true
    exceptions := [insolventCompany]
    deontic := .duty fun _ c => c = .doesNotReceive }

def craftHousehold : Case :=
  { person := oldPerson, companyInHousehold := false, companyInBankruptcyOrLiquidation := false, craftInHousehold := true }

def companyHousehold : Case :=
  { person := oldPerson, companyInHousehold := true, companyInBankruptcyOrLiquidation := false, craftInHousehold := false }

/-- The witness: a person of 70 whose household has too little income; one member has a registered craft that earns nothing,
and nobody is able to maintain the person. All the federal conditions are met (the income of a business would count under
item 2, but there is none), and čl. 22 of the cantonal law refuses for the registration alone. -/
theorem conflict : GenuineConflict federalRight businessBar := by
  refine ⟨craftHousehold, ⟨?_, ?_, .receives, rfl, ?_⟩, unsettled_of_order_ne (by simp [federalRight, businessBar, ks, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, FederalConditions, craftHousehold, oldPerson])
  · exact ⟨Or.inr rfl, by simp [businessBar, insolventCompany, craftHousehold]⟩
  · intro h; cases h

/-- The same for a company without income that is in neither bankruptcy nor liquidation. -/
theorem collide_company : Collide federalRight businessBar companyHousehold := by
  refine ⟨?_, ?_, .receives, rfl, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, FederalConditions, companyHousehold, oldPerson])
  · exact ⟨Or.inl rfl, by simp [businessBar, insolventCompany, companyHousehold]⟩
  · intro h; cases h

/-- Control: with an income from the business that is enough, the federal right is not there. -/
theorem no_collision_with_income (s : Case) (h : s.person.sufficientIncome = true) :
    ¬ Collide federalRight businessBar s := by
  rintro ⟨hf, _⟩
  have := hf.1.2.2.2.2.2.2.2.1
  rw [h] at this
  cases this

/-- Control, the reading not taken: if čl. 19 st. 2 let the canton add conditions to a right whose conditions the federal
law lays down, the federal norm would yield to the cantonal one and the pair would be settled. -/
theorem settled_if_canton_may_add :
    Settled businessBar { federalRight with yields := fun src => src.act = ksAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, federalRight, businessBar, ks, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, federalRight, businessBar, ks, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, federalRight, businessBar, ks, fbih])
    · exact absurd h (by simp [federalRight, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2127CrossCheck
