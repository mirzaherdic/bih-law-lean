import BihLaw.Defeasible

/-!
# BIH-3909: capital increase from own funds decided outside the annual meeting: registration only within 30 days of the annual meeting (RS Закон о привредним друштвима čl. 108 st. 6) vs reporting within 30 days of the change (Zakon o registraciji poslovnih subjekata u Republici Srpskoj čl. 72 st. 1)

Formalized in MH-2601.

**The company law** (127/08):
* čl. 108 st. 6: 'Регистрација повећања из средстава друштва и смањења основног капитала друштва са ограниченом одговорношћу врши се једном годишње и то у року од 30 дана од дана одржавања годишње скупштине чланова друштва.'
* čl. 108 st. 1 and 4: the assembly decides on both; čl. 134 st. 2: 'Сједнице скупштине … које се одржавају између годишњих скупштина су ванредне.' No article keeps these decisions for the annual meeting.
* čl. 9: 'Регистрација података о привредном друштву и објављивање регистрације врши се у складу са законом којим се уређује регистрација пословних субјеката.'

**The registration law** (67/13):
* čl. 72 st. 1: 'Registrovani poslovni subjekt putem Agencije prijavljuje nadležnom registarskom sudu sve izmjene podataka od značaja za pravni promet u roku od 30 dana od dana nastanka tih promjena. Smatra se da je izmjena nastala danom
  pravosnažnosti odluke o izmjeni.'
* čl. 62 st. 1: the court decides on an orderly application 'po pravilu, bez održavanja ročišta, u roku od dva dana'.

Modelling choices.
* **The conduct (`Nat`) is the day the company files with the Agency.** One law speaks of reporting, the other of registration. The entry follows the application by the days the court takes (`courtDays`), so the company meets čl. 108 st. 6 only by filing at a time from which the
  entry falls into a window. If the court could hold an application until the next annual meeting, both could be met (`no_collision_if_court_waits`); čl. 62 gives it no such power.
* **'Pravosnažnost' of an assembly's decision** is not explained. The day is a fact of the situation (`finalOn`), and `collides` holds for every such day from which the 30 days end before the next annual meeting.
* **'Једном годишње'** is left out of the content; it could only make čl. 108 st. 6 stricter.
* **Čl. 9 of the company law** refers registration to the registration law. Read as giving way to čl. 72, it removes the conflict (`no_collision_if_article9_yields`), but then čl. 108 st. 6 says nothing of its own: at the annual meeting čl. 72 has the
  same 30 days, and outside it čl. 108 st. 6 would never apply. So it is not read as a priority clause (`docs/method/conflicts.md`, "A law that refers a matter to another law").
* **Priority.** Same order and rank. Čl. 108 st. 6 is narrower (limited companies, two kinds of change) and earlier (published 31 December 2008, in force on the eighth day, čl. 446; the later amendments only renumbered it). Čl. 72 is wider and later
  (in force 1 December 2013, čl. 91). The rules point opposite ways.
-/

namespace BihLaw.Findings.Bih3909

/-- A change of registered data. Day 0 is the last annual meeting. -/
structure Change where
  /-- a registered business entity, and data that matter in legal transactions -/
  registeredData : Bool
  limitedCompany : Bool
  /-- an increase from the company's own funds, or a decrease, of the capital -/
  ownFundsOrDecrease : Bool
  /-- the day of the assembly that decided -/
  decidedOn : Nat
  /-- the day the decision became final -/
  finalOn : Nat
  /-- the day of the next annual meeting -/
  nextAnnual : Nat
  /-- days from the application to the entry -/
  courtDays : Nat
  deriving DecidableEq, Repr

def zpdSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

def regSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26", article }

/-- Registration law čl. 72 st. 1 (quoted above). Conditions: a registered entity whose registered data change. Compliant: filing after the decision and within 30 days of the day it became final. -/
def report : Norm Change Nat :=
  { source := regSource "čl. 72 st. 1"
    enacted := 20131201
    scope := fun s => s.registeredData = true
    deontic := .duty fun s c => s.decidedOn ≤ c ∧ c ≤ s.finalOn + 30 }

/-- Company law čl. 108 st. 6 (quoted above). Conditions: a limited company, an increase from own funds or a decrease. Compliant: the entry falls within 30 days of an annual meeting, the last one or the next. -/
def window : Norm Change Nat :=
  { source := zpdSource "čl. 108 st. 6"
    enacted := 20090108
    scope := fun s => s.registeredData = true ∧ s.limitedCompany = true ∧ s.ownFundsOrDecrease = true
    deontic := .duty fun s c => c + s.courtDays ≤ 30 ∨ (s.nextAnnual ≤ c + s.courtDays ∧ c + s.courtDays ≤ s.nextAnnual + 30) }

/-- The special rule is the earlier one: neither is settled. -/
theorem unsettled : ¬ Settled window report ∧ ¬ Settled report window :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.1, ⟨true, false, false, 0, 0, 365, 2⟩, rfl, fun h => Bool.noConfusion h.2.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Every decision taken more than 30 days after the annual meeting, whose 30 days for the report (with the days of the court) end before the next one, is a collision. -/
theorem collides (s : Change) (hr : s.registeredData = true) (hl : s.limitedCompany = true) (ho : s.ownFundsOrDecrease = true)
    (hd : 30 < s.decidedOn) (hn : s.finalOn + 30 + s.courtDays < s.nextAnnual) : Collide window report s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hl, ho⟩, Norm.applies_of_no_exceptions rfl hr, ?_⟩
  intro c hc
  have h1 : c + s.courtDays ≤ 30 ∨ (s.nextAnnual ≤ c + s.courtDays ∧ c + s.courtDays ≤ s.nextAnnual + 30) := hc.1
  have h2 : s.decidedOn ≤ c ∧ c ≤ s.finalOn + 30 := hc.2
  omega

def witness : Change := ⟨true, true, true, 40, 70, 365, 2⟩

/-- The witness in words: forty days after its annual meeting a limited company holds an extraordinary one and turns reserves into capital. The decision is final on day 70. The registration law has the company report it by day 100. An entry then falls
outside the 30 days after the annual meeting, and the next such time opens on day 365. -/
theorem conflict : GenuineConflict window report :=
  ⟨witness, collides witness rfl rfl rfl (by decide) (by decide), unsettled⟩

/-! ## Controls -/

/-- A decision taken at the annual meeting itself: filing the same day honours both, if the court is done within 30 days. -/
theorem no_collision_at_annual_meeting (s : Change) (h : s.decidedOn = 0) (hc : s.courtDays ≤ 30) : ¬ Collide window report s :=
  fun hh => hh.2.2 0 ⟨Or.inl (by omega), by omega, by omega⟩

/-- If the court could hold the application until the next annual meeting, the company could report in time and be entered in the window. -/
theorem no_collision_if_court_waits (s : Change) (hd : s.decidedOn ≤ s.finalOn + 30) (hw : s.finalOn + 30 + s.courtDays = s.nextAnnual) :
    ¬ Collide window report s :=
  fun hh => hh.2.2 (s.finalOn + 30) ⟨Or.inr ⟨by omega, by omega⟩, hd, Nat.le_refl _⟩

/-- Čl. 9 of the company law read as giving way to čl. 72 of the registration law. -/
def article9 : Exception Change := { source := zpdSource "čl. 9", holds := report.applies }

theorem no_collision_if_article9_yields (s : Change) : ¬ Collide { window with exceptions := [article9] } report s :=
  fun h => h.1.2 article9 (List.Mem.head _) h.2.1

end BihLaw.Findings.Bih3909
