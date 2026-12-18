import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0540, cross-check (MH-579)

Second formalization, written without reading `BihLaw.Findings.Bih0540`, the medicine part of
`BihLaw.Findings.Bih0329CrossCheck` or the finding's explanation (docs/method.md, "Cross-check"). Written
from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), čl. 5 ("Ciklusi u visokom obrazovanju i evropski sistem prijenosa bodova"):

* st. 1: "Visoko obrazovanje organizira se u tri ciklusa: - prvi ciklus vodi do akademskog zvanja
  završenog dodiplomskog studija … stečenog nakon najmanje tri i najviše četiri godine redovnog studija nakon
  sticanja svjedočanstva o završenoj srednjoj školi, koji se vrednuje sa najmanje 180 odnosno 240 ECTS bodova,
  - drugi ciklus … vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300
  ECTS bodova, …".
* st. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu."
* st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se
  vrednuje do 360 ECTS bodova."
* čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s
  odredbama ovog zakona u periodu od šest mjeseci nakon njegovog stupanja na snagu."
* čl. 63 st. 2: "Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se
  zakonima na nivou Republike Srpske i kantona."
* čl. 65 st. 1: the act does not apply to theological faculties, schools and academies.

*Reading.* St. 3 takes the study of the medical group out of st. 1 and gives it its own value, "do 360 ECTS
bodova": a ceiling, as "do" is read throughout BiH law ('do 1.000 KM'). The study is a first-cycle study,
entered after secondary school (st. 1) and leading to the first degree; the act has no integrated study, so the
six-year study of medicine is, in its terms, this first-cycle study. The value of a study programme is a matter
st. 3 regulates, so čl. 63 st. 2 does not hand it to the RS. The duty: a medical-group study programme is not
valued above 360 ECTS.

St. 2 (30 ECTS a semester) does not decide the pair: the witness, 390 ECTS, is 13 semesters of 30 ECTS.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 16:

* st. 1: "Jedan semestar studija vrednuje se sa najmanje 30 ECTS bodova u svakom ciklusu."
* st. 2: first-cycle studies "traju tri ili četiri godine i vrednuju se sa najmanje 180 ECTS bodova, odnosno
  najmanje 240 ECTS bodova, …".
* st. 6: "Izuzetak od st. 2. i 5. ovog člana su integrisane studije koje se izvode kao jedinstveni studijski
  program koji obuhvata prvi i drugi ciklus studija i vrednuje se sa najmanje 300 ECTS bodova, odnosno
  integrisani studiji medicine i stomatologije koji se vrednuju sa najmanje 360 ECTS bodova."
* st. 7: third-cycle studies follow "akademskog studija drugog ciklusa, odnosno integrisanog studija".
* čl. 150 st. 1: the act does not apply to theological faculties, schools and academies.

*Reading.* "najmanje 360 ECTS bodova" is a floor with no ceiling: any value of at least 360 is lawful for an
integrated study of medicine or dentistry. That is the permission encoded (the floor itself, a duty of at
least 360, is compatible with the state's ceiling at exactly 360 and is not the pair). The integrated study
of medicine "obuhvata prvi i drugi ciklus" and is entered after secondary school: it is the study the state act
calls the first-cycle study of the medical group. Medicine is a study of the medical group; the witness is
medicine (whether dentistry, 'stomatologija', is of the "medicinske grupe nauka" is not needed).

**Conduct.** The number of ECTS credits the study programme is valued at.
-/

namespace BihLaw.Findings.Bih0540CrossCheck

open BihLaw

inductive Discipline where
  | medicine
  | dentistry
  | other
  deriving Repr, DecidableEq

/-- The valuation of a study programme in ECTS credits. -/
structure Situation where
  /-- a study programme of a higher-education institution in BiH -/
  higherEducation : Bool
  /-- the institution is under the RS law (RS čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65 st. 1, RS čl. 150 st. 1) -/
  theological : Bool
  discipline : Discipline
  /-- the study belongs to the medical group of sciences (Okvirni zakon čl. 5 st. 3) -/
  medicalGroup : Bool
  /-- the study is entered after secondary school and leads to the first degree: the first cycle of the
  Okvirni zakon (čl. 5 st. 1, st. 3) -/
  firstCycleStudy : Bool
  /-- organized as one integrated programme covering the first and second cycles (RS čl. 16 st. 6) -/
  integrated : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- ECTS credits the programme is valued at -/
  ects : Nat
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 5 st. 3: "studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360 ECTS
bodova". Conditions: a higher-education study programme of the medical group in the first cycle. Duty: at most
360 ECTS. Exception: čl. 65 st. 1. -/
def stateCeiling : Norm Situation Conduct :=
  { source := ozvo "čl. 5 st. 3",
    scope := fun s => s.higherEducation = true ∧ s.medicalGroup = true ∧ s.firstCycleStudy = true,
    exceptions := [stateTheological],
    deontic := .duty fun _ c => c.ects ≤ 360 }

/-- RS čl. 16 st. 6: "integrisani studiji medicine i stomatologije koji se vrednuju sa najmanje 360 ECTS
bodova". Conditions: an RS higher-education study programme of medicine or dentistry organized as an
integrated study. Permission: any value of at least 360 ECTS. Exception: čl. 150 st. 1. -/
def rsFloor : Norm Situation Conduct :=
  { source := zvoRS "čl. 16 st. 6",
    scope := fun s => s.inRS = true ∧ s.higherEducation = true ∧ s.integrated = true ∧
      (s.discipline = .medicine ∨ s.discipline = .dentistry),
    exceptions := [rsTheological],
    deontic := .permission fun _ c => 360 ≤ c.ects }

/-- The integrated study of medicine at an RS (non-theological) university. -/
def witness : Situation :=
  { higherEducation := true, inRS := true, theological := false, discipline := .medicine,
    medicalGroup := true, firstCycleStudy := true, integrated := true }

theorem state_applies (s : Situation) (h : stateCeiling.scope s) (ht : s.theological = false) :
    stateCeiling.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [stateCeiling, List.mem_singleton] at he
  subst he
  simp [stateTheological, ht]

theorem rs_applies (s : Situation) (h : rsFloor.scope s) (ht : s.theological = false) :
    rsFloor.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [rsFloor, List.mem_singleton] at he
  subst he
  simp [rsTheological, ht]

/-- 390 ECTS (13 semesters of 30) is allowed by the RS floor and above the state ceiling. -/
theorem clash (s : Situation) : Deontic.Clash stateCeiling.deontic rsFloor.deontic s :=
  ⟨⟨390⟩, show 360 ≤ 390 by decide, show ¬ (390 ≤ 360) by decide⟩

/-- 390 is 13 semesters of 30 ECTS: the value also meets Okvirni zakon čl. 5 st. 2 and RS čl. 16 st. 1. -/
theorem witness_semesters : 390 = 13 * 30 := rfl

/-- A state law and an RS law, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled stateCeiling rsFloor ∧ ¬ Settled rsFloor stateCeiling :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the integrated study of medicine at an RS university. It is a first-cycle study of the
medical group for the Okvirni zakon, which caps it at 360 ECTS (čl. 5 st. 3), and an integrated study of
medicine for the RS law, which allows any value of at least 360 (čl. 16 st. 6); valued at 390 ECTS it is
lawful under the RS law and above the state ceiling. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateCeiling rsFloor :=
  ⟨witness,
    ⟨state_applies witness ⟨rfl, rfl, rfl⟩ rfl,
      rs_applies witness ⟨rfl, rfl, rfl, Or.inl rfl⟩ rfl, clash witness⟩,
    unsettled⟩

/-- Control: exactly 360 ECTS honours both; the collision needs a value above 360. -/
theorem both_honoured_at_360 : (360 : Nat) ≤ 360 ∧ 360 ≤ (360 : Nat) := ⟨Nat.le_refl _, Nat.le_refl _⟩

/-- Control: a study outside the medical group (and not medicine or dentistry) falls under neither norm. -/
theorem no_collision_other :
    ¬ Collide stateCeiling rsFloor
      { witness with discipline := .other, medicalGroup := false } := by
  intro ⟨⟨⟨_, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0540CrossCheck
