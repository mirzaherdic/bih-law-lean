import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1209, cross-check (MH-1257)

Second formalization, written without reading `BihLaw.Findings.Bih1209` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1257, the text in
`corpus/canton-sarajevo/zakon-o-predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo/` (26/08 with 21/09, 33/21 and
31/22 applied by the project; no official consolidated text) and the gazette pages its `meta.json` names (SHA-256
checked), read for the dates and the final articles of the amending laws.

**The texts.**

* čl. 67 st. 3, added by 33/21 čl. 11: "Ministar će u roku od 60 dana od dana stupanja na snagu ovog zakona donijeti
  metodologiju rada predškolskih ustanova po kombinovanom i online modelu."
* čl. 67 st. 1 and 2, of 26/08: "Vlada će u roku od šest mjeseci od dana stupanja na snagu ovog Zakona donijeti: …";
  "Ministar će u roku od tri mjeseca od dana stupanja na snagu ovog Zakona donijeti: …".
* čl. 26 st. 3 and čl. 27 st. 4, added by 33/21 čl. 3 and 4: the programmes that may be carried out "po kombinovanom
  ili online modelu". The act had no such model before.
* čl. 72: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Kantona Sarajevo"."

**Dates.** 26/08 was published on 24 July 2008, so the act entered into force on 1 August 2008 (čl. 72, the day of
publication not counted) and 60 days end on 30 September 2008. The Assembly adopted 33/21 on 9 August 2021; published
on 19 August 2021, it entered into force on 27 August 2021 (its čl. 12, its only final provision: it says nothing on
the period).

**Reading.** 33/21 adds st. 3 to čl. 67 of the act of 2008, beside st. 1 and 2, where the same words can only mean the
entry into force of that act (čl. 72). So they mean it in st. 3. Read instead as the entry into force of 33/21, which
the legislature very likely meant, the duty can be met (`amending_law_reading_meetable`). The finding rests on the text
as written.

**What complying means.** Adopting the methodology within the period. A methodology under čl. 67 st. 3 cannot be
adopted before the Assembly adopted that provision; the earliest day, its adoption and not its entry into force, is
taken as the floor.
-/

namespace BihLaw.Findings.Bih1209CrossCheck

open BihLaw

/-- The day the Assembly adopted the act: "na sjednici održanoj 24. jula 2008. godine, donijela je" (26/08). -/
def adopted26_08 : Date := ⟨2008, 7, 24⟩

/-- 26/08 was published on 24 July 2008 (running header of the issue). -/
def published26_08 : Date := ⟨2008, 7, 24⟩

/-- čl. 72: in force on the eighth day from publication. -/
def inForce26_08 : Date := published26_08.addDays 8

theorem inForce26_08_eq : inForce26_08 = ⟨2008, 8, 1⟩ := by decide

/-- "u roku od 60 dana od dana stupanja na snagu ovog zakona", counted from the act's entry into force. -/
def periodEnd : Date := inForce26_08.addDays 60

theorem periodEnd_eq : periodEnd = ⟨2008, 9, 30⟩ := by decide +kernel

/-- The day the Assembly adopted 33/21. -/
def adopted33_21 : Date := ⟨2021, 8, 9⟩

/-- The entry into force of 33/21, the eighth day from its publication (33/21 čl. 12): the duty joins the act. -/
def dutyStart : Date := (⟨2021, 8, 19⟩ : Date).addDays 8

theorem dutyStart_eq : dutyStart = ⟨2021, 8, 27⟩ := by decide

/-- A holder of a public office on a day, and the state of the methodology. -/
structure Situation where
  /-- "ministar" -/
  minister : Bool
  today : Date
  /-- the methodology has already been adopted (the duty is then discharged) -/
  alreadyAdopted : Bool

/-- What the minister does: adopts the methodology on a day. -/
structure Conduct where
  adoptDay : Date

/-- Complying when the period ends on `p`: the methodology is adopted by `p`, and not before the Assembly adopted
its legal basis (čl. 67 st. 3) and the combined and online model it regulates (čl. 26 st. 3, čl. 27 st. 4), all written by
33/21. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  adopted33_21 ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- čl. 67 st. 3 with the period ending on `p`. Conditions: the minister ("Ministar će … donijeti"), from the day the
provision is in force, while the methodology is not adopted. The article writes no exception. -/
def adoptBy (p : Date) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
        gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
        article := "čl. 67 st. 3" }
    enacted := 20080801
    scope := fun s => s.minister = true ∧ dutyStart ≤ s.today ∧ s.alreadyAdopted = false
    deontic := .duty (CompliantBy p) }

/-- čl. 67 st. 3 as written in the act. -/
def adoptDuty : Norm Situation Conduct := adoptBy periodEnd

/-- The minister on the day 33/21 enters into force, with nothing adopted. -/
def witness : Situation := { minister := true, today := dutyStart, alreadyAdopted := false }

/-- Every situation the duty governs is impossible, for any count of the period that ends before the Assembly
adopted 33/21: the result does not rest on how the days are counted. -/
theorem impossibleAt {p : Date} (hp : p < adopted33_21) (s : Situation) (hs : (adoptBy p).scope s) :
    ImpossibleDutyAt (adoptBy p) s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem witness_scope (p : Date) : (adoptBy p).scope witness := ⟨rfl, Nat.le_refl _, rfl⟩

/-- On 27 August 2021 the minister must have adopted the methodology by 30 September 2008, under a provision the Assembly
adopted only on 9 August 2021: no conduct complies. -/
theorem defect : ImpossibleDuty adoptDuty := by
  refine ⟨witness, impossibleAt ?_ witness (witness_scope _)⟩
  rw [periodEnd_eq]
  decide

/-- The reading not taken: the period counted from 33/21 itself (to 26 October 2021, 60 days from its entry into force)
can be met. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (adoptBy ⟨2021, 10, 26⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2021, 10, 26⟩) rfl
    fun _ _ => ⟨⟨dutyStart⟩, by rw [dutyStart_eq]; decide, by rw [dutyStart_eq]; decide⟩

end BihLaw.Findings.Bih1209CrossCheck
