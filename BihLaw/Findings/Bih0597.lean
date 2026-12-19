import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0597: the Government of FBiH to prescribe how seized property is handed over to the Federation "u roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona", a period that ended eight years before 40/10 wrote the duty

Federacija BiH, Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22; 33/02 from the Government's register with the eight amending acts
applied in `corpus/`), čl. 55 st. 2, inserted by 40/10 čl. 27 ("U članu 55. iza stava 1. dodaje se novi stav 2. koji
glasi: „ Način i postupak davanja i preuzimanja zaplijenjene imovine iz stava 1. ovog člana propisat će Vlada Federacije
podzakonskim aktom u roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona.'' Dosadašnji stav 2. postaje
stav 3.", read in MH-684 on the Government's register page of 40/10, 2010/zakoni/26bos.html, a source of `meta.json`).
The 33/02 čl. 55 (the register page of 33/02, reread in MH-684) had two paragraphs and no duty to adopt a bylaw: the
paragraph, its period included, is 40/10's.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o Poreznoj upravi, whose entry into force čl. 99 fixes:
"Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u ''Službenim novinama Federacije BiH'', a njegova primjena
počinje po isteku trideset dana od dana stupanja na snagu ovog zakona." 33/02 appeared on 19 July 2002 (the act list of
Službene novine FBiH, `scripts/corpus/gazette_toc.py`, read in MH-684), so the act entered into force on 27 July 2002 and
the 60 days, the day of entry into force not counted, ended on 25 September 2002 (`deadline_act`). Read so
(`Reading.act`, the reading on which BIH-0409, BIH-0429, BIH-0447, BIH-0514 and BIH-0595 were certified), no bylaw can
meet the period: 40/10 appeared on 14 July 2010 (the same act lists) and entered into force on the eighth day (its
čl. 48: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u “Službenim novinama Federacije BiH“."), 22 July
2010; and it was voted no earlier than 2009, since its čl. 1 amends the act "(''Službene novine Federacije BiH, br.:
33/02, 28/04 i 57/09)", citing an issue of 2009. Counted from the act's first day of application (26 August 2002) the
period would still end in 2002. The other reading (`Reading.amendingLaw`) counts from 40/10's entry into force (to
20 September 2010); the duty is then meetable (`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0597

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 33/02: the issue of 19 July 2002 (the gazette's act list), in force on the eighth day after publication (čl. 99). -/
def published33 : Date := ⟨2002, 7, 19⟩
def inForce33 : Date := published33.addDays 8
theorem inForce33_eq : inForce33 = ⟨2002, 7, 27⟩ := by decide +kernel

/-- 40/10: the issue of 14 July 2010 (the gazette's act list), in force on the eighth day after publication (its
čl. 48). -/
def published40 : Date := ⟨2010, 7, 14⟩
def inForce40 : Date := published40.addDays 8
theorem inForce40_eq : inForce40 = ⟨2010, 7, 22⟩ := by decide +kernel

/-- No day before this one can be the day the Parliament voted 40/10: its čl. 1 cites 57/09, an issue of 2009. The
real day of the vote (before the issue of 14 July 2010) is later, which only makes compliance harder. -/
def voted40Bound : Date := ⟨2009, 1, 1⟩

/-- The last day of the 60 days "od dana stupanja na snagu ovog zakona", on each reading (the day of entry into force
not counted). -/
def deadline : Reading → Date
  | .act => inForce33.addDays 60
  | .amendingLaw => inForce40.addDays 60

theorem deadline_act : deadline .act = ⟨2002, 9, 25⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2010, 9, 20⟩ := by decide +kernel

/-- The Government of the Federation on a day. -/
structure Situation where
  /-- čl. 55 st. 2: "Vlada Federacije" -/
  government : Bool
  /-- the day of publication of a bylaw on the manner and procedure of handing over and taking over seized property
  already in force on the situation's day, if there is one -/
  existing : Option Date
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

/-- čl. 55 st. 2: "Način i postupak davanja i preuzimanja zaplijenjene imovine iz stava 1. ovog člana propisat će Vlada
Federacije podzakonskim aktom u roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona."

Conditions encoded: the addressee is the Government of the Federation, on a day the paragraph governs (from 40/10's
entry into force, 22 July 2010; before, čl. 55 had no such paragraph). St. 1 (the cases in which the Tax
Administration gives seized property to the Federation) says what the bylaw is about, not when the duty arises; no
exception is written elsewhere. Čl. 97 ("Podzakonski akti iz ovog zakona donijet će se u roku od 30 dana od dana
stupanja na snagu ovog zakona.", 33/02) gives a shorter period, from the same day, which only makes compliance harder.

Complying (conduct: the day the bylaw is published): a bylaw on the matter already in force counts, if it was
published within the period; otherwise the bylaw is published on a calendar day no later than the last day of the
60 days, and not before 2009: a bylaw cannot be adopted under a provision the Parliament has not yet voted, and 40/10
was voted no earlier than 2009 (`voted40Bound`). Any later bound only makes compliance harder. -/
def prescribeAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 55 st. 2",
    enacted := 20100722,
    scope := fun s => s.government = true ∧ inForce40 ≤ s.day,
    deontic := .duty fun s d =>
      (∃ e, s.existing = some e ∧ e ≤ deadline r) ∨ (d.Valid ∧ d ≤ deadline r ∧ voted40Bound ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def prescribe : Norm Situation Date := prescribeAt .act

/-- The witness: the Government of the Federation on 22 July 2010, the day 40/10 enters into force, with no bylaw on
handing over seized property in force (the act lists of Službene novine FBiH for 2002 and 2010 to 2012 show no act
with "zaplijenjen…" in its title, MH-684; a bylaw already in force would not help unless it appeared by 25 September
2002). The paragraph governs the situation; complying would need the bylaw by 25 September 2002 and not before
1 January 2009, and no day is both. -/
def witness : Situation := { government := true, existing := none, day := ⟨2010, 7, 22⟩ }

theorem defect : ImpossibleDuty prescribe := by
  refine (impossibleDuty_iff (n := prescribe) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [prescribe, prescribeAt]⟩, ?_⟩
  intro d h
  rcases h with ⟨e, he, _⟩ | ⟨_, h1, h2⟩
  · exact Option.noConfusion he
  · exact not_between (a := deadline .act) (b := voted40Bound) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 40/10's entry into force (to 20 September 2010), the duty can be met in every situation it
governs (the bylaw published on 1 September 2010, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (prescribeAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := prescribeAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2010, 9, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0597
