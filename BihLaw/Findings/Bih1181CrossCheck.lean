import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1181, cross-check (MH-1237)

Second formalization, written without reading `BihLaw.Findings.Bih1181` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1237 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-predskolskom-odgoju-i-naobrazbi/`,
`corpus/canton-zapadnohercegovacki/zakon-o-ustanovama/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton čl. 34 st. 1: "Za ravnatelja dječjeg vrtića može biti imenovana osoba koja ispunjava uvjete za odgojitelja
  ili stručnog suradnika te ima najmanje 5 godina radnog staža u odgojno-obrazovnoj djelatnosti." Čl. 23 st. 1: the
  prescribed 'stručna sprema', 'položen stručni ispit', 'utvrđena zdravstvena sposobnost'; st. 2: "odgojitelji djece
  od prve godine do polaska u osnovnu školu s višom stručnom spremom"; st. 3: the minister sets the kind ('vrstu') of
  the st. 2 education. Čl. 24: no conviction or ban listed there. Čl. 34 st. 2: chosen on a public competition.
* State čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja,
  pedagogije, specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan
  istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja."

**Readings.** Only the 'odgojitelj' branch of čl. 34 st. 1 is encoded: čl. 23 gives no level for a 'stručni
suradnik'. Čl. 34 st. 1 allows the appointment and limits it; the permission is what collides. The conditions on the
person bind private kindergartens too: cantonal čl. 35 lifts only the provisions on 'način izbora' and 'trajanje
mandata', and state čl. 53 st. 2 extends the law to private institutions. So the founder is no condition of either.

**The state exception.** Whether a teacher is 'istaknuti, u praksi dokazani' is for the appointing body, but the factual
core is not: the person must be a teacher of preschool education with practice as one. The exception is written for
everybody with such practice, which only widens it. Cantonal čl. 34 st. 1 asks for five years in *any*
'odgojno-obrazovna djelatnost' (a school too), so it allows a person who has none, and no determination is needed.
(The module as committed blind also had 'istaknuti' as an open term, with a second theorem resting on it; both were
taken out after the comparison, because `conflict` never used them.)

**Transitional rules.** State čl. 54 st. 2 and 3 (staff without the education who may stay) concern 'odgajatelji' and
those already employed, not the appointment of a director.

**The state law binds the canton.** Čl. 3: the education authorities of the cantons "obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom"; čl. 51: the cantons must within six months "donijeti svoje
zakone i uskladiti ih s ovim zakonom". That is a duty to align, not a clause by which the unaligned cantonal
provision gives way, so neither norm `yields`. The laws belong to two legal orders: *specialis* and *posterior*
do not reach across.

**Dates.** The cantonal law entered into force on the eighth day after 16 June 1998 (čl. 53), the state law on
the day after 20 November 2007 (čl. 55).
-/

namespace BihLaw.Findings.Bih1181CrossCheck

open BihLaw

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Levels of education, in rising order. -/
inductive Education where
  | srednja
  | visa
  | visoka
  deriving DecidableEq

/-- The four fields of state čl. 37 st. 2, or another one. -/
inductive Field where
  | preschoolEducation
  | pedagogy
  | specialPedagogy
  | psychology
  | other
  deriving DecidableEq

/-- A director's post in a kindergarten in the canton, and the person considered for it. -/
structure Situation where
  education : Education
  field : Field
  /-- the kind of education the minister has set for an educator (cantonal čl. 23 st. 3) -/
  prescribedKind : Bool
  /-- "položen stručni ispit" (čl. 23 st. 1) -/
  passedExam : Bool
  /-- "utvrđenu zdravstvenu sposobnost" (čl. 23 st. 1) -/
  fitHealth : Bool
  /-- a conviction or ban of čl. 24 -/
  convictedOrBanned : Bool
  /-- years of service in "odgojno-obrazovnoj djelatnosti", of any kind -/
  yearsInEducation : Nat
  /-- chosen on the public competition (čl. 34 st. 2) -/
  chosenOnCompetition : Bool
  /-- has practised, as a qualified teacher (beyond a traineeship), as a teacher of preschool education -/
  practisedPreschoolTeacher : Bool

/-- What the appointing body does with the person. -/
structure Conduct where
  appointed : Bool

/-- The conditions for an 'odgojitelj' (cantonal čl. 23 st. 1 to 3 and čl. 24); 'viša' is the least education. -/
def MeetsEducatorConditions (s : Situation) : Prop :=
  (s.education = .visa ∨ s.education = .visoka) ∧ s.prescribedKind = true ∧ s.passedExam = true ∧
    s.fitHealth = true ∧ s.convictedOrBanned = false

/-- State čl. 37 st. 2, second sentence ("Izuzetno"): written for every teacher of preschool education with
practice as one, distinguished or not. -/
def distinguishedTeacher : Exception Situation :=
  { source := stateLaw "čl. 37 st. 2"
    holds := fun s => s.practisedPreschoolTeacher = true }

/-- Cantonal čl. 34 st. 1 with čl. 23 and 24: such a person "može biti" appointed director. -/
def cantonalEligibility : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 34 st. 1"
    enacted := 19980624
    scope := fun s => MeetsEducatorConditions s ∧ 5 ≤ s.yearsInEducation ∧ s.chosenOnCompetition = true
    deontic := .permission fun _ c => c.appointed = true }

/-- State čl. 37 st. 2, first sentence: whoever is appointed "mora imati visoku stručnu spremu" in one of the four
fields. -/
def stateEducation : Norm Situation Conduct :=
  { source := stateLaw "čl. 37 st. 2"
    enacted := 20071121
    scope := fun _ => True
    exceptions := [distinguishedTeacher]
    deontic := .duty fun s c => c.appointed = true → s.education = .visoka ∧ s.field ≠ .other }

/-- A person with 'viša' education of the prescribed kind who meets the other conditions; `practised` says whether
the years were served as a preschool teacher. -/
def candidate (practised : Bool) : Situation :=
  { education := .visa, field := .preschoolEducation, prescribedKind := true, passedExam := true,
    fitHealth := true, convictedOrBanned := false, yearsInEducation := 5, chosenOnCompetition := true,
    practisedPreschoolTeacher := practised }

theorem unsettled : ¬ Settled cantonalEligibility stateEducation ∧ ¬ Settled stateEducation cantonalEligibility :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem conflictAt (practised : Bool) (h : ¬ distinguishedTeacher.holds (candidate practised)) :
    GenuineConflictAt cantonalEligibility stateEducation (candidate practised) := by
  refine ⟨⟨⟨⟨⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩, Nat.le_refl 5, rfl⟩, ?_⟩, ⟨trivial, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    cases he
  · intro e he
    simp only [stateEducation, List.mem_singleton] at he
    subst he
    exact h
  · refine ⟨⟨true⟩, rfl, fun hd => ?_⟩
    have h1 : Education.visa = Education.visoka := (hd rfl).1
    cases h1

/-- The witness: a person with 'viša' education in preschool education, the exam, health and a clean record, with
five years of service in a school, not as a preschool teacher. The canton allows the appointment. The state law requires 'visoka', and
its exception is for a teacher of preschool education proven in practice, which this person is not. -/
theorem conflict : GenuineConflict cantonalEligibility stateEducation :=
  ⟨candidate false, conflictAt false (fun h => by cases h)⟩

/-- The control: with 'visoka' education in one of the four fields nothing collides. -/
theorem no_collision_of_visoka (s : Situation) (h : s.education = .visoka) (hf : s.field ≠ .other) :
    ¬ Collide cantonalEligibility stateEducation s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn (fun _ => ⟨h, hf⟩)

end BihLaw.Findings.Bih1181CrossCheck
