import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0929: a doctor or master of science in planning and building whose thesis was not in urban or spatial planning: relieved of the professional exam (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 30 st. 3) and bound to have passed it (HNK Zakon o prostornom uređenju čl. 40 st. 1, 3)

Hercegovačko-neretvanski kanton: Zakon o prostornom uređenju (ZPU; Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14,
16/25; čl. 40 is text of 4/04). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i
Hercegovine (ZPP; Službene novine Federacije BiH 2/06 … 72/24). Formalized in MH-894.

* ZPU čl. 40 st. 1: "Stručni djelatnici različitih specijalnosti koji obavljaju stručne poslove prostornog uređenja moraju imati
  položen stručni ispit."
* ZPU čl. 40 st. 2: "Stručni ispit se polaže po pravilniku i programima koje donosi Federalno Ministarstvo prostornog uređenja i
  okoliša."
* ZPU čl. 40 st. 3: "Izuzetno od stava 1. ovog članka od polaganja stručnog ispita oslobađaju se doktori i magistri znanosti
  ukoliko je tema njihovog doktorskog ili magistarskog rada bila iz područja urbanističkog ili prostornog planiranja."
* ZPP čl. 30 st. 1: "Stručnjaci iz oblasti regionalnog i prostornog planiranja, urbanizma, arhitekture, građevinarstva, mašinstva,
  elektrotehnike i saobraćaja, hortikulture i pejzažne arhitekture, koji obavljaju stručne poslove planiranja prostora i
  građenja, moraju imati položen stručni ispit."
* ZPP čl. 30 st. 3: "Izuzetno od stava 1. ovog člana, od polaganja stručnog ispita oslobađaju se doktori nauka i magistri u
  oblasti planiranja prostora i građenja i lica koja imaju položen stručni ispit na teritoriji Bosne i Hercegovine."

**Conduct** is doing the professional planning work with or without a passed exam. The federal st. 3 is written as a permission to
do it without; the cantonal st. 1 as a duty not to, with st. 3 as its exception. The second limb of the federal st. 3 (an exam
passed anywhere in BiH) is left out: that person has passed the exam, which is what the ZPU asks.

**The field.** "Doktori nauka i magistri u oblasti planiranja prostora i građenja" may mean a degree in either field or one that
covers both (`FieldReading`). The conflict holds on both (`conflict_of`): the witness's degree covers both fields and only the
thesis is on another subject.

**What the exemption reaches** (`Reach`), on which the theorem rests:
* `.theExam`, taken here: st. 3 relieves of the exam itself. There is one exam: the federal minister prescribes it and names its
  commission (ZPP čl. 30 st. 2, 4), and ZPU čl. 40 st. 2 sends the canton's planners to that same exam. St. 1 names experts who do
  "stručne poslove planiranja prostora i građenja" without limiting them to the Federation's own plans, and čl. 116a obliges the
  cantons to align their laws with the ZPP.
* `.federalWorkOnly`: the ZPP regulates planning "na nivou Federacije" (čl. 1 st. 1), so its duty and its exemption concern the
  Federation's planning documents only. Work on a municipal or cantonal plan is then outside st. 3, and nothing collides
  (`no_collision_if_federal_work_only`).

**Priority.** Two legal orders. Neither text gives way to the other; čl. 116a orders the cantons to align their laws, which names
the ZPP as the law to follow but is a duty of the assemblies, not a clause that decides which norm applies. Nothing settles the
pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0929

open BihLaw

/-- An expert who is to do professional spatial-planning work in the canton. -/
structure Expert where
  /-- in one of the professions of ZPP čl. 30 st. 1 -/
  listedProfession : Bool
  /-- does "stručne poslove prostornog uređenja" / "planiranja prostora" -/
  planningWork : Bool
  /-- the work is on a planning document of the Federation, not of the canton or a municipality -/
  federalDocument : Bool
  /-- a doctor or master of science -/
  doctorOrMaster : Bool
  /-- the degree is in the field of spatial planning -/
  degreeInPlanning : Bool
  /-- the degree is in the field of building -/
  degreeInBuilding : Bool
  /-- the thesis was in urban or spatial planning (ZPU čl. 40 st. 3) -/
  thesisInPlanning : Bool
  deriving Repr

/-- Doing the work. -/
structure Work where
  /-- having passed the professional exam -/
  examPassed : Bool
  deriving Repr

/-- "u oblasti planiranja prostora i građenja" -/
inductive FieldReading where
  | either
  | both
  deriving Repr, DecidableEq

def FieldReading.inField : FieldReading → Expert → Prop
  | .either, e => e.degreeInPlanning = true ∨ e.degreeInBuilding = true
  | .both, e => e.degreeInPlanning = true ∧ e.degreeInBuilding = true

/-- What the exemption of ZPP čl. 30 st. 3 reaches. -/
inductive Reach where
  | theExam
  | federalWorkOnly
  deriving Repr, DecidableEq

def Reach.covers : Reach → Expert → Prop
  | .theExam, _ => True
  | .federalWorkOnly, e => e.federalDocument = true

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def zppSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article }

/-- ZPU čl. 40 st. 3 (quoted above): the canton's own exemption, by the subject of the thesis. -/
def thesisExempt : Exception Expert :=
  { source := cantonSrc "čl. 40 st. 3", holds := fun e => e.doctorOrMaster = true ∧ e.thesisInPlanning = true }

/-- ZPU čl. 40 st. 1 (quoted above). Conditions encoded: professional planning work; the ZPU governs the canton's planning
documents, so the work is not on a document of the Federation. Exception: st. 3. Compliant: the exam is passed. -/
def examRequired : Norm Expert Work :=
  { source := cantonSrc "čl. 40 st. 1",
    enacted := 20040616,
    scope := fun e => e.planningWork = true ∧ e.federalDocument = false,
    exceptions := [thesisExempt],
    deontic := .duty fun _ w => w.examPassed = true }

/-- ZPP čl. 30 st. 3 with st. 1 (quoted above). Conditions encoded: a listed profession, planning work, a doctor or master of
science, the degree in the field, and what the exemption reaches. Allows: the work without a passed exam. -/
def exempt (f : FieldReading) (r : Reach) : Norm Expert Work :=
  { source := zppSrc "čl. 30 st. 3",
    enacted := 20060126,
    scope := fun e => e.listedProfession = true ∧ e.planningWork = true ∧ e.doctorOrMaster = true ∧ f.inField e ∧ r.covers e,
    deontic := .permission fun _ w => w.examPassed = false }

/-- An architect with a doctorate in planning and building, whose thesis was on the structure of buildings, is to work on a
municipal spatial plan. -/
def witness : Expert :=
  { listedProfession := true, planningWork := true, federalDocument := false, doctorOrMaster := true,
    degreeInPlanning := true, degreeInBuilding := true, thesisInPlanning := false }

theorem not_excepted (e : Expert) (ht : e.thesisInPlanning = false) : ∀ x ∈ examRequired.exceptions, ¬ x.holds e := by
  intro x hx h
  cases hx with
  | head => exact Bool.noConfusion (ht.symm.trans h.2)
  | tail _ hx => cases hx

theorem collide_of (f : FieldReading) (e : Expert) (hl : e.listedProfession = true) (hw : e.planningWork = true)
    (hd : e.doctorOrMaster = true) (hf : f.inField e) (hc : e.federalDocument = false) (ht : e.thesisInPlanning = false) :
    Collide (exempt f .theExam) examRequired e :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hl, hw, hd, hf, trivial⟩, ⟨⟨hw, hc⟩, not_excepted e ht⟩,
    ⟨{ examPassed := false }, rfl, fun h => Bool.noConfusion h⟩⟩

/-- On either reading of the field. -/
theorem conflict_of (f : FieldReading) : GenuineConflict (exempt f .theExam) examRequired :=
  ⟨witness, collide_of f witness rfl rfl rfl (by cases f; exact Or.inl rfl; exact ⟨rfl, rfl⟩) rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness in words: an architect with a doctorate in planning and building, the thesis on the structure of buildings, has
never sat the exam and is to work on a municipal spatial plan. ZPP čl. 30 st. 3 relieves the architect of the exam; ZPU čl. 40
st. 1 requires it, since st. 3 exempts only by a thesis in urban or spatial planning. Two legal orders; neither gives way. -/
theorem conflict : GenuineConflict (exempt .both .theExam) examRequired := conflict_of .both

/-- The reading not taken: if the federal exemption concerns the Federation's own documents only, the two never meet. -/
theorem no_collision_if_federal_work_only (f : FieldReading) (e : Expert) :
    ¬ Collide (exempt f .federalWorkOnly) examRequired e := by
  intro ⟨ha, hb, _⟩
  have h1 : e.federalDocument = true := ha.1.2.2.2.2
  exact Bool.noConfusion (hb.1.2.symm.trans h1)

/-- Control: a thesis in urban or spatial planning is exempt under both laws. -/
theorem no_collision_if_thesis_in_planning (f : FieldReading) (r : Reach) (e : Expert) (hd : e.doctorOrMaster = true)
    (ht : e.thesisInPlanning = true) : ¬ Collide (exempt f r) examRequired e :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, hd, ht⟩

end BihLaw.Findings.Bih0929
