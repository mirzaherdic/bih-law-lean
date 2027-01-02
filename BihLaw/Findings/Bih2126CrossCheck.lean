import BihLaw.Defeasible

/-!
# BIH-2126, cross-check (MH-3084)

A second formalization, written from the claim and the articles alone.

The federal law gives the permanent allowance under three conditions: incapacity for work, too little income, nobody able
to maintain. Kanton Sarajevo adds that the applicant may not own real property beyond the household's needs (čl. 21 st. 1)
and that who sold or gave away property has no right for a period (čl. 21 st. 2).
-/

namespace BihLaw.Findings.Bih2126CrossCheck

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
  /-- KS čl. 21 st. 1: owner of real property (a house, a flat, other). -/
  ownsRealProperty : Bool
  /-- KS čl. 21 st. 2: the applicant or household gave its property away ('darovali svoju imovinu'). -/
  gaveAwayProperty : Bool
  /-- KS čl. 21 st. 2: the applicant or household got money by selling property ('ostvarili sredstva prodajom imovine'). -/
  soldProperty : Bool
  /-- Months since the gift or sale. -/
  monthsSince : Nat
  /-- The tax base of the property transferred, in KM ('osnovica za plaćanje poreza na promet nekretnina'). -/
  taxBaseKM : Nat
  /-- The monthly permanent allowance the person would have, in KM. -/
  monthlyAllowanceKM : Nat
  deriving Repr, DecidableEq

/-- KS čl. 21 st. 1: whether the property is beyond the household's needs, or could yield the means of subsistence, is
assessed in each case by the expert team of the Service. -/
def beyondNeeds : OpenTerm Case :=
  { term := "nekretnina (kuće, stana i druge nekretnine) koje svojom veličinom prelaze potrebe domaćinstva, odnosno čijom bi se prodajom ili davanjem u zakup mogla ostvariti sredstva potrebna za izdržavanje ili bi se po osnovu te imovine izdržavanje moglo obezbijediti ugovorom o doživotnom izdržavanju"
    source := ks "čl. 21 st. 1"
    decidedBy := "stručni tim Službe socijalne zaštite"
    why := "'što u svakom konkretnom slučaju procjenjuje stručni tim Službe': the law gives no measure of size or of value." }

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

/-- The period of KS čl. 21 st. 2: 'za razdoblje za koje iznos pomoći odgovara visini osnovice za plaćanje poreza na promet
nekretnina': until the monthly allowances add up to the tax base. -/
def WithinPeriod (s : Case) : Prop := s.monthsSince * s.monthlyAllowanceKM < s.taxBaseKM

/-- KS čl. 21 st. 2: 'Korisnik ili domaćinstvo koji su ostvarili sredstva prodajom imovine ili su darovali svoju imovinu
nemaju pravo na stalnu novčanu pomoć za razdoblje …'. -/
def transferBar : Norm Case Outcome :=
  { source := ks "čl. 21 st. 2"
    scope := fun s => (s.gaveAwayProperty = true ∨ s.soldProperty = true) ∧ WithinPeriod s
    deontic := .duty fun _ c => c = .doesNotReceive }

/-- KS čl. 21 st. 1: 'Za ostvarivanje prava na stalnu novčanu pomoć, osim uvjeta propisanih Federalnim zakonom i ovim
zakonom, korisnik ne smije biti vlasnik nekretnina … koje svojom veličinom prelaze potrebe domaćinstva, odnosno …, što u
svakom konkretnom slučaju procjenjuje stručni tim Službe.' -/
def ownerBar : Norm Case Outcome :=
  { source := ks "čl. 21 st. 1"
    scope := fun s => s.ownsRealProperty = true ∧ beyondNeeds.Holds s
    deontic := .duty fun _ c => c = .doesNotReceive }

def donor : Case :=
  { person := oldPerson, ownsRealProperty := false, gaveAwayProperty := true, soldProperty := false,
    monthsSince := 12, taxBaseKM := 60000, monthlyAllowanceKM := 300 }

/-- Owns a house larger than one person needs, in a place where nobody buys or rents it and nobody offers maintenance for
it: so the means cannot be secured otherwise (federal čl. 15). -/
def owner : Case :=
  { person := oldPerson, ownsRealProperty := true, gaveAwayProperty := false, soldProperty := false,
    monthsSince := 0, taxBaseKM := 0, monthlyAllowanceKM := 300 }

/-- The witness: a person of 70 without income, means or relatives gave a flat away a year ago (tax base 60,000 KM, allowance
300 KM a month, so a bar of 200 months). Nothing is left to live on, all the federal conditions are met, and čl. 21 st. 2
says there is no right. This needs no assessment by the expert team. -/
theorem conflict : GenuineConflict federalRight transferBar := by
  refine ⟨donor, ⟨?_, ?_, .receives, rfl, ?_⟩, unsettled_of_order_ne (by simp [federalRight, transferBar, ks, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, FederalConditions, donor, oldPerson])
  · exact Norm.applies_of_no_exceptions rfl (by simp [transferBar, WithinPeriod, donor])
  · intro h; cases h

/-- The first half of the claim: the owner whose house the expert team finds beyond the household's needs. -/
theorem conflict_owner (h : beyondNeeds.Holds owner) : GenuineConflict federalRight ownerBar := by
  refine ⟨owner, ⟨?_, ?_, .receives, rfl, ?_⟩, unsettled_of_order_ne (by simp [federalRight, ownerBar, ks, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, FederalConditions, owner, oldPerson])
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩
  · intro h; cases h

/-- Control: an owner who can live on the property by selling or letting it has other means, so on the strict reading of
čl. 15 the federal right is not there and nothing collides. -/
theorem no_collision_if_property_gives_means (s : Case) (h : s.person.canSecureMeansOtherwise = true) :
    ¬ Collide federalRight ownerBar s := by
  rintro ⟨hf, _⟩
  have := hf.1.2.2.2.2.2.1
  rw [h] at this
  cases this

/-- Control, the reading not taken: if čl. 19 st. 2 let the canton add conditions to a right whose conditions the federal
law lays down, the federal norm would yield to the cantonal one and the pair would be settled. -/
theorem settled_if_canton_may_add :
    Settled transferBar { federalRight with yields := fun src => src.act = ksAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, federalRight, transferBar, ks, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, federalRight, transferBar, ks, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, federalRight, transferBar, ks, fbih])
    · exact absurd h (by simp [federalRight, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2126CrossCheck
