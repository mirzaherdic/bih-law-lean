import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1181: director of a kindergarten in Zapadnohercegovački kanton: a person who meets the conditions for an educator, for whom viša education is enough, with five years of service (Zakon o predškolskom odgoju i naobrazbi čl. 34 st. 1, čl. 23 st. 2) vs higher (visoka) education in preschool education, pedagogy, special pedagogy or psychology, exceptionally an outstanding preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 2)

Formalized in MH-942, in the shape of the certified BIH-0262, BIH-0342, BIH-0345 and BIH-0560.

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by position):
* čl. 34 st. 1: 'Za ravnatelja dječjeg vrtića može biti imenovana osoba koja ispunjava uvjete za odgojitelja ili stručnog
  suradnika te ima najmanje 5 godina radnog staža u odgojno-obrazovnoj djelatnosti.'
* čl. 23 st. 1: 'stručnu spremu propisanu ovim Zakonom i propisom donesenim na temelju ovoga Zakona, položen stručni ispit te
  … utvrđenu zdravstvenu sposobnost'; st. 2: 'odgojitelji djece od prve godine do polaska u osnovnu školu s višom stručnom
  spremom'; st. 3: 'Vrstu stručne spreme iz stavka 2. ovoga članka te vrstu i stupanj stručne spreme ostalih djelatnika u
  vrtiću utvrđuje ministar.'
* čl. 24: educators and associates may not be persons convicted of the listed offences or barred from educational work.
* čl. 26 st. 3 and 6: the professional examination follows an internship, which may be done 'bez zasnivanja radnog odnosa'.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3 and čl. 51 bind the cantons.

Modelling choices.
* Situation: a candidate for director of a municipal kindergarten of the canton. Conduct: whether the candidate is appointed.
  Kindergartens of private founders are left out for both norms: whether canton čl. 35 ('način izbora') also lifts the
  conditions of čl. 34 st. 1 for them is not decided here.
* 'visoka stručna sprema' does not include 'viša': framework čl. 30 lists 'visokom, višom i srednjom stručnom spremom' as
  three levels, čl. 54 st. 1–2 sets educators 'sa višom i srednjom školskom spremom' apart from those with 'visoka', and
  canton čl. 23 st. 2 itself writes 'višom ili visokom'.
* **The minister's regulation cannot raise an educator's level.** čl. 23 st. 3 gives the minister the kind ('vrstu') of
  education for the staff of st. 2 and the kind and level ('vrstu i stupanj') only for the others. The level of an educator is
  the law's own: viša. The regulation (not in corpus) may fix the field; the witness holds viša education for educators.
* An expert associate's level is for that regulation, so the associate is a second case only (`conflict_associate`).
* **The framework's exception** is encoded by what its words need at the least: a preschool teacher who has worked as one after
  the internship ('u praksi dokazani'), as in BIH-1145. 'Istaknuti' is dropped, which only widens the exception. The witness
  has no such practice, so no body's assessment is needed and there is no open term. An educator with ordinary service in a
  kindergarten may also fall under the framework's duty, but that depends on the assessment of 'istaknuti'; not claimed.
* 'odgojno-obrazovna djelatnost' is wider than preschool education: a pupils' home does 'odgojno-obrazovni rad' too
  (the canton's Zakon o odgoju i obrazovanju u srednjoj školi čl. 16 st. 5).
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1181

inductive Level where
  | visoka
  | visa
  | lower
  deriving Repr, DecidableEq

/-- The post whose conditions the candidate meets (čl. 34 st. 1). -/
inductive Profile where
  | educator
  | associate
  | neither
  deriving Repr, DecidableEq

/-- A candidate for director of a municipal kindergarten of the canton. -/
structure Candidate where
  profile : Profile
  level : Level
  /-- The education is in preschool education, pedagogy, special pedagogy or psychology. -/
  frameworkField : Bool
  /-- The kind of education (for an associate also its level) is the one the minister's regulation asks for (čl. 23 st. 3). -/
  meetsRegulation : Bool
  /-- 'položen stručni ispit' and 'utvrđenu zdravstvenu sposobnost' (čl. 23 st. 1). -/
  examAndHealth : Bool
  /-- A conviction or a ban named in čl. 24. -/
  barred : Bool
  /-- Is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years worked as a preschool teacher after the internship. -/
  yearsAsPreschoolTeacher : Nat
  /-- Years of service 'u odgojno-obrazovnoj djelatnosti'. -/
  yearsEducation : Nat
  deriving Repr

/-- The conditions for an educator or expert associate: čl. 23 st. 1–3 and čl. 24. An educator needs at least viša
education (st. 2); an associate the level the regulation sets. -/
def Candidate.meetsPost (a : Candidate) : Prop :=
  a.examAndHealth = true ∧ a.barred = false ∧ a.meetsRegulation = true ∧
    ((a.profile = .educator ∧ (a.level = .visa ∨ a.level = .visoka)) ∨ a.profile = .associate)

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article := "čl. 37 st. 2" }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno … istaknuti, u praksi dokazani nastavnik predškolskog odgoja i
obrazovanja.' Written for every preschool teacher with any practice after the internship. -/
def provenTeacherException : Exception Candidate :=
  { source := frameworkSource
    holds := fun a => a.preschoolTeacher = true ∧ 0 < a.yearsAsPreschoolTeacher }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti …'
Conditions encoded: a candidate without it. Compliant: no appointment. -/
def frameworkDirector : Norm Candidate Bool :=
  { source := frameworkSource
    scope := fun a => ¬ (a.level = .visoka ∧ a.frameworkField = true)
    exceptions := [provenTeacherException]
    deontic := .duty fun _ c => c = false }

/-- Canton čl. 34 st. 1 with čl. 23 and 24. Conditions encoded: those for an educator or expert associate, and five years of
service in educational activity. Allowed: appointment. -/
def cantonDirector : Norm Candidate Bool :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o predškolskom odgoju i naobrazbi",
        gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article := "čl. 34 st. 1" }
    scope := fun a => a.meetsPost ∧ 5 ≤ a.yearsEducation
    deontic := .permission fun _ c => c = true }

/-- Witness: in 2026 a person with viša education for educators, who did the internship as a volunteer in a kindergarten,
passed the professional examination and has since worked six years as an educator in a pupils' home, applies to be director
of a municipal kindergarten in Široki Brijeg. -/
def witness : Candidate :=
  { profile := .educator, level := .visa, frameworkField := true, meetsRegulation := true, examAndHealth := true,
    barred := false, preschoolTeacher := true, yearsAsPreschoolTeacher := 0, yearsEducation := 6 }

theorem framework_applies {a : Candidate} (hl : a.level ≠ .visoka)
    (he : ¬ (a.preschoolTeacher = true ∧ 0 < a.yearsAsPreschoolTeacher)) : frameworkDirector.applies a := by
  refine ⟨fun h => hl h.1, ?_⟩
  intro e hm
  simp only [frameworkDirector, List.mem_singleton] at hm
  subst hm
  exact he

theorem unsettled : ¬ Settled frameworkDirector cantonDirector ∧ ¬ Settled cantonDirector frameworkDirector :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The canton's law lets the founder appoint the witness; the framework law requires visoka education, and the witness has
no practice as a preschool teacher that could be proven. -/
theorem conflict : GenuineConflict frameworkDirector cantonDirector :=
  ⟨witness, ⟨framework_applies (by decide) (by decide),
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled⟩

/-- An expert associate with viša education, if the minister's regulation admits that level: no preschool teacher at all, so
outside the exception on every reading. -/
theorem conflict_associate :
    GenuineConflictAt frameworkDirector cantonDirector
      { witness with profile := .associate, preschoolTeacher := false } :=
  ⟨⟨framework_applies (by decide) (by decide),
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, Or.inr rfl⟩, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled⟩

/-- Control: visoka education in one of the four fields meets both. -/
theorem no_collision_visoka (a : Candidate) (hl : a.level = .visoka) (hf : a.frameworkField = true) :
    ¬ Collide frameworkDirector cantonDirector a :=
  fun h => h.1.1 ⟨hl, hf⟩

/-- Control: a preschool teacher with practice may fall under the framework's exception; nothing is claimed there. -/
theorem no_collision_proven (a : Candidate) (ht : a.preschoolTeacher = true) (hy : 0 < a.yearsAsPreschoolTeacher) :
    ¬ Collide frameworkDirector cantonDirector a :=
  not_collide_of_defeated_left ⟨provenTeacherException, by simp [frameworkDirector], ht, hy⟩

end BihLaw.Findings.Bih1181
