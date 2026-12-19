import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409
import BihLaw.Findings.Bih0597

/-!
# BIH-0598: the Federal Minister of Finance to prescribe the manner and procedure of the Tax Administration's opinions "u roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona", a period that ended eight years before 40/10 wrote the duty

Federacija BiH, Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22; 33/02 from the Government's register with the eight amending acts
applied in `corpus/`), čl. 96 st. 2, as 40/10 čl. 46 replaced the whole article ("Član 96. mijenja se i glasi:", read
in MH-684 on the Government's register page of 40/10, 2010/zakoni/26bos.html, a source of `meta.json`): st. 1 makes
giving opinions a duty of the Tax Administration, st. 2 reads "Način i postupak davanja mišljenja iz prethodnog stava
propisat će ministar podzakonskim aktom u roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona."

**The duty is 40/10's.** The 33/02 čl. 96 (the register page of 33/02, reread in MH-684) let the Tax Administration
give opinions ("Porezna uprava može izdavati mišljenja poreznim obveznicima …") and left "Uvjeti i naknade za mišljenje"
to bylaws, with no period of its own (čl. 97 gave all bylaws 30 days). 40/10 made the bylaw one on the manner and
procedure of opinions that are now a duty, and gave it 60 days.

**The reading.** As in BIH-0597 (same act, same amending act, same words): "ovog zakona" is the Zakon o Poreznoj
upravi, in force from 27 July 2002 (33/02 of 19 July 2002, čl. 99); the 60 days ended on 25 September 2002; the
paragraph exists from 22 July 2010 (40/10 of 14 July 2010, its čl. 48), and 40/10 was voted no earlier than 2009 (its
čl. 1 cites 57/09). The other reading (from 40/10's entry into force, to 20 September 2010) makes the duty meetable
(`amendingLaw_meetable`). The finding rests on the first reading.

**The rulebook already in force.** On 22 July 2010 the Pravilnik o uvjetima, postupku i naknadama za mišljenja Porezne
uprave was in force: it appeared in Službene novine FBiH 54/03 of 31 October 2003 (the gazette's act list, MH-684) and
was repealed only by the Pravilnik o mišljenjima Porezne uprave (32/24, in `corpus/`), čl. 35: "Stupanjem na snagu ovog
pravilnika prestaje da važi Pravilnik o uslovima, postupku i naknadama za mišljenja Porezne uprave (\"Službene novine
Federacije BiH\", broj 54/03)." 54/03 is not in `corpus/` and was not read. The module counts a bylaw already in force
as compliance, but only if it was published within the period (a bylaw prescribes from its publication); 54/03 appeared
more than a year after the period ended, so the duty is impossible with it (`defect`, the witness as things stood) and
without it (`defect_without_rulebook`). Whether 54/03, adopted under the old permission on conditions and fees, prescribes
"način i postupak davanja mišljenja" at all is therefore not needed. The act lists of 2002 show no act with "mišljenj…"
in its title, so no bylaw on opinions appeared within the period.
-/

namespace BihLaw.Findings.Bih0598

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)
open BihLaw.Findings.Bih0597 (inForce40 voted40Bound deadline src)

/-- 54/03: the issue of 31 October 2003 (the gazette's act list). -/
def published54_03 : Date := ⟨2003, 10, 31⟩

/-- The Federal Minister of Finance on a day. -/
structure Situation where
  /-- čl. 96 st. 2: "ministar" (čl. 4 st. 2: "federalnog ministra finansija (u daljnjem tekstu: ministar)") -/
  minister : Bool
  /-- the day of publication of a bylaw on the manner and procedure of giving opinions already in force on the
  situation's day, if there is one -/
  existing : Option Date
  /-- the day of the situation -/
  day : Date

/-- čl. 96 st. 2: "Način i postupak davanja mišljenja iz prethodnog stava propisat će ministar podzakonskim aktom u
roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona."

Conditions encoded: the addressee is the Minister, on a day the paragraph governs (from 40/10's entry into force,
22 July 2010). St. 1 (the Tax Administration's duty to give opinions on request) says what the bylaw is about; no
exception is written elsewhere. Čl. 97 (30 days from the same day, 33/02) only makes compliance harder.

Complying (conduct: the day the bylaw is published): a bylaw on the matter already in force counts, if it was
published within the period; otherwise the bylaw is published on a calendar day no later than the last day of the
60 days, and not before 2009 (`voted40Bound`: a bylaw cannot be adopted under a provision not yet voted). -/
def prescribeAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 96 st. 2",
    enacted := 20100722,
    scope := fun s => s.minister = true ∧ inForce40 ≤ s.day,
    deontic := .duty fun s d =>
      (∃ e, s.existing = some e ∧ e ≤ deadline r) ∨ (d.Valid ∧ d ≤ deadline r ∧ voted40Bound ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def prescribe : Norm Situation Date := prescribeAt .act

/-- No conduct meets the duty, on the literal reading, for the Minister on a day it governs, if no bylaw on the matter
published by 25 September 2002 is in force. -/
theorem unmeetable_of (s : Situation) (hs : ∀ e, s.existing = some e → ¬ e ≤ deadline .act) (d : Date) :
    ¬ ((∃ e, s.existing = some e ∧ e ≤ deadline .act) ∨
        (d.Valid ∧ d ≤ deadline .act ∧ voted40Bound ≤ d)) := by
  intro h
  rcases h with ⟨e, he, hle⟩ | ⟨_, h1, h2⟩
  · exact hs e he hle
  · exact not_between (a := deadline .act) (b := voted40Bound) (by decide +kernel) ⟨h1, h2⟩

/-- The witness as things stood: the Federal Minister of Finance on 22 July 2010, the day 40/10 enters into force,
with the rulebook of 54/03 (31 October 2003) in force and no bylaw yet adopted under the rewritten čl. 96 st. 2. The
paragraph governs the situation; the rulebook appeared after 25 September 2002, and a new bylaw would need a day no
later than 25 September 2002 and not before 1 January 2009. -/
def witness : Situation := { minister := true, existing := some published54_03, day := ⟨2010, 7, 22⟩ }

theorem defect : ImpossibleDuty prescribe := by
  refine (impossibleDuty_iff (n := prescribe) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [prescribe, prescribeAt]⟩, ?_⟩
  refine unmeetable_of witness ?_
  intro e he
  cases he
  decide +kernel

/-- The same day without any bylaw on opinions in force: also impossible. -/
theorem defect_without_rulebook : ImpossibleDuty prescribe := by
  refine (impossibleDuty_iff (n := prescribe) rfl).2
    ⟨{ witness with existing := none }, ⟨⟨rfl, by decide +kernel⟩, by simp [prescribe, prescribeAt]⟩, ?_⟩
  exact unmeetable_of _ (fun e he => Option.noConfusion he)

/-- Control: counted from 40/10's entry into force (to 20 September 2010), the duty can be met in every situation it
governs (the bylaw published on 1 September 2010, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (prescribeAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := prescribeAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2010, 9, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0598
