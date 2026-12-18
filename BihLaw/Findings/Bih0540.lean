import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0540: ECTS of a study of medicine: the first-cycle study of the medical group of sciences is valued up to 360 ECTS (Okvirni zakon o visokom obrazovanju čl. 5 st. 3) vs integrated studies of medicine and dentistry are valued at least 360 ECTS, with no ceiling (RS Zakon o visokom obrazovanju čl. 16 st. 6)

Formalized in MH-573, on a stated reading of the framework (below); the reading that removes the collision is
proved to remove it.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; 59/09 changed only
čl. 6 and čl. 61; the text in corpus is 59/07 with 59/09 applied by hand), čl. 5:
* st. 1: 'Visoko obrazovanje organizira se u tri ciklusa: - prvi ciklus vodi do akademskog zvanja završenog
  dodiplomskog studija … stečenog nakon najmanje tri i najviše četiri godine redovnog studija nakon sticanja
  svjedočanstva o završenoj srednjoj školi, koji se vrednuje sa najmanje 180 odnosno 240 ECTS bodova, - drugi ciklus
  … i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova, i - treći ciklus …'.
* st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'
* st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do
  360 ECTS bodova.'
čl. 63 st. 1: 'Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
ovog zakona …'; st. 2: 'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se
zakonima na nivou Republike Srpske i kantona.'

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 did not change čl. 16), čl. 16:
* st. 1: 'Jedan semestar studija vrednuje se sa najmanje 30 ECTS bodova u svakom ciklusu.'
* st. 6: 'Izuzetak od st. 2. i 5. ovog člana su integrisane studije koje se izvode kao jedinstveni studijski program
  koji obuhvata prvi i drugi ciklus studija i vrednuje se sa najmanje 300 ECTS bodova, odnosno integrisani studiji
  medicine i stomatologije koji se vrednuju sa najmanje 360 ECTS bodova.'
* st. 7: 'Studije trećeg ciklusa izvode se nakon akademskog studija drugog ciklusa, odnosno integrisanog studija …'.

Modelling choices.
* Situation: a study programme of medicine at a higher education institution in Republika Srpska, entered after
  secondary school (`afterSecondary`), and whether it is run as one integrated programme covering the first and the
  second cycle (`integrated`).
* Conduct: the programme's ECTS value in all (`Nat`).
* The RS norm: 'najmanje 360' is a floor; read, as for BIH-0329's semester and third cycle, as a permission of every
  value at or above it (the act names no ceiling; čl. 16 st. 1 allows a semester of more than 30).
* The framework norm: 'do 360' read as a ceiling (at most 360). The collision holds also if 'do 360' is only the
  bound of the exemption: a study above 360 is not exempted, falls back under st. 1 and st. 2, and a first cycle of at
  most four years of 30-ECTS semesters carries at most 240, which is below 360; so 'at most 360' is the weaker of the
  two duties and the witness breaks both.
* The framework reading (`Reading`), the finding's main doubt:
  - `.medicalStudy` (reading (a) of the finding, the one the conflict rests on): the framework knows no integrated
    studies; st. 3 names the study of medicine entered after secondary school ('u prvom ciklusu': the cycle a student
    enters first) and takes it out of the three-cycle frame of st. 1 because it is longer than a first cycle. An RS
    integrated study of medicine is that study, one programme from secondary school to the degree, with the third cycle
    after it (RS čl. 16 st. 7). Against reading (c): st. 1 says higher education 'organizira se u tri ciklusa', which
    leaves no fourth kind of study unregulated, and st. 3 is the framework's own rule on the ECTS value of the medical
    study after secondary school; the name RS law gives the study does not take it out of the framework.
  - `.notRegulated` (reading (c)): an integrated study is a matter the framework does not regulate, left to RS law by
    čl. 63 st. 2; st. 3 then reaches only a medical study organised as a first cycle, not an integrated one.
    `no_collision_notRegulated` proves there is then no collision in any situation.
  Reading (b) of the finding (the integrated study is a first plus a second cycle of st. 1, summing to 300) forbids
  the witness too and is not modelled.
* Dentistry: whether it belongs to the 'medicinska grupa nauka' is not decided (the framework does not define the
  group); the witness is a study of medicine.
* Binding force: framework čl. 63 st. 1. Whether the State could bind RS in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0540

/-- A study programme of medicine at a higher education institution in Republika Srpska. -/
structure Programme where
  /-- Entered after the secondary-school certificate. -/
  afterSecondary : Bool
  /-- Run as one integrated study programme covering the first and the second cycle (RS čl. 16 st. 6). -/
  integrated : Bool
  deriving Repr

/-- How framework čl. 5 st. 3 'studij medicinske grupe nauka u prvom ciklusu' is read. -/
inductive Reading where
  /-- Reading (a): the study of medicine entered after secondary school, however RS law organises it. -/
  | medicalStudy
  /-- Reading (c): only a medical study organised as a first cycle; integrated studies are left to RS law
  (čl. 63 st. 2). -/
  | notRegulated
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- The programmes the reading lets framework čl. 5 st. 3 reach. -/
def Reading.reaches : Reading → Programme → Prop
  | .medicalStudy, p => p.afterSecondary = true
  | .notRegulated, p => p.afterSecondary = true ∧ p.integrated = false

/-- Framework čl. 5 st. 3 ('Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu
koji se vrednuje do 360 ECTS bodova'), read with st. 1 and st. 2.

Conditions encoded: a study of medicine (the situation type) entered after secondary school, as far as the reading
reaches. Compliant: at most 360 ECTS. -/
def framework (r : Reading) : Norm Programme Nat :=
  ({ source := frameworkSource "čl. 5 st. 3"
     applies := fun p => r.reaches p
     compliant := fun _ ects => ects ≤ 360 } : Duty Programme Nat).toNorm

/-- RS čl. 16 st. 6, second limb ('integrisani studiji medicine i stomatologije koji se vrednuju sa najmanje 360 ECTS
bodova'), with st. 1.

Conditions encoded: an integrated study of medicine (the situation type) entered after secondary school, run as one
programme covering the first and the second cycle. Allowed: 360 ECTS or more. -/
def rsIntegrated : Norm Programme Nat :=
  ({ source := rsSource "čl. 16 st. 6"
     applies := fun p => p.afterSecondary = true ∧ p.integrated = true
     allows := fun _ ects => 360 ≤ ects } : Permission Programme Nat).toNorm

/-- Witness: a university in Republika Srpska adopts an integrated study of medicine, entered after secondary school,
of thirteen semesters of 30 ECTS each (six and a half years), 390 ECTS in all. -/
def witness : Programme := { afterSecondary := true, integrated := true }

/-- The witness in words: RS čl. 16 st. 6 allows the 390-ECTS integrated study of medicine (at least 360, no
ceiling). On reading (a) it is the framework's study of medicine entered after secondary school, valued at most 360 (as
the ceiling of st. 3, or, above 360, under the 240 that st. 1 and st. 2 leave a first cycle). Different legal orders and
no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .medicalStudy) rsIntegrated :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show witness.afterSecondary = true from rfl),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨390, show 360 ≤ 390 by decide, show ¬ 390 ≤ 360 by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On reading (c) there is no collision in any situation: the framework then reaches no integrated study, and the
RS permission governs only integrated ones. -/
theorem no_collision_notRegulated (p : Programme) : ¬ Collide (framework .notRegulated) rsIntegrated p := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- Control: the common six-year programme of 360 ECTS meets both norms on either reading; the collision is only with
what RS law allows above 360. -/
theorem value360_meets_both (r : Reading) :
    (match (framework r).deontic with
     | .duty f => f witness 360
     | .permission _ => False) ∧
    (match rsIntegrated.deontic with
     | .permission q => q witness 360
     | .duty _ => False) :=
  ⟨show 360 ≤ 360 by decide, show 360 ≤ 360 by decide⟩

end BihLaw.Findings.Bih0540
