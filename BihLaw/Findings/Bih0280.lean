import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0280: an assistant (and a senior assistant) kept in the title after the election period: the cooperative term extended by two (three) years (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 96 st. 3) vs assistant for four years 'bez mogućnosti reizbora', senior assistant re-elected only with a third-cycle degree, contract only for the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 4)

Formalized in MH-641, on the binding force of the framework law taken by the certified BIH-0276, BIH-0279 and
BIH-0324.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33 st. 1: 'Period na
koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine bez mogućnosti reizbora; - viši
asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; …'. st. 4:
'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je
izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa svakim članom
akademskog osoblja koji je izabran u isto ili više akademsko zvanje.' čl. 63 st. 1: cantonal higher education laws
'uskladit će se s odredbama ovog zakona'.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24), čl. 96
st. 1 tač. b: 'asistent – na period od četiri godine bez mogućnosti ponovnog izbora'; tač. d: 'viši asistent – na period
od pet godina s mogućnošću jednog ponovnog izbora isključivo ako postigne stepen trećeg ciklusa'; st. 3: 'Period na koji
se može produžiti saradnički staž: a) akademskom osoblju u zvanju asistenta moguće je produžiti saradnički staž u
trajanju od dvije godine nakon isteka postojećeg izbornog mandatnog perioda, uz uslov da su upisali drugi ili treći
ciklus studija; b) akademskom osoblju u zvanju višeg asistenta moguće je produžiti saradnički staž u trajanju od tri
godine nakon isteka postojećeg izbornog mandatnog perioda, uz uslov da su upisali treći ciklus studija ili prijavili
doktorsku tezu.' čl. 1 st. 2: the law sets its principles and standards 'u skladu sa relevantnim odredbama i principima
Okvirnog zakona'.

Modelling choices.
* Situation: a member of the academic staff of a university in the canton in the title of assistant (or senior
  assistant) whose election period ends: whether at a university (both articles speak of 'na univerzitetu'; USK
  čl. 97, for a college, has no extension), whether enrolled in a second or third cycle, enrolled in the third cycle,
  with a registered doctoral thesis, and whether the third-cycle degree is attained.
* Conduct: the whole months the person serves in the title, counted from the election (`Nat`).
* **The reading of 'produžiti saradnički staž'.** An assistant is a 'saradničko zvanje' (USK čl. 91 st. 1 heading,
  'naučno-nastavna i saradnička zvanja'), so the 'saradnički staž' of an assistant is the service in that title; to
  extend it 'nakon isteka postojećeg izbornog mandatnog perioda' is to keep the person in the title, and in
  employment in it, after the period. Whether that is called a longer period or a second one does not matter for the
  framework: the period is fixed at four years and re-election is barred (st. 1), and the contract runs only for the
  period of election (st. 4). Either way the framework does not let the person serve in the title beyond 48 months.
  The doubt MH-474 recorded (an extension is not in form a re-election) is answered so: the framework's bar does not
  rest on the word 're-election' alone but on the fixed period and st. 4.
* Framework čl. 33 st. 4's second sentence (a new contract after the period for those elected 'u isto ili više
  akademsko zvanje') does not reach the witness: an assistant cannot be elected again to the same title, and the
  witness is not elected to a higher one.
* No exception of either act reaches the witness: USK čl. 139 st. 1 keeps those in a title on the day 26/24 entered
  into force only 'do isteka perioda na koje su birani', and čl. 91 st. 4 extends the time limits 'za izbor' (for
  maternity leave and the like), not the period of election; the witness has had no such leave.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0280

/-- A member of the academic staff in the title of assistant or senior assistant whose election period ends. -/
structure Staff where
  /-- Employed at a university, not a college ('na univerzitetu', framework čl. 33 st. 1, USK čl. 96 st. 1). -/
  atUniversity : Bool
  /-- In the title of senior assistant ('viši asistent'); otherwise assistant. -/
  senior : Bool
  /-- Enrolled in a second- or third-cycle study ('upisali drugi ili treći ciklus studija', USK čl. 96 st. 3 tač. a). -/
  enrolledSecondOrThird : Bool
  /-- Enrolled in a third-cycle study ('upisali treći ciklus studija', USK čl. 96 st. 3 tač. b). -/
  enrolledThird : Bool
  /-- Has registered a doctoral thesis ('prijavili doktorsku tezu', USK čl. 96 st. 3 tač. b). -/
  thesisRegistered : Bool
  /-- Has attained the third-cycle degree ('postigne stepen trećeg ciklusa', framework čl. 33 st. 1). -/
  thirdCycleDegree : Bool
  deriving Repr

/-- The assistant's election period in months: four years (framework čl. 33 st. 1, USK čl. 96 st. 1 tač. b). -/
def assistantPeriod : Nat := 48

/-- The senior assistant's election period in months: five years (framework čl. 33 st. 1, USK čl. 96 st. 1 tač. d). -/
def seniorPeriod : Nat := 60

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 33 st. 1, indent 1, with st. 4: 'asistent na period od četiri godine bez mogućnosti reizbora'; 'Akademsko
osoblje zaključuje ugovor o radu … na određeno vrijeme, i to na period na koji je izabran.'

Conditions encoded: an assistant at a university. Compliant: serving in the title at most the four years of the period
(no re-election, no contract beyond the period). -/
def frameworkAssistant : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.atUniversity = true ∧ s.senior = false
    deontic := .duty fun _ months => months ≤ assistantPeriod }

/-- USK čl. 96 st. 3 tač. a: 'akademskom osoblju u zvanju asistenta moguće je produžiti saradnički staž u trajanju od
dvije godine nakon isteka postojećeg izbornog mandatnog perioda, uz uslov da su upisali drugi ili treći ciklus
studija'.

Conditions encoded: an assistant at a university (the article's heading: 'Period na koji se bira akademsko osoblje na
univerzitetu') enrolled in a second- or third-cycle study. Allowed: serving in the title up to the four-year period and
two years more. -/
def uskAssistant : Norm Staff Nat :=
  { source := uskSource "čl. 96 st. 3 tač. a"
    scope := fun s => s.atUniversity = true ∧ s.senior = false ∧ s.enrolledSecondOrThird = true
    deontic := .permission fun _ months => months ≤ assistantPeriod + 24 }

/-- Witness: an assistant at a faculty of the University of Bihać (a hypothetical case), elected under 26/24 for four
years, enrolled in a master's (second-cycle) study in the last year of the period, without a doctorate. -/
def witness : Staff :=
  { atUniversity := true, senior := false, enrolledSecondOrThird := true, enrolledThird := false,
    thesisRegistered := false, thirdCycleDegree := false }

theorem framework_applies : frameworkAssistant.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem usk_applies : uskAssistant.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- In the witness both norms govern: the university extends the enrolled assistant's cooperative term by two years,
so she serves 72 months in the title, which USK čl. 96 st. 3 tač. a allows; the framework fixes the assistant's period
at four years without re-election and ties the contract to it, so 72 months in the title are unlawful under it.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAssistant uskAssistant :=
  ⟨witness, ⟨framework_applies, usk_applies, ⟨72, by decide, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an assistant enrolled in no second- or third-cycle study gets no extension; nothing collides. -/
theorem no_collision_not_enrolled :
    ¬ Collide frameworkAssistant uskAssistant { witness with enrolledSecondOrThird := false } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Framework čl. 33 st. 1, indent 2, with st. 4: 'viši asistent na period od pet godina s mogućnošću ponovnog izbora
isključivo ako postigne stepen trećeg ciklusa'.

Conditions encoded: a senior assistant at a university without the third-cycle degree. Compliant: serving in the
title at most the five years of the period (re-election only with the degree; no contract beyond the period). -/
def frameworkSenior : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.atUniversity = true ∧ s.senior = true ∧ s.thirdCycleDegree = false
    deontic := .duty fun _ months => months ≤ seniorPeriod }

/-- USK čl. 96 st. 3 tač. b: 'akademskom osoblju u zvanju višeg asistenta moguće je produžiti saradnički staž u trajanju od
tri godine nakon isteka postojećeg izbornog mandatnog perioda, uz uslov da su upisali treći ciklus studija ili prijavili
doktorsku tezu.'

Conditions encoded: a senior assistant at a university enrolled in the third cycle or with a registered doctoral
thesis. Allowed: serving in the title up to the five-year period and three years more. -/
def uskSenior : Norm Staff Nat :=
  { source := uskSource "čl. 96 st. 3 tač. b"
    scope := fun s => s.atUniversity = true ∧ s.senior = true ∧ (s.enrolledThird = true ∨ s.thesisRegistered = true)
    deontic := .permission fun _ months => months ≤ seniorPeriod + 36 }

/-- The same collision for a senior assistant with a registered doctoral thesis and no doctorate yet: the cantonal law
allows 96 months in the title, the framework at most 60 without the third-cycle degree. -/
theorem conflict_senior : GenuineConflict frameworkSenior uskSenior :=
  ⟨{ witness with senior := true, enrolledThird := true, thesisRegistered := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
      ⟨96, by decide, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a senior assistant who has attained the third-cycle degree may be re-elected under the framework, and
the framework norm modelled here does not reach her. -/
theorem no_collision_senior_with_degree :
    ¬ Collide frameworkSenior uskSenior
      { witness with senior := true, enrolledThird := true, thirdCycleDegree := true } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0280
