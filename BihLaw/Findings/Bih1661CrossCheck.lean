import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1661, cross-check (MH-1499)

Second formalization, written without reading `BihLaw.Findings.Bih1661` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1499 and the articles in `corpus/`.

**The period.** The laws have teachers and professional associates assessed "jedanput u dvije godine", with no exception for
those who worked less; the primary-school law fines a school that "jedanput u dvije godine ne ocijeni rad nastavnika" (čl. 91
st. 1 item 7). The rulebook assesses the work done "u periodu od dvije godine" (čl. 3 st. 1) and says of one who worked less than six months in
a teaching year that the work "ne ocjenjuje se u smislu stava (1) člana 3." (čl. 4 st. 2). The laws leave to the Ministry how the
assessment is done (čl. 64 st. 3; čl. 90 st. 3), not whether.

**How many short years.** Čl. 4 st. 2 says "u toku nastavne godine" and does not say whether one short year of the two is enough. The
witness worked under six months in each, so both readings cover it (`conflict`, `conflict_if_both_years_needed`).

**Work there was.** One who did no work in the period leaves nothing to assess; the situation type lets that be, but both scopes
require some work, so that the conflict does not rest on such a case.
-/

namespace BihLaw.Findings.Bih1661CrossCheck

open BihLaw

inductive School where
  | primary
  | secondary
  deriving DecidableEq, Repr

/-- Those both the laws and the rulebook name. The secondary-school law adds 'saradnici', whom the rulebook does not cover. -/
inductive Role where
  | teacher
  | professionalAssociate
  deriving DecidableEq, Repr

/-- A person's work in a two-year assessment period. -/
structure Period where
  school : School
  role : Role
  /-- employed for an indefinite time through the period -/
  permanent : Bool
  /-- whole months worked in the first and in the second teaching year -/
  monthsFirst : Nat
  monthsSecond : Nat
  deriving DecidableEq, Repr

/-- Whether the work is assessed for the period. -/
structure Conduct where
  assessed : Bool
  deriving DecidableEq, Repr

abbrev Worked (p : Period) : Prop := 0 < p.monthsFirst + p.monthsSecond

def primaryLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

def secondaryLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o srednjoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- The rulebook of the Ministry of education, adopted under čl. 64 of the primary-school law and čl. 90 of the
secondary-school law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw
    act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu"
    gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article }

/-- Primary-school law čl. 64 st. 1: "Za samostalno i uspješno izvršavanje poslova i zadataka i ostvarivanje odgojno-obrazovnog
rada, nastavnici i stručni saradnici ocjenjuju se jedanput u dvije godine." -/
def assessPrimary : Norm Period Conduct :=
  { source := primaryLaw "čl. 64 st. 1"
    scope := fun p => p.school = .primary ∧ p.permanent = true ∧ Worked p
    deontic := .duty fun _ c => c.assessed = true }

/-- Secondary-school law čl. 90 st. 1: "… nastavnici, stručni saradnici i saradnici ocjenjuju se jedanput u dvije godine." -/
def assessSecondary : Norm Period Conduct :=
  { source := secondaryLaw "čl. 90 st. 1"
    scope := fun p => p.school = .secondary ∧ p.permanent = true ∧ Worked p
    deontic := .duty fun _ c => c.assessed = true }

/-- Rulebook čl. 4 st. 2: "Rad nastavnika i stručnog saradnika koji je radio u odgojno-obrazovnim ustanovama manje od šest mjeseci u
toku nastavne godine ne ocjenjuje se u smislu stava (1) člana 3. ovoga pravilnika." Čl. 3 st. 1: the work is assessed "u periodu
od dvije godine". Permanent employment is not a condition of st. 2; it is in both scopes to leave short fixed-term work, for
which no two-year period need arise, out of the question. -/
def notAssessed : Norm Period Conduct :=
  { source := rulebook "čl. 4 st. 2"
    scope := fun p => p.permanent = true ∧ Worked p ∧ (p.monthsFirst < 6 ∨ p.monthsSecond < 6)
    deontic := .duty fun _ c => c.assessed = false }

/-- The same, if only short work in both years excludes the assessment. -/
def notAssessedBoth : Norm Period Conduct :=
  { notAssessed with scope := fun p => p.permanent = true ∧ Worked p ∧ p.monthsFirst < 6 ∧ p.monthsSecond < 6 }

/-- A permanently employed teacher of a primary school who, on a long leave between them, worked five months in each of the two
teaching years. -/
def witness : Period :=
  { school := .primary, role := .teacher, permanent := true, monthsFirst := 5, monthsSecond := 5 }

theorem clash (p : Period) : Deontic.Clash assessPrimary.deontic notAssessed.deontic p :=
  fun _ ⟨h, h'⟩ => Bool.noConfusion (h.symm.trans h')

/-- **The conflict.** The law has the witness assessed for the two years, the rulebook forbids it. -/
theorem conflict : GenuineConflict assessPrimary notAssessed :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, Or.inl (by decide)⟩, clash witness⟩,
    unsettled_of_rank_ne (by simp [assessPrimary, notAssessed, primaryLaw, rulebook]) id id⟩

/-- The same for a teacher of a secondary school. -/
theorem conflict_secondary : GenuineConflict assessSecondary notAssessed :=
  ⟨{ witness with school := .secondary },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, Or.inl (by decide)⟩, clash _⟩,
    unsettled_of_rank_ne (by simp [assessSecondary, notAssessed, secondaryLaw, rulebook]) id id⟩

/-- The conflict stays if both years have to be short. -/
theorem conflict_if_both_years_needed : GenuineConflict assessPrimary notAssessedBoth :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, by decide⟩, clash witness⟩,
    unsettled_of_rank_ne (by simp [assessPrimary, notAssessedBoth, notAssessed, primaryLaw, rulebook]) id id⟩

/-- Control: with six months or more in each year nothing collides. -/
theorem no_collision_from_six_months {p : Period} (h₁ : 6 ≤ p.monthsFirst) (h₂ : 6 ≤ p.monthsSecond) :
    ¬ Collide assessPrimary notAssessed p := by
  intro hc
  have h := hc.2.1.1.2.2
  omega

end BihLaw.Findings.Bih1661CrossCheck
