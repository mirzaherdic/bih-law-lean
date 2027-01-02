import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2580: official travel of exactly 12 hours: one per diem ('12 i duže sati') vs half a per diem ('od 8 do 12 sati') (travel decision čl. 5 st. 2)

Formalized in MH-1904.

Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na naknadu za službeno putovanje (Službeni glasnik BiH 6/12, 10/18, 75/18), čl. 5:
* st. 1: 'Jedna se dnevnica obračunava za svaka 24 sata provedena na službenom putovanju.'
* st. 2 (as written by 10/18): 'Za službeno putovanje koje traje 12 i duže sati obračunava se jedna dnevnica, a za službeno putovanje koje traje od 8 do 12 sati pola dnevnice.'
* st. 7: with free meals the per diem due is cut by 70 %. It works on the result of st. 2 and is left out of the model.

Modelling choices.
* Situation: one official travel by its length in minutes, at most 24 hours: for longer travel st. 1 counts the full days, and whether st. 2 is then used for the rest is not said.
* Conduct: the number of half per diems reckoned. Each half of the sentence fixes one amount, so each is a duty on the institution to reckon exactly that.
* **'Od 8 do 12 sati' includes 12.** The reading the finding rests on, the ordinary one of 'do'. Before 10/18 the first half began above 12 hours ('duže od 12 sati'), so the unchanged words of the
  second half then had to cover exactly 12 hours, or such travel had no rule. Read as 'less than 12', nothing collides (`no_collision_if_below_12`).
* Priority: one act, one sentence, no clause; neither band contains the other.
-/

namespace BihLaw.Findings.Bih2580

open BihLaw

/-- One official travel of at most 24 hours. -/
structure Travel where
  /-- from the departure to the return, reckoned under čl. 5 st. 5 or 6 -/
  minutes : Nat
  deriving Repr

def src : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na naknadu za službeno putovanje",
    gazette := "Službeni glasnik BiH 6/12, 10/18, 75/18", article := "čl. 5 st. 2" }

/-- Čl. 5 st. 2, first half: 'Za službeno putovanje koje traje 12 i duže sati obračunava se jedna dnevnica'. Two halves. -/
def full : Norm Travel Nat :=
  { source := src
    scope := fun t => 12 * 60 ≤ t.minutes ∧ t.minutes ≤ 24 * 60
    deontic := .duty fun _ halves => halves = 2 }

/-- Čl. 5 st. 2, second half: 'za službeno putovanje koje traje od 8 do 12 sati pola dnevnice'. Both ends included. -/
def half : Norm Travel Nat :=
  { source := src
    scope := fun t => 8 * 60 ≤ t.minutes ∧ t.minutes ≤ 12 * 60
    deontic := .duty fun _ halves => halves = 1 }

/-- An employee leaves by car at 7.00 and returns at 19.00. -/
def witness : Travel := { minutes := 720 }

theorem collide : Collide full half witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 12 * 60 ≤ 720 ∧ 720 ≤ 24 * 60 by decide),
    Norm.applies_of_no_exceptions rfl (show 8 * 60 ≤ 720 ∧ 720 ≤ 12 * 60 by decide),
    fun n ⟨(h1 : n = 2), (h2 : n = 1)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- Fifteen hours are in the first band only, ten hours in the second only. -/
theorem incomparable : ¬ MoreSpecific full half ∧ ¬ MoreSpecific half full :=
  ⟨not_moreSpecific_of (t := { minutes := 900 }) (show 12 * 60 ≤ 900 ∧ 900 ≤ 24 * 60 by decide) (show ¬ (8 * 60 ≤ 900 ∧ 900 ≤ 12 * 60) by decide),
    not_moreSpecific_of (t := { minutes := 600 }) (show 8 * 60 ≤ 600 ∧ 600 ≤ 12 * 60 by decide) (show ¬ (12 * 60 ≤ 600 ∧ 600 ≤ 24 * 60) by decide)⟩

/-- The travel lasts twelve hours. It lasts '12 i duže sati', so one per diem is reckoned, and 'od 8 do 12 sati', so half of one. One act, neither band narrower, no clause on priority. -/
theorem conflict : GenuineConflict full half :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Exactly twelve hours is the only case. -/
theorem overlap_only_at_12 (t : Travel) (h : Collide full half t) : t.minutes = 720 := by
  have h1 : 12 * 60 ≤ t.minutes := h.1.1.1
  have h2 : t.minutes ≤ 12 * 60 := h.2.1.1.2
  omega

/-- The reading not taken: 'do 12 sati' as less than twelve hours. -/
def halfBelow12 : Norm Travel Nat :=
  { half with scope := fun t => 8 * 60 ≤ t.minutes ∧ t.minutes < 12 * 60 }

theorem no_collision_if_below_12 (t : Travel) : ¬ Collide full halfBelow12 t := by
  intro h
  have h1 : 12 * 60 ≤ t.minutes := h.1.1.1
  have h2 : t.minutes < 12 * 60 := h.2.1.1.2
  omega

/-- The first half as it was before 10/18, 'duže od 12 sati'. -/
def fullBefore2018 : Norm Travel Nat :=
  { full with scope := fun t => 12 * 60 < t.minutes ∧ t.minutes ≤ 24 * 60 }

/-- Before 10/18 nothing collided, and with 'do 12' as less than twelve hours the travel of exactly twelve hours would have had no rule. -/
theorem before_2018 :
    (∀ t, ¬ Collide fullBefore2018 half t) ∧ ¬ fullBefore2018.scope witness ∧ ¬ halfBelow12.scope witness := by
  refine ⟨?_, ?_, ?_⟩
  · intro t h
    have h1 : 12 * 60 < t.minutes := h.1.1.1
    have h2 : t.minutes ≤ 12 * 60 := h.2.1.1.2
    omega
  · show ¬ (12 * 60 < 720 ∧ 720 ≤ 24 * 60)
    decide
  · show ¬ (8 * 60 ≤ 720 ∧ 720 < 12 * 60)
    decide

end BihLaw.Findings.Bih2580
