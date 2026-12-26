import BihLaw.Defeasible

/-!
# BIH-2104, cross-check (MH-1852)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The Programme co-financing the stay of children in private kindergartens in Kanton Sarajevo (2026/27) says
'Strani državljani nisu korisnici ovog programa.' The canton's preschool law, which the Programme names as its
basis (čl. 3 and 7), obliges the educational authorities to secure education 'pod jednakim uvjetima za svu djecu'.
-/

namespace BihLaw.Findings.Bih2104CrossCheck

/-- A month of stay of one preschool child in a private kindergarten in Kanton Sarajevo. The family has fewer than
three children, so the higher amounts for larger families play no part. -/
structure Stay where
  /-- Age in months. -/
  ageMonths : Nat
  /-- The child has started primary school. -/
  inPrimarySchool : Bool
  /-- A citizen of Bosnia and Herzegovina. -/
  citizenBiH : Bool
  /-- 'sa adresom stalnog boravka na području Kantona Sarajevo' -/
  permanentAddressKS : Bool
  /-- The kindergarten is in Kanton Sarajevo. -/
  kindergartenInKS : Bool
  /-- 'privatnim predškolskim ustanovama upisanim u Registar', with a co-financing contract with the Ministry. -/
  registeredWithContract : Bool
  /-- The price rose by no more than the Programme's 10, 5 or 3 %. -/
  priceWithinLimits : Bool
  /-- Enrolled 'putem sistema EMIS-predškolsko'. -/
  enrolledThroughEmis : Bool
  /-- 'roditelji blagovremeno izvršavaju svoje finansijske obaveze' -/
  parentsPayOnTime : Bool
  /-- The month lies in 'period od 01. septembra 2026. godine, do 30. augusta 2027. godine'. -/
  inPeriod : Bool
  /-- 'cjelodnevni boravak' (else 'poludnevni'). -/
  fullDay : Bool

/-- What the Ministry pays for the month, in fening: for this child, and for a child alike in every respect named in
`Stay` who is a citizen of Bosnia and Herzegovina. -/
structure Payment where
  thisChild : Nat
  citizenAlike : Nat

/-- 'Sufinansiranje u iznosu od 235,00 KM mjesečno … cjelodnevnog boravka i 120,00 KM mjesečno … poludnevnog'. -/
def rate (s : Stay) : Nat := if s.fullDay then 23500 else 12000

def programme : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .bylaw
  act := "Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama na području Kantona Sarajevo u školskoj 2026/27. godini"
  gazette := "Službene novine Kantona Sarajevo 16/26"
  article := "Program"

def preschoolLaw : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
  article := "čl. 3; čl. 7 st. 1 i 2"

def frameworkLaw : Source where
  jurisdiction := .state
  rank := .law
  act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 88/07"
  article := "čl. 3; čl. 6 st. 1"

/-- The Programme: 'obuhvata djecu od šest mjeseci do polaska u školu'; 'Korisnici ovog Programa su porodice/djeca
predškolskog uzrasta, državljani Bosne i Hercegovine, sa adresom stalnog boravka na području Kantona Sarajevo.
Strani državljani nisu korisnici ovog programa.' For the foreign child nothing is paid; the citizen who meets the
same conditions gets the fixed monthly amount ('ostvaruju djeca …'). -/
def foreignersExcluded : Norm Stay Payment where
  source := programme
  scope s := 6 ≤ s.ageMonths ∧ s.inPrimarySchool = false ∧ s.citizenBiH = false ∧ s.permanentAddressKS = true ∧
    s.kindergartenInKS = true ∧ s.registeredWithContract = true ∧ s.priceWithinLimits = true ∧
    s.enrolledThroughEmis = true ∧ s.parentsPayOnTime = true ∧ s.inPeriod = true
  deontic := .duty fun s c => c.thisChild = 0 ∧ c.citizenAlike = rate s

/-- Čl. 3: 'obrazovne vlasti u Kantonu Sarajevo … obavezni su … osigurati odgoj i obrazovanje pod jednakim uvjetima
za svu djecu.' Čl. 7: 'Svako dijete ima jednako pravo pristupa i jednake mogućnosti učešća … bez diskriminacije po
bilo kojem osnovu'; equal access means 'obezbjeđivanje jednakih uvjeta i prilika za sve, za početak i nastavak'.
Scope: čl. 1 st. 1, children 'od šest mjeseci starosti do polaska u osnovnu školu', in the canton. 'Svu djecu' and
'svako dijete' carry no condition of citizenship. The authority that pays part of the price for one child must pay it
alike for another who differs only in citizenship.

Reading: the public share of the price is one of the 'uvjeti' of access. The Programme takes the same view: it is
made 'u skladu sa čl. 3. i 7.' of this law and wants 'obrazovanje dostupno svima'. The exceptions of the state law on
discrimination (Zakon o zabrani diskriminacije čl. 5) are not modelled: they are for 'zakonske mjere', and tač. e)
for citizenship 'na način predviđen zakonom'; the Programme is not a law, and čl. 3 here does not depend on what
counts as discrimination. -/
def equalConditions : Norm Stay Payment where
  source := preschoolLaw
  scope s := 6 ≤ s.ageMonths ∧ s.inPrimarySchool = false ∧ s.kindergartenInKS = true
  deontic := .duty fun _ c => c.thisChild = c.citizenAlike

/-- The state framework law, čl. 3 ('nadležne obrazovne vlasti' of the cantons 'obavezni su … osigurati odgoj i
obrazovanje pod jednakim uvjetima za svu djecu') and čl. 6 st. 1: the same duty. The framework law speaks of
'djeca predškolske dobi' (čl. 2). -/
def equalConditionsFramework : Norm Stay Payment :=
  { equalConditions with source := frameworkLaw }

/-- A four-year-old foreign citizen with a permanent address in Sarajevo, all day in a registered private kindergarten
in October 2026, every other condition met. -/
def witness : Stay where
  ageMonths := 48
  inPrimarySchool := false
  citizenBiH := false
  permanentAddressKS := true
  kindergartenInKS := true
  registeredWithContract := true
  priceWithinLimits := true
  enrolledThroughEmis := true
  parentsPayOnTime := true
  inPeriod := true
  fullDay := true

theorem collide : Collide foreignersExcluded equalConditions witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · simp [foreignersExcluded, witness]
  · simp [equalConditions, witness]
  · rintro c ⟨⟨h0, hr⟩, heq⟩
    simp [rate, witness] at hr
    omega

/-- **The conflict.** For the witness the Programme has the Ministry pay nothing, and 235 KM for a citizen child alike
in everything else; the law wants the same for both. A bylaw against its law: nothing settles it. -/
theorem conflict : GenuineConflict foreignersExcluded equalConditions :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the state framework law. -/
theorem conflict_framework : GenuineConflict foreignersExcluded equalConditionsFramework :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a child who is a citizen the exclusion does not apply. -/
theorem citizen_not_excluded (s : Stay) (h : s.citizenBiH = true) : ¬ foreignersExcluded.applies s := by
  intro ha
  have := ha.1.2.2.1
  simp [h] at this

end BihLaw.Findings.Bih2104CrossCheck
