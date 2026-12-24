import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0929, cross-check (MH-1196)

Second formalization, written without reading `BihLaw.Findings.Bih0929` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**Canton.** Zakon o prostornom uređenju (4/04, 4/14, 16/25), čl. 40:

* st. 1: "Stručni djelatnici različitih specijalnosti koji obavljaju stručne poslove prostornog uređenja moraju
  imati položen stručni ispit."
* st. 2: "Stručni ispit se polaže po pravilniku i programima koje donosi Federalno Ministarstvo prostornog uređenja i
  okoliša." It refers to the federal rulebook for how the exam is taken; who is exempt it settles itself, in st. 3.
* st. 3: "Izuzetno od stava 1. ovog članka od polaganja stručnog ispita oslobađaju se doktori i magistri znanosti
  ukoliko je tema njihovog doktorskog ili magistarskog rada bila iz područja urbanističkog ili prostornog
  planiranja."

**Federation.** Zakon o prostornom planiranju i korištenju zemljišta na nivou FBiH (2/06 … 72/24), čl. 30:

* st. 1: "Stručnjaci iz oblasti regionalnog i prostornog planiranja, urbanizma, arhitekture, građevinarstva,
  mašinstva, elektrotehnike i saobraćaja, hortikulture i pejzažne arhitekture, koji obavljaju stručne poslove
  planiranja prostora i građenja, moraju imati položen stručni ispit."
* st. 3: "Izuzetno od stava 1. ovog člana, od polaganja stručnog ispita oslobađaju se doktori nauka i magistri u
  oblasti planiranja prostora i građenja i lica koja imaju položen stručni ispit na teritoriji Bosne i Hercegovine."
* čl. 116a: the cantonal assemblies "dužne su uskladiti kantonalne zakone iz oblasti prostornog uređenja sa
  odredbama ovog zakona" within six months. So the act means its provisions to govern where cantonal law applies.

The federal rulebook made under st. 2 (41/18, 77/19, 1/22, 76/22, čl. 27 st. 1) reads the exemption as "doktori nauka
i magistri nauka u oblasti planiranja prostora i građenja čiji sadržaj magistarskog odnosno doktorskog rada pripada
oblasti planiranja i građenja". It is a condition the law does not write; it is put into the federal scope here, so
the conflict stands on the narrower reading too.

**Readings.** "Oblast planiranja prostora i građenja" is one field, named as the work is in st. 1; a thesis on the
construction of buildings belongs to it and is not "iz područja urbanističkog ili prostornog planiranja". The second
federal exemption (an exam already passed) is no part of the conflict: such a person has the exam.
-/

namespace BihLaw.Findings.Bih0929CrossCheck

open BihLaw

inductive Degree where
  | none
  /-- "magistri znanosti", "magistri (nauka)" -/
  | master
  /-- "doktori znanosti", "doktori nauka" -/
  | doctor
  deriving Repr, DecidableEq

inductive ThesisTopic where
  /-- "iz područja urbanističkog ili prostornog planiranja" -/
  | urbanOrSpatialPlanning
  /-- building ("građenje"): structures, materials, execution of works -/
  | building
  | other
  deriving Repr, DecidableEq

/-- An expert doing professional work in Hercegovačko-neretvanski kanton. -/
structure Expert where
  /-- professional work of spatial planning ("stručne poslove prostornog uređenja", "planiranja prostora") -/
  doesPlanningWork : Bool
  /-- the profession is one of those čl. 30 st. 1 of the federal law lists -/
  listedProfession : Bool
  degree : Degree
  /-- the degree is "u oblasti planiranja prostora i građenja" -/
  degreeInPlanningAndBuilding : Bool
  thesis : ThesisTopic

/-- How the expert does the work: having passed the professional exam, or not. -/
structure Practice where
  examPassed : Bool

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
    article }

/-- Doctor or master of science. -/
def HasDegree (e : Expert) : Prop := e.degree = .doctor ∨ e.degree = .master

/-- Canton čl. 40 st. 1, with the exception of st. 3 (thesis in urban or spatial planning). -/
def examRequired : Norm Expert Practice :=
  { source := hnk "čl. 40 st. 1"
    scope := fun e => e.doesPlanningWork = true
    exceptions := [{ source := hnk "čl. 40 st. 3"
                     holds := fun e => HasDegree e ∧ e.thesis = .urbanOrSpatialPlanning }]
    deontic := .duty fun _ p => p.examPassed = true }

/-- FBiH čl. 30 st. 3 (with st. 1): doctors and masters of science in the field of planning and building may do the
work without the exam. The last condition is that of the rulebook's čl. 27 st. 1. -/
def exempt : Norm Expert Practice :=
  { source := fed "čl. 30 st. 3"
    scope := fun e => e.doesPlanningWork = true ∧ e.listedProfession = true ∧ HasDegree e ∧
      e.degreeInPlanningAndBuilding = true ∧ (e.thesis = .urbanOrSpatialPlanning ∨ e.thesis = .building)
    deontic := .permission fun _ _ => True }

/-- A civil engineer, doctor of science in the field of planning and building, with a thesis on building structures,
who works on a spatial plan in the canton. -/
def witness : Expert :=
  { doesPlanningWork := true, listedProfession := true, degree := .doctor, degreeInPlanningAndBuilding := true,
    thesis := .building }

/-- The federal law exempts the engineer of `witness` from the exam; the cantonal law requires it, since the thesis
was not in urban or spatial planning. Two legal orders; neither norm yields. -/
theorem conflict : GenuineConflict examRequired exempt := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨⟨rfl, rfl, Or.inl rfl, rfl, Or.inr rfl⟩, ?_⟩, ⟨false⟩, trivial, ?_⟩,
    unsettled_of_order_ne (by simp [examRequired, exempt, hnk, fed]) (fun h => h) (fun h => h)⟩
  · simp [examRequired, witness]
  · simp [exempt]
  · simp

/-- Control: with a thesis in urban or spatial planning the cantonal exception holds and nothing collides. -/
theorem planning_thesis_no_conflict (e : Expert) (hd : HasDegree e) (ht : e.thesis = .urbanOrSpatialPlanning) :
    ¬ GenuineConflictAt examRequired exempt e :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, hd, ht⟩)

end BihLaw.Findings.Bih0929CrossCheck
