import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0812: the instruction of čl. 15a and the decision of čl. 31 due within three months of 8 January 2004, four years before either article existed

Zapadnohercegovački kanton, Zakon o unutarnjim poslovima (Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 – ispravka,
16/08, 14/16, 15/21; amendments applied in `corpus/`), čl. 39 st. 1: 'U roku tri mjeseca od dana stupanja na snagu ovog Zakona
ministar će donijeti sljedeće podzakonske propise: Instrukciju o pružanju pomoći drugim tijelima uprave i pravnim osobama
(članak 15. a), Odluku o dodatku na plaću za državne službenike i namještenike (članak 31). Pravilnik o priznanjima, pohvalama
i nagradama (članak 35.).' Formalized in MH-807.

Who wrote what. 16/08 čl. 28 made old čl. 90 into čl. 39 'koji se mijenja i glasi' as quoted; 16/08 čl. 9 inserted čl. 15a and
16/08 čl. 21 čl. 31. The law of 2003 asked for neither act: its čl. 12 (assistance by police stations) provided for no
instruction, its čl. 90 listed nineteen acts due in 90 days, none on assistance or on a pay supplement (12/03 and 16/08 read in
the Ministry's copies of the gazette pages, the sources of `meta.json`).

**The reading.** Inside the act, 'ovaj Zakon' is the Zakon o unutarnjim poslovima, whose entry into force čl. 42 fixes: 'Ovaj
Zakon stupa na snagu osmog dana od dana objave u «Narodnim novinama Županije Zapadnohercegovačke».' (12/03 published 31 December
2003, `meta.json` `published`; in force 8 January 2004). Read so (`Reading.act`), the three months ended on 8 April 2004, while
16/08 was adopted on 3 November 2008 (Broj: 01-XVIII-805/08), published on 10 November 2008 and in force the next day (its
čl. 32: 'narednog dana od dana objave'). 16/08 has no provision of its own on the period. Counted from 16/08's entry into force
(`Reading.amendingLaw`) each duty is meetable (`amendingLaw_meetable`). The finding rests on the first reading, that of
BIH-0409 and BIH-0410.
-/

namespace BihLaw.Findings.Bih0812

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 12/03: published 31 December 2003 (the issue's running head, `meta.json` `published`), in force on the eighth day
(čl. 42). -/
def published03 : Date := ⟨2003, 12, 31⟩
def inForce03 : Date := published03.addDays 8
theorem inForce03_eq : inForce03 = ⟨2004, 1, 8⟩ := by decide

/-- 16/08: adopted 3 November 2008, published 10 November 2008, in force on the next day (its čl. 32; `meta.json` notes). -/
def adopted08 : Date := ⟨2008, 11, 3⟩
def published08 : Date := ⟨2008, 11, 10⟩
def inForce08 : Date := published08.addDays 1
theorem inForce08_eq : inForce08 = ⟨2008, 11, 11⟩ := by decide

/-- The first day čl. 31 no longer applies: Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke
(Narodne novine Županije Zapadnohercegovačke 14/26) čl. 57 st. 1 tač. a, 'Danom primjene ovoga Zakona prestaju važiti: a)
odredbe članka 31. Zakona o unutarnjim poslovima', applied from 1 June 2026 (its čl. 60). -/
def end31 : Date := ⟨2026, 6, 1⟩

def start : Reading → Date
  | .act => inForce03
  | .amendingLaw => inForce08

/-- The last day of the three months, counted to the day of the same number in the third month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 3

theorem deadline_act : deadline .act = ⟨2004, 4, 8⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2009, 2, 11⟩ := by decide

/-- The two acts of čl. 39 st. 1 whose subject 16/08 wrote. -/
inductive Item where
  /-- 'Instrukciju o pružanju pomoći drugim tijelima uprave i pravnim osobama (članak 15. a)' -/
  | instruction
  /-- 'Odluku o dodatku na plaću za državne službenike i namještenike (članak 31)' -/
  | supplement
  deriving DecidableEq

/-- The minister of internal affairs of the canton on a day. -/
structure Situation where
  day : Date

def src : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
    article := "čl. 39 st. 1" }

/-- čl. 39 st. 1 (quoted above) for one of its items. Legal bases: čl. 15a st. 4, 'Način i opseg pružanja pomoći, kao i
postupanje policijskih službenika detaljnije će propisati instrukcija koju, na prijedlog policijskog komesara, donosi
ministar.'; čl. 31 st. 3, 'Dodatak iz stavka 2. ovog članka određuje ministar posebnim aktom.'

Conditions encoded: a day on which the item governs, from 16/08's entry into force (11 November 2008) and, for the decision of
čl. 31, before that article ended (1 June 2026). The addressee is the minister, with no further condition; no exception is
written elsewhere.

Complying (conduct: the day the act is adopted): a calendar day no later than the last day of the period, and not before the
Assembly adopted the article that is the act's legal basis (3 November 2008): an instruction of 'članak 15. a' is one adopted on
that article, which did not exist before. A later bound (publication, entry into force), or the commissioner's proposal for the
instruction, only makes compliance harder. -/
def adoptAt (i : Item) (r : Reading) : Norm Situation Date :=
  { source := src
    enacted := 20081111
    scope := fun s => inForce08 ≤ s.day ∧ (i = .supplement → s.day < end31)
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r ∧ adopted08 ≤ d }

/-- The instruction on assistance to other bodies, on the reading the finding rests on. -/
def instruction : Norm Situation Date := adoptAt .instruction .act

/-- The decision on the pay supplement, on the same reading. -/
def supplement : Norm Situation Date := adoptAt .supplement .act

/-- The witness: the minister on 11 November 2008, the day 16/08 enters into force. -/
def witness : Situation := ⟨⟨2008, 11, 11⟩⟩

/-- Either duty governs the minister on that day and no adoption day meets it: due by 8 April 2004, possible only from
3 November 2008. -/
theorem impossible (i : Item) : ImpossibleDuty (adoptAt i .act) := by
  refine (impossibleDuty_iff (n := adoptAt i .act) rfl).2
    ⟨witness, ⟨⟨by decide, fun _ => by decide⟩, by simp [adoptAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act) (b := adopted08) (by decide) ⟨h1, h2⟩

theorem defect : ImpossibleDuty instruction := impossible _

theorem defect_supplement : ImpossibleDuty supplement := impossible _

/-- Control: counted from 16/08's entry into force (to 11 February 2009), each duty can be met in every situation it governs
(adoption on 15 January 2009, for instance). -/
theorem amendingLaw_meetable (i : Item) : ¬ ImpossibleDuty (adoptAt i .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt i .amendingLaw) rfl
    fun _ _ => ⟨⟨2009, 1, 15⟩, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih0812
