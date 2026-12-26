import BihLaw.Defeasible

/-!
# BIH-2510: the day the 2024 budget execution law of Kanton 10 entered into force: its adoption (čl. 45) vs not before it is published (FBiH Constitution čl. V.7 st. 7)

Formalized in MH-2260 together with BIH-3270 (the same čl. 45 against the canton's own Constitution).

Modelling choices.
* Situation: a law of the canton with the day of its adoption, the day of its publication in the canton's gazette and the day its text was first made public in any
  way. Conduct: the day from which it is held to be in force. One act enters into force on one day.
* The law was adopted at the Assembly's session of 14 February 2024 and published in 2/24 of 27 February 2024 (`meta.json`).
* **'Objavljeni'** in čl. V.7 st. 7 does not name the gazette (čl. IV.A.20 st. 1 tač. d, on federal laws, does). Read here as publication in the canton's gazette, the publication
  čl. 45 itself provides for ('objavit će se u „Narodnim novinama …'). On the wider reading, any way of making the text public, the pair collides
  unless the text was public on the day of adoption (`collide_any_publication`, `no_collision_if_public_on_adoption`); whether it was is not known.
* A federal and a cantonal act: neither the later nor the special one prevails. The Constitution lets a law fix its own day only from publication on, so it does not
  yield to čl. 45.
-/

namespace BihLaw.Findings.Bih2510

open BihLaw

/-- A law of the canton. Days are written `YYYYMMDD`. -/
structure Law where
  /-- it is the budget execution law for 2024 -/
  budgetLaw2024 : Bool
  /-- the day it was adopted -/
  adopted : Nat
  /-- the day it was published in the canton's gazette -/
  published : Nat
  /-- the day its text was first made public in any way -/
  firstPublic : Nat
  deriving Repr

/-- Čl. 45: "Ovaj Zakon stupa na snagu danom donošenja a objavit će se u „Narodnim novinama Hercegbosanske županije, i primjenjivat će se za fiskalnu 2024.
godinu." The conduct is the day from which the law is held to be in force. -/
def ownDay : Norm Law Nat :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o izvršavanju Proračuna Hercegbosanske županije za 2024. godinu",
                gazette := "Narodne novine Hercegbosanske županije 2/24, 8/24, 1/25", article := "čl. 45" }
    scope := fun l => l.budgetLaw2024 = true
    deontic := .duty fun l d => d = l.adopted }

/-- FBiH Constitution čl. V.7 st. 7: "Kantonalni zakoni stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni." Every cantonal
law. -/
def notBeforePublication : Norm Law Nat :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. V.7 st. 7" }
    scope := fun _ => True
    deontic := .duty fun l d => l.published ≤ d }

/-- The law as adopted on 14 February 2024 and published on 27 February 2024, its text not public before. -/
def witness : Law := ⟨true, 20240214, 20240227, 20240227⟩

/-- The two collide whenever the law is published after the day of its adoption. -/
theorem collide {l : Law} (hb : l.budgetLaw2024 = true) (h : l.adopted < l.published) : Collide ownDay notBeforePublication l := by
  refine ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = l.adopted := h1
  have h2' : l.published ≤ d := h2
  omega

/-- The witness in words: the law adopted on 14 February 2024 enters into force that day by its own čl. 45, and not before its publication on 27 February 2024 by the
federal Constitution. No day meets both. The legal orders differ and neither norm yields. -/
theorem conflict : GenuineConflict ownDay notBeforePublication :=
  ⟨witness, collide rfl (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The wider reading: any way of making the text public is enough. -/
def notBeforePublic : Norm Law Nat :=
  { notBeforePublication with deontic := .duty fun l d => l.firstPublic ≤ d }

theorem collide_any_publication {l : Law} (hb : l.budgetLaw2024 = true) (h : l.adopted < l.firstPublic) :
    Collide ownDay notBeforePublic l := by
  refine ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = l.adopted := h1
  have h2' : l.firstPublic ≤ d := h2
  omega

theorem no_collision_if_public_on_adoption {l : Law} (h : l.firstPublic ≤ l.adopted) : ¬ Collide ownDay notBeforePublic l :=
  fun hc => hc.2.2 l.adopted ⟨rfl, h⟩

end BihLaw.Findings.Bih2510
