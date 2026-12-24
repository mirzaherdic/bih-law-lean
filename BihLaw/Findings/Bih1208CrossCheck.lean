import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1208, cross-check (MH-1257)

Second formalization, written without reading `BihLaw.Findings.Bih1208` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1257, the text in
`corpus/canton-sarajevo/zakon-o-predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo/` (26/08 with 21/09, 33/21 and
31/22 applied by the project; no official consolidated text) and the gazette pages its `meta.json` names (SHA-256
checked), read for the dates and the final articles of the amending laws.

**The texts.**

* čl. 53h st. 4, inserted by 31/22 čl. 2: "Podaci iz dokumentacije i evidencije moraju biti zaštićeni od zloupotrebe,
  uništenja, gubitka, neovlaštenih promjena ili pristupa, u skladu s odredbama zakona i pravilnikom o primjeni
  informacionog sistema EMIS u Kantonu, a kojeg donosi ministar najkasnije u roku od dvanaest mjeseci nakon usvajanja
  ovog zakona."
* čl. 53h st. 5: the same rulebook ("pravilnikom iz stava (4) ovog člana") prescribes the detailed protection measures.
* čl. 53a st. 1, inserted by the same article of 31/22: "… evidencija u elektronskom obliku iz člana 53. ovog zakona
  vodi se kroz sistem "Electronic Management Information System (u daljem tekstu: EMIS), …".
* čl. 72: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Kantona Sarajevo"."

**Dates.** The Assembly adopted the act on 24 July 2008 (the enacting clause and the signature of 26/08), so twelve
months end on 24 July 2009. It adopted 31/22 on 27 July 2022, published on 4 August 2022, in force on the eighth day,
12 August 2022 (its čl. 3, its only final provision: it says nothing on the period). The period runs from the
adoption ('usvajanja'), not from the entry into force; from the latter it would end on 1 August 2009, which changes
nothing (`impossibleAt` holds for every end before 27 July 2022).

**Reading.** 31/22 inserts čl. 53h as an article of the act of 2008, so 'ovog zakona' in it is that act. The words
inserted by the same article of 31/22 use 'ovog zakona' so: "iz člana 53. ovog zakona" (čl. 53a st. 1), "iz člana 53.
stav (1) ovog zakona" (čl. 53e st. 3). Read instead as the adoption of 31/22, which the legislature very likely meant,
the duty can be met (`amending_law_reading_meetable`). The finding rests on the text as written.

**What complying means.** Adopting the rulebook within the period. A rulebook on EMIS under čl. 53h st. 4 cannot be
adopted before the Assembly adopted that provision; the earliest day, its adoption and not its entry into force, is
taken as the floor.
-/

namespace BihLaw.Findings.Bih1208CrossCheck

open BihLaw

/-- The day the Assembly adopted the act: "na sjednici održanoj 24. jula 2008. godine, donijela je" (26/08). -/
def adopted26_08 : Date := ⟨2008, 7, 24⟩

/-- 26/08 was published on 24 July 2008 (running header of the issue). -/
def published26_08 : Date := ⟨2008, 7, 24⟩

/-- čl. 72: in force on the eighth day from publication. -/
def inForce26_08 : Date := published26_08.addDays 8

theorem inForce26_08_eq : inForce26_08 = ⟨2008, 8, 1⟩ := by decide

/-- "najkasnije u roku od dvanaest mjeseci nakon usvajanja ovog zakona": a period in months ends on the same day of
the month, twelve months after the act's adoption. -/
def periodEnd : Date := { adopted26_08 with year := adopted26_08.year + 1 }

theorem periodEnd_eq : periodEnd = ⟨2009, 7, 24⟩ := by decide

/-- The day the Assembly adopted 31/22. -/
def adopted31_22 : Date := ⟨2022, 7, 27⟩

/-- The entry into force of 31/22, the eighth day from its publication (31/22 čl. 3): the duty joins the act. -/
def dutyStart : Date := (⟨2022, 8, 4⟩ : Date).addDays 8

theorem dutyStart_eq : dutyStart = ⟨2022, 8, 12⟩ := by decide

/-- A holder of a public office on a day, and the state of the rulebook. -/
structure Situation where
  /-- "ministar" -/
  minister : Bool
  today : Date
  /-- the rulebook has already been adopted (the duty is then discharged) -/
  alreadyAdopted : Bool

/-- What the minister does: adopts the rulebook on a day. -/
structure Conduct where
  adoptDay : Date

/-- Complying when the period ends on `p`: the rulebook is adopted by `p`, and not before the Assembly adopted
its legal basis (čl. 53h and the EMIS system of čl. 53a, both written by 31/22). -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  adopted31_22 ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- čl. 53h st. 4 with the period ending on `p`. Conditions: the minister ("donosi ministar"), from the day the
provision is in force, while the rulebook is not adopted. The article writes no exception. -/
def adoptBy (p : Date) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
        gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
        article := "čl. 53h st. 4" }
    enacted := 20080801
    scope := fun s => s.minister = true ∧ dutyStart ≤ s.today ∧ s.alreadyAdopted = false
    deontic := .duty (CompliantBy p) }

/-- čl. 53h st. 4 as written in the act. -/
def adoptDuty : Norm Situation Conduct := adoptBy periodEnd

/-- The minister on the day 31/22 enters into force, with nothing adopted. -/
def witness : Situation := { minister := true, today := dutyStart, alreadyAdopted := false }

/-- Every situation the duty governs is impossible, for any count of the period that ends before the Assembly
adopted 31/22: the result does not rest on how the days are counted. -/
theorem impossibleAt {p : Date} (hp : p < adopted31_22) (s : Situation) (hs : (adoptBy p).scope s) :
    ImpossibleDutyAt (adoptBy p) s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem witness_scope (p : Date) : (adoptBy p).scope witness := ⟨rfl, Nat.le_refl _, rfl⟩

/-- On 12 August 2022 the minister must have adopted the rulebook by 24 July 2009, under a provision the Assembly
adopted only on 27 July 2022: no conduct complies. -/
theorem defect : ImpossibleDuty adoptDuty := by
  refine ⟨witness, impossibleAt ?_ witness (witness_scope _)⟩
  rw [periodEnd_eq]
  decide

/-- The reading not taken: the period counted from 31/22 itself (to 27 July 2023, twelve months from its adoption)
can be met. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (adoptBy ⟨2023, 7, 27⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2023, 7, 27⟩) rfl
    fun _ _ => ⟨⟨dutyStart⟩, by rw [dutyStart_eq]; decide, by rw [dutyStart_eq]; decide⟩

end BihLaw.Findings.Bih1208CrossCheck
