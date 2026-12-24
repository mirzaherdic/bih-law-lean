import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0981, cross-check (MH-1203)

Second formalization, written without reading `BihLaw.Findings.Bih0981` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1203 and the text in `corpus/` of Zeničko-dobojski kanton's Zakon o
predškolskom odgoju i obrazovanju (12/26, "ZDK") and the state Okvirni zakon o predškolskom odgoju i obrazovanju u BiH
(88/07, "OZ"), which binds the canton and its institutions (OZ čl. 1 st. 2, čl. 3, čl. 53 st. 2).

**The stand-in is an educator, not an assistant.** ZDK čl. 53 st. 1 takes the person "na poslove odgajatelja" and st. 2
lets them work "s djecom kao jedan od dvaju odgajatelja". OZ čl. 30 opens the work to people without the qualification
only "u svojstvu asistenta i volontera". So the qualified colleague beside them does not cure it: OZ čl. 54 st. 1 speaks
of every educator who works with children.

**No emergency clause.** OZ has none for an unsuccessful competition. Čl. 54 st. 2 (20 years of service) and st. 3 (a
transitional period "za zaposlene") are exceptions below; ZDK čl. 53 admits people not yet employed, at any time in the
future, so it is no transitional period for the employed.

**Changed after the comparison** (the blind version is the branch's first commit): the exception `listedSpecialist`,
taken from the first module. The blind version also counted expert associates as cases of the conflict.
-/

namespace BihLaw.Findings.Bih0981CrossCheck

open BihLaw

inductive Level where
  | srednja
  | visa
  | visoka
  deriving DecidableEq, Repr

/-- Whom ZDK čl. 53 st. 1 names, and anyone else. -/
inductive Profile where
  /-- 'osoba koja ispunjava uvjete za stručne saradnike' (čl. 42 st. 3) -/
  | expertAssociate
  /-- 'apsolvent predškolskog odgoja i obrazovanja': has attended the studies and not yet finished them -/
  | finalYearPreschool
  /-- 'profesor razredne nastave' -/
  | classTeacher
  | other
  deriving DecidableEq, Repr

/-- In what capacity a person works with the children. -/
inductive Role where
  | educator
  | assistantOrVolunteer
  deriving DecidableEq, Repr

/-- An educator's post in a preschool institution of the canton, and a person who could take it. -/
structure Situation where
  /-- the day of the work, `YYYYMMDD` -/
  day : Nat
  /-- a public competition for the educator was held and nobody who meets ZDK čl. 42 st. 2 applied -/
  noQualifiedApplicant : Bool
  profile : Profile
  /-- the person's completed qualification -/
  level : Level
  /-- the completed qualification is in preschool education -/
  preschoolField : Bool
  yearsOfService : Nat
  /-- already employed, with a transitional period of the canton's law still running (OZ čl. 54 st. 3) -/
  inTransition : Bool
  deriving DecidableEq, Repr

/-- How the person works with the children. -/
structure Conduct where
  role : Role
  months : Nat
  /-- in a 'vrtićka odgojna grupa' (from three years of age) -/
  kindergartenGroup : Bool
  /-- one of two educators, the other meeting ZDK čl. 42 st. 2 -/
  besideQualifiedEducator : Bool
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article }

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

/-- ZDK čl. 53 st. 1: "Ako se na javni konkurs za odgajatelja ne javi osoba koja ispunjava uvjete iz člana 42. stav (2)
ovog Zakona, kao nestručna osoba može se, najduže na period od šest mjeseci, na poslove odgajatelja primiti osoba koja
ispunjava uvjete za stručne saradnike …, apsolvente predškolskog odgoja i obrazovanja, profesore razredne nastave."
St. 2: the person "može izvoditi odgojno-obrazovni rad s djecom kao jedan od dvaju odgajatelja u vrtićkoj odgojnoj grupi
uz odgajatelja koji ispunjava uvjete iz člana 42. stav (2)". In force 6. 6. 2026 (čl. 87). -/
def standInAllowed : Norm Situation Conduct :=
  { source := zdk "čl. 53 st. 1–2"
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.noQualifiedApplicant = true ∧ s.profile ≠ .other
    deontic := .permission fun _ c => c.role = .educator ∧ c.months ≤ 6 ∧
      c.kindergartenGroup = true ∧ c.besideQualifiedEducator = true }

/-- OZ čl. 54 st. 2: educators with "više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati". -/
def longService : Exception Situation :=
  { source := oz "čl. 54 st. 2", holds := fun s => 20 < s.yearsOfService ∧ s.level ≠ .visoka }

/-- OZ čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde
nadležne obrazovne vlasti." -/
def transition : Exception Situation :=
  { source := oz "čl. 54 st. 3", holds := fun s => s.inTransition = true }

/-- OZ čl. 29 st. 2: programmes are carried out also by "specijalizirani stručnjaci različitih profila (pedagozi,
specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom". Written for every
expert associate, which only narrows the state duty. -/
def listedSpecialist : Exception Situation :=
  { source := oz "čl. 29 st. 2", holds := fun s => s.profile = .expertAssociate }

/-- OZ čl. 54 st. 1: "… odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u
oblasti predškolskog odgoja." It binds whoever works as an educator; an assistant or volunteer falls under čl. 30
("mogu učestvovati i lica s visokom, višom i srednjom stručnom spremom … u svojstvu asistenta i volontera"). -/
def educatorsQualified : Norm Situation Conduct :=
  { source := oz "čl. 54 st. 1"
    enacted := 20071121
    scope := fun s => 20071121 ≤ s.day
    exceptions := [longService, transition, listedSpecialist]
    deontic := .duty fun s c =>
      c.role = .educator → s.level = .visoka ∧ s.preschoolField = true }

/-- After an unsuccessful competition, a final-year student of preschool education with no finished higher studies. -/
def witness : Situation :=
  { day := 20261224, noQualifiedApplicant := true, profile := .finalYearPreschool, level := .srednja
    preschoolField := false, yearsOfService := 0, inTransition := false }

/-- The same post and a class teacher with a higher qualification, in another field. -/
def teacherWitness : Situation :=
  { witness with profile := .classTeacher, level := .visoka }

/-- Six months as one of the two educators of a kindergarten group, beside a qualified one. -/
def standIn : Conduct :=
  { role := .educator, months := 6, kindergartenGroup := true, besideQualifiedEducator := true }

/-- In any situation of ZDK čl. 53 outside OZ's transitional rules, a person other than an expert
associate, without a higher qualification in preschool education, is a case of the conflict. -/
theorem conflict_at {s : Situation} (hs : standInAllowed.scope s)
    (h20 : ¬ (20 < s.yearsOfService ∧ s.level ≠ .visoka)) (ht : s.inTransition = false)
    (hp : s.profile ≠ .expertAssociate)
    (hq : ¬ (s.level = .visoka ∧ s.preschoolField = true)) :
    GenuineConflictAt standInAllowed educatorsQualified s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hs, ⟨?_, ?_⟩, standIn, ?_, fun h => hq (h rfl)⟩,
    unsettled_of_order_ne (by simp [standInAllowed, educatorsQualified, zdk, oz]) id id⟩
  · exact Nat.le_trans (by decide) hs.1
  · intro e he
    simp [educatorsQualified] at he
    rcases he with h | h | h
    · subst h; exact h20
    · subst h; simp [transition, ht]
    · subst h; exact hp
  · simp [standInAllowed, standIn]

/-- Witness: nobody qualified answered the competition, and the institution takes a final-year student of preschool
education for six months as the second educator of a kindergarten group. ZDK čl. 53 allows it; OZ čl. 54 st. 1 requires
a completed higher qualification in preschool education of every educator who works with children. -/
theorem conflict : GenuineConflict standInAllowed educatorsQualified :=
  ⟨witness, conflict_at (by simp [standInAllowed, witness]) (by simp [witness]) rfl (by simp [witness])
    (by simp [witness])⟩

/-- The same for a class teacher: the qualification is higher, but not in preschool education. -/
theorem conflict_class_teacher : GenuineConflictAt standInAllowed educatorsQualified teacherWitness :=
  conflict_at (by simp [standInAllowed, teacherWitness, witness]) (by simp [teacherWitness, witness]) rfl
    (by simp [teacherWitness]) (by simp [teacherWitness, witness])

/-- As an assistant or volunteer (OZ čl. 30) the same person breaks no state duty. -/
theorem assistant_lawful (s : Situation) (c : Conduct) (h : c.role = .assistantOrVolunteer) :
    c.role = .educator → s.level = .visoka ∧ s.preschoolField = true := by
  intro h'; rw [h] at h'; cases h'

end BihLaw.Findings.Bih0981CrossCheck
