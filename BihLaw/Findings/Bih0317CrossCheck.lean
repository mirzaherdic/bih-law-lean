import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0317, cross-check (MH-592)

Second formalization, written without reading `BihLaw.Findings.Bih0317` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23,
59/26):

* čl. 104 st. 1: "Poslove nastavnika može da obavlja lice koje, osim opštih uslova utvrđenih opštim propisom o
  radu, ispunjava i sljedeće posebne uslove: 1) ima završen najmanje prvi ciklus studijskog programa u
  četvorogodišnjem trajanju, sa ostvarenih najmanje 240 ECTS bodova ili ekvivalent i stručno zvanje u određenoj
  oblasti, 2) ima ljekarsko uvjerenje o psihičkoj i fizičkoj sposobnosti za rad sa učenicima, 3) ima položen
  stručni ispit za rad u nastavi, osim ako se javni konkurs raspisuje za prijem pripravnika."
* čl. 103 st. 2: "Na prava i dužnosti zaposlenih u školi koje nisu uređene ovim zakonom primjenjuje se opšti
  propis o radu …"
* čl. 102 st. 4: no one convicted, or against whom criminal proceedings are pending, for the listed offences,
  nor anyone in the register of persons convicted of the sexual abuse of children, may work in a school (an
  exception to the permission; the witness is none of them).
* čl. 108 st. 5: "Ministar donosi pravilnik o postupku za prijem u radni odnos u srednjoj školi i načinu bodovanja
  kriterijuma za prijem." The rulebook is to regulate the procedure and the scoring; the law gives it no power to
  add conditions of eligibility, and čl. 104 st. 1 has no clause giving way to it.

**General labour law** (the "opšti propis o radu"). Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18,
91/21, 119/21, 112/23, 39/24, 28/26, 59/26):

* čl. 26: "Radni odnos može da se zasnuje sa licem koje ima najmanje 15 godina, odgovarajuću zdravstvenu
  sposobnost i koje ispunjava druge uslove utvrđene posebnim zakonom, opštim aktom poslodavca, aktom o
  sistematizaciji ili posebnom odlukom poslodavca." A ministerial rulebook is not among these sources.
* čl. 31: "Strani državljanin ili lice bez državljanstva može da zasnuje radni odnos pod uslovima utvrđenim ovim
  zakonom i posebnim zakonom."
* čl. 2 st. 3: the law applies to employed foreigners working in the Republic.

**Special law on foreigners.** Zakon o zapošljavanju stranih državljana i lica bez državljanstva (Službeni glasnik
Republike Srpske 24/09, 117/11, 56/22): čl. 1 st. 2 (a foreigner is anyone without the citizenship of Republika
Srpska or of Bosnia and Herzegovina), čl. 4 (a foreigner needs a work permit from the Zavod), čl. 10 st. 2:
"Stranci sa odobrenim stalnim boravkom u BiH, stranci sa odobrenom međunarodnom zaštitom u BiH i stranci sa
odobrenom privremenom zaštitom imaju pravo na rad u Republici Srpskoj kao i njeni građani, bez obaveze
pribavljanja radne dozvole."

*Reading.* Citizenship is not a condition of the general labour law, of the special law on foreigners or of the
education law. A foreigner meets the labour law's conditions for foreigners with a work permit, or without one
under čl. 10 st. 2. So a foreigner with permanent residence in BiH who meets the special conditions of čl. 104
st. 1 may do a teacher's work and may be hired after the public competition.

**Bylaw.** Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем
(Službeni glasnik Republike Srpske 24/19; under Zakon čl. 108 st. 5, preamble). Čl. 1: the procedure of hiring "у
јавним средњим школама"; čl. 2: hiring of teachers, professional associates, secretaries and accountants.

* čl. 5 st. 1 tač. 1: "Општи услови које кандидат треба да испуњава приликом пријављивања на јавни конкурс су:
  1) да је држављанин Републике Српске или Босне и Херцеговине, а то се доказује увјерењем о држављанству,"
* čl. 7 st. 2–3: the commission checks whether the candidate meets the conditions of the competition; incomplete
  applications are not considered and are rejected.

*Reading.* A candidate who is not a citizen of Republika Srpska or of BiH does not meet a general condition of
applying and so cannot be admitted to the selection or hired through the competition.

**Conduct.** Whether the public school admits the candidate to the selection as one who meets the conditions of
the competition (and so may hire the candidate as a teacher).
-/

namespace BihLaw.Findings.Bih0317CrossCheck

open BihLaw

/-- A foreigner's position under the Zakon o zapošljavanju stranih državljana i lica bez državljanstva. -/
inductive ForeignStatus where
  /-- a citizen of Republika Srpska or of BiH (not a foreigner, čl. 1 st. 2) -/
  | citizen
  /-- a foreigner with approved permanent residence in BiH (čl. 10 st. 2) -/
  | permanentResidence
  /-- a foreigner with approved international or temporary protection in BiH (čl. 10 st. 2) -/
  | protection
  /-- a foreigner with a work permit issued by the Zavod (čl. 4) -/
  | workPermit
  /-- a foreigner with none of these -/
  | none
  deriving Repr, DecidableEq

/-- The foreigner meets the labour law's conditions for foreigners (Zakon o radu čl. 31 with Zakon o
zapošljavanju stranaca čl. 4 and čl. 10 st. 2); a citizen is not a foreigner. -/
def ForeignStatus.mayWork : ForeignStatus → Bool
  | .none => false
  | _ => true

/-- An RS citizen or a BiH citizen (Pravilnik čl. 5 st. 1 tač. 1). -/
def ForeignStatus.isCitizen : ForeignStatus → Bool
  | .citizen => true
  | _ => false

structure Situation where
  /-- a public secondary school in the RS (Pravilnik čl. 1) -/
  rsPublicSecondary : Bool
  /-- a public competition for a teacher's post (Zakon čl. 106 st. 1; Pravilnik čl. 2) -/
  teacherCompetition : Bool
  /-- the competition is for a trainee (pripravnik) -/
  traineeCompetition : Bool
  /-- the candidate's age in years -/
  age : Nat
  /-- appropriate health capacity (Zakon o radu čl. 26) -/
  healthCapacity : Bool
  /-- other conditions of the employer's general act, systematisation act or decision (Zakon o radu čl. 26) -/
  employerConditions : Bool
  status : ForeignStatus
  /-- first cycle of four years, at least 240 ECTS or equivalent, with a professional title (čl. 104 st. 1 tač. 1) -/
  degree240 : Bool
  /-- medical certificate of fitness to work with pupils (čl. 104 st. 1 tač. 2) -/
  medicalCertificate : Bool
  /-- passed the professional exam for teaching (čl. 104 st. 1 tač. 3) -/
  professionalExam : Bool
  /-- barred by Zakon čl. 102 st. 4 (conviction, pending proceedings for the listed offences, register) -/
  criminalBar : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the school admits the candidate to the selection as meeting the conditions (and may hire) -/
  admitted : Bool
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Zakon čl. 102 st. 4: "Rad u školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je
protiv njega pokrenut krivični postupak za krivična djela …, niti lice koje se vodi u Registru …". -/
def criminalException : Exception Situation :=
  { source := zsov "čl. 102 st. 4", holds := fun s => s.criminalBar = true }

/-- Zakon čl. 104 st. 1 with čl. 103 st. 2, Zakon o radu čl. 26 and čl. 31, and Zakon o zapošljavanju stranaca
čl. 4 and čl. 10 st. 2. Conditions: a teacher's post in an RS secondary school; at least 15 years and appropriate
health capacity; the employer's own conditions; for a foreigner, a work permit or an exemption of čl. 10 st. 2;
the 240-ECTS degree, the medical certificate, and the professional exam unless the competition is for a trainee.
Exception: čl. 102 st. 4. Permission: the person may do a teacher's work, so the school may admit and hire. -/
def lawPermission : Norm Situation Conduct :=
  { source := zsov "čl. 104 st. 1",
    scope := fun s =>
      s.rsPublicSecondary = true ∧ s.teacherCompetition = true ∧
      15 ≤ s.age ∧ s.healthCapacity = true ∧ s.employerConditions = true ∧
      s.status.mayWork = true ∧
      s.degree240 = true ∧ s.medicalCertificate = true ∧
      (s.professionalExam = true ∨ s.traineeCompetition = true),
    exceptions := [criminalException],
    deontic := .permission fun _ c => c.admitted = true }

/-- Pravilnik čl. 5 st. 1 tač. 1 (with čl. 1, čl. 2 and čl. 7 st. 2–3): "Општи услови које кандидат треба да
испуњава приликом пријављивања на јавни конкурс су: 1) да је држављанин Републике Српске или Босне и
Херцеговине". Conditions: a public competition of an RS public secondary school for a teacher's post; the
candidate is not a citizen of Republika Srpska or of BiH. Duty: the candidate is not admitted. -/
def bylawCitizenship : Norm Situation Conduct :=
  { source := pravilnik "čl. 5 st. 1 tač. 1",
    scope := fun s =>
      s.rsPublicSecondary = true ∧ s.teacherCompetition = true ∧ s.status.isCitizen = false,
    deontic := .duty fun _ c => c.admitted = false }

/-- A foreign national with approved permanent residence in BiH, 30 years old and healthy, with a four-year
240-ECTS degree and a professional title, a medical certificate and the professional exam, with no criminal bar,
applying to an RS public secondary school's competition for an experienced teacher. -/
def witness : Situation :=
  { rsPublicSecondary := true, teacherCompetition := true, traineeCompetition := false, age := 30,
    healthCapacity := true, employerConditions := true, status := .permanentResidence, degree240 := true,
    medicalCertificate := true, professionalExam := true, criminalBar := false }

theorem law_applies : lawPermission.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [lawPermission, List.mem_singleton] at he
  subst he
  simp [criminalException, witness]

theorem bylaw_applies : bylawCitizenship.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- Admitting the candidate is allowed by the law and forbidden by the rulebook. -/
theorem clash : Deontic.Clash lawPermission.deontic bylawCitizenship.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

/-- A law and a bylaw of the RS, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled lawPermission bylawCitizenship ∧ ¬ Settled bylawCitizenship lawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a foreigner with permanent residence in BiH who meets every condition of the general labour law
(age, health, the right to work without a work permit under Zakon o zapošljavanju stranaca čl. 10 st. 2) and the
special conditions of Zakon čl. 104 st. 1, applying to an RS public secondary school's competition for a teacher.
The law lets the candidate do a teacher's work; the rulebook makes RS or BiH citizenship a general condition of
applying. Admitting the candidate breaks the rulebook; refusing denies what the law allows. A law and its bylaw,
neither yielding: genuine (the bylaw is unlawful where it collides). -/
theorem conflict : GenuineConflict lawPermission bylawCitizenship :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-- Control: a citizen is outside the rulebook's condition. -/
theorem no_collision_citizen :
    ¬ Collide lawPermission bylawCitizenship { witness with status := .citizen } := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2.2 (by decide)

/-- Control: a foreigner with neither a work permit nor an exemption is outside the law's permission. -/
theorem no_collision_without_right_to_work :
    ¬ Collide lawPermission bylawCitizenship { witness with status := .none } := by
  intro ⟨ha, _, _⟩
  exact absurd ha.1.2.2.2.2.2.1 (by decide)

end BihLaw.Findings.Bih0317CrossCheck
