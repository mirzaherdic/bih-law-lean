import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3158 (rejected): first report on finances and property: state of the day of election or appointment (state Zakon o sprečavanju sukoba interesa čl. 16 st. 1) vs accurate data as of the day of filing (čl. 16 st. 3)

Formalized in MH-2178.

**The law**: Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine, Službeni glasnik BiH 18/24, čl. 16:
* st. 1: 'Nosilac javne funkcije dužan je Komisiji u roku od 30 dana od dana stupanja na javnu funkciju podnijeti izvještaj o finansijskom stanju i imovini …, u skladu sa stanjem na dan izbora ili imenovanja.'
* st. 3: 'Nosilac javne funkcije dužan je u izvještaju navesti tačne i potpune podatke, u skladu s tržišnom vrijednosti imovine iz stava (2) ovog člana, na dan podnošenja izvještaja.'
* st. 4 tač. a: a report each year 'za prethodnu godinu'.

**Why it is rejected.** 'Na dan podnošenja izvještaja' belongs either to the market value or to all the data.
* *To the market value* (the reading taken, the words that stand next to it): st. 1 says which property is reported, st. 3 at what price. The property of the day of appointment, priced on the day of filing, meets both (`not_genuine`). The yearly report points the same way: it
  is 'za prethodnu godinu', so the day of filing cannot be the day whose property every report shows.
* *To all the data*: st. 3 speaks of every report, st. 1 of the first one only, so st. 1 is the special rule and prevails (`settled_if_all_data`).

**This is an inference**: the comma before 'na dan' leaves the other reading open. Only if st. 3 dated all the data and were compared for the first report alone would the conflict be genuine (`genuine_if_first_report_alone`).
-/

namespace BihLaw.Findings.Bih3158

/-- A report of a public office-holder. Property is counted in things of st. 2. -/
structure Filing where
  /-- the first report, after taking office (st. 1); otherwise a later one (st. 4, 5) -/
  first : Bool
  onAppointment : Nat
  /-- at the end of the period a later report is about -/
  onPeriodEnd : Nat
  onFiling : Nat
  deriving Repr

inductive Day where
  | appointment
  | filing
  deriving Repr, DecidableEq

structure Report where
  listed : Nat
  /-- the day whose market prices are used -/
  pricedOn : Day
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

/-- st. 1 (quoted above). Condition: the first report. Compliant: it lists the property of the day of election or appointment. -/
def firstReport : Norm Filing Report :=
  { source := src "čl. 16 st. 1"
    enacted := 20240323
    scope := fun s => s.first = true
    deontic := .duty fun s r => r.listed = s.onAppointment }

/-- The property a report is about: st. 1 for the first one, the period for the others. -/
def subject (s : Filing) : Nat := if s.first then s.onAppointment else s.onPeriodEnd

/-- st. 3 (quoted above). Condition: every report. Compliant: the property the report is about, accurate and complete, at the market value of the day of filing. -/
def accurate : Norm Filing Report :=
  { source := src "čl. 16 st. 3"
    enacted := 20240323
    scope := fun _ => True
    deontic := .duty fun s r => r.listed = subject s ∧ r.pricedOn = .filing }

/-- Both can be met in every case. -/
theorem no_collision (s : Filing) : ¬ Collide firstReport accurate s := by
  intro ⟨h1, _, h⟩
  have hf : s.first = true := h1.1
  exact h ⟨s.onAppointment, .filing⟩ ⟨rfl, by simp [subject, hf], rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict firstReport accurate := fun ⟨s, h⟩ => no_collision s h.1

/-! ## The day of filing for all the data -/

def accurateOnFiling : Norm Filing Report :=
  { accurate with deontic := .duty fun s r => r.listed = s.onFiling ∧ r.pricedOn = .filing }

/-- Appointed with two cars, one sold before the report is filed. -/
def carSold : Filing := { first := true, onAppointment := 2, onPeriodEnd := 1, onFiling := 1 }

theorem collide_if_all_data : Collide firstReport accurateOnFiling carSold := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro r ⟨h1, h2, _⟩
  have h1' : r.listed = 2 := h1
  have h2' : r.listed = 1 := h2
  omega

theorem settled_if_all_data : Settled firstReport accurateOnFiling :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { carSold with first := false }, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: st. 3 dates all the data and is compared for the first report alone. -/
def accurateFirst : Norm Filing Report := { accurateOnFiling with scope := fun s => s.first = true }

theorem genuine_if_first_report_alone : GenuineConflict firstReport accurateFirst :=
  ⟨carSold, ⟨collide_if_all_data.1, Norm.applies_of_no_exceptions rfl rfl, collide_if_all_data.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3158
