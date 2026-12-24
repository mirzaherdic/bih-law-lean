import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1716: the regulation on the price of the identity card "u roku od 90 dana od dana stupanja na snagu ovog zakona", a period that ended before the paragraph was written

State Zakon o ličnoj karti državljana Bosne i Hercegovine (Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12),
čl. 40 st. 4: "U roku od 90 dana od dana stupanja na snagu ovog zakona, Vijeće ministara Bosne i Hercegovine, na prijedlog
Agencije, donosi propis o cijeni lične karte." St. 3 has the same words on time for the Agency's regulations.

Written by amending laws (IDDEEA's copies, read again in MH-1263):

* 18/12 čl. 12 inserts st. 4, and tač. e) in st. 3; adopted 29 February 2012 (second House, preamble), published 6 March
  2012 (act list of the gazette), in force on the eighth day (čl. 13): 14 March 2012.
* 56/08 čl. 11 inserts st. 3 with tač. a) to d); adopted 17 June 2008, published 14 July 2008, in force on the eighth day
  (čl. 13): 22 July 2008. 18/12 only put the Agency's name for 'organ koji vodi centralnu evidenciju'.

**The reading.** Inside the act, "ovaj zakon" is the identity card law, whose entry into force čl. 42 fixes: "Ovaj zakon
stupa na snagu 30 dana od dana objavljivanja u “ Službenom glasniku BiH“" (32/01, published 28 December 2001; in force 27
January 2002). Read so (`Reading.act`), the 90 days ended on 27 April 2002, almost ten years before 18/12 was adopted.
Counted from the law that wrote the provision (`Reading.amendingLaw`), which the legislature evidently meant, the duty is
meetable. The finding rests on the first reading, as BIH-0409 and BIH-0534.
-/

namespace BihLaw.Findings.Bih1716

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 32/01: published 28 December 2001 (`meta.json` `published`), in force 30 days later (čl. 42). -/
def published32 : Date := ⟨2001, 12, 28⟩
def inForce32 : Date := published32.addDays 30
theorem inForce32_eq : inForce32 = ⟨2002, 1, 27⟩ := by decide +kernel

/-- The regulations čl. 40 st. 3 and 4 ask for, by the law that wrote the provision. -/
inductive Matter where
  /-- st. 4: the price of the identity card, written by 18/12 -/
  | price
  /-- st. 3 tač. e), written by 18/12 -/
  | st3e
  /-- st. 3 tač. a) to d), written by 56/08 -/
  | st3aToD
  deriving DecidableEq

/-- The two addressees. -/
inductive Body where
  /-- the Council of Ministers of BiH -/
  | council
  /-- the Agency (for st. 3 until 18/12: the authority that keeps the central register) -/
  | agency
  deriving DecidableEq

def addressee : Matter → Body
  | .price => .council
  | .st3e => .agency
  | .st3aToD => .agency

/-- The day the second House adopted the law that wrote the provision. -/
def adopted : Matter → Date
  | .st3aToD => ⟨2008, 6, 17⟩
  | _ => ⟨2012, 2, 29⟩

/-- The day that law was published. -/
def published : Matter → Date
  | .st3aToD => ⟨2008, 7, 14⟩
  | _ => ⟨2012, 3, 6⟩

/-- The day that law entered into force, the eighth after publication: the provision governs from then. -/
def inForce (m : Matter) : Date := (published m).addDays 8

theorem inForce_price : inForce .price = ⟨2012, 3, 14⟩ := by decide +kernel
theorem inForce_st3aToD : inForce .st3aToD = ⟨2008, 7, 22⟩ := by decide +kernel

def start : Reading → Matter → Date
  | .act, _ => inForce32
  | .amendingLaw, m => inForce m

/-- The last of the 90 days. -/
def deadline (r : Reading) (m : Matter) : Date := (start r m).addDays 90

theorem deadline_act (m : Matter) : deadline .act m = ⟨2002, 4, 27⟩ := by cases m <;> decide +kernel
theorem deadline_amendingLaw_price : deadline .amendingLaw .price = ⟨2012, 6, 12⟩ := by decide +kernel

/-- A body on a day. -/
structure Situation where
  body : Body
  day : Date
  /-- it has already adopted a regulation on the matter -/
  hasRegulation : Bool

/-- čl. 40 st. 4 for `price`, st. 3 for the other matters (quoted above).

Conditions encoded: the addressee, on a day the provision governs (from the entry into force of the law that wrote it). No
exception is written elsewhere. The Agency's proposal (st. 4) is a step of the procedure, not a condition of the duty:
leaving it out only helps compliance.

Complying (conduct: the day the regulation is adopted): nothing more is needed where there is one; otherwise it is adopted
on a calendar day no later than the last of the 90 days, and not before the law that wrote the provision was adopted: a
regulation cannot be adopted under a provision that is not yet a law's. Any later bound only makes it harder. -/
def regulateAt (r : Reading) (m : Matter) : Norm Situation Date :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12",
        article := if m = .price then "čl. 40 st. 4" else "čl. 40 st. 3" }
    enacted := (inForce m).key
    scope := fun s => s.body = addressee m ∧ inForce m ≤ s.day
    deontic := .duty fun s x =>
      s.hasRegulation = true ∨ (x.Valid ∧ x ≤ deadline r m ∧ adopted m ≤ x) }

/-- čl. 40 st. 4 on the reading the finding rests on. -/
def regulatePrice : Norm Situation Date := regulateAt .act .price

/-- The witnesses: the addressee on the day the provision enters into force, without a regulation. -/
def witness (m : Matter) : Situation := { body := addressee m, day := inForce m, hasRegulation := false }

/-- Both paragraphs are impossible on this reading, st. 3 as st. 4. -/
theorem defect_each (m : Matter) : ImpossibleDuty (regulateAt .act m) := by
  refine ⟨witness m, Norm.applies_of_no_exceptions rfl (by cases m <;> exact ⟨rfl, by decide +kernel⟩), ?_⟩
  intro x hx
  rcases hx with hx | ⟨_, h1, h2⟩
  · exact nomatch (show false = true from hx)
  · exact not_between (a := deadline .act m) (b := adopted m) (by cases m <;> decide +kernel) ⟨h1, h2⟩

/-- **BIH-1716.** On 14 March 2012 the Council of Ministers has no regulation on the price of the identity card; it would have
to adopt one by 27 April 2002 and not before 29 February 2012. -/
theorem defect : ImpossibleDuty regulatePrice := defect_each .price

/-- Control: counted from the law that wrote the provision (for st. 4 to 12 June 2012), each duty can be met. -/
theorem amendingLaw_meetable (m : Matter) : ¬ ImpossibleDuty (regulateAt .amendingLaw m) :=
  not_impossibleDuty_of_meetable (n := regulateAt .amendingLaw m) rfl fun _ _ => by
    refine ⟨inForce m, Or.inr ?_⟩
    cases m <;> exact ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩

end BihLaw.Findings.Bih1716
