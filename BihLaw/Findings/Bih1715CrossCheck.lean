import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1715, cross-check (MH-1524)

Second formalization, written without reading `BihLaw.Findings.Bih1715` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1524, the act in `corpus/` and the amending laws.

**The texts** (Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine):

* čl. 32 st. 3: "U roku od 90 dana od dana stupanja na snagu ovog zakona organ koji vodi centralnu evidenciju, u skladu
  sa Zakonom kojim se regulira oblast centralne evidencije i razmjene podataka u BiH, donosi propise o: a) zaštiti
  podataka u centralnoj evidenciji …; b) načinu dostavljanja podataka; c) način razmjene podataka između organa koji
  vodi centralnu evidenciju i nadležnih organa. d) provođenju člana 7a. stav 1. i člana 8. st. 2.,3. i 4. ovog zakona."
* čl. 11 st. 1: the central register is kept by the Agency ("Agencija … vodi i održava centralnu evidenciju").
* čl. 38: "Ovaj zakon stupa na snagu 30 dana od dana objavljivanja u “ Službenom glasniku BiH“ …"
* 56/08 čl. 9 added st. 3 with items a) to c); its čl. 12: in force "osmog dana od dana objavljivana". 58/15 čl. 9
  added item d); its čl. 10: in force "osmog dana od dana objavljivanja". čl. 7a and the present čl. 8 st. 2 to 4 are
  58/15's own (čl. 1 and 2). (IDDEEA's copy of 56/08 and sluzbenilist.ba for 58/15, reread in this session.)

**Dates.** 32/01 in force on 27 January 2002; the 90 days ended on 27 April 2002. 56/08, published 14 July 2008, in
force on 22 July 2008; 58/15, published 21 July 2015, in force on 29 July 2015.

**What complying means.** The authority adopts regulations on every item ("propise o: a) … d)"), each within the
period. A regulation that already stands when its item becomes law counts; otherwise it can be adopted under the item
from that day on. The adoption "u skladu sa Zakonom …" is asked too. No exception is written. čl. 32 st. 2 (the MCP,
90 days from publication) is another duty of another body.

**Reading.** The amending law writes the words into the act, where "ovog zakona" names the act throughout; so "stupanja
na snagu ovog zakona" is the entry into force of 32/01. The other reading (the entry into force of the amending law,
which the legislature evidently meant) makes the duty meetable: `amending_law_reading_meetable`. No other article of
the amending law sets a period for this duty; its final articles were read.

-/

namespace BihLaw.Findings.Bih1715CrossCheck

open BihLaw

/-- The act, 32/01, published 28 December 2001 (`meta.json`). -/
def published32_01 : Date := ⟨2001, 12, 28⟩

def zppb (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15", article }

/-- čl. 38: 30 days from publication. -/
def inForce : Date := published32_01.addDays 30

theorem inForce_eq : inForce = ⟨2002, 1, 27⟩ := by decide +kernel

/-- "U roku od 90 dana". -/
def periodEnd : Date := inForce.addDays 90

theorem periodEnd_eq : periodEnd = ⟨2002, 4, 27⟩ := by decide +kernel

/-- 56/08 (published 14 July 2008) in force on the eighth day: st. 3 with items a) to c). -/
def start56_08 : Date := (⟨2008, 7, 14⟩ : Date).addDays 8

theorem start56_08_eq : start56_08 = ⟨2008, 7, 22⟩ := by decide +kernel

/-- 58/15 (published 21 July 2015) in force on the eighth day: item d). -/
def start58_15 : Date := (⟨2015, 7, 21⟩ : Date).addDays 8

theorem start58_15_eq : start58_15 = ⟨2015, 7, 29⟩ := by decide +kernel

/-- The subjects of čl. 32 st. 3. -/
inductive Item where
  | dataProtection
  | delivery
  | exchange
  /-- item d) "provođenju člana 7a. stav 1. i člana 8. st. 2.,3. i 4. ovog zakona" -/
  | carryingOut
  deriving DecidableEq

/-- The day the item became law. -/
def Item.start : Item → Date
  | .carryingOut => start58_15
  | _ => start56_08

/-- A body on a day. -/
structure Situation where
  day : Date
  /-- "organ koji vodi centralnu evidenciju" -/
  keepsCentralRegister : Bool
  /-- the regulation on the item already stood when the item became law -/
  alreadyRegulated : Item → Bool

/-- For each item: whether and when the body adopts the regulation. -/
structure Conduct where
  adopts : Item → Bool
  adoptionDay : Item → Date
  /-- "u skladu sa Zakonom kojim se regulira oblast centralne evidencije i razmjene podataka u BiH" -/
  inAccordance : Bool

def CompliantWith (p : Date) (s : Situation) (c : Conduct) : Prop :=
  ∀ i : Item, i.start ≤ s.day → s.alreadyRegulated i = true ∨
    (c.adopts i = true ∧ c.inAccordance = true ∧ i.start ≤ c.adoptionDay i ∧ c.adoptionDay i ≤ p)

/-- čl. 32 st. 3 with the period ending on `p`. Conditions: the body keeps the central register, on a day on which the
paragraph is law. Each item binds from the day it is law. -/
def bylawDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zppb "čl. 32 st. 3"
    enacted := 20080722
    scope := fun s => start56_08 ≤ s.day ∧ s.keepsCentralRegister = true
    deontic := .duty (CompliantWith p) }

/-- čl. 32 st. 3 as written: 90 days from the act's entry into force. -/
def bylawDuty : Norm Situation Conduct := bylawDutyBy periodEnd

/-- Any item in force and not yet regulated makes the duty impossible, if the period ended before the item was law. -/
theorem impossibleAt {p : Date} (s : Situation) (hs : (bylawDutyBy p).scope s) (i : Item)
    (hi : i.start ≤ s.day) (hp : p < i.start) (hn : s.alreadyRegulated i = false) :
    ImpossibleDutyAt (bylawDutyBy p) s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc i hi with h | ⟨_, _, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- The witness: the Agency on 29 July 2015, with regulations on items a) to c) and none on item d). -/
def witness : Situation :=
  { day := start58_15, keepsCentralRegister := true,
    alreadyRegulated := fun i => decide (i ≠ .carryingOut) }

/-- čl. 32 st. 3 as written is an impossible duty: the regulation on carrying out čl. 7a st. 1 was due by 27 April 2002
and could be adopted under item d) only from 29 July 2015. -/
theorem defect : ImpossibleDuty bylawDuty :=
  ⟨witness, impossibleAt witness ⟨by decide +kernel, rfl⟩ .carryingOut (Nat.le_refl _) (by decide +kernel) rfl⟩

/-- Items a) to c) alone, as 56/08 left the paragraph, fail in the same way: on 22 July 2008, with no regulation. -/
theorem defect_as_of_56_08 :
    ImpossibleDutyAt bylawDuty
      { day := start56_08, keepsCentralRegister := true, alreadyRegulated := fun _ => false } :=
  impossibleAt _ ⟨Nat.le_refl _, rfl⟩ .delivery (Nat.le_refl _) (by decide +kernel) rfl

/-- The reading not taken: 90 days from the entry into force of the law that wrote the item (27 October 2015 for
item d)). Each item can then be regulated on the day it becomes law. -/
theorem amending_law_reading_meetable (i : Item) : ∃ d : Date, i.start ≤ d ∧ d ≤ i.start.addDays 90 :=
  ⟨i.start, Nat.le_refl _, by cases i <;> decide +kernel⟩

/-- So too for the whole paragraph, counted from the entry into force of 58/15. -/
theorem amending_law_58_15_meetable : ¬ ImpossibleDuty (bylawDutyBy (start58_15.addDays 90)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantWith (start58_15.addDays 90)) rfl
    fun _ _ => ⟨⟨fun _ => true, Item.start, true⟩,
      fun i _ => Or.inr ⟨rfl, rfl, Nat.le_refl _, by cases i <;> decide +kernel⟩⟩

end BihLaw.Findings.Bih1715CrossCheck
