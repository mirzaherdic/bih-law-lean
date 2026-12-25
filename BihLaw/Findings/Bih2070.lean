import BihLaw.Defeasible

/-!
# BIH-2070: the day the FBiH building land law entered into force (Zakon o građevinskom zemljištu čl. 97, FBiH Constitution čl. IV.A.20 st. 1 tač. d)

* Čl. 97: 'Ovaj zakon stupa na snagu 16. maja 2003. godine i bez odlaganja se objavljuje u "Službenim novinama Federacije BiH".'
* Constitution čl. IV.A.20 st. 1 tač. d: 'Zakoni stupaju na snagu kako je u njima utvrđeno, ali ne ranije nego što budu objavljeni u službenom
  glasilu Federacije'.

Formalized in MH-1492. The Parliament's law was published in Službene novine Federacije BiH 67/05 of 30 November 2005 (`meta.json`, `published`).

**The High Representative's text.** The same law had been imposed by a Decision of 16 May 2003, published in 25/03 of 12 June 2003 (`meta.json`; the Decision is not in the
corpus). That may explain the date, and a reader may take čl. 97 as only confirming what already governed. Čl. 97 does not say so: it sets the day on
which 'ovaj zakon' enters into force. Even counted from 25/03 the day is before publication (`also_before_first_publication`).

**Priority.** The Constitution is higher, so its limit applies (`constitution_prevails`); rank does not make the collision disappear (`unsettled_of_rank_ne`). It lets a law fix its own
day 'kako je u njima utvrđeno', but only from publication on, so it does not yield to čl. 97.
-/

namespace BihLaw.Findings.Bih2070

/-- A law of the Parliament of the Federation. Days are written `YYYYMMDD`. -/
structure Law where
  /-- it is the building land law of 67/05 -/
  buildingLandLaw : Bool
  /-- the day it was published in the official gazette -/
  published : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

def constitutionSrc : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08", article := "čl. IV.A.20 st. 1" }

/-- Čl. 97 (quoted above). The conduct is the day from which the law is held to be in force. -/
def ownDay : Norm Law Nat :=
  { source := src "čl. 97"
    scope := fun l => l.buildingLandLaw = true
    deontic := .duty fun _ d => d = 20030516 }

/-- Constitution čl. IV.A.20 st. 1 tač. d (quoted above): every law of the Federation. -/
def notBeforePublication : Norm Law Nat :=
  { source := constitutionSrc
    scope := fun _ => True
    deontic := .duty fun l d => l.published ≤ d }

/-- The law as published in 67/05 on 30 November 2005. -/
def witness : Law := ⟨true, 20051130⟩

theorem collide : Collide ownDay notBeforePublication witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = 20030516 := h1
  have h2' : 20051130 ≤ d := h2
  omega

/-- The witness in words: the law published on 30 November 2005 says that it entered into force on 16 May 2003; the Constitution lets no law enter
into force before it is published. No day meets both. The ranks differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : PrevailsBy .superior notBeforePublication ownDay :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Counted from the gazette of the imposed text (25/03, 12 June 2003) the day is still too early. -/
theorem also_before_first_publication : Collide ownDay notBeforePublication ⟨true, 20030612⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = 20030516 := h1
  have h2' : 20030612 ≤ d := h2
  omega

end BihLaw.Findings.Bih2070
