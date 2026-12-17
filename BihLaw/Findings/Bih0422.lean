import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409
import BihLaw.Findings.Bih0421

/-!
# BIH-0422: employers with gross-wage contracts to raise the wage by the contributions "u roku od 30 dana od dana stupanja na snagu ovog zakona", a period that ended nearly six years before the duty was written

Republika Srpska, Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26,
59/26; amendments applied in `corpus/`, no official consolidated text), čl. 271g, inserted into the transitional and
final provisions (Glava XXII) by 119/21 čl. 18: employers whose contracts fix the wage before tax must, "u roku od 30
dana od dana stupanja na snagu ovog zakona", align the existing contracts with "odredbama ovog zakona" by raising the
wage by the contributions under the rules in force until 31 December 2021. 119/21 inserted in the same words čl. 271v
(the makers of the bylaws, 30 days, `defect_271v`) and čl. 268a (the minister's rulebook on the written wage
statement, 60 days, `defect_268a`).

**The reading.** As in BIH-0421: inside the act "ovaj zakon" is the Zakon o radu, in force on 20 January 2016
(čl. 273; 1/16 published 12 January 2016). Read so (`Reading.act`), the 30 days ended on 19 February 2016 and the 60
days on 20 March 2016, nearly six years before the National Assembly adopted 119/21 (15 December 2021; published
29 December 2021, in force on 1 January 2022, the day its čl. 19 fixes: "a stupa na snagu 1. januara 2022. godine").
Counted from 119/21's entry into force (`Reading.amendingLaw`) each duty is meetable. The finding rests on the first
reading.
-/

namespace BihLaw.Findings.Bih0422

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)
open BihLaw.Findings.Bih0421 (inForce1 inForce1_eq)

/-- 119/21: adopted by the National Assembly on 15 December 2021 (Broj: 02/1-021-1067/21, the adopted text),
published on 29 December 2021 (`meta.json` notes), in force on 1 January 2022 (its čl. 19). -/
def adopted119 : Date := ⟨2021, 12, 15⟩
def inForce119 : Date := ⟨2022, 1, 1⟩

/-- The day a period of `n` days "od dana stupanja na snagu ovog zakona" ends, on each reading. -/
def deadline (r : Reading) (n : Nat) : Date :=
  match r with
  | .act => inForce1.addDays n
  | .amendingLaw => inForce119.addDays n

theorem deadline_act_30 : deadline .act 30 = ⟨2016, 2, 19⟩ := by decide +kernel
theorem deadline_act_60 : deadline .act 60 = ⟨2016, 3, 20⟩ := by decide +kernel
theorem deadline_amendingLaw_30 : deadline .amendingLaw 30 = ⟨2022, 1, 31⟩ := by decide +kernel
theorem deadline_amendingLaw_60 : deadline .amendingLaw 60 = ⟨2022, 3, 2⟩ := by decide +kernel

/-- The addressee on a day. -/
structure Situation where
  /-- čl. 271g: "Poslodavci koji sa radnicima imaju zaključene ugovore o radu na iznos plate prije oporezivanja" -/
  grossWageEmployer : Bool
  /-- the contract is an existing one ("postojeće ugovore o radu"): concluded before the period began on either
  reading, and still in force on the day -/
  existing : Bool
  /-- čl. 271v: "Donosioci svih podzakonskih akata donesenih na osnovu ovog zakona" -/
  bylawMaker : Bool
  /-- čl. 268a: "Ministar" -/
  minister : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- A duty inserted by 119/21 to act within `n` days "od dana stupanja na snagu ovog zakona", on provisions 119/21
itself wrote.

Complying (conduct: the day the act is done): a calendar day no later than the last day of the period, and not
before the provisions it is done on were adopted by the National Assembly (15 December 2021): for čl. 271g and 271v,
čl. 120 st. 1 ("Radnik ostvaruje pravo na bruto platu") and čl. 121 ("… poreza na dohodak i doprinosa") as 119/21
čl. 1 and 2 worded them, which contracts and bylaws are to be aligned with; for čl. 268a, čl. 126 st. 5 ("Ministar
donosi pravilnik kojim se propisuje sadržaj pismenog obračuna plate"), inserted by 119/21 čl. 8, the rulebook's legal
basis. Nothing can be aligned with, or adopted on, provisions that are not yet a law's; any later bound
(publication, entry into force) only makes compliance harder. -/
def dutyAt (article : String) (addressee : Situation → Prop) (n : Nat) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := 20220101,
    scope := fun s => addressee s ∧ inForce119 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r n ∧ adopted119 ≤ d }

/-- čl. 271g: "Poslodavci koji sa radnicima imaju zaključene ugovore o radu na iznos plate prije oporezivanja dužni
su da, u roku od 30 dana od dana stupanja na snagu ovog zakona, postojeće ugovore o radu usklade sa odredbama ovog
zakona na način da postojeći iznos plate prije oporezivanja uvećaju za iznos doprinosa u skladu sa propisima o
doprinosima koji su važili do 31. decembra 2021. godine."

Conditions encoded: an employer with existing contracts that fix the wage before tax, on a day the article governs
(from 1 January 2022; it did not exist before). No exception is written elsewhere. -/
def employersAt (r : Reading) : Norm Situation Date :=
  dutyAt "čl. 271g" (fun s => s.grossWageEmployer = true ∧ s.existing = true) 30 r

/-- čl. 271v: "Donosioci svih podzakonskih akata donesenih na osnovu ovog zakona dužni su, u roku od 30 dana od dana
stupanja na snagu ovog zakona, uskladiti njihove odredbe sa odredbama čl. 120. i 121. ovog zakona." -/
def bylawsAt (r : Reading) : Norm Situation Date :=
  dutyAt "čl. 271v" (fun s => s.bylawMaker = true) 30 r

/-- čl. 268a: "Ministar će u roku od 60 dana od dana stupanja na snagu ovog zakona donijeti Pravilnik o sadržaju
pismenog obračuna plate (član 126. stav 5)." -/
def rulebookAt (r : Reading) : Norm Situation Date :=
  dutyAt "čl. 268a" (fun s => s.minister = true) 60 r

/-- The article on the reading the finding rests on. -/
def employers : Norm Situation Date := employersAt .act

/-- The witness: on 1 January 2022, the day 119/21 enters into force, an employer with a contract concluded before
20 January 2016 that fixes the wage before tax. The makers of bylaws adopted under the act (the minister's rulebooks
of čl. 268 st. 1, for instance) and the minister are the addressees of the other two articles, on the same day. -/
def witness : Situation :=
  { grossWageEmployer := true, existing := true, bylawMaker := false, minister := false, day := ⟨2022, 1, 1⟩ }

def witnessBylaw : Situation := { witness with grossWageEmployer := false, existing := false, bylawMaker := true }

def witnessMinister : Situation := { witness with grossWageEmployer := false, existing := false, minister := true }

/-- Every such duty, read with the act's entry into force, governs a situation on 1 January 2022 that meets its
addressee condition, and no day meets it when the period ended before 119/21 was adopted (`hn`: February or March
2016 against 15 December 2021). -/
theorem impossible (article : String) (addressee : Situation → Prop) (n : Nat)
    (hn : deadline .act n < adopted119) (w : Situation)
    (hw : addressee w) (hday : w.day = ⟨2022, 1, 1⟩) : ImpossibleDuty (dutyAt article addressee n .act) := by
  refine (impossibleDuty_iff (n := dutyAt article addressee n .act) rfl).2
    ⟨w, ⟨⟨hw, by rw [hday]; decide +kernel⟩, by simp [dutyAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act n) (b := adopted119) hn ⟨h1, h2⟩

theorem defect : ImpossibleDuty employers :=
  impossible _ _ 30 (by decide +kernel) witness ⟨rfl, rfl⟩ rfl

theorem defect_271v : ImpossibleDuty (bylawsAt .act) :=
  impossible _ _ 30 (by decide +kernel) witnessBylaw rfl rfl

theorem defect_268a : ImpossibleDuty (rulebookAt .act) :=
  impossible _ _ 60 (by decide +kernel) witnessMinister rfl rfl

/-- Control: counted from 119/21's entry into force (to 31 January 2022 for 30 days, 2 March 2022 for 60), each duty
can be met in every situation it governs (on 20 January 2022, for instance). -/
theorem amendingLaw_meetable (article : String) (addressee : Situation → Prop) (n : Nat)
    (hn : (⟨2022, 1, 20⟩ : Date) ≤ deadline .amendingLaw n) :
    ¬ ImpossibleDuty (dutyAt article addressee n .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := dutyAt article addressee n .amendingLaw) rfl
    fun _ _ => ⟨⟨2022, 1, 20⟩, by decide +kernel, hn, by decide +kernel⟩

theorem employers_amendingLaw_meetable : ¬ ImpossibleDuty (employersAt .amendingLaw) :=
  amendingLaw_meetable _ _ 30 (by decide +kernel)

theorem bylaws_amendingLaw_meetable : ¬ ImpossibleDuty (bylawsAt .amendingLaw) :=
  amendingLaw_meetable _ _ 30 (by decide +kernel)

theorem rulebook_amendingLaw_meetable : ¬ ImpossibleDuty (rulebookAt .amendingLaw) :=
  amendingLaw_meetable _ _ 60 (by decide +kernel)

end BihLaw.Findings.Bih0422
