import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0595: the Federal Minister of Finance to adopt the rulebook on calculating and paying contributions "u roku od 60 dana od dana stupanja na snagu ovog Zakona", a period that ended almost ten years before 14/08 wrote the duty

Federacija BiH, Zakon o doprinosima (Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08,
91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25; the Tax Administration's unofficial consolidation in `corpus/`,
corrected to the official texts in MH-665), čl. 20 st. 1, as 14/08 čl. 20 replaced the whole article ("Član 20.
mijenja se i glasi:", read on the Government register page of 14/08, a source of `meta.json`): "Federalni ministar
finansija će u roku od 60 dana od dana stupanja na snagu ovog Zakona donijeti pravilnik o načinu obračunavanja i
plaćanja doprinosa."

**The period is 14/08's.** The 35/98 wording of čl. 20 asked for an instruction within ten days ("Uputstvo o nacinu
obracuna i uplate doprinosa donijet ce Federalni ministar finansija … u roku od deset dana od dana stupanja na snagu
ovog zakona", the register page of 35/98, retyped without diacritics). 14/08 made the duty new in kind (a rulebook)
and in period (60 days). Of the acts between them, 16/01, 37/01, 1/02 and 17/06 touch no čl. 20 (their register
pages, sources of `meta.json`; 1/02 čl. 2 names an "Uputstvo o načinu obračunavanja i uplate doprinosa" only in
čl. 7). Whatever 54/00 did (its articles were replaced by 37/01), every act before 14/08 is later than the period.

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o doprinosima, whose entry into force čl. 23 fixes: "Ovaj
zakon stupa na snagu osmog dana od dana objavljivanja u ‘’Službenim novinama Federacije BiH’’." 35/98 appeared on
3 September 1998 (`meta.json` `published`, the gazette's act list), so the act entered into force on 11 September 1998
and the 60 days, the day of entry into force not counted, ended on 10 November 1998 (`deadline_act`). Read so
(`Reading.act`, the reading on which BIH-0409, BIH-0429, BIH-0447 and BIH-0514 were certified), no rulebook adopted
under the provision 14/08 wrote can meet the period: 14/08 appeared in the issue of 24 March 2008 (`meta.json` notes,
the gazette's act list) and entered into force on the eighth day ("Ovaj Zakon stupa na snagu osmog dana od dana
objavljivanja u "Službenim novinama Federacije BiH", a primjenjivat će se od 1. januara 2009. godine.", its čl. 23),
1 April 2008; and it was voted no earlier than 2006, since its čl. 1 amends the act as published "br. 35/98, 54/00,
16/01, 37/01, 1/02 i 17/06", citing an issue of 2006. The other reading (`Reading.amendingLaw`) counts from 14/08's
entry into force; the duty is then meetable (`amendingLaw_meetable`). Counted from 14/08's first day of application
(1 January 2009) it is meetable too. The finding rests on the first reading and says so.
-/

namespace BihLaw.Findings.Bih0595

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 35/98: the issue of 3 September 1998 (`meta.json` `published`), in force on the eighth day after publication
(čl. 23). -/
def published35 : Date := ⟨1998, 9, 3⟩
def inForce35 : Date := published35.addDays 8
theorem inForce35_eq : inForce35 = ⟨1998, 9, 11⟩ := by decide +kernel

/-- 14/08: the issue of 24 March 2008 (`meta.json` notes, the gazette's act list), in force on the eighth day after
publication (its čl. 23). -/
def published14 : Date := ⟨2008, 3, 24⟩
def inForce14 : Date := published14.addDays 8
theorem inForce14_eq : inForce14 = ⟨2008, 4, 1⟩ := by decide +kernel

/-- No day before this one can be the day the Parliament voted 14/08: its čl. 1 cites 17/06, an issue of 2006. The
real day of the vote (before the issue of 24 March 2008) is later, which only makes compliance harder. -/
def voted14Bound : Date := ⟨2006, 1, 1⟩

/-- The last day of the 60 days "od dana stupanja na snagu ovog Zakona", on each reading (the day of entry into force
not counted). -/
def deadline : Reading → Date
  | .act => inForce35.addDays 60
  | .amendingLaw => inForce14.addDays 60

theorem deadline_act : deadline .act = ⟨1998, 11, 10⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2008, 5, 31⟩ := by decide +kernel

/-- The Federal Minister of Finance on a day. -/
structure Situation where
  /-- čl. 20 st. 1: "Federalni ministar finansija" -/
  minister : Bool
  /-- a rulebook on the manner of calculating and paying contributions under the rewritten st. 1 has already been
  adopted (then nothing is left to do) -/
  rulebookAdopted : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o doprinosima",
    gazette := "Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25",
    article }

/-- čl. 20 st. 1: "Federalni ministar finansija će u roku od 60 dana od dana stupanja na snagu ovog Zakona donijeti
pravilnik o načinu obračunavanja i plaćanja doprinosa."

Conditions encoded: the addressee is the Federal Minister of Finance, on a day the paragraph in its 14/08 wording
governs (from 14/08's entry into force, 1 April 2008; before, čl. 20 asked for an instruction within ten days). No
exception is written elsewhere: st. 2 and 3 (the yearly publication of the bases) take no case out of st. 1, and
čl. 21 and 22 concern the regulations that applied before the act and the rules in force when the obligation arises.

Complying (conduct: the day the rulebook is adopted): a Minister who has already adopted the rulebook needs nothing
(counting it as complying only helps compliance); otherwise the rulebook is adopted on a calendar day no later than
the last day of the 60 days, and not before 2006: a rulebook cannot be adopted under a provision the Parliament has
not yet voted, and 14/08 was voted no earlier than 2006 (`voted14Bound`). Any later bound (the real day of the vote,
publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 20 st. 1",
    enacted := 20080401,
    scope := fun s => s.minister = true ∧ inForce14 ≤ s.day,
    deontic := .duty fun s d => s.rulebookAdopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ voted14Bound ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Federal Minister of Finance on 1 April 2008, the day 14/08 enters into force, with no rulebook
adopted under the rewritten st. 1 (none could rest on that provision before it was in force; whether one was adopted
later is not in `corpus/` and does not matter: a later rulebook cannot meet a period that ended in 1998). The paragraph
governs the situation; complying would need the rulebook adopted by 10 November 1998 and not before 1 January 2006,
and no day is both. -/
def witness : Situation := { minister := true, rulebookAdopted := false, day := ⟨2008, 4, 1⟩ }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := voted14Bound) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 14/08's entry into force (to 31 May 2008), the duty can be met in every situation it
governs (the rulebook adopted on 2 May 2008, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2008, 5, 2⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0595
