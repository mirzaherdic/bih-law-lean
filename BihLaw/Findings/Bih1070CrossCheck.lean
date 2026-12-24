import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1070, cross-check (MH-1221)

Second formalization, written without reading `BihLaw.Findings.Bih1070` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08):

* čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature." No exception
  is written there or elsewhere in the act.
* čl. 2 tač. b: the institution of secondary vocational education is "srednja škola organizirana kao srednja tehnička i
  stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola koje ispunjavaju uslove za obavljanje
  djelatnosti obrazovanja, u skladu sa ovim i drugim odgovarajućim zakonima". A gimnazija gives general education and is
  outside it.
* čl. 11 st. 3 leaves the competent authorities the "pravila i procedure ocjenjivanja i ispitivanja". That is how pupils are
  examined, not whether the education may end without the exam st. 2 requires; read so, it does not make st. 2 yield.
* čl. 24: the cantons' laws "bit će usaglašeni sa odredbama ovog zakona" within six months. The canton is bound; the
  clause does not say that st. 2 gives way.

**Cantonal law.** Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04):

* čl. 75 st. 4: "Učenici koji su postigli odličan uspjeh u svim razredima srednje četverogodišnje škole oslobođeni su
  polaganja mature ili završnog ispita." 'Mature ili završnog ispita' covers both exams of čl. 42 st. 1 (the matura; in a
  vocational school the final exam), so technical, art and four-year vocational schools are meant as well as gimnazije.
* čl. 2 lists the kinds of school; čl. 45 st. 1 (technical, four years), čl. 46 st. 1 (vocational, one to four years) and
  čl. 52 st. 1 (art, at least four years) give their length.
* The exemption is a permission: the pupil may still take the exam.

**The conduct** is how the pupil's education ends: with the exam or without it. A pupil who takes the exam all the same breaches
neither provision; the conflict is that the canton allows the end without an exam that the state law does not know.
-/

namespace BihLaw.Findings.Bih1070CrossCheck

open BihLaw

/-- The kinds of secondary school of čl. 2 of the cantonal law. -/
inductive SchoolKind where
  | gimnazija | technical | vocational | art | special | religious
  deriving Repr, DecidableEq

/-- A pupil who has finished the last grade of a secondary school. -/
structure Situation where
  /-- the school is in Srednjobosanski kanton, under its Zakon o srednjoj školi -/
  inCanton : Bool
  /-- the kind of school (cantonal čl. 2) -/
  kind : SchoolKind
  /-- a school of another kind that meets the conditions for vocational education (state čl. 2 tač. b, 'druge vrste škola',
  'škole posebne namjene') -/
  otherVocational : Bool
  /-- length of the programme in years -/
  years : Nat
  /-- the number of its grades the pupil finished with excellent success ('odličan uspjeh') -/
  excellentGrades : Nat
  deriving Repr, DecidableEq

/-- How the pupil's secondary education ends. -/
inductive Conduct where
  | withExam
  | withoutExam
  deriving Repr, DecidableEq

/-- State čl. 2 tač. b: an institution of secondary vocational education and training. -/
def VocationalInstitution (s : Situation) : Prop :=
  s.kind = .technical ∨ s.kind = .vocational ∨ s.kind = .art ∨
    ((s.kind = .special ∨ s.kind = .religious) ∧ s.otherVocational = true)

/-- Okvirni zakon čl. 11 st. 2: "Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature."
Condition: a school of čl. 2 tač. b. Published on 5 August 2008, in force on the eighth day (čl. 25). -/
def endsWithExam : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 11 st. 2" }
    enacted := 20080813
    scope := VocationalInstitution
    deontic := .duty fun _ c => c = .withExam }

/-- Cantonal law čl. 75 st. 4: "Učenici koji su postigli odličan uspjeh u svim razredima srednje četverogodišnje škole
oslobođeni su polaganja mature ili završnog ispita." Conditions: a secondary school of the canton, a four-year one,
excellent success in all its grades. Published on 24 August 2001, in force on the eighth day (čl. 127). -/
def exempt : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 75 st. 4" }
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ s.years = 4 ∧ s.excellentGrades = s.years
    deontic := .permission fun _ _ => True }

/-- The witness: a pupil of a four-year technical school in the canton, excellent in all four grades. -/
def witness : Situation :=
  { inCanton := true, kind := .technical, otherVocational := false, years := 4, excellentGrades := 4 }

/-- The limit of the conflict: the state norm does not govern a gimnazija, where the exemption stands alone. -/
theorem gimnazija_outside {s : Situation} (h : s.kind = .gimnazija) : ¬ endsWithExam.applies s := by
  intro ⟨hs, _⟩
  rcases hs with hs | hs | hs | ⟨hs | hs, _⟩ <;> rw [h] at hs <;> cases hs

/-- A pupil of a four-year technical school in Srednjobosanski kanton, excellent in every grade. The cantonal provision
covers the pupil (a four-year school, excellent success in all grades) and lets the education end without the exam. The
state provision covers the school (čl. 2 tač. b names technical schools) and lets the education end only by the exam. The
laws are of different legal orders and neither yields: genuine. -/
theorem conflict : GenuineConflict exempt endsWithExam :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, by intro e he; cases he⟩, ⟨Or.inl rfl, by intro e he; cases he⟩,
      .withoutExam, trivial, by intro h; cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1070CrossCheck
