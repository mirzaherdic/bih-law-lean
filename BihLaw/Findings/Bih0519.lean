import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0519: the rulebook of čl. 29 st. 4 due "u roku tri mjeseca od dana stupanja na snagu ovog Zakona", a period that ended before the item was written

Federation of BiH, Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in
`corpus/`, no official consolidated text), čl. 111 st. 5: "Federalni ministar donijet će propise iz člana 29. stav 4
čl. 30. stav 2.; čl. 76. stav 2.; čl. 81. stav 5. i čl. 83. stav 5. ovog Zakona u roku tri mjeseca od dana stupanja
na snagu ovog Zakona." 4/10 čl. 41 wrote the words "člana 29. stav 4" into the list of 2/06 ("donijet će propise iz
čl. 30." becomes "donijet će propise iz člana 29. stav 4 čl. 30.") and left the period of 2/06 as it was. čl. 29
st. 4 ("Evidencija, arhiviranje i uvid u planske dokumente iz nadležnosti Federacije uredit će se pravilnikom kojeg
donosi Ministar."), the rulebook's legal basis, was inserted by 4/10 čl. 9.

**The reading.** The period is the text of 2/06; for the acts 2/06 listed it ran from the act's entry into force
(čl. 118: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u ”Službenim novinama Federacije BiH”."; 2/06
published 18 January 2006, `meta.json` `published`; in force 26 January 2006), and one sentence names one day. Read
so (`Reading.act`, the reading of BIH-0410), the rulebook of čl. 29 st. 4 was due by 26 April 2006, while 4/10 was
published on 27 January 2010 and entered into force on 4 February 2010 (the eighth day, its čl. 46). 4/10 states no
period of its own for the new item. Counted from 4/10's entry into force (`Reading.amendingLaw`) it is meetable.
-/

namespace BihLaw.Findings.Bih0519

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 2/06: published 18 January 2006 (act list of the gazette, `meta.json` `published`), in force on the eighth day
(čl. 118). -/
def published2 : Date := ⟨2006, 1, 18⟩
def inForce2 : Date := published2.addDays 8
theorem inForce2_eq : inForce2 = ⟨2006, 1, 26⟩ := by decide

/-- 32/08: published 4 June 2008 (act list of Službene novine FBiH 32/08). 4/10 čl. 1 amends the act "br. 2/06,
72/07 i 32/08", so čl. 29 st. 4, which 4/10 čl. 9 wrote, was adopted after this day: the earliest day it can be
taken to exist. The day the two Houses adopted 4/10 is not printed on the register's page; any later floor
(adoption, publication on 27 January 2010, entry into force) only makes compliance harder. -/
def published32 : Date := ⟨2008, 6, 4⟩

/-- 4/10: published 27 January 2010 (act list of Službene novine FBiH 4/10), in force on the eighth day (its
čl. 46: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja"). -/
def published4 : Date := ⟨2010, 1, 27⟩
def inForce4 : Date := published4.addDays 8
theorem inForce4_eq : inForce4 = ⟨2010, 2, 4⟩ := by decide

def start : Reading → Date
  | .act => inForce2
  | .amendingLaw => inForce4

/-- The last day of the three months, counted to the day of the same number in the third month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 3

theorem deadline_act : deadline .act = ⟨2006, 4, 26⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2010, 5, 4⟩ := by decide

/-- The federal minister on a day, and the rulebook of čl. 29 st. 4. -/
structure Situation where
  /-- the addressee is the federal minister ("Federalni ministar"; "Ministar" in čl. 29 st. 4) -/
  minister : Bool
  /-- the day of the situation -/
  day : Date
  /-- the minister has already adopted the rulebook of čl. 29 st. 4 -/
  adopted : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- čl. 111 st. 5, as far as it names čl. 29 st. 4: "Federalni ministar donijet će propise iz člana 29. stav 4 …
ovog Zakona u roku tri mjeseca od dana stupanja na snagu ovog Zakona."

Conditions encoded: the addressee is the federal minister, on a day the item governs (from 4/10's entry into force,
4 February 2010; the words "člana 29. stav 4" did not stand in st. 5 before). No exception is written elsewhere in
the act.

Complying (conduct: the day the minister adopts the rulebook): a minister who already has the rulebook needs nothing
(counting it as complying only helps compliance); otherwise the rulebook is adopted on a calendar day no later than
the last day of the three months, and not before its legal basis, čl. 29 st. 4, can exist (after 32/08 of 4 June
2008, which 4/10 amends): a rulebook "iz člana 29. stav 4" is one adopted on that paragraph. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 111 st. 5",
    enacted := 20100204,
    scope := fun s => s.minister = true ∧ inForce4 ≤ s.day,
    deontic := .duty fun s d =>
      s.adopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ published32 ≤ d) }

/-- The item on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the federal minister on 4 February 2010, the day the item enters into force, without the rulebook
of čl. 29 st. 4. The item governs it; complying would need the rulebook adopted by 26 April 2006 and not before
4 June 2008, and no day is both. -/
def witness : Situation := { minister := true, day := ⟨2010, 2, 4⟩, adopted := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := published32) (by decide) ⟨h1, h2⟩

/-- Control: counted from 4/10's entry into force (to 4 May 2010), the duty can be met in every situation it
governs (the rulebook adopted on 1 March 2010, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2010, 3, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0519
