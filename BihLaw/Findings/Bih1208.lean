import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1208: the minister to adopt the EMIS rulebook "najkasnije u roku od dvanaest mjeseci nakon usvajanja ovog zakona", a period that ended in 2009, thirteen years before the duty was written

Kanton Sarajevo, Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08,
21/09, 33/21, 31/22; the amending laws applied in `corpus/`, no official consolidated text), čl. 53h st. 4, inserted by
31/22 čl. 2: "Podaci iz dokumentacije i evidencije moraju biti zaštićeni od zloupotrebe, uništenja, gubitka, neovlaštenih
promjena ili pristupa, u skladu s odredbama zakona i pravilnikom o primjeni informacionog sistema EMIS u Kantonu, a kojeg
donosi ministar najkasnije u roku od dvanaest mjeseci nakon usvajanja ovog zakona."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo. The
articles 31/22 inserted with čl. 53h use the words so themselves: čl. 53a st. 1 has "evidencija u elektronskom obliku iz
člana 53. ovog zakona" and čl. 53e st. 3 "pravilnikom iz člana 53. stav (1) ovog zakona", and only the act has a čl. 53. The
Assembly adopted the act on 24 July 2008 (the enacting clause and the signature of 26/08, Broj 01-02-23724/08), the day it
was published. The twelve months ended on 24 July 2009 (`Reading.act`), thirteen years before the Assembly adopted 31/22 (27 July
2022, Broj 01-02-29307/22). The period runs from the adoption ("usvajanja"), not the entry into force of čl. 72; counted
from the latter it would end on 1 August 2009, and nothing changes (`defect_fromEntry`).

31/22 has three articles: čl. 1 replaces čl. 53, čl. 2 inserts čl. 53a to 53h, čl. 3 is its own entry into force ("osmog dana
od dana objavljivanja"; published 4 August 2022, so 12 August 2022). It has no transitional rule that sets another period.
Counted from the adoption of 31/22 (`Reading.amendingLaw`) the duty can be met (`amendingLaw_meetable`); the Assembly
evidently meant that. The finding is about the text as written and rests on the first reading, as BIH-0564 does.
-/

namespace BihLaw.Findings.Bih1208

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 26/08: adopted by the Assembly and published on 24 July 2008; in force on the eighth day after publication (čl. 72). -/
def adopted26 : Date := ⟨2008, 7, 24⟩
def published26 : Date := ⟨2008, 7, 24⟩
def inForce26 : Date := published26.addDays 8
theorem inForce26_eq : inForce26 = ⟨2008, 8, 1⟩ := by decide +kernel

/-- 31/22: adopted by the Assembly on 27 July 2022, published on 4 August 2022, in force on the eighth day after
publication (its čl. 3). -/
def adopted31 : Date := ⟨2022, 7, 27⟩
def published31 : Date := ⟨2022, 8, 4⟩
def inForce31 : Date := published31.addDays 8
theorem inForce31_eq : inForce31 = ⟨2022, 8, 12⟩ := by decide +kernel

/-- The day of "usvajanja ovog zakona" on each reading. -/
def start : Reading → Date
  | .act => adopted26
  | .amendingLaw => adopted31

/-- The last day of the twelve months, the day of the same number in the twelfth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 12

theorem deadline_act : deadline .act = ⟨2009, 7, 24⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2023, 7, 27⟩ := by decide +kernel

/-- The minister on a day. -/
structure Situation where
  /-- the addressee is the minister of education of the canton ("donosi ministar") -/
  minister : Bool
  /-- a rulebook on the application of the EMIS system in the canton was already in force before the paragraph was
  written: a minister who has it needs to do nothing -/
  hasRulebook : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article }

/-- čl. 53h st. 4 (quoted above), with the last day `last` for the rulebook.

Conditions encoded: the addressee is the minister, on a day the paragraph governs (from 31/22's entry into force, 12 August
2022; it did not exist before). No exception is written elsewhere; st. 5 only adds matters the same rulebook settles.

Complying (conduct: the day the rulebook is adopted): a minister who already has it needs nothing (counting this as
complying only helps compliance); otherwise the rulebook is adopted on a calendar day no later than the last day of the
twelve months, and not before the Assembly adopted the paragraph that calls for it (27 July 2022). Any later bound
(publication, entry into force) only makes compliance harder. -/
def adoptBy (last : Date) : Norm Situation Date :=
  { source := src "čl. 53h st. 4",
    enacted := 20220812,
    scope := fun s => s.minister = true ∧ inForce31 ≤ s.day,
    deontic := .duty fun s d => s.hasRulebook = true ∨ (d.Valid ∧ d ≤ last ∧ adopted31 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptBy (deadline .act)

/-- The witness: the minister on 12 August 2022, the day čl. 53h enters into force, without the rulebook. -/
def witness : Situation := { minister := true, hasRulebook := false, day := ⟨2022, 8, 12⟩ }

/-- With any last day before the Assembly adopted 31/22, the duty is impossible for the witness. -/
theorem impossible_of_last {last : Date} (h : last < adopted31) : ImpossibleDuty (adoptBy last) := by
  refine (impossibleDuty_iff (n := adoptBy last) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adoptBy]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, h1, h2⟩
  · exact absurd hd (by decide)
  · exact not_between h ⟨h1, h2⟩

/-- The minister on 12 August 2022 without the rulebook is governed by čl. 53h st. 4; complying would need the rulebook
adopted by 24 July 2009 and not before 27 July 2022, and no day is both. -/
theorem defect : ImpossibleDuty adopt := impossible_of_last (by decide +kernel)

/-- The same if the twelve months are counted from the act's entry into force (čl. 72) instead of its adoption. -/
theorem defect_fromEntry : ImpossibleDuty (adoptBy (plusMonths inForce26 12)) := impossible_of_last (by decide +kernel)

/-- Control: counted from the adoption of 31/22 (to 27 July 2023), the duty can be met in every situation it governs (the
rulebook adopted on 1 March 2023, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptBy (deadline .amendingLaw)) :=
  not_impossibleDuty_of_meetable (n := adoptBy (deadline .amendingLaw)) rfl
    fun _ _ => ⟨⟨2023, 3, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1208
