import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1145, cross-check (MH-1233)

Second formalization, written without reading `BihLaw.Findings.Bih1145` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1233 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-predskolskom-odgoju/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton, čl. 47 st. 1: "Za ravnatelja dječjeg vrtića može biti imenovana osoba koja pored općih uvjeta utvrđenih zakonom ispunjava i
  uvjete za odgojitelja ili stručnog suradnika i koja ima najmanje tri (3) godine rada u djelatnosti predškolskog odgoja ili ima najmanje
  pet (5) godina rada u društvenim djelatnostima i koja mora imati visoku ili višu stručnu spremu."
* Canton, čl. 28 st. 2 item 1: "odgojitelji s višom stručnom spremom za rad s djecom …"; st. 3: the Ministry prescribes the kind and
  degree of education of educators and professional associates.
* Canton, čl. 29 st. 1: a person convicted of an offence that makes them unworthy cannot be chosen as a 'rukovodni djelatnik'.
* Canton, čl. 50: the provisions on the procedure of appointment, the term and the dismissal of the director do not apply to a private
  kindergarten, whose director is chosen under its founding act and statute.
* State, čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja, pedagogije,
  specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
  nastavnik predškolskog odgoja i obrazovanja."

**Readings.**

* The cantonal sentence is read as: the conditions for an educator or associate, and the years of work (three in preschool education or
  five in social activities), and a 'visoka' or 'viša' degree. It would allow more on the other grouping (five years in place
  of the first two conditions), so this is the narrower permission.
* Private kindergartens are taken out of the cantonal norm (čl. 50); whether čl. 47 st. 1 is 'procedure' does not matter then.
* Whether a preschool teacher is 'istaknuti, u praksi dokazani' only the appointing board can say: an `OpenTerm`. It matters only for a
  person who is a preschool teacher at all. `conflict` takes a professional associate who is not one, so it rests on no open term;
  `conflict_educator` is the case of an educator with a 'viša' degree, on the condition that they are not found outstanding.
* Čl. 37 st. 1 leaves the procedure to the canton, not the qualification: the state norm does not yield.
-/

namespace BihLaw.Findings.Bih1145CrossCheck

open BihLaw

inductive Degree where
  | srednja
  | visa
  | visoka
  deriving DecidableEq, Repr

inductive Field where
  | predskolskiOdgoj
  | pedagogija
  | specijalnaPedagogija
  | psihologija
  /-- any other, such as social work or speech therapy (state čl. 29 st. 2 names both among a kindergarten's specialists) -/
  | drugo
  deriving DecidableEq, Repr

/-- A person to be appointed director. -/
structure Person where
  degree : Degree
  field : Field
  /-- the general conditions of the law, and none of the convictions of čl. 29 -/
  generalConditions : Bool
  /-- meets the conditions for an educator (canton čl. 28) -/
  educator : Bool
  /-- meets the conditions for a professional associate (canton čl. 28) -/
  associate : Bool
  /-- years of work in preschool education -/
  preschoolYears : Nat
  /-- years of work in social activities -/
  socialYears : Nat
  /-- a teacher of preschool education ('nastavnik predškolskog odgoja i obrazovanja') -/
  preschoolTeacher : Bool
  deriving DecidableEq, Repr

/-- The appointment of a kindergarten's director in the canton. -/
structure Situation where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- a kindergarten 'u privatnom vlasništvu' (canton čl. 7 st. 4) -/
  isPrivate : Bool
  deriving DecidableEq, Repr

/-- The person appointed. -/
abbrev Conduct := Person

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o predškolskom odgoju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Čl. 37 st. 2, second sentence. -/
def outstanding : OpenTerm Person where
  term := "istaknuti, u praksi dokazani"
  source := okvirni "čl. 37 st. 2"
  decidedBy := "the governing board that appoints the director (čl. 37 st. 1)"
  why := "the law gives no measure of standing or of proof in practice"

def privateKindergarten : Exception Situation where
  source := hnk "čl. 50"
  holds s := s.isPrivate = true

/-- Čl. 47 st. 1, since 15. 8. 2000 (čl. 92). -/
def cantonDirector : Norm Situation Conduct where
  source := hnk "čl. 47 st. 1"
  enacted := 20000815
  scope s := 20000815 ≤ s.day
  exceptions := [privateKindergarten]
  deontic := .permission fun _ p =>
    p.generalConditions = true ∧ (p.educator = true ∨ p.associate = true) ∧
      (3 ≤ p.preschoolYears ∨ 5 ≤ p.socialYears) ∧ (p.degree = .visoka ∨ p.degree = .visa)

/-- Čl. 37 st. 2, since 21. 11. 2007 (čl. 55), for every preschool institution (čl. 53 st. 2: private ones too). Duty: the director has a
'visoka' degree in one of the four fields, or is an outstanding preschool teacher proven in practice. -/
def stateDirector : Norm Situation Conduct where
  source := okvirni "čl. 37 st. 2"
  enacted := 20071121
  scope s := 20071121 ≤ s.day
  deontic := .duty fun _ p =>
    (p.degree = .visoka ∧ (p.field = .predskolskiOdgoj ∨ p.field = .pedagogija ∨ p.field = .specijalnaPedagogija ∨
      p.field = .psihologija)) ∨ (p.preschoolTeacher = true ∧ outstanding.Holds p)

/-- A public kindergarten appoints its director today. -/
def witness : Situation := { day := 20261224, isPrivate := false }

theorem permission_applies : cantonDirector.applies witness := by
  refine ⟨(by decide : 20000815 ≤ 20261224), ?_⟩
  intro e he
  simp only [cantonDirector, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  cases h

theorem unsettled : ¬ Settled cantonDirector stateDirector ∧ ¬ Settled stateDirector cantonDirector :=
  unsettled_of_order_ne (by simp [cantonDirector, stateDirector, hnk, okvirni]) (fun h => h) (fun h => h)

/-- A professional associate, for instance a social worker, with a 'viša' degree and three years in the kindergarten; not a teacher. -/
def associateVisa : Person :=
  { degree := .visa, field := .drugo, generalConditions := true, educator := false, associate := true
    preschoolYears := 3, socialYears := 3, preschoolTeacher := false }

/-- The same person with a 'visoka' degree in that field. -/
def associateVisoka : Person := { associateVisa with degree := .visoka }

/-- An educator with the 'viša' degree čl. 28 st. 2 item 1 asks for, and three years of work. -/
def educatorVisa : Person :=
  { degree := .visa, field := .predskolskiOdgoj, generalConditions := true, educator := true, associate := false
    preschoolYears := 3, socialYears := 3, preschoolTeacher := true }

theorem genuine_of (p : Person)
    (ha : p.generalConditions = true ∧ (p.educator = true ∨ p.associate = true) ∧
      (3 ≤ p.preschoolYears ∨ 5 ≤ p.socialYears) ∧ (p.degree = .visoka ∨ p.degree = .visa))
    (hd : ¬ (p.degree = .visoka ∧ (p.field = .predskolskiOdgoj ∨ p.field = .pedagogija ∨ p.field = .specijalnaPedagogija ∨
      p.field = .psihologija)))
    (ht : ¬ (p.preschoolTeacher = true ∧ outstanding.Holds p)) :
    GenuineConflict cantonDirector stateDirector :=
  ⟨witness, ⟨permission_applies, Norm.applies_of_no_exceptions rfl (by decide : 20071121 ≤ 20261224), p, ha,
    fun h => h.elim hd ht⟩, unsettled⟩

/-- A public kindergarten appoints as director a professional associate with a 'viša' degree and three years of work there. The canton
allows it; the state law asks for a 'visoka' degree in one of four fields, and the person is not a preschool teacher, so the
exception cannot help. -/
theorem conflict : GenuineConflict cantonDirector stateDirector :=
  genuine_of associateVisa (by decide) (by decide) (fun h => by cases h.1)

/-- The field alone suffices: an associate with a 'visoka' degree in another field. -/
theorem conflict_field : GenuineConflict cantonDirector stateDirector :=
  genuine_of associateVisoka (by decide) (by decide) (fun h => by cases h.1)

/-- An educator with a 'viša' degree, unless the board finds them outstanding and proven in practice. -/
theorem conflict_educator (h : ¬ outstanding.Holds educatorVisa) : GenuineConflict cantonDirector stateDirector :=
  genuine_of educatorVisa (by decide) (by decide) (fun ht => h ht.2)

end BihLaw.Findings.Bih1145CrossCheck
