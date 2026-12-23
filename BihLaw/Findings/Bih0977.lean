import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0977: the cantonal ministry of health to adopt the instruction on applying the UKC founder law 'u roku od 30 (trideset) dana od dana stupanja na snagu ovog Zakona', a period that ended five months before the duty was written

Tuzlanski kanton, Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla (Službene
novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02; amendments applied in `corpus/`,
no official consolidated text), čl. 25a, inserted by 1/98 čl. 2. Formalized in MH-888; the shape of BIH-0429.

**The reading.** Inside the act 'ovaj Zakon' is the law of 1997, whose entry into force čl. 26 fixes: 'Ovaj Zakon stupa na
snagu osmog dana od dana objavljivanja u “Službenim novinama Tuzlansko-podrinjskog kantona”.' (9/97, the issue of 21 July
1997; in force 29 July 1997). The same sentence's 'Uputstvo o primjeni odredaba ovog Zakona' can only mean that law. Read so
(`Reading.act`), the 30 days ended on 28 August 1997. 1/98 was adopted on 28 January 1998 and entered into force on the day of
its publication, 6 February 1998 (its čl. 3). The other reading (`Reading.amendingLaw`) counts from 1/98's entry into force,
to 8 March 1998; the duty is then meetable (`amendingLaw_meetable`). It is evidently what was meant, but needs 'ovog Zakona'
to name the amending law in one place and the amended law in the other. The finding rests on the first reading, as BIH-0409,
BIH-0425 and BIH-0429 do.

**An instruction already adopted.** Unlike the package of BIH-0429, an instruction on applying the 1997 law could have been
adopted before čl. 25a existed. A ministry that had done so is counted as complying (`adoptedBefore`); the witness is one that
had not.
-/

namespace BihLaw.Findings.Bih0977

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 9/97: the issue of 21 July 1997 (its masthead; `meta.json` `published`), in force on the eighth day (čl. 26). -/
def published9 : Date := ⟨1997, 7, 21⟩
def inForce9 : Date := published9.addDays 8
theorem inForce9_eq : inForce9 = ⟨1997, 7, 29⟩ := by decide +kernel

/-- 1/98: in force on the day of publication, 6 February 1998 (its čl. 3; `meta.json` notes). -/
def inForce1 : Date := ⟨1998, 2, 6⟩

/-- The last day of the 30 days "od dana stupanja na snagu ovog Zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce9.addDays 30
  | .amendingLaw => inForce1.addDays 30

theorem deadline_act : deadline .act = ⟨1997, 8, 28⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨1998, 3, 8⟩ := by decide +kernel

/-- A cantonal body on a day. -/
structure Situation where
  /-- čl. 25a: "Ministarstvo zdravstva Kantona" -/
  ministry : Bool
  /-- an instruction on applying the law was adopted before 6 February 1998 (then nothing is left to do) -/
  adoptedBefore : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla",
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02",
    article }

/-- čl. 25a: "Ministarstvo zdravstva Kantona će u roku od 30 ( trideset ) dana od dana stupanja na snagu ovog Zakona
donijeti Uputstvo o primjeni odredaba ovog Zakona."

Conditions encoded: the addressee is the cantonal ministry of health, on a day the article governs (from 6 February 1998). No
exception is written elsewhere.

Complying (conduct: the day the instruction is adopted): a ministry that adopted one before 6 February 1998 needs nothing;
for any other the day of adoption is, by what `adoptedBefore = false` says, 6 February 1998 or later, and must be a calendar
day no later than the last of the 30 days. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 25a",
    enacted := 19980206,
    scope := fun s => s.ministry = true ∧ inForce1 ≤ s.day,
    deontic := .duty fun s d => s.adoptedBefore = true ∨ (d.Valid ∧ d ≤ deadline r ∧ inForce1 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the ministry on 6 February 1998, the day čl. 25a enters into force, with no instruction adopted. Complying
would need one adopted by 28 August 1997 and not before 6 February 1998, and no day is both. -/
def witness : Situation := { ministry := true, adoptedBefore := false, day := ⟨1998, 2, 6⟩ }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := inForce1) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 1/98's entry into force (to 8 March 1998), the duty can be met in every situation it governs (the
instruction adopted on 20 February 1998, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨1998, 2, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0977
