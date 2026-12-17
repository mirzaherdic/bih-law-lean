import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0151 (rejected): health care of athletes over 15 outside compulsory insurance (Pravilnik o osnovama standarda i normativa čl. 38 st. 2) vs only care aimed at sports ability excluded (ZZO čl. 71 tač. 20, čl. 27 tač. 2)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; the corpus's
consolidation; čl. 27 and 71 tač. 20 unchanged by 67/26), the Правилник о основама стандарда и норматива
здравствене заштите из обавезног здравственог осигурања (Službeni glasnik Republike Srpske 48/24, no amendment), the
Zakon o sportu Republike Srpske (79/20, no amendment) and the Правилник о здравственој заштити спортиста (47/21, no
amendment). Formalized in MH-448.

The law: care 'na teret sredstava obaveznog zdravstvenog osiguranja' comprises among other things 'prehospitalno i
hospitalno hitno zbrinjavanje, dijagnostičke procedure, liječenje, …' (čl. 27 tač. 2); not provided within compulsory
insurance is 'zdravstvena zaštita profesionalnih sportista i amaterskih sportista starijih od 15 godina koja ima za
cilj utvrđivanje ili poboljšanje sportske sposobnosti' (čl. 71 tač. 20).

The standards rulebook čl. 38 (section '5. Стандарди и нормативи здравствене заштите радника и спортиста'): st. 1
'Здравствену заштиту радника на раду обезбјеђује послодавац из својих средстава.'; st. 2 '… здравствена заштита
професионалних спортиста и аматерских спортиста узраста преко 15 година обезбјеђује се изван система обавезног
здравственог осигурања, у складу са законом којим се уређује област спорта.' Čl. 39–40 set the teams of occupational
and sports medicine and of the Zavod za medicinu rada i sporta.

Two readings of čl. 38 st. 2.
* Literally (`Reading.allCare`), all health care of athletes over 15, an appendectomy included, is outside
  compulsory insurance. It then collides with ZZO čl. 27 and 71 (`literal_collides`), and also with the law it says
  it follows: the Zakon o sportu čl. 33 st. 1, 'Sportista-amater može ostvariti prava iz zdravstvenog osiguranja, u
  skladu sa propisima kojima se uređuje obavezno zdravstveno osiguranje' (`literal_against_sports_law`).
* In its context (`Reading.sportsMedical`), st. 2 concerns sports-medical care, as st. 1 concerns occupational care
  ('радника на раду', not all care of workers): the section is on occupational and sports medicine, and the care
  'у складу са законом којим се уређује област спорта' is the care that law regulates: the assessment of health
  fitness by systematic examinations (Zakon o sportu čl. 120–123, paid by the Ministry, sports organisations,
  athletes or local self-government; the Pravilnik o zdravstvenoj zaštiti sportista 47/21 covers only those
  examinations and the fitness assessment, čl. 1, 5–14). That is care 'koja ima za cilj utvrđivanje ili poboljšanje
  sportske sposobnosti', which ZZO čl. 71 tač. 20 excludes too, and then nothing collides (`compatible`).

The second reading is the rulebook's: the first makes it contradict the very law it names as its measure, and reads
st. 2 unlike st. 1 of the same article. The finding is rejected.

Modelling choices.
* Situation: an insured person: whether a professional or an amateur athlete, the age in years, and whether the care
  needed aims to establish or improve sports ability. Being insured is taken as given (a child under ZZO čl. 19–20,
  a professional athlete under čl. 15 tač. 12).
* Conduct: whether the care is financed within compulsory insurance or outside it.
* The law norm is čl. 27 (care within the content of the right, here all care of the model) with čl. 71 tač. 20 as
  its `Exception`. The other exclusions of čl. 71 are left out of both readings alike.
* The sports law norm is a permission whose scope is the amateur and the ZZO's own conditions ('u skladu sa
  propisima kojima se uređuje obavezno zdravstveno osiguranje'), so it carries the same exception.
-/

namespace BihLaw.Findings.Bih0151

/-- An insured person needing health care. -/
structure Case where
  /-- A professional athlete ('profesionalni sportista'). -/
  professional : Bool
  /-- An amateur athlete ('sportista-amater', 'amaterski sportista'). -/
  amateur : Bool
  /-- Age in completed years. -/
  age : Nat
  /-- The care 'ima za cilj utvrđivanje ili poboljšanje sportske sposobnosti' (ZZO čl. 71 tač. 20): fitness
  assessment, systematic examinations for sport, training of sports ability. -/
  aimsAtSportsAbility : Bool
  deriving Repr

/-- How the care is financed. -/
inductive Financing where
  | withinInsurance
  | outsideInsurance
  deriving Repr, DecidableEq

/-- The readings of rulebook čl. 38 st. 2. -/
inductive Reading where
  /-- All health care of athletes over 15. -/
  | allCare
  /-- Sports-medical care: the care the sports law regulates, aimed at establishing or improving sports ability. -/
  | sportsMedical
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања",
    gazette := "Službeni glasnik Republike Srpske 48/24", article }

def sportSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o sportu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 79/20", article }

/-- A professional or amateur athlete over 15. -/
def athleteOver15 (c : Case) : Prop := (c.professional = true ∨ c.amateur = true) ∧ 15 < c.age

/-- ZZO čl. 71 tač. 20: "zdravstvena zaštita profesionalnih sportista i amaterskih sportista starijih od 15 godina
koja ima za cilj utvrđivanje ili poboljšanje sportske sposobnosti". -/
def sportsAbilityExcluded : Exception Case :=
  { source := zzoSource "čl. 71 tač. 20", holds := fun c => athleteOver15 c ∧ c.aimsAtSportsAbility = true }

/-- ZZO čl. 27 tač. 2: "Sadržaj prava na zdravstvenu zaštitu koje se … može koristiti … na teret sredstava obaveznog
zdravstvenog osiguranja … čine: … 2) prehospitalno i hospitalno hitno zbrinjavanje, dijagnostičke procedure,
liječenje, …".

Conditions encoded: an insured person needing care (every case of the model). Exception: čl. 71 tač. 20.
Compliant: the care is financed within compulsory insurance. -/
def lawWithin : Norm Case Financing :=
  { source := zzoSource "čl. 27 tač. 2"
    scope := fun _ => True
    exceptions := [sportsAbilityExcluded]
    deontic := .duty fun _ f => f = .withinInsurance }

/-- The care rulebook čl. 38 st. 2 puts outside insurance, on a reading. -/
def coveredByRulebook : Reading → Case → Prop
  | .allCare, c => athleteOver15 c
  | .sportsMedical, c => athleteOver15 c ∧ c.aimsAtSportsAbility = true

/-- Rulebook čl. 38 st. 2: "… здравствена заштита професионалних спортиста и аматерских спортиста узраста преко 15
година обезбјеђује се изван система обавезног здравственог осигурања, у складу са законом којим се уређује област
спорта."

Conditions encoded: a professional or amateur athlete over 15, and on the contextual reading care aimed at sports
ability. Compliant: the care is financed outside compulsory insurance. -/
def rulebookOutside (r : Reading) : Norm Case Financing :=
  { source := rulebookSource "čl. 38 st. 2"
    scope := coveredByRulebook r
    deontic := .duty fun _ f => f = .outsideInsurance }

/-- Zakon o sportu čl. 33 st. 1: "Sportista-amater može ostvariti prava iz zdravstvenog osiguranja, u skladu sa
propisima kojima se uređuje obavezno zdravstveno osiguranje."

Conditions encoded: an amateur athlete; 'u skladu sa propisima …' brings in the ZZO's exclusion of čl. 71 tač. 20 as
an exception. Allows: the care is financed within compulsory insurance. -/
def sportsLawAmateur : Norm Case Financing :=
  { source := sportSource "čl. 33 st. 1"
    scope := fun c => c.amateur = true
    exceptions := [sportsAbilityExcluded]
    deontic := .permission fun _ f => f = .withinInsurance }

/-- A 16-year-old amateur footballer needs hospital treatment for appendicitis. -/
def appendicitis : Case :=
  { professional := false, amateur := true, age := 16, aimsAtSportsAbility := false }

theorem appendicitis_not_excluded : ∀ e ∈ [sportsAbilityExcluded], ¬ e.holds appendicitis := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  simp [sportsAbilityExcluded, appendicitis]

/-- On the literal reading the rulebook collides with the law on the appendectomy. -/
theorem literal_collides : Collide lawWithin (rulebookOutside .allCare) appendicitis :=
  ⟨⟨trivial, appendicitis_not_excluded⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, by decide⟩,
    fun _ ⟨h1, h2⟩ => Financing.noConfusion (h1.symm.trans h2)⟩

/-- On the literal reading the rulebook also collides with the sports law it says it follows. -/
theorem literal_against_sports_law : Collide sportsLawAmateur (rulebookOutside .allCare) appendicitis :=
  ⟨⟨rfl, appendicitis_not_excluded⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, by decide⟩,
    .withinInsurance, rfl, fun h => Financing.noConfusion h⟩

/-- On the contextual reading the rulebook never collides with the law: it puts outside insurance exactly care the
law excludes. -/
theorem compatible (c : Case) : ¬ Collide lawWithin (rulebookOutside .sportsMedical) c := by
  intro ⟨⟨_, hex⟩, ⟨hr, _⟩, _⟩
  exact hex sportsAbilityExcluded (List.mem_singleton.mpr rfl) hr

/-- Nor with the sports law. -/
theorem compatible_sports_law (c : Case) : ¬ Collide sportsLawAmateur (rulebookOutside .sportsMedical) c := by
  intro ⟨⟨_, hex⟩, ⟨hr, _⟩, _⟩
  exact hex sportsAbilityExcluded (List.mem_singleton.mpr rfl) hr

/-- So, on the rulebook's reading, it is in no genuine conflict with the law in any situation. -/
theorem no_genuine (c : Case) : ¬ GenuineConflictAt lawWithin (rulebookOutside .sportsMedical) c :=
  fun h => compatible c h.1

end BihLaw.Findings.Bih0151
