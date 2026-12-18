import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0428, cross-check (MH-564)

Second formalization, written without reading `BihLaw.Findings.Bih0428` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-564 and the text in
`corpus/rs/zakon-o-bankama-republike-srpske/` (4/17 with 19/18, 54/19, 63/24 and 45/25 applied by the
project, not an official consolidation; the dates are those its `meta.json` records).

**The texts** (Zakon o bankama Republike Srpske, Službeni glasnik Republike Srpske 4/17, 19/18, 54/19,
63/24, 45/25):

* čl. 291a, inserted into the act by 45/25 čl. 44 ("after čl. 291", the corpus edit list), under the title
  "Donošenje podzakonskih akata", in GLAVA XIV "Prelazne i završne odredbe":
  st. 1 "Agencija će donijeti podzakonske propise predviđene ovim zakonom u roku od šest mjeseci od dana
  stupanja na snagu ovog zakona."
  st. 2 "Do donošenja propisa iz stava 1. ovog člana primjenjuju se podzakonski propisi koji su važili na
  dan stupanja na snagu ovog zakona, a koji nisu sa njim u suprotnosti."
  st. 3 "Agencija će uskladiti podzakonske akte sa stopom adekvatnosti regulatornog kapitala iz člana 37.
  stav 9. ovog zakona najkasnije 90 dana prije dana primjene te stope."
* čl. 296: "Ovaj zakon stupa na snagu osmog dana od dana objavlјivanja u „Službenom glasniku Republike
  Srpske”."
* čl. 2: the "Agencija za bankarstvo Republike Srpske (u dalјem tekstu: Agencija)".
* čl. 291 st. 1 (4/17), kept: "Agencija će donijeti podzakonske propise predviđene ovim zakonom u roku od
  šest mjeseci od dana stupanja na snagu ovog zakona, osim podzakonskih propisa iz čl. od 221. do 259. ovog
  zakona koje će donijeti u roku od devet mjeseci …". čl. 291a st. 1 repeats its words.
* A bylaw a provision written by 45/25 provides for: čl. 230 st. 9, inserted by 45/25 čl. 35, "Agencija
  donosi akt kojim propisuje način i postupak, te razrađuje uslove otpisa ili konverzije elemenata kapitala i
  prihvatljivih obaveza iz ovog člana." (others: čl. 37 st. 9 and 10, čl. 219 st. 5, čl. 250 st. 7 as 45/25
  wrote them). Such a bylaw could not be adopted under 45/25's provision before 45/25 existed.

**Dates** (`meta.json`): 4/17 published 17 January 2017, so in force on 25 January 2017 (čl. 296, eighth day,
the day of publication not counted: `Date.addDays 8`). Six months from that day end on 25 July 2017
(`periodEnd`, the day of the sixth month with the same number; any count of the six months ends in 2017).
45/25 published 30 May 2025 and in force on the eighth day after publication (as `meta.json` records; 45/25
is in `corpus/` only through its edit list): 7 June 2025, the day čl. 291a joins the act (`dutyStart`). The
proof holds for any end of the period before 7 June 2025 (`impossible_of_periodEnd`).

**What complying means.** The Agency adopts the bylaw (`adopts`), on a day `adoptDay` within the period. What
is possible: čl. 291a governs only from 7 June 2025, and the bylaw it asks for is one a provision written by
45/25 provides for. The situation is the Agency on 7 June 2025 with such a bylaw not yet adopted
(`newBylawPending`): it is adopted on that day or later (`dutyStart ≤ adoptDay`).

**The defect.** The Agency must adopt the bylaw by 25 July 2017 and can adopt it only from 7 June 2025: no
conduct complies (`defect`).

**Reading.** čl. 291a is an article *of the act* (45/25 inserts it into the Zakon o bankama), so "stupanja na
snagu ovog zakona" is the act's entry into force under čl. 296, as "predviđene ovim zakonom" in the same
sentence is the act. Read as the entry into force of 45/25, the duty is meetable
(`amending_law_reading_meetable`): the legislator very likely meant that, as st. 3 (a time limit counted
from the day the new capital rate applies) also suggests. The finding rests on the text as written. Bylaws
provided for by provisions of 4/17 that 45/25 left alone are not the witness: for them the period ended in
2017 under čl. 291 too.
-/

namespace BihLaw.Findings.Bih0428CrossCheck

open BihLaw

/-- 4/17, published 17 January 2017 (`meta.json` "published", the masthead). -/
def published4_17 : Date := ⟨2017, 1, 17⟩

/-- The act's entry into force (čl. 296): the eighth day after publication. -/
def inForce4_17 : Date := published4_17.addDays 8

theorem inForce4_17_eq : inForce4_17 = ⟨2017, 1, 25⟩ := by decide

/-- "u roku od šest mjeseci od dana stupanja na snagu ovog zakona", read in the act: 25 July 2017. -/
def periodEnd : Date := ⟨2017, 7, 25⟩

/-- 45/25, published 30 May 2025 (`meta.json` notes). -/
def published45_25 : Date := ⟨2025, 5, 30⟩

/-- 45/25's entry into force (eighth day after publication): the day čl. 291a joins the act. -/
def dutyStart : Date := published45_25.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2025, 6, 7⟩ := by decide

/-- The Agency and one bylaw under čl. 291a st. 1, on the day the article enters into force. -/
structure Situation where
  /-- "Agencija" (čl. 2) -/
  agency : Bool
  /-- "podzakonske propise predviđene ovim zakonom": the bylaw is one the act provides for -/
  providedByAct : Bool
  /-- the provision that provides for it was written by 45/25 (e.g. čl. 230 st. 9), and the bylaw is not
  adopted on the day čl. 291a enters into force -/
  newBylawPending : Bool

/-- What the Agency does: the day it adopts the bylaw, and whether it adopts it. -/
structure Conduct where
  adoptDay : Date
  adopts : Bool

def zb (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25",
    article }

/-- Complying with čl. 291a st. 1 when the period ends on `p`: the bylaw is adopted on a day the duty and the
provision it implements govern, within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- čl. 291a st. 1, with the period ending on `p`. Conditions: the Agency; a bylaw the act provides for. No
exception is written (st. 2 says which bylaws apply meanwhile; st. 3 is a separate duty). -/
def adoptDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zb "čl. 291a st. 1"
    enacted := 20250607
    scope := fun s => s.agency = true ∧ s.providedByAct = true ∧ s.newBylawPending = true
    deontic := .duty (CompliantBy p) }

/-- čl. 291a st. 1 as written: six months from the act's entry into force, 25 July 2017. -/
def adoptDuty : Norm Situation Conduct := adoptDutyBy periodEnd

/-- The witness: the Agency on 7 June 2025 with the act of čl. 230 st. 9 not yet adopted. -/
def witness : Situation := { agency := true, providedByAct := true, newBylawPending := true }

theorem impossibleAt_of_pending {p : Date} (hp : p < dutyStart) (s : Situation)
    (ha : s.agency = true) (hb : s.providedByAct = true) (hn : s.newBylawPending = true) :
    ImpossibleDutyAt (adoptDutyBy p) s := by
  refine ⟨⟨⟨ha, hb, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- For any end of the six months before 7 June 2025. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (adoptDutyBy p) :=
  ⟨witness, impossibleAt_of_pending hp witness rfl rfl rfl⟩

/-- čl. 291a st. 1 as written is an impossible duty: the period ended on 25 July 2017, the duty arose on
7 June 2025. -/
theorem defect : ImpossibleDuty adoptDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: six months from 45/25's entry into force, 7 December 2025. Read so, the Agency
complies by adopting the bylaw on 7 June 2025. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (adoptDutyBy ⟨2025, 12, 7⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2025, 12, 7⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by rw [dutyStart_eq]; decide⟩

end BihLaw.Findings.Bih0428CrossCheck
