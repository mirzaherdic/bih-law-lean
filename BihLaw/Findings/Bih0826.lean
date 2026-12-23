import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0826: Plans not covering the common core: 'Samo međunarodne privatne škole mogu imati nastavne planove i programe koji u potpunosti ne pokrivaju zajedničko jezgro', which every public and private school must apply (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 31 st. 2, čl. 42) vs Kanton Sarajevo lets a school that meets the legal conditions, a public school included, realise 'nastavni planovi i programi drugih država, asocijacija država ili međunarodni programi' with the Ministry's consent, with no condition on the common core, and makes the diplomas equivalent (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 32 st. 1, 2, čl. 129 st. 3)

Formalized in MH-813. The cantonal act is read as published in 27/24 (no amendment, corpus `meta.json`).

Okvirni zakon čl. 31 st. 2: 'Samo međunarodne privatne škole mogu imati nastavne planove i programe koji u potpunosti ne
pokrivaju zajedničko jezgro nastavnih planova i programa.' čl. 42: 'U svim javnim i privatnim školama u Bosni i
Hercegovini uspostavit će se i primjenjivati zajedničko jezgro nastavnih planova i programa.' čl. 44 st. 1: 'Velika većina
pedagoških aktivnosti u školi sastojat će se od predmeta i nastavnih programa i planova predviđenih zajedničkim jezgrama
…'. čl. 59 st. 4: teaching in all schools is to be based on the common cores.

KS čl. 32 st. 1: 'U školi koja ispunjava uslove predviđene pozitivno pravnim propisima mogu se realizirati nastavni
planovi i programi drugih država, asocijacija država ili međunarodni programi, isključivo uz saglasnost Ministarstva.'
st. 2: the diploma 'ekvivalentna je' to that of the corresponding school in the Canton. st. 5: the Ministry regulates the
programme by an agreement with the school. čl. 29 st. 1 makes the common core compulsory for the plans 'iz člana 28. ovog
zakona', the Canton's own. čl. 129 st. 3: 'programima drugih država i međunarodnim programima u javnim ustanovama koje
realiziraju međunarodne programe', so the act has public schools in mind.

Modelling choices.
* Situation: a school of the Canton and one programme of another state, an association of states or an international one
  that it may run. Conduct: whether the school runs that programme (`Bool`).
* **What the framework forbids** (`PlanReading`). On `eachPlan` a school other than an international private one may have no
  plan that does not fully cover the common core: čl. 31 st. 2 speaks of the plans a school may have ('mogu imati nastavne
  planove i programe koji …') and begins with 'Samo'. On `schoolWide` it is enough that the school applies the common core
  in its other classes; then such a school may add the programme (`no_collision_schoolWide`), and the conflict is left to
  a school that applies the core nowhere.
* **The conditions of KS čl. 32 st. 1** (`ConditionReading`). On `ofSchool` 'uslove predviđene pozitivno pravnim propisima'
  are conditions of the school (premises, staff, registration): the relative clause qualifies 'školi'. On `importsCore` the
  positive law includes the framework's rule on the common core; then the permission never reaches a programme the
  framework forbids (`no_conflict_importsCore`).
* That the programme does not fully cover the common core is a fact of the situation. The agreement on the common core
  (framework čl. 43 st. 3) is not in corpus; KS čl. 32 sets no condition on it.
* KS čl. 31 (a school or class another state itself organises) is another rule and not used.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0826

/-- The kinds of school the framework's rule tells apart. -/
inductive SchoolKind where
  | publicSchool
  | domesticPrivate
  /-- 'međunarodne privatne škole' (framework čl. 31 st. 2). -/
  | internationalPrivate
  deriving Repr, DecidableEq

/-- A school of Kanton Sarajevo and a programme of another state, an association of states or an international one. -/
structure Programme where
  school : SchoolKind
  /-- The programme fully covers the common core. -/
  coversCore : Bool
  /-- The school applies the common core in its other classes. -/
  coreInOtherClasses : Bool
  /-- The school meets the conditions the regulations set for it (KS čl. 32 st. 1). -/
  schoolMeetsConditions : Bool
  /-- 'uz saglasnost Ministarstva' (KS čl. 32 st. 1). -/
  ministryConsented : Bool
  /-- The Ministry and the school signed the agreement of KS čl. 32 st. 5. -/
  agreementSigned : Bool
  deriving Repr

/-- The two readings of framework čl. 31 st. 2 with čl. 42. -/
inductive PlanReading where
  /-- Every plan the school runs must fully cover the common core. -/
  | eachPlan
  /-- It is enough that the school applies the common core in its other classes. -/
  | schoolWide
  deriving Repr, DecidableEq

/-- The two readings of 'uslove predviđene pozitivno pravnim propisima' (KS čl. 32 st. 1). -/
inductive ConditionReading where
  /-- Conditions the school meets: premises, staff, registration. -/
  | ofSchool
  /-- Also the framework's rule on the common core. -/
  | importsCore
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- Framework čl. 31 st. 2: 'Samo međunarodne privatne škole mogu imati nastavne planove i programe koji u potpunosti ne
pokrivaju zajedničko jezgro nastavnih planova i programa.', with čl. 42.

Conditions encoded: a school other than an international private one; a programme that does not fully cover the common
core; on `schoolWide` also that the school does not apply the core in its other classes. Compliant: not running it. -/
def frameworkCore (r : PlanReading) : Norm Programme Bool :=
  ({ source := frameworkSource "čl. 31 st. 2"
     applies := fun p => p.school ≠ .internationalPrivate ∧ p.coversCore = false ∧
       (r = .schoolWide → p.coreInOtherClasses = false)
     compliant := fun _ runs => runs = false } : Duty Programme Bool).toNorm

/-- KS čl. 32 st. 1: 'U školi koja ispunjava uslove predviđene pozitivno pravnim propisima mogu se realizirati nastavni
planovi i programi drugih država, asocijacija država ili međunarodni programi, isključivo uz saglasnost Ministarstva.'

Conditions encoded: the school meets the conditions; on `importsCore` also the framework's (a programme that covers the
common core, or an international private school); the Ministry's consent; the agreement of st. 5. Allowed: running the
programme. -/
def ksForeignProgramme (q : ConditionReading) : Norm Programme Bool :=
  ({ source := ksSource "čl. 32 st. 1"
     applies := fun p => p.schoolMeetsConditions = true ∧ p.ministryConsented = true ∧ p.agreementSigned = true ∧
       (q = .importsCore → p.coversCore = true ∨ p.school = .internationalPrivate)
     allows := fun _ runs => runs = true } : Permission Programme Bool).toNorm

/-- Witness: a public gymnasium in Sarajevo that teaches the Canton's plan in its other classes runs another state's
secondary programme for one class, with the Ministry's consent and the agreement of čl. 32 st. 5. The programme does not
fully cover the common core. -/
def witness : Programme :=
  { school := .publicSchool, coversCore := false, coreInOtherClasses := true, schoolMeetsConditions := true,
    ministryConsented := true, agreementSigned := true }

/-- On the `eachPlan` and `ofSchool` readings both norms govern the witness: the cantonal law allows the gymnasium to run
the programme, and the framework law allows only international private schools a plan that does not fully cover the common
core. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkCore .eachPlan) (ksForeignProgramme .ofSchool) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, fun h => by cases h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => by cases h⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `importsCore` reading there is no conflict, whatever the framework forbids: the permission reaches only what
the framework allows. -/
theorem no_conflict_importsCore (r : PlanReading) :
    ¬ GenuineConflict (frameworkCore r) (ksForeignProgramme .importsCore) := by
  intro ⟨_, ⟨⟨⟨hk, hc, _⟩, _⟩, ⟨⟨_, _, _, hq⟩, _⟩, _⟩, _⟩
  cases hq rfl with
  | inl h => rw [hc] at h; exact Bool.noConfusion h
  | inr h => exact hk h

/-- On the `schoolWide` reading a school that applies the common core in its other classes, as the witness does, may add
the programme. -/
theorem no_collision_schoolWide (q : ConditionReading) (p : Programme) (h : p.coreInOtherClasses = true) :
    ¬ Collide (frameworkCore .schoolWide) (ksForeignProgramme q) p := by
  intro ⟨⟨⟨_, _, h'⟩, _⟩, _⟩
  have h2 := h' rfl
  rw [h] at h2
  exact Bool.noConfusion h2

/-- Control: an international private school may run the programme under both laws. -/
theorem no_collision_international (r : PlanReading) (q : ConditionReading) (p : Programme)
    (h : p.school = .internationalPrivate) : ¬ Collide (frameworkCore r) (ksForeignProgramme q) p := by
  intro ⟨⟨⟨h', _⟩, _⟩, _⟩
  exact h' h

/-- Control: a programme that fully covers the common core collides with nothing. -/
theorem no_collision_core_covered (r : PlanReading) (q : ConditionReading) (p : Programme)
    (h : p.coversCore = true) : ¬ Collide (frameworkCore r) (ksForeignProgramme q) p := by
  intro ⟨⟨⟨_, h', _⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

end BihLaw.Findings.Bih0826
