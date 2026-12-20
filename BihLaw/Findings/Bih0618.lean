import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0618: the Federal Ministry of Finance to issue the regulation on reporting on collected and distributed public revenues "u roku tri mjeseca od dana stupanja na snagu ovog zakona", a period that ended eight years before 35/14 wrote the duty

Federacija BiH, Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH
22/06, 43/08, 22/09, 35/14, 94/15, 17/22; 22/06 from the Government's register with the amending acts applied in
`corpus/`, MH-695), čl. 22 as 35/14 čl. 10 wrote it ("Član 22. mijenja se i glasi: "Federalno ministarstvo finansija
donijet će propis kojim će se urediti sadržaj, način i rokovi izvještavanja o prikupljenim i raspoređenim prihodima
budžeta, vanbudžetskih fondova i ostalih korisnika javnih prihoda na teritoriji Federacije Bosne i Hercegovine u roku
tri mjeseca od dana stupanja na snagu ovog zakona."", read in MH-698 on the Government's register page of 35/14,
2014/zakoni/11.html, a source of `meta.json`). The 22/06 čl. 22 put a different duty on the Federation (quarterly and
final financial reports of the local self-government units "u roku od tri mjeseca nakon usvajanja ovog Zakona"): the
duty to adopt the reporting regulation, its period included, is 35/14's.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o pripadnosti javnih prihoda, whose entry into force čl. 26
fixes: "Ovaj zakon stupa na snagu narednog dana od dana objavljivanja u "Službenim novinama Federacije BiH", a
primjenjuje se od januara 2006. godine." 22/06 appeared on 8 May 2006 (`meta.json` `published`; the gazette's act list,
read again in MH-698), so the act entered into force on 9 May 2006 and the three months ended on 9 August 2006
(`deadline_act`). Read so (`Reading.act`, the reading on which BIH-0409, BIH-0429, BIH-0447, BIH-0514, BIH-0595,
BIH-0597 and BIH-0598 were certified), no regulation adopted under the new čl. 22 can meet the period: 35/14 appeared on
9 May 2014 (the gazette's act list, MH-695) and entered into force on the eighth day (its čl. 13: "Ovaj zakon stupa na
snagu osmog dana od dana objavljivanja u "Službenim novinama Federacije BiH"."), 17 May 2014; and it was voted no
earlier than 2009, since its čl. 1 amends the act "("Službene novine Federacije BiH", br. 22/06, 43/08 i 22/09)",
citing an issue of 2009. Counted from the act's first day of application (January 2006) the period would end earlier
still. The other reading (`Reading.amendingLaw`) counts from 35/14's entry into force (to 17 August 2014); the duty is
then meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0618

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 22/06: the issue of 8 May 2006 (`meta.json` `published`), in force on the day after publication (čl. 26). -/
def published22 : Date := ⟨2006, 5, 8⟩
def inForce22 : Date := published22.addDays 1
theorem inForce22_eq : inForce22 = ⟨2006, 5, 9⟩ := by decide +kernel

/-- 35/14: the issue of 9 May 2014 (the gazette's act list), in force on the eighth day after publication (its
čl. 13). -/
def published35 : Date := ⟨2014, 5, 9⟩
def inForce35 : Date := published35.addDays 8
theorem inForce35_eq : inForce35 = ⟨2014, 5, 17⟩ := by decide +kernel

/-- No day before this one can be the day the Parliament voted 35/14: its čl. 1 cites 22/09, an issue of 2009. The
real day of the vote (before the issue of 9 May 2014) is later, which only makes compliance harder. -/
def voted35Bound : Date := ⟨2009, 1, 1⟩

/-- The last day of the three months "od dana stupanja na snagu ovog zakona", on each reading, counted to the day of
the same number in the third month. -/
def deadline : Reading → Date
  | .act => plusMonths inForce22 3
  | .amendingLaw => plusMonths inForce35 3

theorem deadline_act : deadline .act = ⟨2006, 8, 9⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2014, 8, 17⟩ := by decide +kernel

/-- The Federal Ministry of Finance on a day. -/
structure Situation where
  /-- čl. 22: "Federalno ministarstvo finansija" -/
  ministry : Bool
  /-- the day of publication of a regulation on the content, manner and deadlines of reporting on collected and
  distributed revenues of budgets, extra-budgetary funds and other users of public revenues already in force on the
  situation's day, if there is one -/
  existing : Option Date
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22",
    article }

/-- čl. 22: "Federalno ministarstvo finansija donijet će propis kojim će se urediti sadržaj, način i rokovi
izvještavanja o prikupljenim i raspoređenim prihodima budžeta, vanbudžetskih fondova i ostalih korisnika javnih
prihoda na teritoriji Federacije Bosne i Hercegovine u roku tri mjeseca od dana stupanja na snagu ovog zakona."

Conditions encoded: the addressee is the Federal Ministry of Finance, on a day the article governs (from 35/14's entry
into force, 17 May 2014; before, čl. 22 put another duty on the Federation). No exception is written elsewhere. Čl. 19
st. 2, inserted by 35/14 čl. 8 ("Federalno ministarstvo finansija donijet će podzakonske akte kojima se uređuje način
uplate, pripadnost i raspodjela javnih prihoda i izvještavanje o ukupno prikupljenim i raspoređenim javnim prihodima
…"), gives the Ministry a power over the same matter with no period; it does not lift čl. 22's period.

Complying (conduct: the day the regulation is published): a regulation on the matter already in force counts, if it was
published within the period; otherwise the regulation is published on a calendar day no later than the last day of
the three months, and not before 2009: a regulation cannot be adopted under a provision the Parliament has not yet
voted, and 35/14 was voted no earlier than 2009 (`voted35Bound`). Any later bound only makes compliance harder. -/
def regulateAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 22",
    enacted := 20140517,
    scope := fun s => s.ministry = true ∧ inForce35 ≤ s.day,
    deontic := .duty fun s d =>
      (∃ e, s.existing = some e ∧ e ≤ deadline r) ∨ (d.Valid ∧ d ≤ deadline r ∧ voted35Bound ≤ d) }

/-- The article on the reading the finding rests on. -/
def regulate : Norm Situation Date := regulateAt .act

/-- The witness: the Federal Ministry of Finance on 17 May 2014, the day 35/14 enters into force, with no regulation
on the matter published by 9 August 2006 (the act lists of Službene novine FBiH for 2006 show, of the Ministry's acts
up to that day, a payment rulebook, 29/06, and an instruction on reports on the verification of old foreign-currency
savings, 36/06; neither title is about reporting on collected and distributed revenues; MH-698). The article governs
the situation; complying would need the regulation by 9 August 2006 and not before 1 January 2009, and no day is both. -/
def witness : Situation := { ministry := true, existing := none, day := ⟨2014, 5, 17⟩ }

theorem defect : ImpossibleDuty regulate := by
  refine (impossibleDuty_iff (n := regulate) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [regulate, regulateAt]⟩, ?_⟩
  intro d h
  rcases h with ⟨e, he, _⟩ | ⟨_, h1, h2⟩
  · exact Option.noConfusion he
  · exact not_between (a := deadline .act) (b := voted35Bound) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 35/14's entry into force (to 17 August 2014), the duty can be met in every situation it
governs (the regulation published on 1 August 2014, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (regulateAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := regulateAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2014, 8, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0618
