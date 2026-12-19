import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0286, cross-check (MH-650)

Second formalization, written without reading `BihLaw.Findings.Bih0286` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-650 and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona
5/26) and `corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje/`
(27/18 with 31/21, 26/22 and 25/25 applied by the project; no official consolidated text).

**The texts.**

* Zakon čl. 65 st. 3: "Za direktora predškolske ustanove može biti imenovano lice koje, pored općih uvjeta, u
  pogledu stručne spreme ima VI ili VII stepen stručne spreme odnosno I, II i III ciklus bolonjskog
  visokoobrazovnog procesa ili ekvivalent nastavničkog, ekonomskog ili pravnog usmjerenja odnosno ispunjava uvjete
  stručne spreme stručnog saradnika iz oblasti pedagogije, specijalne pedagogije ili psihologije i ima najmanje pet
  godina radnog iskustva u struci."
* Zakon čl. 65 st. 6: "Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
  nastavnik/profesor predškolskog odgoja i obrazovanja i ima najmanje pet godina radnog iskustva na poslovima u
  nastavi ili na pedagoško-psihološkim poslovima ili drugim poslovima stručnog saradnika, da se ističe svojim radom,
  sposobnostima organizacije odgojno-obrazovnog rada o čemu posjeduje mjerljive pokazatelje."
* Zakon čl. 96 st. 2: "Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona primjenjivat će se
  postojeći Pedagoški standardi i normativi za predškolski odgoj i obrazovanje („Službeni glasnik Unsko-sanskog
  kantona“, broj: 27/18, 31/21, 26/22 i 25/25)." čl. 5 st. 2: the standards are the act with the measures of the
  institution's conditions as to "kvalifikacija zaposlenih".
* Standardi čl. XII st. 1 (POGLAVLJE XII): "Za direktora predškolske ustanove može biti imenovano lice koje pored
  općih uvjeta ima i višu ili visoku školu nastavnog smjera i najmanje tri godine radnog iskustva u struci."

**The model.** The situation is a candidate for director of a preschool institution in the canton, after 5/26
entered into force; the conduct is whether the candidate is appointed.

* *Standards čl. XII st. 1* (`bylawPermission`): allows the appointment of a candidate with the general conditions,
  a degree of a 'viša ili visoka škola' (VI or VII level) of teaching orientation and three years in the
  profession, while the standards still apply (čl. 96 st. 2: no new standards adopted).
* *Law čl. 65 st. 3* (`lawCondition`): the conditions for director are an exhaustive list: a candidate is appointed
  only if they have the general conditions, a VI or VII level degree (or a Bologna cycle or equivalent) of teaching,
  economic or legal orientation, or the qualification of an expert associate in pedagogy, special pedagogy or
  psychology, **and** five years in the profession. Exception (st. 6, 'Izuzetno'): a prominent, proven preschool
  teacher with five years in teaching, pedagogical-psychological or expert associate work; 'istaknuti, u praksi
  dokazani … da se ističe svojim radom' is an `OpenTerm`, never needed here, because the witness has four years.

**Readings.**

* 'može biti imenovano lice koje …' in the law sets eligibility conditions: a person without them may not be
  appointed (the usual reading of conditions for an office; otherwise the law would set none). The standards' 'može
  biti imenovano' is read as what it says, a permission; `conflict_reverse` reads the standards as eligibility
  conditions too and finds the opposite collision (an economist or lawyer the law allows and the standards forbid).
* 'višu ili visoku školu' is read as the VI or VII level of the law, and 'nastavnog smjera' as 'nastavničkog
  usmjerenja'; 'radnog iskustva u struci' is the same in both.
-/

namespace BihLaw.Findings.Bih0286CrossCheck

open BihLaw

/-- The orientation of the candidate's degree. -/
inductive Orientation where
  | teaching
  | economic
  | legal
  /-- the qualification of an expert associate in pedagogy, special pedagogy or psychology (čl. 65 st. 3) -/
  | expertAssociate
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in the canton, after the Zakon 5/26 entered into force. -/
structure Situation where
  /-- the general conditions ("opći uvjeti") -/
  generalConditions : Bool
  /-- a VI or VII level degree, a Bologna cycle or equivalent ('viša ili visoka škola') -/
  higherDegree : Bool
  orientation : Orientation
  /-- years of work experience in the profession ("u struci") -/
  yearsInProfession : Nat
  /-- the candidate is a teacher/professor of preschool education (čl. 65 st. 6) -/
  preschoolTeacher : Bool
  /-- years in teaching, pedagogical-psychological or expert associate work (čl. 65 st. 6) -/
  yearsTeachingOrExpert : Nat
  /-- new standards under čl. 35 of the Zakon have been adopted (čl. 96 st. 2) -/
  newStandardsAdopted : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is appointed. -/
structure Conduct where
  appoint : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article }

/-- The conditions of čl. 65 st. 3. -/
def lawConditions (s : Situation) : Prop :=
  s.generalConditions = true ∧
    ((s.higherDegree = true ∧
        (s.orientation = .teaching ∨ s.orientation = .economic ∨ s.orientation = .legal)) ∨
      s.orientation = .expertAssociate) ∧
    5 ≤ s.yearsInProfession

/-- The conditions of the standards' čl. XII st. 1. -/
def bylawConditions (s : Situation) : Prop :=
  s.generalConditions = true ∧ s.higherDegree = true ∧ s.orientation = .teaching ∧ 3 ≤ s.yearsInProfession

/-- čl. 65 st. 6: "istaknuti, u praksi dokazani nastavnik/profesor … da se ističe svojim radom, sposobnostima
organizacije odgojno-obrazovnog rada o čemu posjeduje mjerljive pokazatelje". -/
def prominent : OpenTerm Situation :=
  { term := "istaknuti, u praksi dokazani nastavnik/profesor predškolskog odgoja i obrazovanja … da se ističe svojim radom, sposobnostima organizacije odgojno-obrazovnog rada o čemu posjeduje mjerljive pokazatelje"
    source := lawSrc "čl. 65 st. 6"
    decidedBy := "the body that appoints the director (upravni odbor of a public institution, the founder of a private one, čl. 65 st. 1 and 7)"
    why := "whether a teacher is prominent and proven in practice is an evaluation the law leaves to the appointing body" }

/-- čl. 65 st. 3 as an eligibility rule: a director is appointed only if the conditions hold. Exception: čl. 65
st. 6. -/
def lawCondition : Norm Situation Conduct :=
  { source := lawSrc "čl. 65 st. 3"
    scope := fun _ => True
    exceptions := [{ source := lawSrc "čl. 65 st. 6",
                     holds := fun s => s.preschoolTeacher = true ∧ 5 ≤ s.yearsTeachingOrExpert ∧
                       prominent.Holds s }]
    deontic := .duty fun s c => c.appoint = true → lawConditions s }

/-- Standards čl. XII st. 1, kept in application by čl. 96 st. 2 of the Zakon until new standards: the
appointment of a candidate who meets its conditions is allowed. -/
def bylawPermission : Norm Situation Conduct :=
  { source := bylawSrc "čl. XII st. 1"
    scope := fun s => s.newStandardsAdopted = false ∧ bylawConditions s
    deontic := .permission fun _ c => c.appoint = true }

/-- A preschool teacher with a VII level teaching degree, the general conditions and four years in the profession
(and in teaching), before new standards are adopted. -/
def witness : Situation :=
  { generalConditions := true, higherDegree := true, orientation := .teaching, yearsInProfession := 4,
    preschoolTeacher := true, yearsTeachingOrExpert := 4, newStandardsAdopted := false }

theorem collide : Collide bylawPermission lawCondition witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, by decide⟩, fun e he => by cases he⟩, ⟨trivial, ?_⟩, ⟨true⟩, rfl, ?_⟩
  · intro e he
    simp [lawCondition] at he
    subst he
    intro ⟨_, h5, _⟩
    exact absurd h5 (by decide)
  · intro h
    exact absurd (h rfl).2.2 (by decide)

theorem unsettled : ¬ Settled bylawPermission lawCondition ∧ ¬ Settled lawCondition bylawPermission :=
  unsettled_of_rank_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A preschool teacher with a teaching degree of the VII level and four years of experience in the profession
stands for director of a preschool institution while the 2018 standards still apply: čl. XII st. 1 of the
standards allows the appointment (three years), čl. 65 st. 3 of the Zakon forbids it (five years), and the
exception of st. 6 needs five years too. A bylaw against a law, no clause on priority: genuine (the law prevails,
the bylaw's lower requirement is unlawful where it collides). -/
theorem conflict : GenuineConflict bylawPermission lawCondition :=
  ⟨witness, collide, unsettled⟩

/-! ## The reverse reading -/

/-- čl. 65 st. 3 read as a permission. -/
def lawPermission : Norm Situation Conduct :=
  { source := lawSrc "čl. 65 st. 3"
    scope := lawConditions
    deontic := .permission fun _ c => c.appoint = true }

/-- Standards čl. XII st. 1 read as an eligibility rule. -/
def bylawCondition : Norm Situation Conduct :=
  { source := bylawSrc "čl. XII st. 1"
    scope := fun s => s.newStandardsAdopted = false
    deontic := .duty fun s c => c.appoint = true → bylawConditions s }

/-- A lawyer with a VII level degree and ten years in the profession. -/
def witnessLawyer : Situation :=
  { generalConditions := true, higherDegree := true, orientation := .legal, yearsInProfession := 10,
    preschoolTeacher := false, yearsTeachingOrExpert := 0, newStandardsAdopted := false }

/-- A lawyer with ten years in the profession: the Zakon allows the appointment (legal orientation), the
standards, read as eligibility conditions, forbid it (teaching orientation only). Genuine for the same reason. -/
theorem conflict_reverse : GenuineConflict lawPermission bylawCondition := by
  refine ⟨witnessLawyer, ⟨⟨⟨rfl, Or.inl ⟨rfl, Or.inr (Or.inr rfl)⟩, by decide⟩, fun e he => by cases he⟩,
    ⟨rfl, fun e he => by cases he⟩, ⟨true⟩, rfl, ?_⟩, ?_⟩
  · intro h
    have := (h rfl).2.2.1
    cases this
  · exact unsettled_of_rank_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- With five years in the profession the candidate meets the Zakon too. -/
theorem no_collision_five_years :
    ¬ Collide bylawPermission lawCondition { witness with yearsInProfession := 5 } := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn fun _ => ⟨rfl, Or.inl ⟨rfl, Or.inl rfl⟩, by decide⟩

/-- Once new standards under čl. 35 are adopted, the 2018 standards no longer apply (čl. 96 st. 2). -/
theorem no_collision_new_standards :
    ¬ Collide bylawPermission lawCondition { witness with newStandardsAdopted := true } := by
  intro ⟨⟨⟨h, _⟩, _⟩, _⟩
  cases h

end BihLaw.Findings.Bih0286CrossCheck
