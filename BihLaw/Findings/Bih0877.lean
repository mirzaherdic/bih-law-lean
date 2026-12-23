import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0877: a one-year internship before the professional exam for every health worker of higher education (HBŽ Zakon o zdravstvenoj zaštiti čl. 78 st. 1, čl. 79, čl. 80 st. 1) vs the exam straight after graduating for graduates under the Bologna process (FBiH Zakon o zdravstvenoj zaštiti čl. 142 st. 3, čl. 145 st. 2)

Kanton 10: Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; 11/05 with 10/22 applied in
`corpus/`, not an official consolidation; 10/22 changes only čl. 43–46). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 changes only čl. 53). Formalized in MH-830.

The texts.
* HBŽ čl. 78 st. 1: 'Zdravstveni djelatnici su obvezni nakon završenog obrazovanja obaviti pripravnički staž.' Čl. 79:
  'Pripravnički staž zdravstvenih djelatnika traje jednu godinu za djelatnike sa završenom visokom stručnom spremom,
  devet mjeseci za djelatnike sa završenom višom stručnom spremom, odnosno šest mjeseci za djelatnike sa srednjom
  stručnom spremom.' Čl. 80 st. 1: 'Nakon obavljenog obaveznog stručnog staža, zdravstveni djelatnici visoke stručne
  spreme polažu stručni ispit pred ispitnom komisijom federalnog Ministarstva zdravstva.' (st. 2: higher-school and
  secondary-school workers, 'Nakon obavljenog obaveznog pripravničkog staža', before the cantonal commission).
* FBiH čl. 142 st. 1: 'Zdravstveni radnici sa završenim fakultetom zdravstvenog usmjerenja, odnosno srednjom školom
  zdravstvenog usmjerenja, obavezni su nakon završenog obrazovanja obaviti pripravnički staž u trajanju od šest
  mjeseci.' St. 3: 'Izuzetno od stava 1. ovog člana, doktori medicine, doktori stomatologije, magistri farmacije i lica
  sa završenim fakultetom zdravstvenih studija koji su studij … obavili po bolonjskom procesu, ne obavljaju pripravnički
  staž.' Čl. 145 st. 1: the exam 'Nakon obavljenog pripravničkog staža'. St. 2: 'Izuzetno od stava 1. ovog člana,
  zdravstveni radnici koji su završili fakultet zdravstvenog usmjerenja po bolonjskom procesu, odmah nakon završenog
  obrazovanja mogu pristupiti polaganju stručnog ispita pred ispitnom komisijom Federalnog ministarstva.'

Why both govern. The federal law governs health care 'na teritoriji Federacije' (čl. 1), the cantonal one in the canton
(čl. 1); each defines a health worker by education of health orientation and direct provision of health care (HBŽ čl. 75,
FBiH čl. 137 st. 1). Neither has a saving clause for the other: HBŽ čl. 78–84 do not defer to federal law ('sukladno
zakonu' in čl. 84 st. 2 concerns volunteering only), FBiH čl. 140 only to special laws on health professions for matters
the federal law leaves open.

Readings.
* 'obavezni stručni staž' (HBŽ čl. 80 st. 1) is the pripravnički staž of čl. 78–79: the act knows no other staž before the
  exam, and st. 2 calls it so for the other workers.
* 'visoka stručna sprema' covers a completed medical faculty whatever its study system: čl. 76 names the faculties and
  knows no distinction by the Bologna process.
* 'traje jednu godinu' is read as at least one year before the exam (the reading that forbids least).

Why no reconciling rule decides. Two legal orders, so *lex specialis* and *lex posterior* do not order the norms and
neither yields (`unsettled_of_order_ne`). That federal law may prevail makes the cantonal rule unlawful where it
collides; it does not settle the collision.

Modelling choices.
* Situation: a health worker in the canton: the level of education and whether a faculty was completed under the Bologna
  process. Conduct: the months of internship done before sitting the exam (0: straight after graduating).
* Internship done or recognised abroad (FBiH čl. 146) is left out for both norms alike.
* The commission is the federal one in both texts, so it is no part of the conduct.
-/

namespace BihLaw.Findings.Bih0877

open BihLaw

/-- Completed education of health orientation (HBŽ čl. 76, 79; FBiH čl. 137 st. 2, 142 st. 1). -/
inductive Education where
  /-- A faculty ('visoka stručna sprema'); `bologna`: the study was done under the Bologna process. -/
  | faculty (bologna : Bool)
  /-- A higher school ('viša stručna sprema'), a level the federal law does not name. -/
  | higherSchool
  /-- A secondary school ('srednja stručna sprema'). -/
  | secondarySchool
  deriving DecidableEq, Repr

/-- A person in the canton who has finished education and wants to sit the professional exam. -/
structure Case where
  /-- A health worker: education of health orientation, directly providing health care (HBŽ čl. 75, FBiH čl. 137). -/
  healthWorker : Bool
  education : Education
  deriving Repr

/-- The path to the exam. -/
structure Path where
  /-- Whole months of internship completed before sitting the exam. -/
  internshipMonths : Nat
  deriving DecidableEq, Repr

/-- HBŽ čl. 79: one year, nine months, six months. -/
def cantonalMonths : Education → Nat
  | .faculty _ => 12
  | .higherSchool => 9
  | .secondarySchool => 6

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- HBŽ čl. 78 st. 1 ("Zdravstveni djelatnici su obvezni nakon završenog obrazovanja obaviti pripravnički staž."), with
the length of čl. 79 and the order of čl. 80 st. 1–2 ("Nakon obavljenog obaveznog stručnog staža, … polažu stručni
ispit").

Conditions encoded: a health worker. No exception is written in the act. Compliant: the exam is sat only after the
internship of the length čl. 79 fixes for the level of education. -/
def cantonalInternship : Norm Case Path :=
  { source := cantonSrc "čl. 78 st. 1, čl. 79, čl. 80 st. 1"
    scope := fun c => c.healthWorker = true
    deontic := .duty fun c p => cantonalMonths c.education ≤ p.internshipMonths }

/-- FBiH čl. 145 st. 2: "Izuzetno od stava 1. ovog člana, zdravstveni radnici koji su završili fakultet zdravstvenog
usmjerenja po bolonjskom procesu, odmah nakon završenog obrazovanja mogu pristupiti polaganju stručnog ispita …" (with
čl. 142 st. 3: they "ne obavljaju pripravnički staž").

Conditions encoded: a health worker; a faculty completed under the Bologna process. Allowed: sitting the exam with no
internship. -/
def bolognaExam : Norm Case Path :=
  { source := fbihSrc "čl. 145 st. 2, čl. 142 st. 3"
    scope := fun c => c.healthWorker = true ∧ c.education = .faculty true
    deontic := .permission fun _ p => p.internshipMonths = 0 }

/-- FBiH čl. 142 st. 3 and čl. 145 st. 2 ('Izuzetno od stava 1.'): Bologna graduates are outside the general rule. -/
def bolognaException : Exception Case :=
  { source := fbihSrc "čl. 142 st. 3, čl. 145 st. 2"
    holds := fun c => c.education = .faculty true }

/-- FBiH čl. 145 st. 1 with čl. 142 st. 1: after the internship "u trajanju od šest mjeseci" the workers with a faculty or
a secondary school sit the exam.

Conditions encoded: a health worker with a faculty or a secondary school; exception: Bologna graduates. Allowed: sitting
the exam after six months. -/
def sixMonthExam : Norm Case Path :=
  { source := fbihSrc "čl. 142 st. 1, čl. 145 st. 1"
    scope := fun c => c.healthWorker = true ∧
      ((∃ b, c.education = .faculty b) ∨ c.education = .secondarySchool)
    exceptions := [bolognaException]
    deontic := .permission fun _ p => p.internshipMonths = 6 }

/-- Witness: a doctor of medicine who graduated in 2025 under the Bologna process, in Livno. -/
def witness : Case := { healthWorker := true, education := .faculty true }

theorem collide : Collide bolognaExam cantonalInternship witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨0⟩, rfl, by show ¬ (12 ≤ 0); decide⟩⟩

/-- The witness in words: a doctor of medicine who graduated in 2025 under the Bologna process and works in Livno wants to
sit the professional exam in 2026 without an internship. Federal čl. 145 st. 2 lets him do so straight after finishing
education and čl. 142 st. 3 says such doctors do no internship. Cantonal čl. 78 st. 1 obliges every health worker to do
one, čl. 79 fixes it at one year for higher education, and čl. 80 st. 1 puts the exam after it. Sitting the exam now is
allowed by the one and forbidden by the other. Two legal orders, neither yields: no reconciling rule decides. -/
theorem conflict : GenuineConflict bolognaExam cantonalInternship :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A faculty graduate of the older study system. -/
def preBologna : Case := { witness with education := .faculty false }

/-- The second situation of the same articles: a faculty graduate of the older system who has done six months may sit
the exam under federal law and not under the cantonal one (one year). -/
theorem conflict_preBologna : GenuineConflict sixMonthExam cantonalInternship := by
  refine ⟨preBologna, ⟨⟨⟨rfl, Or.inl ⟨false, rfl⟩⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨6⟩, rfl, by show ¬ (12 ≤ 6); decide⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [sixMonthExam, List.mem_singleton] at he
  subst he
  simp [bolognaException, preBologna]

/-- Control: for secondary-school workers both laws ask six months; nothing collides. -/
theorem no_collision_secondary (c : Case) (h : c.education = .secondarySchool) :
    ¬ Collide bolognaExam cantonalInternship c ∧ ¬ Collide sixMonthExam cantonalInternship c := by
  constructor
  · intro ⟨⟨⟨_, he⟩, _⟩, _⟩
    rw [h] at he
    exact Education.noConfusion he
  · intro ⟨_, _, p, hp, hn⟩
    have hp' : p.internshipMonths = 6 := hp
    apply hn
    show cantonalMonths c.education ≤ p.internshipMonths
    rw [h, hp']
    decide

/-- Control: the higher-school level is not claimed; no federal norm here governs it. -/
theorem no_collision_higherSchool (c : Case) (h : c.education = .higherSchool) :
    ¬ Collide bolognaExam cantonalInternship c ∧ ¬ Collide sixMonthExam cantonalInternship c := by
  constructor
  · intro ⟨⟨⟨_, he⟩, _⟩, _⟩
    rw [h] at he
    exact Education.noConfusion he
  · intro ⟨⟨⟨_, he⟩, _⟩, _⟩
    rw [h] at he
    rcases he with ⟨_, he⟩ | he <;> exact Education.noConfusion he

end BihLaw.Findings.Bih0877
