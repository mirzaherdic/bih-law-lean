import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0839: integrated studies: the first two cycles sum to 300 ECTS, only the medical group being exempted (Okvirni zakon o visokom obrazovanju čl. 5 st. 1, 3) vs integrated studies of five or six years in any field, at least 300 or at least 360 ECTS (Kanton Sarajevo Zakon o visokom obrazovanju čl. 89 st. 3)

Formalized in MH-817, on a stated reading of the framework (below); the other reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 5:
* st. 1: 'Visoko obrazovanje organizira se u tri ciklusa: … - drugi ciklus vodi do akademskog zvanja magistra ili
  ekvivalenta, stečenog nakon završenog dodiplomskog studija, traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120
  ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova, …'
* st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360
  ECTS bodova.'
* čl. 63 st. 2: 'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se zakonima na
  nivou Republike Srpske i kantona.'

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; the amending law applied to the published text;
it changed only čl. 31, 172a and 175):
* čl. 89 st. 3: 'Integrisani studij iz člana 88. tačka c) ovog zakona traje traje pet ili šest godina studija, a vrednuje
  se sa najmanje 300, odnosno najmanje 360 ECTS bodova.' ('traje traje' as printed)
* čl. 3 tač. s: '"integrisani studij" znači studij koji traje pet ili šest studijskih godina i vodi do stručnog zvanja
  magistra, odnosno doktora, a vrednuje se sa 300, odnosno 360 ECTS bodova;'
* čl. 88 tač. c: 'integrisani studij koji vodi do stručnog zvanja magistra ili ekvivalenta odnosno stručnog zvanja doktora
  ili ekvivalenta'; čl. 61 st. 1 tač. j: 'integrisane studijske programe I i II ciklusa'.

Modelling choices.
* Situation: a study programme that takes the student through the first and the second cycle: whether it is integrated and
  whether it is a study of the medical group of sciences.
* Conduct: the programme's design, its years and its ECTS in all.
* The framework: 'nosi 300' is the value of the sum and not a floor (as in the certified BIH-0328). St. 3 is an `Exception`
  for every programme of the medical group (wider than its words, which only narrows the framework norm).
* KS: a permission of every design čl. 89 st. 3 describes: five years with at least 300 ECTS, six with at least 360. The
  act limits neither length to a field.
* The KS definition (čl. 3 tač. s) has 300 and 360 without 'najmanje'. The six-year witness carries exactly 360 and so
  meets the definition too: `conflict_definition` proves the collision with the definition's exact values in place of the
  floors.
* The six-year length and the title of 'doktor': 'magistra, odnosno doktora' may pair six years with the professional title
  of doctor. The act does not say which studies lead to it. If only studies of the medical group did, the six-year witness
  would fall away; `conflict_five_years` (five years, 330 ECTS) does not depend on this, but rests on 'najmanje' against
  the definition. Each witness survives the other's doubt; both doubts together would remove the collision.
* **Integrated programmes and the framework** (`Reading`), as in BIH-0667. The framework does not name them.
  - `.bothCycles`, the reading the theorems rest on: framework st. 1 organises higher education in three cycles and leaves
    no fourth kind of study; the KS law itself calls these programmes 'I i II ciklusa', so the sum fixed for the two cycles
    is fixed for them. That KS čl. 3 tač. g lists the integrated study beside the cycles does not bind the framework.
  - `.notRegulated`: integrated programmes are a matter the framework does not regulate, left to the canton by čl. 63 st. 2.
    `no_collision_notRegulated` proves that then nothing collides.
* Whether a field belongs to the 'medicinska grupa nauka' the framework does not define; the witness is architecture. The
  part of the claim on medicine above 360 ECTS is not formalized (the KS definition stands against it).
* Theological institutions are outside the framework (čl. 65 st. 1): an `Exception` of its norm. The KS act has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module does not
  decide (as in the certified BIH-0326 and BIH-0330). Two legal orders and no clause of either act by which one norm yields
  to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0839

/-- A study programme covering the first and the second cycle, adopted by an institution in Kanton Sarajevo. -/
structure Programme where
  /-- Run as one integrated study (KS čl. 88 tač. c). -/
  integrated : Bool
  /-- A study of the medical group of sciences (framework čl. 5 st. 3). -/
  medical : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- The design of the programme: its years and its ECTS in all. -/
structure Design where
  years : Nat
  ects : Nat
  deriving Repr

/-- Whether the framework's sum for the two cycles reaches an integrated programme. -/
inductive Reading where
  /-- It does: the programme is the first and the second cycle in one. -/
  | bothCycles
  /-- It does not: integrated programmes are left to cantonal law (čl. 63 st. 2). -/
  | notRegulated
  deriving Repr, DecidableEq

/-- The programmes framework čl. 5 st. 1 reaches under each reading. -/
def Reading.reaches : Reading → Programme → Prop
  | .bothCycles, _ => True
  | .notRegulated, p => p.integrated = false

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Programme :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 5 st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se
vrednuje do 360 ECTS bodova.' Written for every programme of the medical group. -/
def medicalExemption : Exception Programme :=
  { source := frameworkSource "čl. 5 st. 3", holds := fun p => p.medical = true }

/-- Framework čl. 5 st. 1, second indent: 'u zbiru s prvim ciklusom nosi 300 ECTS bodova'.

Conditions encoded: a programme covering the first and second cycle (the situation type), as far as the reading reaches.
Exceptions: the medical group (st. 3), čl. 65. Compliant: 300 ECTS in all. -/
def frameworkSum (r : Reading) : Norm Programme Design :=
  { source := frameworkSource "čl. 5 st. 1"
    scope := fun p => r.reaches p
    exceptions := [medicalExemption, theologicalInstitution]
    deontic := .duty fun _ d => d.ects = 300 }

/-- KS čl. 89 st. 3: 'traje … pet ili šest godina studija, a vrednuje se sa najmanje 300, odnosno najmanje 360 ECTS
bodova'.

Conditions encoded: an integrated study. Allowed: five years with 300 ECTS or more, six years with 360 or more. -/
def ksIntegrated : Norm Programme Design :=
  ({ source := ksSource "čl. 89 st. 3"
     applies := fun p => p.integrated = true
     allows := fun _ d => (d.years = 5 ∧ 300 ≤ d.ects) ∨ (d.years = 6 ∧ 360 ≤ d.ects) } :
     Permission Programme Design).toNorm

/-- The same permission cut down to the values of the KS definition (čl. 3 tač. s): 'traje pet ili šest studijskih godina …
a vrednuje se sa 300, odnosno 360 ECTS bodova'.

Conditions encoded: an integrated study. Allowed: five years with 300 ECTS, six years with 360. -/
def ksDefinition : Norm Programme Design :=
  ({ source := ksSource "čl. 3 tač. s"
     applies := fun p => p.integrated = true
     allows := fun _ d => (d.years = 5 ∧ d.ects = 300) ∨ (d.years = 6 ∧ d.ects = 360) } :
     Permission Programme Design).toNorm

/-- The five-year limb of KS čl. 89 st. 3 alone: 'pet … godina studija, a vrednuje se sa najmanje 300 … ECTS bodova'.

Conditions encoded: an integrated study. Allowed: five years with 300 ECTS or more. -/
def ksFiveYears : Norm Programme Design :=
  ({ source := ksSource "čl. 89 st. 3"
     applies := fun p => p.integrated = true
     allows := fun _ d => d.years = 5 ∧ 300 ≤ d.ects } : Permission Programme Design).toNorm

/-- Witness: an integrated study of architecture at an institution in the canton (a hypothetical case). -/
def witness : Programme := { integrated := true, medical := false, theological := false }

/-- Six years, 360 ECTS. -/
def sixYears : Design := { years := 6, ects := 360 }

/-- Five years of ten 33-ECTS semesters, 330 ECTS. -/
def fiveYears : Design := { years := 5, ects := 330 }

theorem framework_applies : (frameworkSum .bothCycles).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · subst h; exact Bool.noConfusion
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion

/-- In the witness both norms govern: the KS law allows an integrated study of architecture of six years and 360 ECTS;
under the framework the first and second cycle together carry 300, and only the medical group may carry more. Different
legal orders and no deferring clause: genuine, on the reading that an integrated programme is both cycles. -/
theorem conflict : GenuineConflict (frameworkSum .bothCycles) ksIntegrated :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl rfl,
    ⟨sixYears, Or.inr ⟨rfl, by decide⟩, fun h => absurd (show (360 : Nat) = 300 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same six-year study collides if the exact values of the KS definition replace the floors of čl. 89 st. 3. -/
theorem conflict_definition : GenuineConflict (frameworkSum .bothCycles) ksDefinition :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl rfl,
    ⟨sixYears, Or.inr ⟨rfl, rfl⟩, fun h => absurd (show (360 : Nat) = 300 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The five-year limb alone collides too: 330 ECTS ('najmanje 300'). It does not depend on which studies may last six
years. -/
theorem conflict_five_years : GenuineConflict (frameworkSum .bothCycles) ksFiveYears :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl rfl,
    ⟨fiveYears, ⟨rfl, by decide⟩, fun h => absurd (show (330 : Nat) = 300 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework does not reach integrated programmes: nothing collides. -/
theorem no_collision_notRegulated (p : Programme) :
    ¬ Collide (frameworkSum .notRegulated) ksIntegrated p := by
  intro ⟨⟨h, _⟩, ⟨h', _⟩, _⟩
  exact Bool.noConfusion ((show p.integrated = false from h).symm.trans h')

/-- Control: the five-year study of 300 ECTS meets both norms. -/
theorem fiveYears300_meets_both :
    (match (frameworkSum .bothCycles).deontic with
      | .duty f => f witness { years := 5, ects := 300 }
      | .permission _ => False) ∧
    (match ksIntegrated.deontic with
      | .permission q => q witness { years := 5, ects := 300 }
      | .duty _ => False) :=
  ⟨rfl, Or.inl ⟨rfl, by decide⟩⟩

/-- Control: a programme of the medical group is outside the framework norm. -/
theorem no_collision_medical (r : Reading) :
    ¬ Collide (frameworkSum r) ksIntegrated { witness with medical := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall medicalExemption (List.mem_cons.mpr (Or.inl rfl)) rfl

end BihLaw.Findings.Bih0839
