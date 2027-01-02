import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-2815: the commission for appointing the Council of the Communications Agency due 'u roku od 15 dana od dana stupanja na snagu ovog zakona' (state Zakon o komunikacijama čl. 39 st. 4), 15 days that ended before the paragraph was written

Zakon o komunikacijama (Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12; consolidated by the project in `corpus/`). Formalized in MH-2001,
on the shape of BIH-0534 and BIH-1716.

* Čl. 39 st. 2: 'Vijeće Agencije ima sedam članova koje imenuje Parlamentarna skupština Bosne i Hercegovine na period od četiri godine …'
* Čl. 39 st. 4: 'Parlamentarna skupština Bosne i Hercegovine, u roku od 15 dana od dana stupanja na snagu ovog zakona, na prijedlog Vijeća
  ministara Bosne i Hercegovine, osniva ad hoc komisiju za provođenje postupka imenovanja Vijeća Agencije …'
* Čl. 50 st. 1: 'Ovaj zakon stupa na snagu osam dana nakon objavljivanja u "Službenom glasniku BiH".'

31/03 was published on 21 October 2003 (`meta.json`, `published`). St. 4 was inserted by 98/12 čl. 1 (read again in MH-2001 on the act page of
sluzbenilist.ba): adopted by the House of Representatives on 22 November 2012 and by the House of Peoples 'održanoj 4. i 6. decembra 2012.
godine', published on 10 December 2012, in force 'osmog dana od dana objavljivanja' (its čl. 2, which sets no period of its own).

**The reading.** Inside the act, 'ovaj zakon' is the act the paragraph stands in, whose entry into force čl. 50 fixes (`Reading.act`); the
paragraphs inserted with st. 4 use the words so ('na poslovima iz djelokruga Agencije, utvrđenim ovim zakonom', st. 3 tač. c; 'član 36. stav 4.
ovog zakona', st. 9). The 15 days ended on 13 November 2003. Counted from the entry into force of 98/12 (`Reading.amendingLaw`), which is
plainly what was meant for the first appointment, they ended on 2 January 2013 and the duty could be met. The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih2815

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 31/03: published on 21 October 2003, in force eight days after publication (čl. 50 st. 1). -/
def published31 : Date := ⟨2003, 10, 21⟩
def inForce31 : Date := published31.addDays 8
theorem inForce31_eq : inForce31 = ⟨2003, 10, 29⟩ := by decide +kernel

/-- 98/12: adopted by the second House on 6 December 2012, published on 10 December 2012, in force on the eighth day (its čl. 2). -/
def adopted98 : Date := ⟨2012, 12, 6⟩
def published98 : Date := ⟨2012, 12, 10⟩
def inForce98 : Date := published98.addDays 8
theorem inForce98_eq : inForce98 = ⟨2012, 12, 18⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce31
  | .amendingLaw => inForce98

/-- The last of the 15 days. -/
def deadline (r : Reading) : Date := (start r).addDays 15

theorem deadline_act : deadline .act = ⟨2003, 11, 13⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2013, 1, 2⟩ := by decide +kernel

/-- A body on a day. -/
structure Situation where
  /-- the addressee is the Parliamentary Assembly of BiH -/
  assembly : Bool
  /-- the day of the situation -/
  day : Date
  /-- a commission such as čl. 39 st. 4 describes existed already when the paragraph was adopted -/
  hasCommission : Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o komunikacijama",
    gazette := "Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12", article }

/-- Čl. 39 st. 4, its duty of the Parliamentary Assembly (quoted above; 'osniva' states a duty).

Conditions encoded: the addressee, on a day the paragraph governs (from 18 December 2012). The proposal of the Council of Ministers and the
commission's composition are how the duty is performed, not conditions of it; leaving them out only helps compliance. No exception is written
elsewhere.

Complying (conduct: the day the commission is set up): a commission that existed already needs nothing; otherwise it is set up on a calendar day
no later than the last of the 15 days and not before the law that orders it was adopted. Any later bound only makes it harder. -/
def setUpIn (r : Reading) : Norm Situation Date :=
  { source := src "čl. 39 st. 4",
    enacted := 20121218,
    scope := fun s => s.assembly = true ∧ inForce98 ≤ s.day,
    deontic := .duty fun s d => s.hasCommission = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted98 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def setUp : Norm Situation Date := setUpIn .act

/-- The witness: the Parliamentary Assembly on 18 December 2012, without a commission. -/
def witness : Situation := { assembly := true, day := ⟨2012, 12, 18⟩, hasCommission := false }

/-- **BIH-2815.** The duty governs the witness; the commission would have to be set up by 13 November 2003 and not before 6 December 2012. -/
theorem defect : ImpossibleDuty setUp := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide +kernel⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted98) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from the entry into force of 98/12 the duty can be met, for instance on 27 December 2012. -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (setUpIn .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := setUpIn .amendingLaw) rfl
    fun _ _ => ⟨⟨2012, 12, 27⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- The limit of that control: it covers the first appointment. No day four years (st. 2) or more after 98/12 came into force lies within the
15 days on either reading, so for the later appointments the paragraph gives no time limit that could be kept. -/
theorem later_appointment_outside (r : Reading) (d : Date) : ¬ (d ≤ deadline r ∧ (⟨2016, 12, 18⟩ : Date) ≤ d) :=
  not_between (by cases r <;> decide +kernel)

end BihLaw.Findings.Bih2815
