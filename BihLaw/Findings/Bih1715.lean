import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1715: regulations of the authority that keeps the central register "u roku od 90 dana od dana stupanja na snagu ovog zakona", a period that ended before the paragraph was written

State Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine (Službeni glasnik BiH 32/01, 56/08, 58/15), čl. 32
st. 3: "U roku od 90 dana od dana stupanja na snagu ovog zakona organ koji vodi centralnu evidenciju, u skladu sa Zakonom
kojim se regulira oblast centralne evidencije i razmjene podataka u BiH, donosi propise o: a) zaštiti podataka u
centralnoj evidenciji …; b) načinu dostavljanja podataka; c) način razmjene podataka …. d) provođenju člana 7a. stav 1. i
člana 8. st. 2.,3. i 4. ovog zakona."

Two amending laws wrote it (both read again in MH-1263):

* 56/08 (IDDEEA's copy) čl. 9 inserts st. 3 with tač. a) to c); adopted 17 June 2008 (second House, preamble), published 14
  July 2008 (act list of the gazette), in force on the eighth day (čl. 12): 22 July 2008.
* 58/15 (sluzbenilist.ba) čl. 9 adds tač. d) to the paragraph; adopted 15 July 2015, published 21 July 2015, in force on
  the eighth day (čl. 10): 29 July 2015. Čl. 7a and the present čl. 8 st. 2 to 4 are of the same law (čl. 1, 2).

**The reading.** Inside the act, "ovaj zakon" is the residence law, whose entry into force čl. 38 fixes: "Ovaj zakon stupa
na snagu 30 dana od dana objavljivanja u “ Službenom glasniku BiH“" (32/01, published 28 December 2001; in force 27
January 2002). Read so (`Reading.act`), the 90 days ended on 27 April 2002, before either law was adopted. The finding
rests on this reading, as BIH-0410 (an item added to such a lead-in) and BIH-0534.

Two other readings are shown. Counted from 56/08, which wrote the lead-in (`Reading.leadIn`), the 90 days ended on 20
October 2008 and tač. d) stays impossible. Only counted for each item from the law that wrote it (`Reading.itemLaw`),
which the legislature evidently meant, can all be met.
-/

namespace BihLaw.Findings.Bih1715

open BihLaw
open BihLaw.Findings.Bih0409 (not_between)

/-- 32/01: published 28 December 2001 (`meta.json` `published`), in force 30 days later (čl. 38). -/
def published32 : Date := ⟨2001, 12, 28⟩
def inForce32 : Date := published32.addDays 30
theorem inForce32_eq : inForce32 = ⟨2002, 1, 27⟩ := by decide +kernel

/-- The matters of čl. 32 st. 3, by the law that wrote them. -/
inductive Item where
  /-- tač. a), b) or c), written by 56/08 -/
  | aToC
  /-- tač. d), written by 58/15 -/
  | d
  deriving DecidableEq

/-- The day the second House adopted the law that wrote the item. -/
def adopted : Item → Date
  | .aToC => ⟨2008, 6, 17⟩
  | .d => ⟨2015, 7, 15⟩

/-- The day that law was published. -/
def published : Item → Date
  | .aToC => ⟨2008, 7, 14⟩
  | .d => ⟨2015, 7, 21⟩

/-- The day that law entered into force, the eighth after publication: the item governs from then. -/
def inForce (i : Item) : Date := (published i).addDays 8

theorem inForce_aToC : inForce .aToC = ⟨2008, 7, 22⟩ := by decide +kernel
theorem inForce_d : inForce .d = ⟨2015, 7, 29⟩ := by decide +kernel

/-- Which entry into force "stupanja na snagu ovog zakona" in čl. 32 st. 3 names. -/
inductive Reading where
  /-- that of the act the paragraph stands in (čl. 38) -/
  | act
  /-- that of 56/08, which wrote the lead-in -/
  | leadIn
  /-- for each item, that of the law that wrote it -/
  | itemLaw
  deriving DecidableEq

def start : Reading → Item → Date
  | .act, _ => inForce32
  | .leadIn, _ => inForce .aToC
  | .itemLaw, i => inForce i

/-- The last of the 90 days. -/
def deadline (r : Reading) (i : Item) : Date := (start r i).addDays 90

theorem deadline_act (i : Item) : deadline .act i = ⟨2002, 4, 27⟩ := by cases i <;> decide +kernel
theorem deadline_leadIn (i : Item) : deadline .leadIn i = ⟨2008, 10, 20⟩ := by cases i <;> decide +kernel
theorem deadline_itemLaw_d : deadline .itemLaw .d = ⟨2015, 10, 27⟩ := by decide +kernel

/-- The authority on a day, and one matter it has to regulate. -/
structure Situation where
  /-- the addressee is the authority that keeps the central register (since 58/15 the Agency, čl. 11 st. 1) -/
  registerAuthority : Bool
  /-- the day of the situation -/
  day : Date
  /-- the matter -/
  item : Item
  /-- it has already adopted a regulation on the matter -/
  hasRegulation : Bool

/-- čl. 32 st. 3 (quoted above), for one of its matters.

Conditions encoded: the addressee is the authority that keeps the central register, on a day the item governs (from the
entry into force of the law that wrote it). No exception is written elsewhere. "U skladu sa Zakonom …" bounds the content
of the regulation, not its time, and is left out.

Complying (conduct: the day the regulation is adopted): nothing more is needed where there is one; otherwise it is adopted
on a calendar day no later than the last of the 90 days, and not before the law that wrote the item was adopted: a
regulation cannot be adopted under a provision that is not yet a law's. Any later bound only makes it harder. -/
def regulateAt (r : Reading) : Norm Situation Date :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15",
        article := "čl. 32 st. 3" }
    enacted := 20150729
    scope := fun s => s.registerAuthority = true ∧ inForce s.item ≤ s.day
    deontic := .duty fun s x =>
      s.hasRegulation = true ∨ (x.Valid ∧ x ≤ deadline r s.item ∧ adopted s.item ≤ x) }

/-- The paragraph on the reading the finding rests on. -/
def regulate : Norm Situation Date := regulateAt .act

/-- The witnesses: the authority on the day the item enters into force, without a regulation on it. -/
def witness (i : Item) : Situation :=
  { registerAuthority := true, day := inForce i, item := i, hasRegulation := false }

theorem impossible_of_lt (r : Reading) (i : Item) (h : deadline r i < adopted i) :
    ImpossibleDutyAt (regulateAt r) (witness i) := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by cases i <;> exact ⟨rfl, by decide +kernel⟩), ?_⟩
  intro x hx
  rcases hx with hx | ⟨_, h1, h2⟩
  · exact nomatch (show false = true from hx)
  · exact not_between h ⟨h1, h2⟩

/-- Every item is impossible: for tač. a) to c) on 22 July 2008 and for tač. d) on 29 July 2015 the 90 days had ended on 27
April 2002. -/
theorem defect_each (i : Item) : ImpossibleDutyAt regulate (witness i) :=
  impossible_of_lt .act i (by cases i <;> decide +kernel)

/-- **BIH-1715.** On 29 July 2015 the authority has no regulation on carrying out čl. 7a st. 1; it would have to adopt one by
27 April 2002 and not before 15 July 2015. -/
theorem defect : ImpossibleDuty regulate := ⟨witness .d, defect_each .d⟩

/-- Counted from 56/08, which wrote the lead-in, tač. d) is impossible still: the 90 days ended on 20 October 2008. -/
theorem defect_leadIn : ImpossibleDuty (regulateAt .leadIn) :=
  ⟨witness .d, impossible_of_lt .leadIn .d (by decide +kernel)⟩

/-- Control: counted for each item from the law that wrote it, the duty can be met in every situation it governs. -/
theorem itemLaw_meetable : ¬ ImpossibleDuty (regulateAt .itemLaw) :=
  not_impossibleDuty_of_meetable (n := regulateAt .itemLaw) rfl fun s _ => by
    refine ⟨inForce s.item, Or.inr ?_⟩
    cases s.item <;> exact ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩

end BihLaw.Findings.Bih1715
