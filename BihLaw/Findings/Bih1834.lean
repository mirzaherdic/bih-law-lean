import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1834: the regulation on special police uniforms due "U roku od tri mjeseca od stupanja na snagu ovog Zakona", a period that ended in August 2005, almost six years before 44/11 wrote the duty

Zakon o policijskim službenicima Federacije Bosne i Hercegovine (Službene novine Federacije BiH 27/05, 70/08, 44/11,
13/18; amendments applied in `corpus/`), čl. 131 st. 1: "U roku od tri mjeseca od stupanja na snagu ovog Zakona ministar
će donijeti propise o: - posebnim policijskim uniformama i dopunskim dijelovima policijske uniforme za obavljanje
poslova i zadataka u specifičnim geografskim i klimatskim uvjetima za policijske službenike zaposlene u policijskom
organu. …" ("ministar će donijeti": the future tense of the transitional provisions states a duty.) 44/11 čl. 8 put this
first indent before 'načinu držanja i nošenja oružja' and left the lead-in of 27/05 unchanged. The indent's legal basis,
čl. 5 st. 5 ("Federalni ministar unutrašnjih poslova propisat će posebne policijske uniforme (…) kao i dopunske dijelove
policijske uniforme …"), was inserted by 44/11 čl. 1. (Which law wrote what: `meta.json` and the edit list in
`scripts/corpus/amendments/`.) Formalized in MH-1342; the federal counterpart of BIH-0719 (Zeničko-dobojski).

**Dates.** 27/05 was published on 4 May 2005 and entered into force the next day (čl. 137: "narednog dana od dana
objavljivanja"), 5 May 2005. 44/11 was published on 20 July 2011 and entered into force the day after, 21 July 2011.

**The reading.** The lead-in is the text of 27/05; for the indents of 27/05 its three months ran from the act's entry into
force, and one lead-in names one day (the reading of BIH-0410, 0517 and 0719). Read so (`Reading.act`), the first indent
was due by 5 August 2005. The act's own usage supports it: where 44/11 meant its own entry into force, in čl. 128a st. 1
and 5, it wrote 'ovog zakona' and called the act 'Zakona'. Counted from 44/11's entry into force (`Reading.amendingLaw`),
which the legislature evidently meant, the duty is meetable (`amendingLaw_meetable`). The finding rests on the first
reading and says so.

The last indent ("zapošljavanju i selekciji policijskih službenika (član 128°. stav 5.)"), added by 70/08 čl. 27 (published
5 November 2008, in force on the eighth day, 13 November 2008) for a regulation under čl. 128a, itself inserted by 70/08,
has the same shape (`defect_recruitment`, on its state when 70/08 entered into force; since 44/11 čl. 128a st. 5 has a
period of its own).
-/

namespace BihLaw.Findings.Bih1834

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 27/05: published 4 May 2005 (act list of the gazette, `meta.json`), in force the next day (čl. 137). -/
def published27 : Date := ⟨2005, 5, 4⟩
def inForce27 : Date := published27.addDays 1
theorem inForce27_eq : inForce27 = ⟨2005, 5, 5⟩ := by decide +kernel

/-- 44/11: published 20 July 2011, in force the day after publication (`meta.json`). -/
def published44 : Date := ⟨2011, 7, 20⟩
def inForce44 : Date := published44.addDays 1
theorem inForce44_eq : inForce44 = ⟨2011, 7, 21⟩ := by decide +kernel

/-- 70/08: published 5 November 2008, in force on the eighth day (`meta.json`). -/
def published70 : Date := ⟨2008, 11, 5⟩
def inForce70 : Date := published70.addDays 8
theorem inForce70_eq : inForce70 = ⟨2008, 11, 13⟩ := by decide +kernel

/-- The day "stupanja na snagu ovog Zakona" names, for an indent whose amending law entered into force on `f`. -/
def start (f : Date) : Reading → Date
  | .act => inForce27
  | .amendingLaw => f

/-- The last day of the three months, on each reading. -/
def deadline (f : Date) (r : Reading) : Date := plusMonths (start f r) 3

theorem deadline_act (f : Date) : deadline f .act = ⟨2005, 8, 5⟩ := by
  show plusMonths inForce27 3 = _
  decide +kernel
theorem deadline_amendingLaw : deadline inForce44 .amendingLaw = ⟨2011, 10, 21⟩ := by decide +kernel

/-- The body čl. 131 charges, on a day. -/
structure Situation where
  /-- the addressee is the federal minister of internal affairs -/
  minister : Bool
  /-- the day of the situation -/
  day : Date
  /-- a regulation that already does what the indent asks stands on that day -/
  alreadyStands : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o policijskim službenicima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18",
    article }

/-- An indent of čl. 131 st. 1 that an amending law in force from `f` inserted with its legal basis.

Conditions encoded: the addressee is the minister, on a day the indent governs (from `f`; it did not exist before). No
exception is written elsewhere (čl. 135 st. 2 only lets the police body apply the older rules for up to three months).

Complying (conduct: the day the regulation is adopted): nothing more is needed where one already stands; otherwise it is
adopted on a calendar day no later than the last day of the period, and not before `floor`, the day from which its legal
basis is there: no regulation can be adopted on a provision that is not yet law. -/
def dutyAt (article : String) (enacted : Nat) (f floor : Date) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := enacted,
    scope := fun s => s.minister = true ∧ f ≤ s.day,
    deontic := .duty fun s d => s.alreadyStands = true ∨ (d.Valid ∧ d ≤ deadline f r ∧ floor ≤ d) }

/-- Čl. 131 st. 1, first indent (basis: čl. 5 st. 5, in force 21 July 2011), on the reading the finding rests on. -/
def uniforms : Norm Situation Date :=
  dutyAt "čl. 131 st. 1, alineja 1" 20110721 inForce44 inForce44 .act

/-- The witness: the minister on 21 July 2011, when 44/11 enters into force, with no regulation on special uniforms. -/
def witness : Situation := ⟨true, ⟨2011, 7, 21⟩, false⟩

/-- On the act's reading, whatever day after 5 August 2005 is taken as the first on which the regulation could be adopted,
the duty is impossible for a minister without one on the day the indent enters into force. -/
theorem impossible (article : String) (n : Nat) (f floor : Date) (h : (⟨2005, 8, 5⟩ : Date) < floor) :
    ImpossibleDuty (dutyAt article n f floor .act) := by
  refine (impossibleDuty_iff (n := dutyAt article n f floor .act) rfl).2
    ⟨⟨true, f, false⟩, ⟨⟨rfl, Nat.le_refl _⟩, by simp [dutyAt]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, h1, h2⟩
  · exact Bool.noConfusion hd
  · exact not_between (deadline_act f ▸ h) ⟨h1, h2⟩

/-- BIH-1834. The witness in words: on 21 July 2011 the indent and čl. 5 st. 5 enter into force and the minister has adopted
no regulation on special police uniforms. The indent governs the minister that day; complying needs a regulation adopted
by 5 August 2005 on a provision that is law only from 21 July 2011, and no day is both. -/
theorem defect : ImpossibleDuty uniforms := by
  refine (impossibleDuty_iff (n := uniforms) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [uniforms, dutyAt]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, h1, h2⟩
  · exact Bool.noConfusion hd
  · exact not_between (a := deadline inForce44 .act) (b := inForce44) (by decide +kernel) ⟨h1, h2⟩

/-- The day the Parliament adopted 44/11 was not read. The result does not depend on it: a regulation prepared on any day
after 5 August 2005 is late too. -/
theorem defect_of_any_later_floor (floor : Date) (h : (⟨2005, 8, 5⟩ : Date) < floor) :
    ImpossibleDuty { uniforms with
      deontic := .duty fun s d => s.alreadyStands = true ∨ (d.Valid ∧ d ≤ deadline inForce44 .act ∧ floor ≤ d) } :=
  impossible "čl. 131 st. 1, alineja 1" 20110721 inForce44 floor h

/-- The last indent, when 70/08 inserted it with čl. 128a. -/
theorem defect_recruitment :
    ImpossibleDuty (dutyAt "čl. 131 st. 1, alineja 13" 20081113 inForce70 inForce70 .act) :=
  impossible _ _ _ _ (by decide +kernel)

/-- Control: counted from 44/11's entry into force (to 21 October 2011), the duty can be met in every situation it governs
(the regulation adopted on 21 July 2011, for instance). -/
theorem amendingLaw_meetable :
    ¬ ImpossibleDuty (dutyAt "čl. 131 st. 1, alineja 1" 20110721 inForce44 inForce44 .amendingLaw) :=
  not_impossibleDuty_of_meetable
    (n := dutyAt "čl. 131 st. 1, alineja 1" 20110721 inForce44 inForce44 .amendingLaw) rfl
    fun _ _ => ⟨inForce44, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1834
