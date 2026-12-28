import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3250, cross-check (MH-2772)

Second formalization, written from the claim and the articles' text in `corpus/` before the first
module was opened.

* Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika
  Srednjobosanskog kantona (13/26), čl. 25: "Ova Uredba stupa na snagu sljedećeg dana od dana
  donošenja i objavit će se u „Službenim novinama Srednjobosanskog kantona”."
* Ustav Srednjobosanskog kantona, čl. 34 st. 1: "Kantonalni propisi stupaju na snagu kao što je u
  njima utvrđeno, ali ne prije nego što budu objavljeni u službenim novinama Kantona."

The situation is a regulation with the days on which it was adopted and published; the conduct is
the day from which those who apply it treat it as in force.
-/

namespace BihLaw.Findings.Bih3250CrossCheck

open BihLaw.Temporal

/-- Who adopted the regulation: the canton's Assembly, its Government, or a minister. -/
inductive Issuer where
  | assembly
  | government
  | minister
  deriving DecidableEq

/-- A regulation whose entry into force is to be determined. -/
structure Regulation where
  /-- It is a regulation of the canton ('kantonalni propis'). -/
  cantonal : Bool
  /-- It is the decree of 13/26 ('Ova Uredba'). -/
  thisDecree : Bool
  issuer : Issuer
  /-- 'dan donošenja' -/
  adopted : Date
  /-- The day it was published in the canton's gazette; `none` while it is not. -/
  published : Option Date

def decreeSource : Source :=
  { jurisdiction := .canton "Srednjobosanski"
    rank := .bylaw
    act := "Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 13/26"
    article := "čl. 25" }

def constitutionSource : Source :=
  { jurisdiction := .canton "Srednjobosanski"
    rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := "čl. 34 st. 1" }

/-- Čl. 25 of the decree. Condition: the regulation is this decree ('Ova Uredba'). Content: it is in
force from the day after the day of its adoption ('sljedećeg dana od dana donošenja'). The second half
('i objavit će se') orders publication and ties no date to it. -/
def decree : Norm Regulation Date where
  source := decreeSource
  enacted := 20261030
  scope := fun r => r.thisDecree = true
  deontic := .duty fun r d => d = r.adopted.next

/-- Čl. 34 st. 1 of the Constitution. Condition: a regulation of the canton ('Kantonalni propisi'),
whoever adopts it: čl. 53 st. 1 a) speaks of 'kantonalnih zakona i drugih propisa' and čl. 56 st. 1 d)
of ministers' 'donošenje propisa', so the word is not kept for the Assembly's acts. Content: the day
the regulation sets, but not before its publication in the canton's gazette; an unpublished one is
not in force on any day. The words 'kao što je u njima utvrđeno' leave the day to the regulation only
within that limit, so they are no clause giving way to it (`yields` stays empty). In force at midnight
of 28 March 1996 (čl. 92 st. 3); no amendment changed čl. 34. -/
def constitution : Norm Regulation Date where
  source := constitutionSource
  enacted := 19960328
  scope := fun r => r.cantonal = true
  deontic := .duty fun r d => ∃ p, r.published = some p ∧ p ≤ d

/-- The decree as it was made: adopted by the Government on 29 October 2026, published in 13/26 on
13 November 2026. -/
def witness : Regulation where
  cantonal := true
  thisDecree := true
  issuer := .government
  adopted := ⟨2026, 10, 29⟩
  published := some ⟨2026, 11, 13⟩

/-- The decree's own day is 30 October 2026. -/
theorem own_day : witness.adopted.next = ⟨2026, 10, 30⟩ := by decide

theorem unsettled : ¬ Settled decree constitution ∧ ¬ Settled constitution decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide for this decree whenever it is published later than the day after its adoption. -/
theorem collide_of_later_publication {r : Regulation} {p : Date} (hd : r.thisDecree = true)
    (hc : r.cantonal = true) (hp : r.published = some p) (hlt : r.adopted.next < p) :
    Collide decree constitution r := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hc, ?_⟩
  intro d hh
  obtain ⟨h1, q, hq, hle⟩ := hh
  rw [hp] at hq
  cases hq
  subst h1
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (Date.lt_def.1 hlt) (Date.le_def.1 hle))

/-- Witness: the decree itself, adopted on 29 October and published on 13 November 2026. It is 'ova
Uredba' of čl. 25, which puts it in force on 30 October, and a regulation of the canton under čl. 34
st. 1 of the Constitution, which lets it be in force on no day before 13 November. No day meets both. -/
theorem conflict : GenuineConflict decree constitution :=
  ⟨witness, collide_of_later_publication rfl rfl rfl (by decide), unsettled⟩

/-- *Lex superior* names the Constitution as the norm to apply; it does not reconcile the two. -/
theorem constitution_prevails : Prevails constitution decree witness :=
  (superior_beats_posterior (a := constitution) (b := decree) rfl (by decide) (fun h => h)
    (fun h => h) (Norm.applies_of_no_exceptions rfl (show witness.cantonal = true from rfl))
    (Norm.applies_of_no_exceptions rfl (show witness.thisDecree = true from rfl))).2

/-- Control: published by the day after its adoption, the decree could have met both. -/
theorem no_collision_if_published_in_time {r : Regulation} {p : Date} (hp : r.published = some p)
    (hle : p ≤ r.adopted.next) : ¬ Collide decree constitution r :=
  fun h => h.2.2 r.adopted.next ⟨rfl, p, hp, hle⟩

/-- The reading not taken: čl. 34, which stands under the heading 'Skupština Kantona', speaks only of
the Assembly's regulations. -/
def constitutionAssemblyOnly : Norm Regulation Date :=
  { constitution with scope := fun r => r.cantonal = true ∧ r.issuer = .assembly }

/-- Control: on that reading a decree of the Government is outside čl. 34 and nothing collides. -/
theorem no_collision_if_assembly_only {r : Regulation} (h : r.issuer = .government) :
    ¬ Collide decree constitutionAssemblyOnly r := by
  intro hc
  have h' : r.issuer = .assembly := hc.2.1.1.2
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih3250CrossCheck
