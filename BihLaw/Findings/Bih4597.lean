import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4597: overtime at night in the cantonal bodies of ŽZH: the decree's increases exclude each other (UN čl. 5 st. (2)) vs they do not (PL čl. 27 st. (2))

Formalized in MH-1900.

Uredba o naknadama koje nemaju karakter plaće (Narodne novine ŽZH 16/26; "UN"), čl. 5:
* st. (1): 'Zaposleniku će se osnovna plaća uvećati za: a) prekovremeni rad 50 %, b) rad noću 35 %, …'
* st. (2): 'Naknade iz stavka (1) ovoga članka se međusobno isključuju.'

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine ŽZH 14/26; "PL"), čl. 27:
* st. (1): 'U slučaju prekovremenog rada, rada u neradne dane, noćnog rada … državni službenik i namještenik ima pravo na naknadu osnovne plaće, razmjerno vremenu trajanja tog rada, uvećanom za postotak …'
* st. (2): 'Naknade iz stavka (1) ovoga članka se međusobno ne isključuju, osim naknade za pripravnost za rad.'
* st. (5): 'Visina i način ostvarivanja prava na naknadu iz stavka (1) ovoga članka utvrđuje se Uredbom Vlade.'

The persons are civil servants and employees of the cantonal bodies. UN also covers others ('zaposlenik', čl. 1 st. (1)). School staff
have the allowances of PL čl. 27 to 39 too (PL čl. 49 st. (1)), so the same collision reaches them (corrected in MH-3989). Neither act applies to police officers.
Night work is 22 to 6 in PL (čl. 2 st. (1) k)) and 22 to 7 in UN (čl. 2 a)); the situation takes the hours both cover.

**Priority.** UN is issued under čl. 27 st. (5), so it stands below the law. That clause leaves the Government 'visina i način ostvarivanja'. Whether two compensations exclude each other is settled by
st. (2) of the law itself, so the clause is not read as leaving it open. An inference: if it did, the decree would be an exception the law allows, and nothing would be left
(`not_genuine_if_delegated`).

**Time.** UN is applied from 1. 6. 2026 (čl. 10), as PL is (čl. 60).

Conduct: which of the two compensations are paid for hours that are both overtime and night work. The rates are left out: nothing depends on them.
-/

namespace BihLaw.Findings.Bih4597

open BihLaw

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := "Uredba o naknadama koje nemaju karakter plaće",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/26", article }

def lawAct : String := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- Work of a civil servant or employee of a cantonal body. -/
structure Work where
  /-- it is overtime (PL čl. 2 st. (1) l), UN čl. 2 b)) -/
  overtime : Bool
  /-- it is done between 22 and 6 (PL čl. 2 st. (1) k); within UN čl. 2 a)) -/
  night : Bool
  /-- the day, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- The compensations the body pays for the work. -/
structure Pay where
  overtimePaid : Bool
  nightPaid : Bool
  deriving Repr, DecidableEq

/-- UN čl. 5 st. (1), (2) (quoted above): each ground gives its increase, but of two that meet only one is paid.

Conditions: work on one of the grounds, from the day the decree is applied (čl. 10). -/
def decree : Norm Work Pay :=
  { source := decreeSource "čl. 5 st. 2"
    enacted := 20260707
    scope := fun m => 20260601 ≤ m.date
    deontic := .duty fun m c =>
      (c.overtimePaid = true → m.overtime = true) ∧ (c.nightPaid = true → m.night = true)
        ∧ ((m.overtime = true ∨ m.night = true) → (c.overtimePaid = true ∨ c.nightPaid = true))
        ∧ ¬ (c.overtimePaid = true ∧ c.nightPaid = true) }

theorem decree_applies (m : Work) (h : 20260601 ≤ m.date) : decree.applies m := Norm.applies_of_no_exceptions rfl h

/-- PL čl. 27 st. (1) and (2) (quoted above): a right to the compensation on each ground, and the two do not exclude each other.

Conditions: work on the ground, from the day the law applies (čl. 60). -/
def law : Norm Work Pay :=
  { source := lawSource "čl. 27 st. 2"
    enacted := 20260618
    scope := fun m => 20260601 ≤ m.date
    deontic := .duty fun m c => (m.overtime = true → c.overtimePaid = true) ∧ (m.night = true → c.nightPaid = true) }

theorem law_applies (m : Work) (h : 20260601 ≤ m.date) : law.applies m := Norm.applies_of_no_exceptions rfl h

/-- All overtime at night since 1. 6. 2026 is a case. -/
theorem collide_overtime_at_night (m : Work) (ho : m.overtime = true) (hn : m.night = true) (h : 20260601 ≤ m.date) : Collide decree law m := by
  refine ⟨decree_applies m h, law_applies m h, ?_⟩
  intro c ⟨⟨_, _, _, hx⟩, hl⟩
  exact hx ⟨hl.1 ho, hl.2 hn⟩

/-- Two hours of overtime from 22 to 24 on a working day in October 2026. -/
def witness : Work := { overtime := true, night := true, date := 20261014 }

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A civil servant works overtime from 22 to 24 in October 2026: the law orders both compensations, the decree only one. The decree stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_overtime_at_night witness rfl rfl (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decree witness :=
  (superior_beats_posterior (a := law) (b := decree) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (decree_applies witness (by decide))).2

/-- Control: work on one ground only gives one compensation under both. -/
theorem no_collision_on_one_ground (m : Work) (h : m.overtime = false ∨ m.night = false) : ¬ Collide decree law m := by
  intro ⟨_, _, hc⟩
  refine hc ⟨m.overtime, m.night⟩ ⟨⟨id, id, id, ?_⟩, id, id⟩
  intro ⟨ho, hn⟩
  rcases h with h | h
  · exact absurd (ho.symm.trans h) (by decide)
  · exact absurd (hn.symm.trans h) (by decide)

/-- Control, the other reading of PL čl. 27 st. (5): 'način ostvarivanja' lets the decree say that the compensations exclude each other. -/
def lawDelegating : Norm Work Pay :=
  { law with exceptions := [{ source := lawSource "čl. 27 st. 5", holds := fun _ => True }] }

theorem not_genuine_if_delegated : ¬ GenuineConflict decree lawDelegating :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih4597
