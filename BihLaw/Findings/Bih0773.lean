import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0773: exceptions from the cycle structure: only the medical-group first cycle (Okvirni zakon o visokom obrazovanju čl. 5 st. 1, 3) vs 'izuzetno i drugi studiji o čemu odlučuje visokoškolska ustanova' (HNK Zakon o visokom obrazovanju čl. 103 st. 3)

Formalized in MH-783.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 5:
* st. 1: 'Visoko obrazovanje organizira se u tri ciklusa: - prvi ciklus vodi do akademskog zvanja završenog dodiplomskog
  studija [the degree of Bachelor] ili ekvivalenta, stečenog nakon najmanje tri i najviše četiri godine redovnog studija
  nakon sticanja svjedočanstva o završenoj srednjoj školi, koji se vrednuje sa najmanje 180 odnosno 240 ECTS bodova, …'
* st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360
  ECTS bodova.'

Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 4/12,
never amended), čl. 103:
* st. 1 tač. a: the first cycle as in the framework, 'najmanje tri (3) i najviše četiri (4) godine studija'.
* st. 2: 'Jedan semestar studija vrednuje se sa 30 ETCS bodova.'
* st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje sa 360
  ECTS bodova, te izuzetno i drugi studiji o čemu odlučuje visokoškolska ustanova.'

Modelling choices.
* Situation: a study an institution in the canton offers: its cycle, whether it is of the medical group, whether the
  institution has decided to exempt it, whether the institution is theological.
* Conduct: the study's design, its semesters of full-time study and its ECTS.
* The framework is a duty on the design of a first cycle. 'najmanje 180 odnosno 240' are floors, paired in order with
  three and four years; the ceiling is the one on the length, 'najviše četiri godine', and the collision rests on it.
* The HNK norm is a permission: a study the institution exempts need not keep within st. 1. St. 2 is not among the
  provisions it is exempted from, so 30 ECTS a semester stays; the clause sets no other limit.
* 'izuzetno' gives no criterion of its own: the sentence leaves the exemption to the institution ('o čemu odlučuje
  visokoškolska ustanova'), so what the norm asks for is that decision, a fact of the situation, not an open term.
* 'drugi studiji' names no field and no cycle. The witness stays in the first cycle, the cycle the same sentence speaks
  of, so the finding does not depend on whether the framework reaches integrated programmes of two cycles (the reading
  BIH-0667 rests on).
* Which fields form the 'medicinska grupa nauka' neither act says; the witness is a study of law.
* Theological institutions are outside both laws (framework čl. 65 st. 1, HNK čl. 136 st. 1).
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in BIH-0328 and BIH-0667). Two legal orders and no clause by which one norm yields to the other:
  `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0773

/-- The three cycles of framework čl. 5 st. 1 and HNK čl. 103 st. 1. -/
inductive Cycle where
  | first
  | second
  | third
  deriving Repr, DecidableEq

/-- A study at a higher education institution in the canton. -/
structure Study where
  cycle : Cycle
  /-- A study of the medical group of sciences. -/
  medical : Bool
  /-- The institution has decided to exempt this study from the cycle structure (HNK čl. 103 st. 3). -/
  exemptedByInstitution : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- The design of the study: semesters of full-time study and ECTS in all. -/
structure Design where
  semesters : Nat
  ects : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12",
    article := article }

/-- Framework čl. 5 st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji
se vrednuje do 360 ECTS bodova.' Written for every study of the medical group, which only narrows the framework norm. -/
def medicalExemption : Exception Study :=
  { source := frameworkSource "čl. 5 st. 3", holds := fun s => s.medical = true }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije.' -/
def frameworkTheological : Exception Study :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- HNK čl. 136 st. 1: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def hnkTheological : Exception Study :=
  { source := hnkSource "čl. 136 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 5 st. 1, first indent (quoted above).

Conditions encoded: a first-cycle study. Exceptions: the medical group (st. 3), čl. 65 st. 1. Compliant: three to four
years of full-time study, at least 180 ECTS, at least 240 where it lasts four years. -/
def frameworkFirstCycle : Norm Study Design :=
  { source := frameworkSource "čl. 5 st. 1"
    scope := fun s => s.cycle = .first
    exceptions := [medicalExemption, frameworkTheological]
    deontic := .duty fun _ d =>
      6 ≤ d.semesters ∧ d.semesters ≤ 8 ∧ 180 ≤ d.ects ∧ (d.semesters = 8 → 240 ≤ d.ects) }

/-- HNK čl. 103 st. 3, last clause, with st. 2: 'te izuzetno i drugi studiji o čemu odlučuje visokoškolska ustanova'.

Conditions encoded: a study outside the medical group ('drugi studiji') that the institution has decided to exempt.
Exception: čl. 136 st. 1. Allowed: any length, at 30 ECTS a semester. -/
def hnkExemption : Norm Study Design :=
  { source := hnkSource "čl. 103 st. 3"
    scope := fun s => s.medical = false ∧ s.exemptedByInstitution = true
    exceptions := [hnkTheological]
    deontic := .permission fun _ d => 0 < d.semesters ∧ d.ects = 30 * d.semesters }

/-- Witness (hypothetical): a university in the canton decides, as an exception, to exempt its first-cycle study of
law. -/
def witness : Study :=
  { cycle := .first, medical := false, exemptedByInstitution := true, theological := false }

/-- Five years of full-time study, 300 ECTS. -/
def fiveYears : Design := { semesters := 10, ects := 300 }

theorem framework_applies : frameworkFirstCycle.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · subst h; exact Bool.noConfusion
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion

theorem hnk_applies : hnkExemption.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness both norms govern. The HNK law lets the exempted first-cycle study of law last five years (ten
semesters of 30 ECTS); the framework lets a first cycle last at most four, and exempts only the medical group. Different
legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkFirstCycle hnkExemption :=
  ⟨witness, ⟨framework_applies, hnk_applies,
    ⟨fiveYears, ⟨by decide, by decide⟩, fun h => absurd (show (10 : Nat) ≤ 8 from h.2.1) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a four-year study of 240 ECTS meets both norms, so the collision is with what the exemption allows beyond
st. 1. -/
theorem fourYears_meets_both :
    (match frameworkFirstCycle.deontic with
      | .duty f => f witness { semesters := 8, ects := 240 }
      | .permission _ => False) ∧
    (match hnkExemption.deontic with
      | .permission q => q witness { semesters := 8, ects := 240 }
      | .duty _ => False) :=
  ⟨⟨by decide, by decide, by decide, fun _ => by decide⟩, by decide, by decide⟩

/-- Control: without the institution's decision the HNK exemption governs nothing and nothing collides. -/
theorem no_collision_without_decision (s : Study) (h : s.exemptedByInstitution = false) :
    ¬ Collide frameworkFirstCycle hnkExemption s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- Control: a study of the medical group is outside the framework norm. -/
theorem no_collision_medical (s : Study) (h : s.medical = true) :
    ¬ Collide frameworkFirstCycle hnkExemption s :=
  not_collide_of_defeated_left ⟨medicalExemption, List.mem_cons.mpr (Or.inl rfl), h⟩

end BihLaw.Findings.Bih0773
