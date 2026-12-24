import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0671, cross-check (MH-1103)

Second formalization, written without reading `BihLaw.Findings.Bih0671` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 88/07)
and `corpus/canton-tuzlanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (consolidated text 10/20 with the later
amendments applied, up to 18/25).

**State law.** čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog
odgoja, pedagogije, specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti
imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja." It covers private institutions too
(čl. 53 st. 2). čl. 3 binds the cantonal authorities and the institutions to the law's "principe i norme"; čl. 51 made
the cantons bring their laws into line.

**Cantonal law.** čl. 67 st. 1: a person may be appointed director who, besides the general conditions of the law, has
"високу стручну спрему (ВСС) или завршен први циклус … 240 ECTS bodova из области предшколског одгоја, педагогије,
специјалне педагогије, психологије или друштвених наука и најмање пет година искуства у струци …, те да се истиче
организационим способностима". čl. 68 bars some persons (st. 2) and a third consecutive term in the same public
institution (st. 1).

**The collision.** A sociologist or a lawyer with five years in the profession, who is no preschool teacher. The
canton lets the institution appoint this person, the state law does not.

**Readings.**

* The conduct is the appointment of the candidate as director.
* "друштвене науке" stands beside pedagogy and psychology in the list, so it adds the other social sciences; the
  field `otherSocial` is one of them.
* The degree levels (VSS; VSS or a first cycle of 240 ECTS) are taken as equal: the finding is about the field.
* The state sentence "Izuzetno …" is an exception. The witness is not a preschool teacher at all, so "istaknuti, u
  praksi dokazani" (open) need not be decided.
* "истиче организационим способностима" is an open term of the canton's condition; the theorem assumes it determined.
* čl. 37 st. 1 of the state law leaves the appointment **procedure** to the cantons, not the conditions of st. 2.

**Priority.** Two legal orders and no clause giving way, so no reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0671CrossCheck

open BihLaw

inductive Field where
  | preschool
  | pedagogy
  | specialPedagogy
  | psychology
  /-- another social science, such as sociology -/
  | otherSocial
  | other
  deriving Repr, DecidableEq

/-- The four fields both articles name. -/
def Field.named : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- A candidate for director of a preschool institution. -/
structure Candidate where
  /-- the institution is in Tuzlanski kanton -/
  inCanton : Bool
  /-- the institution is public -/
  publicInstitution : Bool
  /-- a university degree of the required level -/
  higherDegree : Bool
  field : Field
  /-- a teacher of preschool education -/
  preschoolTeacher : Bool
  /-- whole years of experience in the profession after the degree -/
  yearsAfterDegree : Nat
  /-- the general conditions the law sets -/
  generalConditions : Bool
  /-- one of the bars of čl. 68 st. 2 -/
  barred : Bool
  /-- already twice in a row director of this institution (čl. 68 st. 1) -/
  twoTermsServed : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is appointed director. -/
structure Decision where
  appoints : Bool
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25", article }

def outstanding : OpenTerm Candidate :=
  { term := "istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja",
    source := stateSrc "čl. 37 st. 2",
    decidedBy := "upravni odbor predškolske ustanove, odnosno osnivač privatne ustanove (čl. 37 st. 1, 4)",
    why := "the law sets no measure of an outstanding, proven teacher" }

def organiser : OpenTerm Candidate :=
  { term := "да се истиче организационим способностима", source := cantonSrc "čl. 67 st. 1",
    decidedBy := "управни одбор предшколске установе, односно оснивач приватне установе (čl. 66 st. 6, 7)",
    why := "the law sets no measure of organisational ability" }

/-- čl. 37 st. 2: the director of a preschool institution, public or private, must have a higher degree in one of the
four fields. Exception (second sentence): an outstanding, proven preschool teacher. -/
def stateDegree : Norm Candidate Decision :=
  { source := stateSrc "čl. 37 st. 2",
    scope := fun _ => True,
    exceptions := [{ source := stateSrc "čl. 37 st. 2",
                     holds := fun s => s.preschoolTeacher = true ∧ outstanding.Holds s }],
    deontic := .duty fun s d => d.appoints = true → s.higherDegree = true ∧ s.field.named = true }

/-- čl. 67 st. 1: a person may be appointed director who meets the general conditions, has a higher degree in one of
the four fields or the social sciences, five years of experience after it, and stands out by organisational ability.
Exceptions: čl. 68 st. 1 (third term in a row in a public institution) and st. 2 (barred persons). -/
def cantonDegree : Norm Candidate Decision :=
  { source := cantonSrc "čl. 67 st. 1",
    scope := fun s => s.inCanton = true ∧ s.generalConditions = true ∧ s.higherDegree = true ∧
      (s.field.named = true ∨ s.field = .otherSocial) ∧ 5 ≤ s.yearsAfterDegree ∧ organiser.Holds s,
    exceptions := [
      { source := cantonSrc "čl. 68 st. 1",
        holds := fun s => s.publicInstitution = true ∧ s.twoTermsServed = true },
      { source := cantonSrc "čl. 68 st. 2", holds := fun s => s.barred = true }],
    deontic := .permission fun _ d => d.appoints = true }

theorem unsettled : ¬ Settled cantonDegree stateDegree ∧ ¬ Settled stateDegree cantonDegree :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A sociologist with five years in the profession, never a preschool teacher, candidate for director of a public
preschool institution in the canton. -/
def witness : Candidate :=
  { inCanton := true, publicInstitution := true, higherDegree := true, field := .otherSocial,
    preschoolTeacher := false, yearsAfterDegree := 5, generalConditions := true, barred := false,
    twoTermsServed := false }

/-- The candidate of `witness`, if found to stand out by organisational ability: čl. 67 st. 1 of the cantonal law lets
the board appoint them, čl. 37 st. 2 of the state law demands a degree in one of four other fields. -/
theorem conflict (h : Determined [organiser] witness) : GenuineConflict cantonDegree stateDegree := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, Or.inr rfl, by decide, h _ (by simp)⟩, ?_⟩, ⟨trivial, ?_⟩,
    ⟨true⟩, rfl, fun hd => ?_⟩, unsettled⟩
  · intro e he
    simp only [cantonDegree, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact fun hh => by cases hh.2
    · exact fun hh => by cases hh
  · intro e he
    cases List.mem_singleton.1 he
    exact fun hh => by cases hh.1
  · cases (hd rfl).2

/-- Control: a candidate the canton admits with a degree in one of the four fields may be appointed under both. -/
theorem no_collide_named (s : Candidate) (h : s.field.named = true) : ¬ Collide cantonDegree stateDegree s := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn fun _ => ⟨ha.1.2.2.1, h⟩

end BihLaw.Findings.Bih0671CrossCheck
