import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2564: overtime at night in the ŽZH interior ministry: one supplement (KU čl. 33 st. (2)) vs both (PL čl. 27 st. (2))

Formalized in MH-1900.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"), čl. 33:
* st. (1): 'Osnovna plaća djelatnika, uvećat će se: a) 40% za rad noću između od 22.00 do 06.00 sati, … f) 40% za prekovremeni rad, …'
* st. (2): 'Gore navedeni dodaci međusobno se isključuju i primjenjuje se onaj koji je najpovoljniji za djelatnika osim naknade pod točkom j).'

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine ŽZH 14/26; "PL"), čl. 27:
* st. (1): 'U slučaju prekovremenog rada, rada u neradne dane, noćnog rada … državni službenik i namještenik ima pravo na naknadu osnovne plaće, razmjerno vremenu trajanja tog rada, uvećanom za postotak …'
* st. (2): 'Naknade iz stavka (1) ovoga članka se međusobno ne isključuju, osim naknade za pripravnost za rad.'

The persons are civil servants and employees of the ministry. PL does not apply to police officers (čl. 1 st. (2)). Night work is 22 to 6 in both acts (PL čl. 2 st. (1) k)).

**Priority.** An agreement regulates rights 'sukladno zakonu i drugim propisima' (ŽZH Zakon o radu čl. 140 st. 1), so it stands below the law. KU čl. 3 st. (3), last sentence ('primjenjuje se za
uposlenika najpovoljnije pravo'), stands in the lower act: it is encoded as `overrides`, without effect across ranks. KU čl. 64 st. (3) only obliges the parties to negotiate once new pay laws are in force.

**Time.** KU is in force from 11. 9. 2024 (čl. 67) for 24 months (čl. 62 st. (1)); the further 90 days of st. (2) are not modelled. PL applies from 1. 6. 2026 (čl. 60). Both dates are in the norms' `scope`.
The amendment of KU published in 16/26 could not be read. The press reports that KU's provisions on the same matters cease once the canton's pay laws apply. If its words say so from
1. 6. 2026, no day is left that both norms govern (`no_collision_if_ended`). The theorem is about the two texts that were read.

Conduct: which of the two supplements are paid for hours that are both overtime and night work. The rates are left out: nothing depends on them.
-/

namespace BihLaw.Findings.Bih2564

open BihLaw

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- Work of a civil servant or employee of the ministry. -/
structure Work where
  /-- it is overtime (KU čl. 35 st. (1), PL čl. 2 st. (1) l)) -/
  overtime : Bool
  /-- it is done between 22 and 6 (KU čl. 33 st. (1) a), PL čl. 2 st. (1) k)) -/
  night : Bool
  /-- the day, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- The supplements the ministry pays for the work. -/
structure Pay where
  overtimePaid : Bool
  nightPaid : Bool
  deriving Repr, DecidableEq

/-- KU čl. 33 st. (1) a), f) and st. (2) (quoted above): each ground gives its supplement, but of two that meet only one is paid.

Conditions: work on one of the two grounds, within the time of the agreement. -/
def agreement : Norm Work Pay :=
  { source := agreementSource "čl. 33 st. 2"
    enacted := 20240911
    scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := .duty fun m c =>
      (c.overtimePaid = true → m.overtime = true) ∧ (c.nightPaid = true → m.night = true)
        ∧ ((m.overtime = true ∨ m.night = true) → (c.overtimePaid = true ∨ c.nightPaid = true))
        ∧ ¬ (c.overtimePaid = true ∧ c.nightPaid = true) }

theorem agreement_applies (m : Work) (h : 20240911 ≤ m.date ∧ m.date < 20260911) : agreement.applies m :=
  Norm.applies_of_no_exceptions rfl h

/-- PL čl. 27 st. (1) and (2) (quoted above): a right to the compensation on each ground, and the two do not exclude each other.

Conditions: work on the ground, from the day the law applies (čl. 60). -/
def law : Norm Work Pay :=
  { source := lawSource "čl. 27 st. 2"
    enacted := 20260618
    scope := fun m => 20260601 ≤ m.date
    deontic := .duty fun m c => (m.overtime = true → c.overtimePaid = true) ∧ (m.night = true → c.nightPaid = true) }

theorem law_applies (m : Work) (h : 20260601 ≤ m.date) : law.applies m := Norm.applies_of_no_exceptions rfl h

/-- All overtime at night is a case, in the time both texts share. -/
theorem collide_overtime_at_night (m : Work) (ho : m.overtime = true) (hn : m.night = true) (h₁ : 20260601 ≤ m.date) (h₂ : m.date < 20260911) :
    Collide agreement law m := by
  refine ⟨agreement_applies m ⟨by omega, h₂⟩, law_applies m h₁, ?_⟩
  intro c ⟨⟨_, _, _, hx⟩, hl⟩
  exact hx ⟨hl.1 ho, hl.2 hn⟩

/-- Two hours of overtime from 22 to 24 on a working day in July 2026. -/
def witness : Work := { overtime := true, night := true, date := 20260715 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An employee of the ministry works overtime from 22 to 24 in July 2026: the law orders both compensations, the agreement only one. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_overtime_at_night witness rfl rfl (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- Control: work on one ground only gives one supplement under both. -/
theorem no_collision_on_one_ground (m : Work) (h : m.overtime = false ∨ m.night = false) : ¬ Collide agreement law m := by
  intro ⟨_, _, hc⟩
  refine hc ⟨m.overtime, m.night⟩ ⟨⟨id, id, id, ?_⟩, id, id⟩
  intro ⟨ho, hn⟩
  rcases h with h | h
  · exact absurd (ho.symm.trans h) (by decide)
  · exact absurd (hn.symm.trans h) (by decide)

/-- KU as it would stand if the unread amendment (16/26) ended the provision on the day the pay law applies. -/
def agreementEnded : Norm Work Pay :=
  { agreement with scope := fun m => 20240911 ≤ m.date ∧ m.date < 20260601 }

theorem no_collision_if_ended (m : Work) : ¬ Collide agreementEnded law m := by
  intro ⟨ha, hl, _⟩
  have h₁ : m.date < 20260601 := ha.1.2
  have h₂ : 20260601 ≤ m.date := hl.1
  omega

end BihLaw.Findings.Bih2564
