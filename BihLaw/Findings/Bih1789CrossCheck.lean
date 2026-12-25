import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1789, cross-check (MH-1588)

Second formalization, written without reading `BihLaw.Findings.Bih1789` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/fbih/zakon-o-udruzenjima-i-fondacijama/` and
`corpus/canton-sarajevo/zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo/`.

**The federal law** (45/02), čl. 11 st. 1: "Udruženje mogu osnovati najmanje tri fizička odnosno pravna lica koja su
državljani Bosne i Hercegovine, ili stranci koji su stalno nastanjeni ili borave duže od jedne godine na teritoriji
Federacije sami ili zajedno s građanima Federacije." Čl. 2 st. 1: an association is any voluntary form of joining
for a common or general interest, not for profit.

**The cantonal law** (11/10):

* čl. 8 st. 1: "Studentsku organizaciju mogu osnovati najmanje pet studenta koji su u posljednje dvije studijske godine
  skupili minimalno šezdeset ECTS kredita odnosno pet studenata koji nisu obnovili dva puta jednu godinu studija (studenti
  koji studiraju po starom nastavnom planu i programu)."
* čl. 8 st. 2: students of all cycles and of either curriculum may be founders if they meet st. 1.
* čl. 2 st. 1 tač. a: a student is enrolled at an accredited and licensed institution.
* čl. 7 st. 1 and 2: founding is done as the federal law and this law say, at such institutions of the canton.
* čl. 13 st. 2: "Na visokoškolskim ustanovama studenti mogu osnovati i druge studentske organizacije čija je djelatnost
  zaštita prava i interesa studenata, poboljšanje uvjeta studiranja i druga djelatnost u vezi sa statusom studenta."

**Readings.**

* 'mogu osnovati najmanje pet' sets a condition for founding: fewer than five may not found a student organisation. As a
  mere permission for groups of five it would say nothing the federal law does not already allow.
* 'odnosno' splits the students by curriculum, each measured by its own test; st. 2 lets both kinds be founders
  together, so founders who pass their own test are counted together. The witness does not depend on this.
* Every founder must meet the condition: st. 2 lets students be founders 'uz ispunjavanje uslova iz stava (1)'. As first
  written (before the comparison) `fiveStudents` counted only the qualified founders and let a sixth one without the
  credits join; corrected after the comparison with the first module. The witnesses and the results are the same.
* Čl. 7 st. 1 sends founding to both laws. Read as 'both sets of conditions apply', it repeats the cantonal condition; it
  does not take the permission of the federal law away, which a cantonal law cannot do.

**Priority.** Two legal orders. Čl. 6 of the cantonal law ("ukoliko ovim zakonom nije drugačije određeno") is encoded as
`overrides` and has no effect across legal orders; the federal čl. 11 has no clause by which it yields.
-/

namespace BihLaw.Findings.Bih1789CrossCheck

open BihLaw

/-- One founder. -/
structure Osnivac where
  /-- a citizen of BiH (or a domestic legal person) -/
  drzavljaninBiH : Bool
  /-- a foreigner permanently settled in the Federation, or staying there for more than a year -/
  stranacNastanjen : Bool
  /-- a student of an accredited and licensed institution (cantonal čl. 2 st. 1 tač. a) -/
  student : Bool
  /-- studies under the old curriculum -/
  stariPlan : Bool
  /-- ECTS credits collected in the last two study years -/
  ects : Nat
  /-- has repeated one year of study twice -/
  dvaputObnovio : Bool

/-- Eligible under federal čl. 11 st. 1. -/
def Osnivac.federalno (o : Osnivac) : Bool := o.drzavljaninBiH || o.stranacNastanjen

/-- Qualified under cantonal čl. 8 st. 1: 60 ECTS in the last two years, or, under the old curriculum, no year repeated
twice. -/
def Osnivac.kantonalno (o : Osnivac) : Bool :=
  o.student && (if o.stariPlan then !o.dvaputObnovio else decide (60 ≤ o.ects))

/-- A group that wants to found an association. -/
structure Situation where
  osnivaci : List Osnivac
  /-- a voluntary, non-profit association for a common or general interest (federal čl. 2 st. 1), with aims the law
  allows (čl. 3) -/
  udruzenje : Bool
  /-- at an accredited and licensed higher education institution of Kanton Sarajevo (cantonal čl. 7 st. 2) -/
  naVisokoskolskojUstanovi : Bool
  /-- for the protection of students' rights and interests, better conditions of study or other work connected with
  the status of student (cantonal čl. 13 st. 2) -/
  studentskaDjelatnost : Bool

/-- What the group does. -/
inductive Postupak where
  | osniva
  | odustaje
  deriving Repr, DecidableEq

def federalSource : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o udruženjima i fondacijama"
    gazette := "Službene novine Federacije BiH 45/02"
    article := "čl. 11 st. 1" }

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo"
    rank := .law
    act := "Zakon o studentskom organizovanju na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 11/10"
    article := "čl. 8 st. 1" }

/-- Federal čl. 11 st. 1: at least three founders, each a citizen of BiH or a settled foreigner, may found an
association. -/
def mayFound : Norm Situation Postupak :=
  { source := federalSource
    enacted := 20020928
    scope := fun s =>
      s.udruzenje = true ∧ 3 ≤ s.osnivaci.length ∧ s.osnivaci.all Osnivac.federalno = true
    deontic := .permission fun _ _ => True }

/-- Cantonal čl. 8 st. 1 with čl. 7 st. 2 and čl. 13 st. 2: a student organisation at an institution of the canton may be
founded only by at least five students, and every founder meets the study condition (st. 2). -/
def fiveStudents : Norm Situation Postupak :=
  { source := cantonalSource
    enacted := 20100515
    scope := fun s => s.naVisokoskolskojUstanovi = true ∧ s.studentskaDjelatnost = true
    overrides := fun src => src.act = federalSource.act
    deontic := .duty fun s c => c = .osniva →
      5 ≤ s.osnivaci.length ∧ s.osnivaci.all Osnivac.kantonalno = true }

/-- A student and citizen of BiH with all 120 credits of the last two years. -/
def uspjesan : Osnivac :=
  { drzavljaninBiH := true
    stranacNastanjen := false
    student := true
    stariPlan := false
    ects := 120
    dvaputObnovio := false }

/-- Three such students want to found an association for students' rights at a faculty in Sarajevo. -/
def witness : Situation :=
  { osnivaci := List.replicate 3 uspjesan
    udruzenje := true
    naVisokoskolskojUstanovi := true
    studentskaDjelatnost := true }

theorem unsettled : ¬ Settled mayFound fiveStudents ∧ ¬ Settled fiveStudents mayFound :=
  unsettled_of_order_ne (by simp [mayFound, fiveStudents, federalSource, cantonalSource]) (fun h => h) (fun h => h)

/-- **The conflict.** In `witness` three citizens of BiH may found an association under federal čl. 11 st. 1. What they
found is a student organisation at an institution of the canton, for which čl. 8 st. 1 asks for five. Even with the best
study results three are too few. -/
theorem conflict : GenuineConflict mayFound fiveStudents := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .osniva, trivial, ?_⟩, unsettled⟩
  intro h
  exact absurd (h rfl) (by decide)

/-- Five students, one of them with 50 credits in the last two years. -/
def witnessCredits : Situation :=
  { witness with osnivaci := { uspjesan with ects := 50 } :: List.replicate 4 uspjesan }

/-- The study condition collides by itself: five founders, one of them short of credits. -/
theorem conflict_on_credits : GenuineConflict mayFound fiveStudents := by
  refine ⟨witnessCredits, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .osniva, trivial, ?_⟩, unsettled⟩
  intro h
  exact absurd (h rfl) (by decide)

/-- Control: with five qualified students nothing collides. -/
theorem no_collision_with_five (s : Situation) (h : 5 ≤ s.osnivaci.length)
    (h' : s.osnivaci.all Osnivac.kantonalno = true) : ¬ Collide mayFound fiveStudents s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨h, h'⟩

end BihLaw.Findings.Bih1789CrossCheck
