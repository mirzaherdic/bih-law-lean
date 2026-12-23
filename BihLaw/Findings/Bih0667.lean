import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0667: ECTS of the first and second cycle together 300 (Okvirni zakon o visokom obrazovanju čl. 5 st. 1, 3) vs integrated first-and-second-cycle programmes of at least five years carrying at least 300 (Tuzlanski kanton Zakon o visokom obrazovanju čl. 121 st. 3)

Formalized in MH-734.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 5:
* st. 1: 'Visoko obrazovanje organizira se u tri ciklusa: … - drugi ciklus vodi do akademskog zvanja magistra ili
  ekvivalenta, stečenog nakon završenog dodiplomskog studija, traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120
  ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova, …'
* st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'
* st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360
  ECTS bodova.'
* čl. 63 st. 2: 'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se zakonima na
  nivou Republike Srpske i kantona.'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25; the amending laws applied to the consolidated text), čl. 121:
* st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'
* st. 3: 'Integrisani studijski programi prvog i drugog ciklusa studija traju najmanje pet godina i njihovim završetkom se
  stiče najmanje 300 ECTS bodova.'
* st. 5: the medical group is taken out of st. 1 (pharmacy 300, medicine 360 ECTS).

Modelling choices.
* Situation: a study programme an institution in the canton adopts that covers the first and the second cycle: whether it
  is integrated and whether it is a study of the medical group of sciences.
* Conduct: the programme's design, its semesters and its ECTS in all.
* The framework: 'nosi 300' fixes the sum of the two cycles, a value and not a floor (as in the certified BIH-0328; the
  first cycle has 'najmanje', the sum has not). St. 3 is an `Exception` for every programme of the medical group (wider
  than its words, which only narrows the framework norm).
* The TK norm: 'najmanje' makes both figures floors; read as a permission of every design at or above them (the act names
  no ceiling), at 30 ECTS a semester (st. 2).
* **Integrated programmes and the framework** (`Reading`). The framework does not name them.
  - `.bothCycles`, the reading the theorem rests on: framework st. 1 organises higher education in three cycles and
    leaves no fourth kind of study; the TK law itself calls the programme one 'prvog i drugog ciklusa', it ends in the
    degree of the second cycle, and so the sum fixed for the two cycles is fixed for it.
  - `.notRegulated`: an integrated programme is a matter the framework does not regulate, left to the canton by čl. 63
    st. 2. `no_collision_notRegulated` proves that then nothing collides.
* Whether a field belongs to the 'medicinska grupa nauka' the framework does not define; the witness is architecture.
* Theological institutions are outside both laws (framework čl. 65 st. 1, TK čl. 160 st. 1): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0667

/-- A study programme covering the first and the second cycle, adopted by an institution in Tuzlanski kanton. -/
structure Programme where
  /-- Run as one integrated programme of both cycles (TK čl. 121 st. 3). -/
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

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Programme :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- TK čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tkTheological : Exception Programme :=
  { source := tkSource "čl. 160 st. 1", holds := fun s => s.theological = true }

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

/-- TK čl. 121 st. 3 with st. 2: 'traju najmanje pet godina i njihovim završetkom se stiče najmanje 300 ECTS bodova'.

Conditions encoded: an integrated programme of the first and second cycle. Exception: čl. 160 st. 1. Allowed: ten or more
semesters of 30 ECTS each, with at least 300 ECTS. -/
def tkIntegrated : Norm Programme Design :=
  { source := tkSource "čl. 121 st. 3"
    scope := fun p => p.integrated = true
    exceptions := [tkTheological]
    deontic := .permission fun _ d => 10 ≤ d.semesters ∧ 300 ≤ d.ects ∧ d.ects = 30 * d.semesters }

/-- Witness: an integrated programme of architecture at an institution in the canton (a hypothetical case). -/
def witness : Programme := { integrated := true, medical := false, theological := false }

/-- The design the TK law allows and the framework forbids: six years, 360 ECTS. -/
def sixYears : Design := { semesters := 12, ects := 360 }

theorem framework_applies : (frameworkSum .bothCycles).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · subst h; exact Bool.noConfusion
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion

theorem tk_applies : tkIntegrated.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness both norms govern: the TK law allows the six-year programme of 360 ECTS (at least five years, at least
300); under the framework the first and second cycle together carry 300, and only the medical group may carry more.
Different legal orders and no deferring clause: genuine, on the reading that an integrated programme is both cycles. -/
theorem conflict : GenuineConflict (frameworkSum .bothCycles) tkIntegrated :=
  ⟨witness, ⟨framework_applies, tk_applies,
    ⟨sixYears, ⟨by decide, by decide, by decide⟩, fun h => absurd (show (360 : Nat) = 300 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework does not reach integrated programmes: nothing collides. -/
theorem no_collision_notRegulated (p : Programme) :
    ¬ Collide (frameworkSum .notRegulated) tkIntegrated p := by
  intro ⟨⟨h, _⟩, ⟨h', _⟩, _⟩
  exact Bool.noConfusion ((show p.integrated = false from h).symm.trans h')

/-- Control: the five-year programme of 300 ECTS meets both norms, so the collision is with what the TK law allows beyond
it. -/
theorem fiveYears_meets_both :
    (match (frameworkSum .bothCycles).deontic with
      | .duty f => f witness { semesters := 10, ects := 300 }
      | .permission _ => False) ∧
    (match tkIntegrated.deontic with
      | .permission q => q witness { semesters := 10, ects := 300 }
      | .duty _ => False) :=
  ⟨rfl, by decide, by decide, by decide⟩

/-- Control: a programme of the medical group is outside the framework norm. -/
theorem no_collision_medical (r : Reading) :
    ¬ Collide (frameworkSum r) tkIntegrated { witness with medical := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall medicalExemption (List.mem_cons.mpr (Or.inl rfl)) rfl

end BihLaw.Findings.Bih0667
