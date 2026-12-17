import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0421: employers with net-wage contracts to align them "u roku od 30 dana od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Republika Srpska, Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26,
59/26; amendments applied in `corpus/`, no official consolidated text), čl. 271a, inserted into the transitional and
final provisions (Glava XXII) by 66/18 čl. 5: employers whose employment contracts fix the wage after tax (neto
plata) must align the existing contracts with čl. 121 and 123 "u roku od 30 dana od dana stupanja na snagu ovog
zakona". čl. 271b, inserted by the same article, sets the same period for the makers of the bylaws adopted under the
act (`defect_271b`).

**The reading.** Inside the act, "ovaj zakon" is the Zakon o radu, whose entry into force čl. 273 fixes: "Ovaj zakon
stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“." (1/16 published 12 January
2016, `meta.json` notes; in force 20 January 2016). Read so (`Reading.act`), the 30 days ended on 19 February 2016,
more than two years before the National Assembly adopted 66/18 (4 July 2018) and before it entered into force
(1 August 2018, the day its čl. 6 fixes: "a stupa na snagu 1. avgusta 2018. godine"). The other reading
(`Reading.amendingLaw`) counts from 66/18's entry into force; the duty is then meetable (`amendingLaw_meetable`).
The finding rests on the first reading, as BIH-0409 and BIH-0410 do.
-/

namespace BihLaw.Findings.Bih0421

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 1/16: published 12 January 2016 (`meta.json` notes), in force on the eighth day (čl. 273). -/
def published1 : Date := ⟨2016, 1, 12⟩
def inForce1 : Date := published1.addDays 8
theorem inForce1_eq : inForce1 = ⟨2016, 1, 20⟩ := by decide +kernel

/-- 66/18: adopted by the National Assembly on 4 July 2018 (Broj: 02/1-021-727/18, the adopted text), published on
17 July 2018 (`meta.json` notes), in force on 1 August 2018 (its čl. 6). -/
def adopted66 : Date := ⟨2018, 7, 4⟩
def inForce66 : Date := ⟨2018, 8, 1⟩

/-- The day a period of `n` days "od dana stupanja na snagu ovog zakona" ends, on each reading. -/
def deadline (r : Reading) (n : Nat) : Date :=
  match r with
  | .act => inForce1.addDays n
  | .amendingLaw => inForce66.addDays n

theorem deadline_act : deadline .act 30 = ⟨2016, 2, 19⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw 30 = ⟨2018, 8, 31⟩ := by decide +kernel

/-- An employer (or the maker of a bylaw) on a day. -/
structure Situation where
  /-- čl. 271a: "poslodavci koji sa radnicima imaju zaključene ugovore o radu na iznos plate nakon oporezivanja
  (neto plate)" -/
  netWageEmployer : Bool
  /-- the contract is an existing one ("postojeće ugovore o radu"): it was concluded before the period began on
  either reading, and is still in force on the day -/
  existing : Bool
  /-- čl. 271b: "donosioci svih podzakonskih akata donesenih na osnovu ovog zakona" -/
  bylawMaker : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- čl. 271a: "U roku od 30 dana od dana stupanja na snagu ovog zakona poslodavci koji sa radnicima imaju zaključene
ugovore o radu na iznos plate nakon oporezivanja (neto plate) dužni su uskladiti postojeće ugovore o radu sa
odredbama čl. 121. i 123. ovog zakona tako da postojeće iznose plata uvećaju za iznos poreza na dohodak u skladu sa
odredbama zakona kojim se oporezuje dohodak."

Conditions encoded: the addressee is an employer with existing contracts that fix the wage after tax, on a day the
article governs (from 66/18's entry into force, 1 August 2018; the article did not exist before). No exception is
written elsewhere (čl. 264 st. 1 t. 32, inserted by 66/18 čl. 4, fines an employer "ukoliko ne postupi u skladu sa
odredbom člana 271a."; it adds no condition).

Complying (conduct: the day the contracts are aligned): a calendar day no later than the last day of the 30 days,
and not before the provisions the contracts are to be aligned with were adopted by the National Assembly: čl. 121
st. 3 and 4 and čl. 123 st. 3 as 66/18 čl. 1 and 2 worded them ("Plata iz stava 1. ovog člana je plata prije
oporezivanja porezom na dohodak.", "U elementima za određivanje plate … sadržan je porez na dohodak."), adopted on
4 July 2018. A contract cannot be brought into line with provisions that are not yet a law's; any later bound
(publication, entry into force) only makes compliance harder. -/
def alignAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 271a",
    enacted := 20180801,
    scope := fun s => s.netWageEmployer = true ∧ s.existing = true ∧ inForce66 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r 30 ∧ adopted66 ≤ d }

/-- The article on the reading the finding rests on. -/
def align : Norm Situation Date := alignAt .act

/-- The witness: an employer on 1 August 2018, the day čl. 271a enters into force, with a contract concluded before
20 January 2016 that fixes the wage after tax. The article governs it; complying would need the contract aligned by
19 February 2016 and not before 4 July 2018, and no day is both. -/
def witness : Situation := { netWageEmployer := true, existing := true, bylawMaker := false, day := ⟨2018, 8, 1⟩ }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, rfl, by decide +kernel⟩, by simp [align, alignAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act 30) (b := adopted66) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 66/18's entry into force (to 31 August 2018), the duty can be met in every situation it
governs (contracts aligned on 15 August 2018, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 8, 15⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- čl. 271b: "U roku od 30 dana od dana stupanja na snagu ovog zakona donosioci svih podzakonskih akata donesenih
na osnovu ovog zakona dužni su uskladiti njihove odredbe sa odredbama čl. 121. i 123. ovog zakona."

Conditions encoded: the addressee makes a bylaw adopted under the act, on a day the article governs (from 1 August
2018). Complying: the bylaw aligned on a calendar day no later than the last day of the 30 days and not before
čl. 121 and 123 as 66/18 worded them were adopted (4 July 2018). -/
def bylawsAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 271b",
    enacted := 20180801,
    scope := fun s => s.bylawMaker = true ∧ inForce66 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r 30 ∧ adopted66 ≤ d }

/-- čl. 271b on the same reading is impossible too, for the maker of a bylaw on 1 August 2018. -/
theorem defect_271b : ImpossibleDuty (bylawsAt .act) := by
  refine (impossibleDuty_iff (n := bylawsAt .act) rfl).2
    ⟨{ witness with bylawMaker := true }, ⟨⟨rfl, by decide +kernel⟩, by simp [bylawsAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act 30) (b := adopted66) (by decide +kernel) ⟨h1, h2⟩

theorem bylaws_amendingLaw_meetable : ¬ ImpossibleDuty (bylawsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := bylawsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 8, 15⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

end BihLaw.Findings.Bih0421
