import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0738: ECTS of the first and second cycle together 300 (Okvirni zakon o visokom obrazovanju čl. 5 st. 1, 3) vs integrated first-and-second-cycle programmes of at least five years carrying at least 300 (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 123 st. 3)

Formalized in MH-763, in the shape of BIH-0667 (Tuzlanski kanton).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 5:
* st. 1: 'Visoko obrazovanje organizira se u tri ciklusa: … - drugi ciklus vodi do akademskog zvanja magistra ili
  ekvivalenta, … traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim
  ciklusom nosi 300 ECTS bodova, …'
* st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'
* st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360
  ECTS bodova.'
* čl. 63 st. 2: 'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se zakonima na
  nivou Republike Srpske i kantona.'

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; the Serbian edition, as adopted), čl. 123:
* st. 1 tač. б: the framework's rule, the two cycles 'у збиру' 300 ECTS.
* st. 2: 'Један семестар студија носи 30 ЕЦТС бодова у сваком циклусу.'
* st. 3: 'Интегрисани студијски програми првог и другог циклуса студија трају најмање пет година и њиховим завршетком се
  стиче најмање 300 ЕЦТС бодова.'
* st. 5: the medical group is taken out of st. 1 (pharmacy 300, medicine 360 ECTS).

Modelling choices.
* Situation: a study programme an institution in the canton adopts that covers the first and the second cycle: whether it
  is integrated and whether it is a study of the medical group of sciences.
* Conduct: the programme's design, its semesters and its ECTS in all.
* The framework: 'nosi 300' fixes the sum of the two cycles, a value and not a floor (as in the certified BIH-0328). St. 3
  is an `Exception` for every programme of the medical group (wider than its words, which only narrows the norm).
* The BPK norm: 'најмање' makes both figures floors; read as a permission of every design at or above them, at 30 ECTS a
  semester (st. 2). Within the act st. 3 is the special rule for integrated programmes beside st. 1 tač. б.
* **Integrated programmes and the framework** (`Reading`). The framework does not name them.
  - `.bothCycles`, the reading the theorem rests on: framework st. 1 organises higher education in three cycles and
    leaves no fourth kind of study; the BPK act itself calls the programme one 'првог и другог циклуса', and so the sum
    fixed for the two cycles is fixed for it.
  - `.notRegulated`: an integrated programme is a matter the framework does not regulate, left to the canton by čl. 63
    st. 2. `no_collision_notRegulated` proves that then nothing collides.
* Which fields belong to the 'medicinska grupa nauka' neither act defines; the witness is architecture.
* Theological institutions are outside the framework law only (čl. 65 st. 1), an `Exception` of its norm: the BPK act has no
  such clause. The witness is not theological.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0326 and BIH-0328). BPK čl. 15 ('На питања која нису уређена овим Законом
  примјењује се Оквирни закон') fills gaps and yields nothing the act does regulate, as here. Two legal orders and no
  clause that orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0738

/-- A study programme covering the first and the second cycle, adopted by an institution in the canton. -/
structure Programme where
  /-- Run as one integrated programme of both cycles (BPK čl. 123 st. 3). -/
  integrated : Bool
  /-- A study of the medical group of sciences (framework čl. 5 st. 3). -/
  medical : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

/-- The design of the programme: its semesters and its ECTS in all. -/
structure Design where
  semesters : Nat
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

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Programme :=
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
    exceptions := [medicalExemption, frameworkTheological]
    deontic := .duty fun _ d => d.ects = 300 }

/-- BPK čl. 123 st. 3 with st. 2: 'трају најмање пет година и њиховим завршетком се стиче најмање 300 ЕЦТС бодова'.

Conditions encoded: an integrated programme of the first and second cycle. Allowed: ten or more semesters
of 30 ECTS each, with at least 300 ECTS. -/
def bpkIntegrated : Norm Programme Design :=
  { source := bpkSource "čl. 123 st. 3"
    scope := fun p => p.integrated = true
    deontic := .permission fun _ d => 10 ≤ d.semesters ∧ 300 ≤ d.ects ∧ d.ects = 30 * d.semesters }

/-- Witness: an integrated programme of architecture at an institution in the canton (a hypothetical case). -/
def witness : Programme := { integrated := true, medical := false, theological := false }

/-- The design the BPK law allows and the framework forbids: eleven semesters, 330 ECTS. -/
def elevenSemesters : Design := { semesters := 11, ects := 330 }

theorem framework_applies : (frameworkSum .bothCycles).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · subst h; exact Bool.noConfusion
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion

theorem bpk_applies : bpkIntegrated.applies witness := by
  exact Norm.applies_of_no_exceptions rfl rfl

/-- In the witness both norms govern: the BPK law allows the programme of eleven semesters and 330 ECTS (at least five years, at least
300); under the framework the first and second cycle together carry 300, and only the medical group may carry more.
Different legal orders and no deferring clause: genuine, on the reading that an integrated programme is both cycles. -/
theorem conflict : GenuineConflict (frameworkSum .bothCycles) bpkIntegrated :=
  ⟨witness, ⟨framework_applies, bpk_applies,
    ⟨elevenSemesters, ⟨by decide, by decide, by decide⟩, fun h => absurd (show (330 : Nat) = 300 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework does not reach integrated programmes: nothing collides. -/
theorem no_collision_notRegulated (p : Programme) :
    ¬ Collide (frameworkSum .notRegulated) bpkIntegrated p := by
  intro ⟨⟨h, _⟩, ⟨h', _⟩, _⟩
  exact Bool.noConfusion ((show p.integrated = false from h).symm.trans h')

/-- Control: the five-year programme of 300 ECTS meets both norms, so the collision is with what the BPK law allows beyond
it. -/
theorem fiveYears_meets_both :
    (match (frameworkSum .bothCycles).deontic with
      | .duty f => f witness { semesters := 10, ects := 300 }
      | .permission _ => False) ∧
    (match bpkIntegrated.deontic with
      | .permission q => q witness { semesters := 10, ects := 300 }
      | .duty _ => False) :=
  ⟨rfl, by decide, by decide, by decide⟩

/-- Control: a programme of the medical group is outside the framework norm. -/
theorem no_collision_medical (r : Reading) :
    ¬ Collide (frameworkSum r) bpkIntegrated { witness with medical := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall medicalExemption (List.mem_cons.mpr (Or.inl rfl)) rfl

end BihLaw.Findings.Bih0738
