import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1087: providers of adult education to align their general acts "u roku od jedne godine od dana stupanja na snagu ovoga zakona", a period that ended before the duty was written

Srednjobosanski kanton, Zakon o obrazovanju odraslih osoba (Službene novine Srednjobosanskog kantona 5/17, 10/21; 10/21
applied in `corpus/`, no official consolidated text), čl. 47a st. 1, inserted into chapter XII (transitional and final
provisions) by 10/21 čl. 4: "Organizatori obrazovanja odraslih osoba koji su registrovani na području Kantona obavezni su
uskladiti svoje opće akte s ovim zakonom u roku od jedne godine od dana stupanja na snagu ovoga zakona te, nakon
usklađivanja, podnijeti zahtjev za upis u Registar organizatora obrazovanja odraslih osoba, koji vodi Ministarstvo."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o obrazovanju odraslih osoba, whose entry into force čl. 49 fixes:
"Ovaj zakon stupa na snagu osmoga dana od dana objave u "Službenim novinama Srednjobosanskog kantona"." (5/17 published
14 April 2017, `meta.json` `published`; in force 22 April 2017). Read so (`Reading.act`, the reading BIH-0409, BIH-0421 and
BIH-0525 were certified on), the year ended on 22 April 2018, more than three years before the Assembly adopted 10/21
(15 September 2021) and before it entered into force (20 October 2021, the eighth day after publication on 12 October 2021,
its čl. 5). 10/21 has no transitional period of its own. The other reading (`Reading.amendingLaw`) counts from 10/21's entry
into force; the duty is then meetable (`amendingLaw_meetable`). The legislature evidently meant that one; the finding is
about the text as written and rests on the first reading.

Čl. 47 (5/17) gave institutions registered under earlier rules 12 months to repeat their verification (st. 1) and approved
institutions a year to align (st. 2). It carves nothing out of čl. 47a st. 1, which names every registered provider.
-/

namespace BihLaw.Findings.Bih1087

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 5/17: published 14 April 2017 (the issue's masthead, `meta.json`), in force on the eighth day (čl. 49). -/
def published5 : Date := ⟨2017, 4, 14⟩
def inForce5 : Date := published5.addDays 8
theorem inForce5_eq : inForce5 = ⟨2017, 4, 22⟩ := by decide

/-- 10/21: adopted by the Assembly on 15 September 2021 (Broj: 01-02-819/21), published on 12 October 2021, in force on the
eighth day after publication (its čl. 5; `meta.json` notes). -/
def adopted10 : Date := ⟨2021, 9, 15⟩
def published10 : Date := ⟨2021, 10, 12⟩
def inForce10 : Date := published10.addDays 8
theorem inForce10_eq : inForce10 = ⟨2021, 10, 20⟩ := by decide

def start : Reading → Date
  | .act => inForce5
  | .amendingLaw => inForce10

/-- The last day of the year, counted to the day of the same number twelve months later. -/
def deadline (r : Reading) : Date := plusMonths (start r) 12

theorem deadline_act : deadline .act = ⟨2018, 4, 22⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2022, 10, 20⟩ := by decide

/-- A provider of adult education on a day. -/
structure Situation where
  /-- the addressee is a provider of adult education ("organizator obrazovanja odraslih osoba", čl. 3 item 17, čl. 8 st. 1) -/
  provider : Bool
  /-- it is registered in the canton ("registrovani na području Kantona") -/
  registered : Bool
  /-- the day of the situation -/
  day : Date
  /-- its general acts depart from a provision as 10/21 wrote it (čl. 14 st. 3 and 4, čl. 8 st. 1, čl. 18 st. 1); for
  instance, they have a formal programme announced 15 days before delivery starts, where the new čl. 14 st. 4 asks for
  "najkasnije 30 dana prije početka izvođenja obrazovanja" -/
  departsFrom10 : Bool

/-- What the provider does: the day its general acts are aligned and the day it applies for the Register. -/
structure Conduct where
  aligned : Date
  applied : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o obrazovanju odraslih osoba",
    gazette := "Službene novine Srednjobosanskog kantona 5/17, 10/21", article }

/-- čl. 47a st. 1 (quoted above; "obavezni su": a duty).

Conditions encoded: the addressee is a provider of adult education registered in the canton, on a day the article governs
(from 10/21's entry into force, 20 October 2021; it did not exist before). No exception is written in the act (the regular
schools are excepted only in st. 2).

Complying: general acts that depart from no provision 10/21 wrote need nothing (counting them as aligned only helps
compliance); otherwise they are aligned on a calendar day no later than the last day of the year, and not before the
Assembly adopted the provisions they are aligned with (15 September 2021): one cannot align with provisions that are not
yet a law's, and any later bound only makes compliance harder. After that ("nakon usklađivanja") the provider applies for
entry in the Register; the text is read as setting no period for the application, which again only helps compliance. -/
def alignAt (r : Reading) : Norm Situation Conduct :=
  { source := src "čl. 47a st. 1",
    enacted := 20211020,
    scope := fun s => s.provider = true ∧ s.registered = true ∧ inForce10 ≤ s.day,
    deontic := .duty fun s c =>
      (s.departsFrom10 = false ∨ (c.aligned.Valid ∧ c.aligned ≤ deadline r ∧ adopted10 ≤ c.aligned)) ∧
      c.applied.Valid ∧ c.aligned ≤ c.applied }

/-- The paragraph on the reading the finding rests on. -/
def align : Norm Situation Conduct := alignAt .act

/-- The witness: on 20 October 2021, the day čl. 47a enters into force, a provider registered in the canton in 2020 whose
general acts have formal programmes announced 15 days before delivery starts. The paragraph governs it; complying would need
the acts aligned by 22 April 2018 and not before 15 September 2021, and no day is both. -/
def witness : Situation := { provider := true, registered := true, day := ⟨2021, 10, 20⟩, departsFrom10 := true }

theorem defect : ImpossibleDuty align := by
  refine (impossibleDuty_iff (n := align) rfl).2 ⟨witness, ⟨⟨rfl, rfl, by decide⟩, by simp [align, alignAt]⟩, ?_⟩
  intro c h
  rcases h.1 with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted10) (by decide) ⟨h1, h2⟩

/-- Control: counted from 10/21's entry into force (to 20 October 2022), the duty can be met in every situation it governs
(the acts aligned and the application filed on 1 March 2022, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (alignAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := alignAt .amendingLaw) rfl
    fun _ _ => ⟨⟨⟨2022, 3, 1⟩, ⟨2022, 3, 1⟩⟩, Or.inr ⟨by decide, by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih1087
