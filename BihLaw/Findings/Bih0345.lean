import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0345: qualifications of the director of a preschool institution in Republika Srpska: higher education in preschool education, pedagogy, special pedagogy or psychology, or else a distinguished preschool teacher (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 37 st. 2) vs the RS law also admits a graduate lawyer, a graduate economist or a person qualified as a school teacher (RS Zakon o predškolskom vaspitanju i obrazovanju čl. 87 st. 2)

Formalized in MH-527.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 2:
'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije, specijalne
pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja.' čl. 3: the competent education authorities of the RS, the cantons and
Brčko District, and the institutions registered for preschool education, 'obavezni su primjenjivati i poštivati principe
i norme utvrđene ovim zakonom'; čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na privatne predškolske ustanove.'

Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26; 59/26 applied by hand,
it did not touch čl. 87), čl. 87 st. 2: 'U predškolskoj ustanovi za direktora može biti imenovano, pored lica iz stava 1.
ovog člana, i lice koje ima završen prvi ciklus odgovarajućeg studijskog programa potreban za rad u vaspitno-obrazovnim
ustanovama na poslovima nastavnika ili stručnog saradnika, te diplomirani pravnik i diplomirani ekonomista.' st. 3:
'Pored ispunjenih opštih uslova, lice iz st. 1. i 2. ovog člana mora ispunjavati sljedeće uslove: 1) najmanje pet godina
radnog iskustva u svojoj struci nakon sticanja odgovarajućeg visokog obrazovanja i 2) da nije osuđivano pravosnažnom
presudom na bezuslovnu kaznu zatvora, da se protiv njega ne vodi krivični postupak i da se ne vodi u Registru …'.
st. 8: 'Osnivač javne predškolske ustanove imenuje direktora.'

Modelling choices.
* Situation: a candidate for director of a preschool institution in Republika Srpska: the field of his higher
  education (`Field`), whether it is 'visoka stručna sprema' (`vss`), whether he has completed at least the first cycle
  the RS law names (`firstCycle`), whether he is a preschool teacher (`preschoolTeacher`), his years of experience in his
  profession after that education (`experienceYears`), the general conditions (`generalConditions`) and the record of
  st. 3 tač. 2 (`cleanRecord`).
* Conduct: whether he is appointed director (`Bool`). Who appoints (the founder in RS, the board in the framework) is
  another finding (BIH-0344); both norms here say who may be appointed, whoever appoints.
* The framework's 'mora imati' is a duty: a person without higher education in one of the four fields is not
  appointed. Its 'Izuzetno … istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja' is written as an
  `Exception` that holds for **every** preschool teacher: 'istaknuti, u praksi dokazani' is an open term, and dropping it
  only widens the exception, so it narrows the framework norm (the conservative direction for a conflict).
* The RS norm is a permission ('može biti imenovano'), with every condition of st. 2 and st. 3.
* Binding force: framework čl. 3, čl. 51 (harmonisation within six months), čl. 1 st. 2 (its standards 'ne mogu se
  smanjivati'). Whether the State could bind the entities in preschool education is a constitutional question this
  module does not decide; no clause of either act orders the norms, so no reconciling priority rule applies
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0345

/-- Fields of higher education the two articles name. -/
inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  /-- A study programme qualifying for work as a teacher in educational institutions (class or subject teaching). -/
  | schoolTeaching
  /-- Social work (a stručni saradnik in RS čl. 50 st. 2 tač. 4). -/
  | socialWork
  | law
  | economics
  | other
  deriving Repr, DecidableEq

/-- A candidate for director of a preschool institution in Republika Srpska. -/
structure Applicant where
  field : Field
  /-- His higher education is 'visoka stručna sprema' (a diplomirani degree or its equivalent). -/
  vss : Bool
  /-- He has completed at least the first cycle of that study programme. -/
  firstCycle : Bool
  /-- He is a preschool teacher ('nastavnik predškolskog odgoja i obrazovanja'). -/
  preschoolTeacher : Bool
  /-- Years of experience in his profession after obtaining that education. -/
  experienceYears : Nat
  /-- The general conditions of employment ('opštih uslova'). -/
  generalConditions : Bool
  /-- Not convicted to unconditional imprisonment, no criminal proceedings, not in the register (st. 3 tač. 2). -/
  cleanRecord : Bool
  deriving Repr

/-- The four fields of framework čl. 37 st. 2. -/
def Field.frameworkListed : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- The fields RS čl. 87 st. 2 adds: a first cycle for work as a teacher or stručni saradnik, a graduate lawyer or
economist. (The stručni saradnici are pedagog, psiholog, defektolog or specijalni edukator, socijalni radnik, čl. 50
st. 2.) -/
def Field.rsSt2 : Field → Bool
  | .schoolTeaching | .pedagogy | .psychology | .specialPedagogy | .socialWork | .law | .economics => true
  | _ => false

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26",
    article := article }

/-- Framework čl. 37 st. 2 sentence 2: 'Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u
praksi dokazani nastavnik predškolskog odgoja i obrazovanja.' Written for every preschool teacher (wider than the
text). -/
def distinguishedPreschoolTeacher : Exception Applicant :=
  { source := frameworkSource "čl. 37 st. 2"
    holds := fun a => a.preschoolTeacher = true }

/-- Framework čl. 37 st. 2 sentence 1: 'Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti
predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije.'

Conditions encoded: a candidate for director of a preschool institution (public or private, čl. 53 st. 2) who does
not have 'visoka stručna sprema' in one of the four fields. Exception: a preschool teacher. Compliant: he is not
appointed. -/
def frameworkDirector : Norm Applicant Bool :=
  { source := frameworkSource "čl. 37 st. 2"
    scope := fun a => ¬ (a.field.frameworkListed = true ∧ a.vss = true)
    exceptions := [distinguishedPreschoolTeacher]
    deontic := .duty fun _ c => c = false }

/-- RS čl. 87 st. 2 and st. 3: 'za direktora može biti imenovano … i lice koje ima završen prvi ciklus odgovarajućeg
studijskog programa potreban za rad u vaspitno-obrazovnim ustanovama na poslovima nastavnika ili stručnog saradnika, te
diplomirani pravnik i diplomirani ekonomista'; 'Pored ispunjenih opštih uslova … 1) najmanje pet godina radnog
iskustva u svojoj struci nakon sticanja odgovarajućeg visokog obrazovanja i 2) da nije osuđivano …'.

Conditions encoded: higher education (at least the first cycle) in a field of st. 2, the general conditions, at least
five years of experience, the record of st. 3 tač. 2. Allowed: appointment. -/
def rsDirector : Norm Applicant Bool :=
  ({ source := rsSource "čl. 87 st. 2"
     applies := fun a => a.field.rsSt2 = true ∧ a.firstCycle = true ∧ a.generalConditions = true ∧
       5 ≤ a.experienceYears ∧ a.cleanRecord = true
     allows := fun _ c => c = true } : Permission Applicant Bool).toNorm

/-- Witness: a graduate lawyer ('diplomirani pravnik', visoka stručna sprema in law) with seven years of legal
practice after graduating, never convicted and with no proceedings pending, who is not a preschool teacher, applies
in 2026 to be director of a kindergarten founded by a municipality in Republika Srpska. -/
def witness : Applicant :=
  { field := .law, vss := true, firstCycle := true, preschoolTeacher := false, experienceYears := 7,
    generalConditions := true, cleanRecord := true }

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨fun ⟨h, _⟩ => Bool.noConfusion h, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  simp [distinguishedPreschoolTeacher, witness]

/-- In the witness both norms govern: the RS law allows the lawyer's appointment, the framework requires higher
education in preschool education, pedagogy, special pedagogy or psychology, and he is no preschool teacher. The
appointment the RS law allows is conduct the framework makes unlawful. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict frameworkDirector rsDirector :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a psychologist with visoka stručna sprema (admitted by RS st. 1 or st. 2 as a stručni saradnik) is within
the framework's list, so his appointment collides with nothing. -/
theorem no_collision_psychologist :
    ¬ Collide frameworkDirector rsDirector { witness with field := .psychology } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

/-- Control: a preschool teacher falls under the framework's exception, so the framework norm does not govern him. -/
theorem no_collision_preschool_teacher :
    ¬ Collide frameworkDirector rsDirector { witness with preschoolTeacher := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall distinguishedPreschoolTeacher (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0345
