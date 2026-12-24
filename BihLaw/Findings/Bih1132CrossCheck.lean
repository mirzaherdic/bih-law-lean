import BihLaw.Definitions

/-!
# BIH-1132, cross-check (MH-1231)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`, `docs/method/defects.md` "Formalizing a definition defect"). Act: Zakon o srednjem
strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 2/25).

**Claim.** 'Mentor' is defined twice for the whole law: čl. 3 st. 1 tač. m (employed at the business entity, or a person
who independently carries out an activity) and čl. 27 st. 1 (employed at the business entity). `failure: unsatisfiable`.

## The set

* `defM` (čl. 3 st. 1 tač. m) and `defCl27` (čl. 27 st. 1) are the definitions of 'mentor'. The other uses of the word
  (čl. 3 tač. j, čl. 5, 26, 27 st. 2–4, 30, 34, 52) apply it. Čl. 27 st. 2 and 3 (training before a person may do a
  mentor's work) set a condition for doing the work, not who a mentor is.
* `defPS` (čl. 3 st. 1 tač. l) defines 'poslovni subjekt', the term both use.

'Praktična nastava' (tač. j) and the plan of its realization (tač. o) are the same in both definitions of 'mentor' and
enter as facts, within the task fields.

## Readings

Written into `readings`. On `Cl27.description` (čl. 27 st. 1 only describes the usual mentor) the set has a meaning
(`description_satisfiable`): the finding depends on `Cl27.definition`, the claim's reading.

Tač. l lists 'osoba koja samostalno obavlja djelatnost' **and** 'obrtnik' as alternatives, while tač. m names only the
first. So `witness` is a self-employed person who is no craftsman, and the result does not depend on whether a craftsman
is one who 'samostalno obavlja djelatnost'; `craftsman_fails` shows the same for a craftsman read as such.
-/

namespace BihLaw.Findings.Bih1132CrossCheck

open BihLaw.Definitions

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article }

inductive Term where
  /-- 'mentor' (čl. 3 st. 1 tač. m, čl. 27 st. 1) -/
  | mentor
  /-- 'poslovni subjekt' (čl. 3 st. 1 tač. l) -/
  | poslovniSubjekt
  deriving DecidableEq, Repr

/-- What čl. 3 st. 1 tač. l asks about someone who may be a business entity. -/
structure Subjekt where
  /-- 'gospodarsko društvo, ustanova' -/
  drustvoIliUstanova : Bool
  /-- 'osoba koja samostalno obavlja djelatnost' -/
  samostalnoObavljaDjelatnost : Bool
  /-- 'obrtnik' -/
  obrtnik : Bool
  /-- 'ispunjava propisane uvjete za organizaciju i izvođenje praktične nastave' -/
  ispunjavaUvjete : Bool
  deriving DecidableEq, Repr

/-- A person or organization, by the facts the definitions use. -/
structure Thing where
  self : Subjekt
  /-- the employer, if the person is employed ('zaposlena kod') -/
  poslodavac : Option Subjekt
  /-- where the practical training is held -/
  mjestoNastave : Option Subjekt
  /-- tač. m: 'odgovorna za organizaciju, vođenje i praćenje provođenja praktične nastave … u skladu s planom
  realizacije' -/
  odgovorna : Bool
  /-- čl. 27 st. 1: 'zadužena za provedbu praktične nastave s učenicima u skladu s nastavnim planom i strukovnim
  kurikulom' -/
  zaduzena : Bool
  deriving DecidableEq, Repr

/-- An employer or a place of training looked at by itself. -/
def Subjekt.thing (f : Subjekt) : Thing :=
  { self := f, poslodavac := none, mjestoNastave := none, odgovorna := false, zaduzena := false }

/-- `o` is given and is a 'poslovni subjekt' under the assignment `m`. -/
def jePS (m : Term → Thing → Bool) : Option Subjekt → Bool
  | none => false
  | some f => m .poslovniSubjekt f.thing

def defPS : Definition Term Thing :=
  { term := .poslovniSubjekt, source := zzh "čl. 3 st. 1 tač. l",
    scope := "Pojmovi koji se koriste u ovom Zakonu imaju sljedeće značenje",
    quote := "Poslovni subjekt je gospodarsko društvo, ustanova, osoba koja samostalno obavlja djelatnost ili obrtnik koji ispunjava propisane uvjete za organizaciju i izvođenje praktične nastave.",
    meaning := fun _ x =>
      (x.self.drustvoIliUstanova || x.self.samostalnoObavljaDjelatnost || x.self.obrtnik) &&
        x.self.ispunjavaUvjete }

/-- Employed at a business entity, or self-employed; and responsible for the training held at a business entity. -/
def defM : Definition Term Thing :=
  { term := .mentor, source := zzh "čl. 3 st. 1 tač. m",
    scope := "Pojmovi koji se koriste u ovom Zakonu imaju sljedeće značenje",
    quote := "Mentor je osoba zaposlena kod poslovnog subjekta ili osoba koja samostalno obavlja djelatnost, odgovorna za organizaciju, vođenje i praćenje provođenja praktične nastave kod poslovnog subjekta u skladu s planom realizacije.",
    meaning := fun m x =>
      (jePS m x.poslodavac || x.self.samostalnoObavljaDjelatnost) && x.odgovorna && jePS m x.mjestoNastave }

/-- Employed at a business entity and charged with carrying out the training with pupils. -/
def defCl27 : Definition Term Thing :=
  { term := .mentor, source := zzh "čl. 27 st. 1", scope := "",
    quote := "Mentor je osoba koja je zaposlena kod poslovnog subjekta i koja je zadužena za provedbu praktične nastave s učenicima u skladu s nastavnim planom i strukovnim kurikulom.",
    meaning := fun m x => jePS m x.poslodavac && x.zaduzena }

/-- How čl. 27 st. 1 is read. -/
inductive Cl27 where
  /-- a full definition of 'mentor' for the whole law (the claim's reading) -/
  | definition
  /-- a description of the usual mentor and the mentor's task; čl. 3 alone defines the term -/
  | description
  deriving DecidableEq, Repr

def readings (r : Cl27) : List Reading :=
  [ { words := "Mentor je osoba koja je zaposlena kod poslovnog subjekta", source := zzh "čl. 27 st. 1",
      taken := match r with
        | .definition => "a full definition of 'mentor' for the whole law, beside čl. 3 st. 1 tač. m"
        | .description => "a description of the usual mentor; čl. 3 st. 1 tač. m alone defines the term",
      why := "it has the form of a definition ('Mentor je osoba koja') and names no narrower scope, and čl. 30 st. 1 tač. b refers to čl. 27 for the mentor; the act does not say which it is. On description the set has a meaning (description_satisfiable)" },
    { words := "osoba zaposlena kod poslovnog subjekta ili osoba koja samostalno obavlja djelatnost",
      source := zzh "čl. 3 st. 1 tač. m",
      taken := "a person who independently carries out an activity is not, by that alone, employed at a business entity",
      why := "tač. m names the two as alternatives ('ili'); if the self-employed counted as employed at their own business the second would add nothing" } ]

def mentorSet (r : Cl27) : DefinitionSet Term Thing :=
  { defs := (match r with | .definition => [defCl27] | .description => []) ++ [defM, defPS],
    defined := fun t => by cases r <;> cases t <;> simp [defCl27, defM, defPS],
    readings := readings r }

/-- The business of a self-employed person that meets the prescribed conditions (it also employs a trained mentor of
other pupils, čl. 30 st. 1 tač. b, so that this does not depend on the person's own status). -/
def djelatnost : Subjekt :=
  { drustvoIliUstanova := false, samostalnoObavljaDjelatnost := true, obrtnik := false, ispunjavaUvjete := true }

/-- The self-employed person, employed by nobody, responsible for the pupils' practical training held there and
carrying it out in person. -/
def witness : Thing :=
  { self := djelatnost, poslodavac := none, mjestoNastave := some djelatnost, odgovorna := true, zaduzena := true }

/-- A thing on which tač. m holds through self-employment, and čl. 27 st. 1 fails for want of an employer, admits no
meaning. -/
theorem fails_at (x : Thing) (f : Subjekt) (hs : x.self.samostalnoObavljaDjelatnost = true)
    (he : x.poslodavac = none) (ho : x.odgovorna = true) (hp : x.mjestoNastave = some f)
    (hf : defPS.meaning (fun _ _ => false) f.thing = true) :
    ∀ m, ¬ (mentorSet .definition).Satisfied m := by
  intro m hm
  have h27 := congrFun (hm defCl27 (by simp [mentorSet])) x
  have h3 := congrFun (hm defM (by simp [mentorSet])) x
  have hps : m .poslovniSubjekt f.thing = true := (congrFun (hm defPS (by simp [mentorSet])) f.thing).trans hf
  simp only [defCl27, defM, jePS, he, hs, ho, hp, hps] at h27 h3
  rw [h27] at h3
  simp at h3

/-- On the claim's reading no meaning satisfies the set: `witness` is a mentor by čl. 3 st. 1 tač. m and not by
čl. 27 st. 1. -/
theorem defect : DefinitionUnsatisfiable (mentorSet .definition) :=
  unsatisfiable_of (fun m hm => fails_at witness djelatnost rfl rfl rfl rfl rfl m hm)

/-- A craftsman's workshop that meets the prescribed conditions. -/
def obrt : Subjekt := { djelatnost with obrtnik := true }

/-- The claim's craftsman, employed by nobody, who trains pupils in his own workshop. -/
def craftsman : Thing := { witness with self := obrt, mjestoNastave := some obrt }

/-- The claim's craftsman, read as one who also 'samostalno obavlja djelatnost': the definitions disagree there too. -/
theorem craftsman_fails (m : Term → Thing → Bool) (hps : m .poslovniSubjekt = defPS.meaning m) :
    defM.meaning m craftsman = true ∧ defCl27.meaning m craftsman = false := by
  have h : m .poslovniSubjekt obrt.thing = true := congrFun hps obrt.thing
  constructor
  · simp [defM, craftsman, jePS, witness, obrt, djelatnost] at h ⊢
    exact h
  · rfl

/-- The meaning on the description reading: čl. 3 alone. -/
def descM : Term → Thing → Bool
  | .poslovniSubjekt, x => defPS.meaning (fun _ _ => false) x
  | .mentor, x => defM.meaning (fun _ y => defPS.meaning (fun _ _ => false) y) x

/-- On the description reading the set is satisfiable: no defect. -/
theorem description_satisfiable : ¬ DefinitionUnsatisfiable (mentorSet .description) := by
  apply not_unsatisfiable_of_satisfied (m := descM)
  intro d hd
  simp only [mentorSet, List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at hd
  rcases hd with rfl | rfl
  · funext x
    obtain ⟨_, e, p, _, _⟩ := x
    cases e <;> cases p <;> rfl
  · rfl

end BihLaw.Findings.Bih1132CrossCheck
