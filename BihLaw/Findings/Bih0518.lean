import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0518: the Senate to align the University statute "u narednih 90 dana od dana stupanja na snagu ovog zakona", a period that ended six years before 11/16 wrote the duty

Unsko-sanski kanton, Zakon o Univerzitetu u Bihaću (Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni
tekst, 25/17, 19/25; 25/17 and 19/25 applied in `corpus/`), čl. 50a: "Senat Univerziteta je u obavezi u narednih 90
dana od dana stupanja na snagu ovog zakona usaglasiti odredbe statuta Univerziteta u Bihaću sa odredbama ovog zakona
i isti uputiti Skupštini kantona." The consolidated text does not mark the source of čl. 50a. The Zakon o izmjenama i
dopunama Zakona o Univerzitetu u Bihaću (Službeni glasnik USK 11/16, item 507; adopted by the Assembly at its 10th
extraordinary session on 2 August 2016, Broj: 01-02-1-386/16; read in the gazette in MH-543 and again in MH-557)
inserted it by its čl. 9: "Iza člana 49. dodaje se novi član 49. a. koji glasi: „Član 49. a. (Statut) „Senat
Univerziteta je u obavezi u narednih 90 dana od dana stupanja na snagu ovog Zakona usaglasiti odredbe Statuta …"; the
consolidation numbered it 50a. It is not 11/16's own transitional article (that is its čl. 10, under its own heading
"PRELAZNE I ZAVRŠNE ODREDBE", now čl. 50b).

**The reading.** Inside the act, "ovaj zakon" is the Zakon o Univerzitetu u Bihaću of 16/09 (čl. 51), whose entry into
force čl. 50 fixes: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u „službenom glasniku Unsko sanskog
kantona." 16/09 appeared on 16 October 2009 (the issue's masthead), so the act was in force on 24 October 2009. Read
so (`Reading.act`, the reading of BIH-0409), the 90 days ended on 22 January 2010. 11/16 appeared on 8 August 2016
and entered into force on the eighth day (its čl. 12), 16 August 2016. The other reading (`Reading.amendingLaw`)
counts from 11/16's entry into force; the duty is then meetable (`amendingLaw_meetable`). The finding rests on the
first reading and says so; 19/25 čl. 16 later added čl. 52, which counts a fresh 90 days "od dana stupanja na snagu
izmjena i dopuna ovog Zakona", naming the amending law when it means it.
-/

namespace BihLaw.Findings.Bih0518

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 16/09: published 16 October 2009 (masthead), in force on the eighth day (čl. 50). -/
def published16 : Date := ⟨2009, 10, 16⟩
def inForce16 : Date := published16.addDays 8
theorem inForce16_eq : inForce16 = ⟨2009, 10, 24⟩ := by decide +kernel

/-- 11/16: adopted 2 August 2016, published 8 August 2016 (masthead), in force on the eighth day (its čl. 12). -/
def adopted11 : Date := ⟨2016, 8, 2⟩
def published11 : Date := ⟨2016, 8, 8⟩
def inForce11 : Date := published11.addDays 8
theorem inForce11_eq : inForce11 = ⟨2016, 8, 16⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce16
  | .amendingLaw => inForce11

/-- The last of the "narednih 90 dana", on each reading. -/
def deadline (r : Reading) : Date := (start r).addDays 90

theorem deadline_act : deadline .act = ⟨2010, 1, 22⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2016, 11, 14⟩ := by decide +kernel

/-- The University's Senate on a day, and its statute. -/
structure Situation where
  /-- the addressee is the Senate of the University ("Senat Univerziteta") -/
  senate : Bool
  /-- the day of the situation -/
  day : Date
  /-- the statute departs from a provision as 11/16 wrote it (11/16 čl. 1–8 added to or replaced čl. 9, 16, 21, 22, 30,
  32 and 45, among them the qualifications of the governing board's members, čl. 16 st. 4) -/
  departsFrom11 : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o Univerzitetu u Bihaću",
    gazette := "Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25",
    article }

/-- čl. 50a (quoted above).

Conditions encoded: the addressee is the Senate, on a day the article governs (from 11/16's entry into force,
16 August 2016; the article did not exist before). No exception is written elsewhere.

Complying (conduct: the day the Senate aligns the statute and sends it to the Assembly): a statute that departs from
no provision 11/16 wrote needs nothing (counting it as complying only helps compliance); otherwise the aligned
statute is sent on a calendar day no later than the last of the 90 days, and not before the Assembly adopted 11/16
(2 August 2016): a statute cannot be aligned with provisions that are not yet a law's. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 50a",
    enacted := 20160816,
    scope := fun s => s.senate = true ∧ inForce11 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom11 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted11 ≤ d) }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: the Senate on 16 August 2016, when 11/16 enters into force, with a statute not aligned with the
provisions 11/16 changed. The article governs it; complying would need the aligned statute sent by 22 January 2010
and not before 2 August 2016, and no day is both. -/
def witness : Situation := { senate := true, day := ⟨2016, 8, 16⟩, departsFrom11 := true }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact Bool.noConfusion h
  · exact not_between (a := deadline .act) (b := adopted11) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 11/16's entry into force (to 14 November 2016), the duty can be met in every situation it
governs (the aligned statute sent on 1 October 2016, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2016, 10, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0518
