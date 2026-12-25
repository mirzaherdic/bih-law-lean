import BihLaw.Defeasible

/-!
# BIH-1817, second formalization (MH-1693): a judge's pay after a disciplinary measure in Hercegovačko-neretvanski kanton

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Hercegovačko-neretvanskog kantona (HNK) čl. 54–64, 82–86; Ustav Federacije BiH čl. IV.C.4, V.4, V.11, VI.7;
Zakon o Visokom sudskom i tužilačkom vijeću BiH (ZVSTV) čl. 17, 58, 60.

**Readings.**
* The Federation's sentence forbids a reduction 'osim kao posljedica disciplinskog postupka u skladu sa zakonom'. The
  exception is read as leave to reduce pay in that case. The law it points to is ZVSTV čl. 58 st. 1 tač. c, which sets
  the measure and its limits.
* The canton's two sentences have no exception. They forbid any reduction, whoever makes it and for whatever reason.
* 'Plaće i druge naknade': the reduction is of the pay or of an allowance; both sides treat them alike, so one
  percentage stands for either.
-/

namespace BihLaw.Findings.Bih1817CrossCheck

/-- The level of the court. -/
inductive Court where
  | cantonal
  | municipal
  | other
  deriving DecidableEq

/-- A judge against whom a disciplinary measure of reduced pay may have been imposed. -/
structure Case where
  /-- the court is in Hercegovačko-neretvanski kanton -/
  hnk : Bool
  court : Court
  /-- during the judge's service in that court ('tokom njihove službe', 'za vrijeme vršenja sudijske funkcije') -/
  inService : Bool
  /-- disciplinary proceedings held in line with the law ended with a measure of reduced pay -/
  measureImposed : Bool
  /-- the reduction the measure sets, in per cent of the pay or allowance -/
  measurePercent : Nat
  /-- how long the measure lasts, in months -/
  measureMonths : Nat

/-- The reduction made in the judge's pay or allowance (0 per cent or 0 months: none). -/
structure Reduction where
  percent : Nat
  months : Nat

/-- Some pay is actually taken. -/
def Reduction.isReal (c : Reduction) : Prop := 0 < c.percent ∧ 0 < c.months

/-- ZVSTV čl. 58 st. 1 tač. c: "smanjenje plaće ili naknade za iznos do 50 posto, na period do jedne godine". -/
def lawfulMeasure (s : Case) : Prop :=
  s.measureImposed = true ∧ s.measurePercent ≤ 50 ∧ s.measureMonths ≤ 12

/-- The reduction stays within the measure imposed. -/
def withinMeasure (s : Case) (c : Reduction) : Prop :=
  c.percent ≤ s.measurePercent ∧ c.months ≤ s.measureMonths

/-! ## Sources and priority data -/

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution
    act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

def federationSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Svaki kanton ima ustav … Ustavi kantona moraju biti u skladu sa ovim ustavom." The
Constitution of the Federation has priority over the canton's. That says which norm to apply; it does not reconcile
the two (*lex superior*). -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Hercegovačko-neretvanski" ∧ src.act = "Ustav Hercegovačko-neretvanskog kantona"

/-- The canton's Constitution has no clause giving way to the Federation's in this matter, and the two are of
different legal orders: no reconciling rule decides. -/
theorem unsettled {S C : Type} {a b : Norm S C}
    (ha : a.source.jurisdiction = .canton "Hercegovačko-neretvanski") (hb : b.source.jurisdiction = .fbih)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne (by rw [ha, hb]; decide) hya hyb

/-! ## The Federation: the permission -/

/-- Ustav FBiH čl. V.11 tač. 3: "Plaća i druge naknade sudiji ne mogu biti umanjeni za vrijeme vršenja sudijske funkcije,
osim kao posljedica disciplinskog postupka u skladu sa zakonom." Conditions: a judge of a cantonal court in office; a
lawful disciplinary measure. -/
def federationCantonal : Norm Case Reduction :=
  { source := federationSource "čl. V.11 tač. 3"
    scope := fun s => s.court = .cantonal ∧ s.inService = true ∧ lawfulMeasure s
    outranks := overCantonConstitution
    deontic := .permission withinMeasure }

/-- Ustav FBiH čl. VI.7 tač. 4, the same sentence for the judges of the municipal courts. -/
def federationMunicipal : Norm Case Reduction :=
  { source := federationSource "čl. VI.7 tač. 4"
    scope := fun s => s.court = .municipal ∧ s.inService = true ∧ lawfulMeasure s
    outranks := overCantonConstitution
    deontic := .permission withinMeasure }

/-! ## The canton: the prohibition -/

/-- HNK čl. 63 st. 3: "Plaće i druge naknade sudija ne mogu biti umanjene tokom njihove službe u sudu Kantona." -/
def cantonCantonal : Norm Case Reduction :=
  { source := cantonSource "čl. 63 st. 3"
    scope := fun s => s.hnk = true ∧ s.court = .cantonal ∧ s.inService = true
    deontic := .duty fun _ c => ¬ c.isReal }

/-- HNK čl. 84: "Plaće i ostale naknade sudija ne mogu biti umanjene tokom službe u općinskim sudovima." -/
def cantonMunicipal : Norm Case Reduction :=
  { source := cantonSource "čl. 84"
    scope := fun s => s.hnk = true ∧ s.court = .municipal ∧ s.inService = true
    deontic := .duty fun _ c => ¬ c.isReal }

/-! ## The conflict -/

/-- A serving judge whose pay a lawful measure reduces by 20 per cent for six months. -/
def disciplined (court : Court) : Case :=
  { hnk := true, court := court, inService := true, measureImposed := true, measurePercent := 20, measureMonths := 6 }

/-- Witness: such a judge of the canton's cantonal court. The Federation's Constitution allows the reduction by 20 per
cent for six months; čl. 63 st. 3 forbids it. -/
theorem conflict : GenuineConflict federationCantonal cantonCantonal := by
  refine ⟨disciplined .cantonal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, (unsettled rfl rfl id id).symm⟩
  exact ⟨⟨20, 6⟩, ⟨by decide, by decide⟩, fun h => h ⟨by decide, by decide⟩⟩

/-- Witness: such a judge of a municipal court of the canton. -/
theorem conflict_municipal : GenuineConflict federationMunicipal cantonMunicipal := by
  refine ⟨disciplined .municipal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, (unsettled rfl rfl id id).symm⟩
  exact ⟨⟨20, 6⟩, ⟨by decide, by decide⟩, fun h => h ⟨by decide, by decide⟩⟩

/-- Without a measure the two Constitutions agree: the Federation's leave does not apply. -/
theorem no_permission_without_measure (s : Case) (h : s.measureImposed = false) :
    ¬ federationCantonal.applies s ∧ ¬ federationMunicipal.applies s :=
  ⟨fun hs => absurd (h.symm.trans hs.1.2.2.1) (by decide), fun hs => absurd (h.symm.trans hs.1.2.2.1) (by decide)⟩

/-- The norm to apply is the Federation's (čl. V.4). -/
theorem federation_superior : PrevailsBy .superior federationCantonal cantonCantonal ∧
    PrevailsBy .superior federationMunicipal cantonMunicipal :=
  ⟨⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩⟩

end BihLaw.Findings.Bih1817CrossCheck
