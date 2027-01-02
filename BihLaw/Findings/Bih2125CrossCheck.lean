import BihLaw.Defeasible

/-!
# BIH-2125, cross-check (MH-3084)

A second formalization, written from the claim and the articles alone.

Kanton Sarajevo gives rights under its law only to who has had residence in the canton for at least a year before the
claim. The federal law gives the permanent allowance to who meets three conditions, and has it claimed in the
municipality of residence, without any length of residence.
-/

namespace BihLaw.Findings.Bih2125CrossCheck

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
  /-- Full months of residence in the canton immediately before the claim. -/
  monthsResidentBeforeClaim : Nat
  /-- KS čl. 7 st. 2: resident in the canton on 30 April 1992 and with the status of a returnee. -/
  returneeResident1992 : Bool
  /-- KS čl. 25: a displaced person who cannot safely return and has no accommodation and food under other rules. -/
  displacedArt25 : Bool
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

/-- KS čl. 7 st. 2: 'Izuzetno od prethodnog stava, prava po ovom zakonu mogu ostvariti osobe koje su 30.04.1992. godine
imale prebivalište na području Kantona, pod uvjetom da im je utvrđen status povratnika.' -/
def returnees : Exception Case :=
  { source := ks "čl. 7 st. 2", holds := fun s => s.returneeResident1992 = true }

/-- KS čl. 25: 'Izuzetno od člana 7. ovog zakona pravo na stalnu novčanu pomoć mogu ostvariti i raseljene osobe …'. It also
shows that čl. 7 governs the permanent allowance. -/
def displaced : Exception Case :=
  { source := ks "čl. 25", holds := fun s => s.displacedArt25 = true }

/-- KS čl. 7 st. 1: 'Prava po osnovu ovog zakona mogu ostvariti osobe koje neposredno prije podnošenja zahtjeva imaju
prebivalište najmanje godinu dana u Kantonu Sarajevo …, ukoliko ovim zakonom nije drugačije propisano.' The article
governs every claim; only who has lived there twelve months may receive. -/
def yearOfResidence : Norm Case Outcome :=
  { source := ks "čl. 7 st. 1"
    scope := fun _ => True
    exceptions := [returnees, displaced]
    deontic := .duty fun s c => c = .receives → s.person.residesInKanton = true ∧ 12 ≤ s.monthsResidentBeforeClaim }

def newcomer : Case :=
  { person := oldPerson, monthsResidentBeforeClaim := 3, returneeResident1992 := false, displacedArt25 := false }

/-- The witness: a person of 70 without income, means or relatives moved from Zenica to Sarajevo three months ago. All the
conditions of federal čl. 22 are met, and the municipality of residence is in Sarajevo, so nowhere else can the right be
claimed; neither exception of the cantonal law applies, and čl. 7 st. 1 refuses for nine more months. Two legal orders and
no clause by which one gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict federalRight yearOfResidence := by
  refine ⟨newcomer, ⟨?_, ?_, .receives, rfl, ?_⟩, unsettled_of_order_ne (by simp [federalRight, yearOfResidence, ks, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, FederalConditions, newcomer, oldPerson])
  · refine ⟨trivial, ?_⟩
    intro e he
    simp [yearOfResidence] at he
    rcases he with rfl | rfl <;> simp [returnees, displaced, newcomer]
  · intro h
    have := (h rfl).2
    simp [newcomer] at this

/-- Control: after a year of residence nothing collides. -/
theorem no_collision_after_a_year (s : Case) (h : 12 ≤ s.monthsResidentBeforeClaim) :
    ¬ Collide federalRight yearOfResidence s := by
  rintro ⟨hf, _, c, _, hn⟩
  exact hn fun _ => ⟨hf.1.2.2.2.1, h⟩

/-- Control, the reading not taken: if čl. 19 st. 2 let the canton add conditions to a right whose conditions the federal
law lays down, the federal norm would yield to the cantonal one and the pair would be settled. -/
theorem settled_if_canton_may_add :
    Settled yearOfResidence { federalRight with yields := fun src => src.act = ksAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, federalRight, yearOfResidence, ks, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, federalRight, yearOfResidence, ks, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, federalRight, yearOfResidence, ks, fbih])
    · exact absurd h (by simp [federalRight, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2125CrossCheck
