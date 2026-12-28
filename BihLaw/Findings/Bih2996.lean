import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2996: the Constitution of Srednjobosanski kanton to be aligned with that of the Federation by 19 January 2003 (čl. 97 st. 1, written by an amendment adopted on 26 June 2003): no impossible duty

Decided in MH-2081.

**Where the date comes from.** Constitution of the Federation čl. IX.11d: "U roku od devet mjeseci od dana usvajanja ovih amandmana, ustavi kantona, zakoni, drugi propisi i
akti i sudska pravila bit će usklađeni sa Ustavom Federacije Bosne i Hercegovine." The amendments are those of the High Representative's Decision 149/02 of 19 April 2002
(Službene novine Federacije BiH 16/02), as the date shows; the number of the amendment that
wrote čl. IX.11d was not read. Nine months from that day end on 19 January 2003, the very day čl. 97 st. 1 names.

**The reading taken.** Čl. 97 st. 1 repeats the duty the canton already had, with its last day; it lays down no second one. The duty began on 19 April 2002 and could be met for
nine months. Reasons: the same object, the same measure and the same last day as čl. IX.11d; the paragraph names a calendar day and counts nothing from its own adoption, while
st. 2, on laws and other acts, gives a new time limit from the adoption of the amendments. A duty whose time limit was missed is a breach, not an impossible duty. This is an
inference: čl. 97 does not cite čl. IX.11d.

**The reading not taken**: a new duty that begins with the canton's amendment. Nothing done from then on meets 19 January 2003 (`impossible_if_new_duty`).
-/

namespace BihLaw.Findings.Bih2996

open BihLaw

/-- What čl. 97 st. 1 does. -/
inductive Reading where
  /-- repeats the duty of čl. IX.11d of the Constitution of the Federation -/
  | restates
  /-- lays down a duty of its own, from the adoption of the amendment on -/
  | newDuty
  deriving Repr, DecidableEq

/-- The first day on which the duty can be performed as a duty. The amendment enters into force only on its publication in 8/03, whose day was not read; it cannot be before the
adoption, so the day of adoption is the most favourable one for the duty. -/
def begins : Reading → Date
  | .restates => ⟨2002, 4, 19⟩
  | .newDuty => ⟨2003, 6, 26⟩

/-- 'do 19. januara 2003. godine' -/
def lastDay : Date := ⟨2003, 1, 19⟩

/-- The canton on a day on which it is bound. -/
structure Situation where
  /-- the Assembly, which adopts amendments to the Constitution (čl. 41 tač. a) -/
  assembly : Bool
  day : Date

/-- Čl. 97 st. 1: "Ustav Srednjobosanskog kantona uskladit će se s Ustavom Federacije Bosne i Hercegovine do 19. januara 2003. godine." Conduct: the day on which the
Constitution is aligned. Complying: a calendar day within the life of the duty, from its beginning to its last day. No exception is written. -/
def align (r : Reading) : Norm Situation Date :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .constitution, act := "Ustav Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
                article := "čl. 97 st. 1" }
    scope := fun s => s.assembly = true ∧ begins r ≤ s.day
    deontic := .duty fun _ d => d.Valid ∧ begins r ≤ d ∧ d ≤ lastDay }

/-- As the federal duty repeated, it could be met, for instance on 1 December 2002. -/
theorem not_impossible : ¬ ImpossibleDuty (align .restates) :=
  not_impossibleDuty_of_meetable (n := align .restates) rfl
    fun _ _ => ⟨⟨2002, 12, 1⟩, by decide, by decide, by decide⟩

/-- Control, the reading not taken: as a new duty it is impossible, since its last day is before its beginning. -/
theorem impossible_if_new_duty : ImpossibleDuty (align .newDuty) := by
  refine (impossibleDuty_iff (n := align .newDuty) rfl).2
    ⟨⟨true, ⟨2003, 6, 26⟩⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  have h1 : 20030626 ≤ d.key := h1
  have h2 : d.key ≤ 20030119 := h2
  omega

end BihLaw.Findings.Bih2996
