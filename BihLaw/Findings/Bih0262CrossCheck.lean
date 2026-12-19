import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0262, cross-check (MH-634)

Second formalization, written without reading `BihLaw.Findings.Bih0262` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona
5/26, no amending law) and `corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`
(Službeni glasnik BiH 88/07, no amending law).

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju (USK 5/26), čl. 65 st. 3: "Za direktora
predškolske ustanove može biti imenovano lice koje, pored općih uvjeta, u pogledu stručne spreme ima VI ili VII
stepen stručne spreme odnosno I, II i III ciklus bolonjskog visokoobrazovnog procesa ili ekvivalent nastavničkog,
ekonomskog ili pravnog usmjerenja odnosno ispunjava uvjete stručne spreme stručnog saradnika iz oblasti
pedagogije, specijalne pedagogije ili psihologije i ima najmanje pet godina radnog iskustva u struci." st. 1: the
board appoints the director of a public preschool institution on a public competition with the founder's
consent; st. 6: exceptionally an outstanding preschool teacher with five years' experience; st. 7: a private
institution's director is appointed by the founder.

**The state law.** Okvirni zakon o predškolskom odgoju i obrazovanju u BiH (88/07):

* čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja,
  pedagogije, specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove može biti imenovan
  istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja."
* čl. 3: the competent education authorities of the cantons and the registered institutions "obavezni su
  primjenjivati i poštivati principe i norme utvrđene ovim zakonom"; čl. 1 st. 2: the standards "ne mogu se
  smanjivati"; čl. 53 st. 2: the law applies to private institutions too.

**Readings.**

* "može biti imenovano lice koje … ima" (USK) is a permission: a candidate who meets those conditions may lawfully
  be appointed. "mora imati" (state) is a duty: only a candidate with the listed qualification is appointed.
* "visoka stručna sprema" is at least the VII degree (or a Bologna cycle counted as such); the witness holds a VII
  degree, so the reading of VI and of the Bologna first cycle does not matter for the collision.
* The state exception ("Izuzetno … istaknuti, u praksi dokazani nastavnik predškolskog odgoja") is an
  `Exception`; the witness is no preschool teacher.
* "opći uvjeti" and "radno iskustvo u struci" are facts of the candidate.

**The collision.** The appointment of the director of a public preschool institution in the canton; the candidate
meets the general conditions, holds a VII degree in economics and has five years' experience in the profession,
and is no preschool teacher. USK čl. 65 st. 3 allows the appointment; state čl. 37 st. 2 requires a higher degree
in preschool education, pedagogy, special pedagogy or psychology (`conflict`).

**Priority.** Cantonal against state law; neither yields (USK čl. 65 has no clause deferring to the framework
law): genuine (`unsettled_of_order_ne`).

**Controls.** A candidate with a VII degree in pedagogy falls under both and may be appointed under both
(`no_collision_pedagogue`); a candidate who is an outstanding preschool teacher defeats the state duty
(`no_collision_outstanding_teacher`).
-/

namespace BihLaw.Findings.Bih0262CrossCheck

open BihLaw

/-- The level of the candidate's qualification. -/
inductive Level where
  /-- VI stepen (viša stručna sprema) -/
  | vi
  /-- VII stepen (visoka stručna sprema) -/
  | vii
  /-- a Bologna cycle (I, II or III) -/
  | bologna
  | lower
  deriving Repr, DecidableEq

/-- The field (usmjerenje / oblast) of the qualification. -/
inductive Field where
  | preschoolEducation
  | pedagogy
  | specialPedagogy
  | psychology
  /-- nastavničko usmjerenje other than preschool -/
  | teaching
  | economics
  | law
  | other
  deriving Repr, DecidableEq

/-- The appointment of a director of a preschool institution in the canton, and the candidate. -/
structure Situation where
  publicInstitution : Bool
  /-- "pored općih uvjeta" -/
  generalConditions : Bool
  level : Level
  field : Field
  /-- years of work experience in the profession -/
  yearsInProfession : Nat
  /-- "istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja" -/
  outstandingPreschoolTeacher : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is appointed. -/
structure Conduct where
  appoint : Bool
  deriving Repr, DecidableEq

/-- VI or VII degree or a Bologna cycle (USK čl. 65 st. 3). -/
def uskLevel (l : Level) : Prop := l = .vi ∨ l = .vii ∨ l = .bologna

/-- "nastavničkog, ekonomskog ili pravnog usmjerenja" -/
def uskOrientation (f : Field) : Prop := f = .teaching ∨ f = .economics ∨ f = .law

/-- "uvjete stručne spreme stručnog saradnika iz oblasti pedagogije, specijalne pedagogije ili psihologije" -/
def associateField (f : Field) : Prop := f = .pedagogy ∨ f = .specialPedagogy ∨ f = .psychology

/-- "visoku stručnu spremu" (state čl. 37 st. 2) -/
def highLevel (l : Level) : Prop := l = .vii ∨ l = .bologna

/-- "iz oblasti predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije" -/
def stateField (f : Field) : Prop :=
  f = .preschoolEducation ∨ f = .pedagogy ∨ f = .specialPedagogy ∨ f = .psychology

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- USK čl. 65 st. 3: "Za direktora predškolske ustanove može biti imenovano lice koje, pored općih uvjeta, u
pogledu stručne spreme ima VI ili VII stepen stručne spreme odnosno I, II i III ciklus … ili ekvivalent
nastavničkog, ekonomskog ili pravnog usmjerenja odnosno ispunjava uvjete stručne spreme stručnog saradnika iz
oblasti pedagogije, specijalne pedagogije ili psihologije i ima najmanje pet godina radnog iskustva u struci."
Conditions: general conditions; (VI/VII/Bologna of a teaching, economic or legal orientation, or an associate's
qualification in pedagogy, special pedagogy or psychology); at least five years in the profession. Allows the
appointment. -/
def uskPermission : Norm Situation Conduct :=
  { source := uskSrc "čl. 65 st. 3",
    scope := fun s => s.generalConditions = true ∧
      ((uskLevel s.level ∧ uskOrientation s.field) ∨ associateField s.field) ∧
      5 ≤ s.yearsInProfession,
    deontic := .permission fun _ c => c.appoint = true }

/-- State čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog
odgoja, pedagogije, specijalne pedagogije ili psihologije." Condition: the appointment of a director of a
preschool institution (public or private, čl. 53 st. 2). Duty: an appointed director holds such a qualification.
Exception (st. 2, second sentence): "Izuzetno … istaknuti, u praksi dokazani nastavnik predškolskog odgoja i
obrazovanja." -/
def stateDuty : Norm Situation Conduct :=
  { source := stateSrc "čl. 37 st. 2",
    scope := fun _ => True,
    exceptions := [{ source := stateSrc "čl. 37 st. 2 sentence 2",
                     holds := fun s => s.outstandingPreschoolTeacher = true }],
    deontic := .duty fun s c => c.appoint = true → highLevel s.level ∧ stateField s.field }

/-- The witness: the director of a public preschool institution; the candidate meets the general conditions,
holds a VII degree in economics, has five years in the profession and is no preschool teacher. -/
def witness : Situation :=
  { publicInstitution := true, generalConditions := true, level := .vii, field := .economics,
    yearsInProfession := 5, outstandingPreschoolTeacher := false }

theorem collide : Collide uskPermission stateDuty witness := by
  refine ⟨⟨⟨rfl, Or.inl ⟨Or.inr (Or.inl rfl), Or.inr (Or.inl rfl)⟩, by decide⟩, fun e he => by cases he⟩,
    ⟨trivial, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · intro e he
    simp [stateDuty] at he
    subst he
    intro h; cases h
  · intro h
    have hf := (h rfl).2
    simp [stateField, witness] at hf

theorem unsettled : ¬ Settled uskPermission stateDuty ∧ ¬ Settled stateDuty uskPermission :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A candidate with a VII degree in economics, five years in the profession and the general conditions, for
director of a public preschool institution in the canton: USK čl. 65 st. 3 allows the appointment, state čl. 37
st. 2 requires a higher degree in preschool education, pedagogy, special pedagogy or psychology, and the
candidate is no outstanding preschool teacher. Cantonal against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskPermission stateDuty :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- A VII degree in pedagogy satisfies both: no collision. -/
theorem no_collision_pedagogue : ¬ Collide uskPermission stateDuty { witness with field := .pedagogy } := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn fun _ => ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩

/-- An outstanding preschool teacher defeats the state duty. -/
theorem no_collision_outstanding_teacher :
    ¬ Collide uskPermission stateDuty { witness with outstandingPreschoolTeacher := true } := by
  intro ⟨_, hb, _⟩
  exact hb.2 _ (List.Mem.head _) rfl

end BihLaw.Findings.Bih0262CrossCheck
