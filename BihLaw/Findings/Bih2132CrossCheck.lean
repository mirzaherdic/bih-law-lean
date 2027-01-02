import BihLaw.Defeasible

/-!
# BIH-2132, cross-check (MH-3084)

A second formalization, written from the claim and the articles alone.

The federal law gives training for life and work to every child with an impairment whose abilities and age allow training
for work. Kanton Sarajevo gives it at secondary level only where the training can probably be completed within four years.
-/

namespace BihLaw.Findings.Bih2132CrossCheck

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

structure Case where
  /-- Federal čl. 7 st. 1, 4 (KS čl. 6): a citizen of BiH without the convictions named there. -/
  notBarredArt7 : Bool
  /-- Federal čl. 7 st. 2, čl. 29 st. 1 (KS čl. 8): can have the right on another basis. -/
  otherBasis : Bool
  /-- KS čl. 7: a year of residence in the canton, or a returnee of st. 2. -/
  residenceConditionKS : Bool
  /-- A child impaired in physical or psychological development (federal čl. 29 st. 1, 14; KS čl. 36 st. 1). -/
  impaired : Bool
  age : Nat
  /-- KS čl. 35 st. 2: still in primary schooling up to 18 because of the impairment. -/
  inExtendedPrimary : Bool
  completedPrimary : Bool
  /-- By abilities and age the child can be trained for work (federal čl. 29 st. 1); KS čl. 36 st. 1, second item, asks for
  the probability of training for independent life and work. Both are established by an expert finding (federal čl. 24 st. 2,
  KS čl. 38). -/
  canBeTrained : Bool
  /-- The probable length of the training, in months. -/
  probableMonths : Nat
  deriving Repr, DecidableEq

/-- Whether the child has the training through a secondary school. -/
inductive Outcome where
  | trained
  | notTrained
  deriving Repr, DecidableEq

/-- FBiH čl. 29 st. 1: 'Osposobljavanje za život i rad ostvaruju djeca ometena u psihofizičkom razvoju i odrasla lica …,
ako to pravo ne mogu ostvariti po nekom drugom osnovu, a koja se prema psihofizičkim sposobnostima i godinama života, mogu
osposobiti za rad.' A child is a person up to 18 (čl. 6 st. 1); adults are left to KS čl. 37 and out of this model.

Čl. 19 st. 2 leaves the conditions to the canton only 'ukoliko to nije uređeno ovim zakonom'. Who has this right is laid
down by čl. 29, by abilities and age, so the norm does not yield; čl. 27 st. 2 moreover asks the cantons for more
favourable conditions for children with disabilities. The other reading: `settled_if_canton_may_add`. -/
def federalRight : Norm Case Outcome :=
  { source := fbih "čl. 29 st. 1; čl. 19 st. 2"
    scope := fun s => s.notBarredArt7 = true ∧ s.otherBasis = false ∧ s.impaired = true ∧ s.age < 18 ∧
      s.canBeTrained = true
    deontic := .permission fun _ c => c = .trained }

/-- KS čl. 36 st. 1: 'Djeca ometena u fizičkom ili psihičkom razvoju sa navršenih 15 godina, odnosno 18 godina života,
ostvaruju pravo na školovanje i osposobljavanje za samostalni život i rad kroz redovne srednje škole ili srednje škole
specijalnog tipa …, ako su ispunjeni slijedeći uvjeti: - da je dijete završilo osnovno obrazovanje; - da postoji
vjerovatnost da se dijete … može … osposobiti za samostalan život i rad; - da postoji vjerovatnoća da se osposobljavanje
djeteta može postići u trajanju do četiri godine.' The age of 18 is that of čl. 35 st. 2. -/
def fourYears : Norm Case Outcome :=
  { source := ks "čl. 36 st. 1"
    scope := fun s => s.impaired = true ∧ (if s.inExtendedPrimary then 18 ≤ s.age else 15 ≤ s.age)
    deontic := .duty fun s c => c = .trained →
      s.completedPrimary = true ∧ s.canBeTrained = true ∧ s.probableMonths ≤ 48 }

def fiveYearChild : Case :=
  { notBarredArt7 := true, otherBasis := false, residenceConditionKS := true, impaired := true, age := 16,
    inExtendedPrimary := false, completedPrimary := true, canBeTrained := true, probableMonths := 60 }

/-- The witness: a child of 16 with an impairment, primary school completed, long resident in Sarajevo, who can be trained
for work, probably in five years. Federal čl. 29 gives the training; cantonal čl. 36 does not, for its length alone. Primary
training (čl. 35) ended at 15 and čl. 37 is for adults. -/
theorem conflict : GenuineConflict federalRight fourYears := by
  refine ⟨fiveYearChild, ⟨?_, ?_, .trained, rfl, ?_⟩, unsettled_of_order_ne (by simp [federalRight, fourYears, ks, fbih]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, fiveYearChild])
  · exact Norm.applies_of_no_exceptions rfl (by simp [fourYears, fiveYearChild])
  · intro h
    have := (h rfl).2.2
    simp [fiveYearChild] at this

/-- Control: for a child with primary school completed, the four years alone make the difference. -/
theorem no_collision_within_four_years (s : Case) (hp : s.completedPrimary = true) (h : s.probableMonths ≤ 48) :
    ¬ Collide federalRight fourYears s := by
  rintro ⟨hf, _, c, _, hn⟩
  exact hn fun _ => ⟨hp, hf.1.2.2.2.2, h⟩

/-- Control, the reading not taken: if čl. 19 st. 2 let the canton add conditions to a right whose conditions the federal
law lays down, the federal norm would yield to the cantonal one and the pair would be settled. -/
theorem settled_if_canton_may_add :
    Settled fourYears { federalRight with yields := fun src => src.act = ksAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, federalRight, fourYears, ks, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, federalRight, fourYears, ks, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, federalRight, fourYears, ks, fbih])
    · exact absurd h (by simp [federalRight, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2132CrossCheck
