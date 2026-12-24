import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0877, cross-check (MH-1162)

Second formalization, written without reading `BihLaw.Findings.Bih0877` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1162 and the articles in `corpus/`.

**HBŽ Zakon o zdravstvenoj zaštiti** (11/05, 10/22; 10/22 changed only čl. 43 to 46):

* čl. 75: "Zdravstveni djelatnici su osobe koje imaju obrazovanje zdravstvenog usmjerenja i neposredno pružaju
  zdravstvenu zaštitu pučanstvu …"; čl. 76: they are educated "na medicinskom, stomatološkom, farmaceutskom i
  farmaceutsko-biokemijskom fakultetu, na višim i srednjim školama zdravstvenog usmjerenja".
* čl. 78 st. 1: "Zdravstveni djelatnici su obvezni nakon završenog obrazovanja obaviti pripravnički staž."
* čl. 79: "Pripravnički staž zdravstvenih djelatnika traje jednu godinu za djelatnike sa završenom visokom stručnom
  spremom, devet mjeseci za djelatnike sa završenom višom stručnom spremom, odnosno šest mjeseci za djelatnike sa
  srednjom stručnom spremom."
* čl. 80 st. 1: "Nakon obavljenog obaveznog stručnog staža, zdravstveni djelatnici visoke stručne spreme polažu
  stručni ispit pred ispitnom komisijom federalnog Ministarstva zdravstva."

**FBiH Zakon o zdravstvenoj zaštiti** (46/10, 75/13):

* čl. 142 st. 1: health workers "sa završenim fakultetom zdravstvenog usmjerenja, odnosno srednjom školom
  zdravstvenog usmjerenja, obavezni su nakon završenog obrazovanja obaviti pripravnički staž u trajanju od šest
  mjeseci".
* čl. 142 st. 3: "Izuzetno od stava 1. ovog člana, doktori medicine, doktori stomatologije, magistri farmacije i lica
  sa završenim fakultetom zdravstvenih studija koji su studij medicine, studij stomatologije, studij farmacije i
  zdravstveni studij obavili po bolonjskom procesu, ne obavljaju pripravnički staž."
* čl. 145 st. 2: "Izuzetno od stava 1. ovog člana, zdravstveni radnici koji su završili fakultet zdravstvenog
  usmjerenja po bolonjskom procesu, odmah nakon završenog obrazovanja mogu pristupiti polaganju stručnog ispita pred
  ispitnom komisijom Federalnog ministarstva."

Both laws speak of the same exam, before the commission of the Federal Ministry. Neither has a clause giving way to
the other's rule on the internship. Čl. 241 of the federal law (internships begun before it) and čl. 146
(internships done abroad) concern other persons.
-/

namespace BihLaw.Findings.Bih0877CrossCheck

open BihLaw

/-- The schooling the two laws distinguish. -/
inductive Degree where
  | doctorOfMedicine
  | doctorOfDentistry
  | masterOfPharmacy
  | healthStudies
  /-- another faculty of health orientation (farmaceutsko-biokemijski) -/
  | otherHealthFaculty
  /-- "viša" school -/
  | higherSchool
  /-- "srednja" school -/
  | secondarySchool
  deriving DecidableEq

/-- "fakultet zdravstvenog usmjerenja" -/
def Degree.IsFaculty (d : Degree) : Prop := d ≠ .higherSchool ∧ d ≠ .secondarySchool

/-- The four groups čl. 142 st. 3 names. -/
def Degree.Named (d : Degree) : Prop :=
  d = .doctorOfMedicine ∨ d = .doctorOfDentistry ∨ d = .masterOfPharmacy ∨ d = .healthStudies

/-- A person who has finished schooling and is to take the professional exam. -/
structure Situation where
  /-- under the cantonal law: a health worker of the Hercegbosanska županija -/
  inCanton : Bool
  /-- education of health orientation, directly providing health care (HBŽ čl. 75, FBiH čl. 137 st. 1) -/
  healthWorker : Bool
  degree : Degree
  /-- "visoka stručna sprema" (HBŽ čl. 79 and 80 st. 1) -/
  universityLevel : Bool
  /-- "po bolonjskom procesu" -/
  bologna : Bool

/-- What the person does between graduating and the exam. -/
structure Conduct where
  internshipMonths : Nat
  takesExam : Bool

/-- HBŽ čl. 78 st. 1, čl. 79 and čl. 80 st. 1 for university level: the internship is done, it lasts one year, and
the exam comes after it. No exception is written. -/
def cantonal : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "10", rank := .law
        act := "Zakon o zdravstvenoj zaštiti"
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22"
        article := "čl. 78 st. 1, čl. 79, čl. 80 st. 1" }
    enacted := 20051228
    scope := fun s => s.inCanton = true ∧ s.healthWorker = true ∧ s.universityLevel = true
    deontic := .duty fun _ c => c.internshipMonths = 12 }

/-- FBiH čl. 142 st. 3 with čl. 145 st. 2: the named graduates under the Bologna process do no internship and may take
the exam straight after graduating. -/
def federal : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o zdravstvenoj zaštiti"
        gazette := "Službene novine Federacije BiH 46/10, 75/13"
        article := "čl. 142 st. 3, čl. 145 st. 2" }
    enacted := 20100810
    scope := fun s => s.healthWorker = true ∧ s.degree.Named ∧ s.bologna = true
    deontic := .permission fun _ c => c.internshipMonths = 0 ∧ c.takesExam = true }

/-- FBiH čl. 142 st. 1: six months for graduates of a faculty or a secondary school of health orientation, with st. 3
as its exception. -/
def federalSixMonths : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o zdravstvenoj zaštiti"
        gazette := "Službene novine Federacije BiH 46/10, 75/13"
        article := "čl. 142 st. 1" }
    enacted := 20100810
    scope := fun s => s.healthWorker = true ∧ (s.degree.IsFaculty ∨ s.degree = .secondarySchool)
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law
            act := "Zakon o zdravstvenoj zaštiti"
            gazette := "Službene novine Federacije BiH 46/10, 75/13"
            article := "čl. 142 st. 3" }
         holds := fun s => s.degree.Named ∧ s.bologna = true }]
    deontic := .duty fun _ c => c.internshipMonths = 6 }

/-- A doctor of medicine who studied under the Bologna process, in the canton. -/
def bolognaDoctor : Situation := ⟨true, true, .doctorOfMedicine, true, true⟩

/-- A doctor of medicine of the older study, in the canton. -/
def olderDoctor : Situation := ⟨true, true, .doctorOfMedicine, true, false⟩

/-- The Bologna doctor of medicine goes straight to the exam: the federal law allows it, the cantonal law wants a year
of internship first. The laws are of two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨bolognaDoctor, ⟨?_, ?_, ⟨0, true⟩, ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩
  · intro h
    cases h
  · exact unsettled_of_order_ne (by simp [cantonal, federal]) (fun h => h) (fun h => h)

/-- The rest of the claim: for a doctor of the older study the internship lasts a year under one law and six months
under the other. -/
theorem conflict_length : GenuineConflict cantonal federalSixMonths := by
  refine ⟨olderDoctor, ⟨?_, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact ⟨rfl, Or.inl ⟨by decide, by decide⟩⟩
  · intro e he
    simp only [federalSixMonths, List.mem_singleton] at he
    subst he
    simp [olderDoctor]
  · intro c ⟨h1, h2⟩
    have h1' : c.internshipMonths = 12 := h1
    have h2' : c.internshipMonths = 6 := h2
    omega
  · exact unsettled_of_order_ne (by simp [cantonal, federalSixMonths]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih0877CrossCheck
