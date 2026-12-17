import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0444: the minister to adopt seven rulebooks "u roku od šest mjeseci od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Republika Srpska, Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied in `corpus/`, no official consolidated text), čl. 173b, inserted with čl. 173v and
173g into GLAVA XVIII (transitional and final provisions) by 55/23 čl. 49 ("Poslije člana 173a. dodaju se novi čl.
173b, 173v. i 173g."): the minister adopts "u roku od šest mjeseci od dana stupanja na snagu ovog zakona" seven
rulebooks (čl. 173b), two instructions (čl. 173v) and the catalogue of training programmes (čl. 173g).

**The reading.** Inside the act, "ovaj zakon" is the Zakon o srednjem obrazovanju i vaspitanju, whose entry into
force čl. 179 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske“." (41/18 published 16 May 2018, act list of Službeni glasnik Republike Srpske 41/2018; in force 24 May 2018).
Read so (`Reading.act`, the reading of BIH-0409, certified in MH-537), the six months ended on 24 November 2018,
four and a half years before the National Assembly adopted 55/23 (8 June 2023, Broj: 02/1-021-633/23, the adopted
text) and before it entered into force (30 June 2023, the eighth day after publication on 22 June 2023, act list of
55/2023; its čl. 50). 55/23 has no period of its own: its čl. 50 only fixes its entry into force. The other reading
(`Reading.amendingLaw`) counts from 55/23's entry into force; the duty is then meetable (`amendingLaw_meetable`).
`meta.json` records that the corpus reads 'ovog zakona' in čl. 171a, 173a (59/26) and 176a as the amending law 59/26,
the evident intent; it says nothing of čl. 173b. The finding rests on the first reading. čl. 173v and 173g have the
same words and the same dates; they are proved here too (`defect_173v`, `defect_173g`).
-/

namespace BihLaw.Findings.Bih0444

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 41/18: published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018, `gazette_toc.py`, read in
MH-545), in force on the eighth day (čl. 179). -/
def published41 : Date := ⟨2018, 5, 16⟩
def inForce41 : Date := published41.addDays 8
theorem inForce41_eq : inForce41 = ⟨2018, 5, 24⟩ := by decide

/-- 55/23: adopted by the National Assembly on 8 June 2023 (Broj: 02/1-021-633/23, the Assembly's adopted text),
published on 22 June 2023 (act list of 55/2023), in force on the eighth day after publication (its čl. 50). -/
def adopted55 : Date := ⟨2023, 6, 8⟩
def published55 : Date := ⟨2023, 6, 22⟩
def inForce55 : Date := published55.addDays 8
theorem inForce55_eq : inForce55 = ⟨2023, 6, 30⟩ := by decide

def start : Reading → Date
  | .act => inForce41
  | .amendingLaw => inForce55

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2018, 11, 24⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2023, 12, 30⟩ := by decide

/-- The minister on a day, and one act the article lists. -/
structure Situation where
  /-- the addressee is the minister ("Ministar") -/
  minister : Bool
  /-- the day of the situation -/
  day : Date
  /-- the minister has adopted the act in question (for the witness of čl. 173b the Pravilnik o izvođenju ferijalne
  prakse of čl. 46a st. 5, an article 55/23 čl. 13 inserted) -/
  adopted : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article }

/-- The duty of čl. 173b, 173v and 173g on a reading: the minister, on a day from 55/23's entry into force (30 June
2023; the articles did not exist before), adopts the act. Complying (conduct: the day the minister adopts it): an
act already adopted needs nothing (counting that as complying only helps compliance); otherwise it is adopted on a
calendar day no later than the last day of the six months, and not before the provisions it implements were adopted
by the National Assembly (8 June 2023): a rulebook "(član 46a. stav 5)" cannot be adopted under an article that is
not yet a law's. Any later bound (publication, entry into force) only makes compliance harder. No exception is
written elsewhere in the act. -/
def dutyAt (article : String) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := 20230630,
    scope := fun s => s.minister = true ∧ inForce55 ≤ s.day,
    deontic := .duty fun s d =>
      s.adopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted55 ≤ d) }

/-- čl. 173b: "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti: … 4) Pravilnik o
izvođenju ferijalne prakse (član 46a. stav 5), …" ("Ministar će … donijeti": the future tense of the act's
transitional provisions states a duty, as in čl. 173 "Ministar će u roku od godinu dana … donijeti pravilnike").
Conditions encoded: the addressee is the minister, on a day the article governs (`dutyAt`). -/
def rulebooksAt (r : Reading) : Norm Situation Date := dutyAt "čl. 173b" r

/-- The article on the reading the finding rests on. -/
def rulebooks : Norm Situation Date := rulebooksAt .act

/-- The witness: the minister on 30 June 2023, the day čl. 173b enters into force, without the Pravilnik o izvođenju
ferijalne prakse (čl. 46a st. 5). The article governs it; complying would need the rulebook adopted by 24 November
2018 and not before 8 June 2023, and no day is both. -/
def witness : Situation := { minister := true, day := ⟨2023, 6, 30⟩, adopted := false }

theorem impossible_of (article : String) : ImpossibleDuty (dutyAt article .act) := by
  refine (impossibleDuty_iff (n := dutyAt article .act) rfl).2
    ⟨witness, ⟨⟨rfl, by decide⟩, by simp [dutyAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted55) (by decide) ⟨h1, h2⟩

theorem defect : ImpossibleDuty rulebooks := impossible_of "čl. 173b"

/-- čl. 173v: "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti: 1) Uputstvo o
organizovanju nastave na daljinu (član 57. stav 7), 2) Uputstvo o načinu rada, aktivnostima i sastavu Tima za
karijerno vođenje i savjetovanje u srednjoj školi (član 61a. stav 6)." Same duty, same dates (the Tim of čl. 61a was
inserted by 55/23 too). -/
theorem defect_173v : ImpossibleDuty (dutyAt "čl. 173v" .act) := impossible_of "čl. 173v"

/-- čl. 173g: "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti Katalog programa
obuka i usavršavanja (član 116. stav 4)." Same duty, same dates (čl. 116 as 55/23 replaced it). -/
theorem defect_173g : ImpossibleDuty (dutyAt "čl. 173g" .act) := impossible_of "čl. 173g"

/-- Control: counted from 55/23's entry into force (to 30 December 2023), the duty can be met in every situation it
governs (the rulebook adopted on 1 October 2023, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (rulebooksAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := rulebooksAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2023, 10, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0444
