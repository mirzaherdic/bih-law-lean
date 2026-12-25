import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2105: co-financing of private kindergartens in Kanton Sarajevo halved in August 2026, before the Programme's period begins (dead rule)

Formalized in MH-1530. Programme (Službene novine Kantona Sarajevo 16/26, 23. 4. 2026), 'Iznos i uvjeti sufinansiranja', two paragraphs one after
the other:

* the period: 'Sufinansiranje boravka djece u privatnim predškolskim ustanovama vrši se za period od 01. septembra 2026. godine, do 30. augusta
  2027. godine.'
* the halving: 'U mjesecu augustu 2026. godine sufinansiranje po djetetu umanjuje se za 50% u odnosu na ostale mjesece u godini.'

**The conditions are joined.** The halving reduces 'sufinansiranje po djetetu'. In this Programme that is the co-financing the paragraph before it
allows, and it is given for the period only. So the rule asks for a day of August 2026 on which co-financing under the Programme runs, and there is none.

**The readings on which it lives.** (1) The year is a slip for 2027, the only August of the period (`live_if_2027`); that corrects the text, it does not
read it, and no correction was published up to 50/26. (2) The rule is meant for August 2026 under the programme of the year before
(`live_if_any_programme`). The paragraph names no other programme, and the title and first point limit the act to this one, for 2026/27.
-/

namespace BihLaw.Findings.Bih2105

/-- A day for which a place in a private kindergarten is co-financed. -/
structure Day where
  date : Date
  /-- the co-financing rests on this Programme -/
  underProgramme : Bool
  /-- the ordinary amount for the child, KM a month -/
  ordinary : Nat
  deriving Repr

def programme : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama na području Kantona Sarajevo u školskoj 2026/27. godini",
    gazette := "Službene novine Kantona Sarajevo 16/26", article := "Program" }

/-- 'za period od 01. septembra 2026. godine, do 30. augusta 2027. godine' -/
def inPeriod (d : Date) : Prop := (⟨2026, 9, 1⟩ : Date) ≤ d ∧ d ≤ (⟨2027, 8, 30⟩ : Date)

/-- The halving for August of a given year. Conditions: a calendar day of that August; co-financing under the Programme, which is given only in its
period. Compliant: half the ordinary amount. -/
def halvedIn (year : Nat) : Norm Day Nat :=
  { source := programme
    scope := fun s => s.date.Valid ∧ (s.date.year = year ∧ s.date.month = 8) ∧ s.underProgramme = true ∧ inPeriod s.date
    deontic := .duty fun s paid => 2 * paid = s.ordinary }

/-- The rule as printed: 'U mjesecu augustu 2026. godine'. -/
def halved : Norm Day Nat := halvedIn 2026

/-- No day of August 2026 lies in the period, which begins on 1 September 2026. -/
theorem defect : DeadRule halved := by
  intro s h
  obtain ⟨hv, ⟨hy, hm⟩, _, hp, _⟩ := h
  have hd : s.date.day ≤ 31 := Nat.le_trans hv.2.2.2 (Date.daysIn_le _ _)
  have hk : 2026 * 10000 + 9 * 100 + 1 ≤ s.date.year * 10000 + s.date.month * 100 + s.date.day := hp
  omega

/-- With 2027 in place of 2026 the rule governs the end of the period. -/
theorem live_if_2027 : ¬ DeadRule (halvedIn 2027) :=
  not_deadRule_of_scope (s := ⟨⟨2027, 8, 2⟩, true, 235⟩) ⟨by decide, ⟨rfl, rfl⟩, rfl, by decide, by decide⟩

/-- The rule read as reaching co-financing under any programme. -/
def halvedAnyProgramme : Norm Day Nat :=
  { halved with scope := fun s => s.date.Valid ∧ (s.date.year = 2026 ∧ s.date.month = 8) ∧ (s.underProgramme = true → inPeriod s.date) }

theorem live_if_any_programme : ¬ DeadRule halvedAnyProgramme :=
  not_deadRule_of_scope (s := ⟨⟨2026, 8, 3⟩, false, 235⟩) ⟨by decide, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih2105
