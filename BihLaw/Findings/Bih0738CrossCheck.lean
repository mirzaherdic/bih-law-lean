import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0738, cross-check (MH-1124)

Second formalization, written without reading `BihLaw.Findings.Bih0738` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1124 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The state's numbers.** OZVO čl. 5 st. 1: the first cycle takes "najmanje tri i najviše četiri godine redovnog studija"
and "se vrednuje sa najmanje 180 odnosno 240 ECTS bodova"; the second "traje jednu ili dvije godine, a vrednuje se sa 60
odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova". 'Najmanje' stands with the first
cycle only; the sum is a fixed figure. St. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu."

**An integrated programme is under that sum.** OZVO has no integrated programmes and organizes all higher education "u tri
ciklusa"; ZVO čl. 123 st. 3 itself calls them programmes "првог и другог циклуса", so what they carry is the sum of the two.

**What the canton leaves open.** ZVO čl. 123 st. 3: "Интегрисани студијски програми првог и другог циклуса студија трају
најмање пет година и њиховим завршетком се стиче најмање 300 ЕЦТС бодова." A minimum, for every field, with no maximum:
a six-year programme with 360 credits meets it. It is read as the permission to run such a programme; as a bare duty
('not under 300') it would not collide, since 300 exactly honours both (`three_hundred_honours_both`).
St. 1 tač. б repeats the sum of 300 for the separate cycles; st. 3 is the special rule for integrated programmes.
-/

namespace BihLaw.Findings.Bih0738CrossCheck

open BihLaw

/-- A programme of the first and second cycle to be organized. -/
structure Situation where
  /-- at a higher education institution of Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- "Интегрисани студијски програми првог и другог циклуса" -/
  integrated : Bool
  /-- "studij medicinske grupe nauka" -/
  medicalGroup : Bool
  /-- "teološki fakulteti, visoke teološke škole i akademije" (OZVO čl. 65) -/
  theological : Bool
  deriving DecidableEq, Repr

/-- How long the whole programme lasts and what it carries. -/
structure Conduct where
  semesters : Nat
  ects : Nat
  deriving DecidableEq, Repr

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- The two cycles together under OZVO čl. 5 st. 1–2: a first cycle of 180 to 240 credits and a second of 60 or 120
that make 300, at 30 a semester. -/
def TwoCycles (c : Conduct) : Prop :=
  ∃ first second, 180 ≤ first ∧ first ≤ 240 ∧ (second = 60 ∨ second = 120) ∧ first + second = 300 ∧
    c.ects = first + second ∧ c.ects = 30 * c.semesters

/-- OZVO čl. 5 st. 1–2 (quoted above). Conditions: a programme of the two cycles, not at a theological institution (čl. 65
st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete, …"). Exception, st. 3: "Iz odredbi stava 1. ovog člana
izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360 ECTS bodova", read widely, as
covering every medical programme. -/
def sumIs300 : Norm Situation Conduct :=
  { source := ozvo "čl. 5 st. 1"
    scope := fun s => s.theological = false
    exceptions := [{ source := ozvo "čl. 5 st. 3", holds := fun s => s.medicalGroup = true }]
    deontic := .duty fun _ c => TwoCycles c }

/-- ZVO čl. 123 st. 3 (quoted above), with st. 2 "Један семестар студија носи 30 ЕЦТС бодова у сваком циклусу".
Conditions: an integrated programme in the canton. St. 5, on medicine and pharmacy, departs from st. 1 only. -/
def atLeast300 : Norm Situation Conduct :=
  { source := zvo "čl. 123 st. 3"
    scope := fun s => s.inCanton = true ∧ s.integrated = true
    deontic := .permission fun _ c => 10 ≤ c.semesters ∧ 300 ≤ c.ects ∧ c.ects = 30 * c.semesters }

/-- The state law admits no other total than 300 credits. -/
theorem total_of_twoCycles {c : Conduct} (h : TwoCycles c) : c.ects = 300 := by
  obtain ⟨f, g, _, _, _, hs, he, _⟩ := h
  omega

/-- An integrated six-year programme in architecture, at a university in Goražde. -/
def witness : Situation := { inCanton := true, integrated := true, medicalGroup := false, theological := false }

theorem state_applies : sumIs300.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => by cases h
  | tail _ h => cases h

/-- With twelve semesters and 360 credits the witness programme meets the canton's minimum and exceeds the state's fixed
sum, and is of no medical field. Two legal orders, neither norm yields (OZVO čl. 63 st. 1 has the cantons' laws
"uskladit će se s odredbama ovog zakona"): genuine. -/
theorem conflict : GenuineConflict atLeast300 sumIs300 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, state_applies, ⟨12, 360⟩, by decide,
      fun h => absurd (total_of_twoCycles h) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a ten-semester programme with 300 credits is lawful under both; only the room above 300 collides. -/
theorem three_hundred_honours_both :
    TwoCycles ⟨10, 300⟩ ∧ (10 ≤ 10 ∧ 300 ≤ 300 ∧ 300 = 30 * 10) :=
  ⟨⟨180, 120, by decide⟩, by decide⟩

/-- Control: in the medical group the state's exception removes the collision. -/
theorem no_collide_medical (s : Situation) (h : s.medicalGroup = true) : ¬ Collide atLeast300 sumIs300 s :=
  not_collide_of_defeated_right ⟨_, .head _, h⟩

/-! ## Added after the comparison: st. 3 as a floor only -/

/-- ZVO čl. 123 st. 3 read as a duty that sets a minimum and allows nothing in terms, so that the sum of 300 in st. 1
tač. б still caps the two cycles. The text does not exclude this reading (the finding's explanation). -/
def floorOnly : Norm Situation Conduct :=
  { atLeast300 with deontic := .duty fun _ c => 10 ≤ c.semesters ∧ 300 ≤ c.ects ∧ c.ects = 30 * c.semesters }

/-- On the floor reading there is no conflict in any situation: ten semesters with 300 credits meet both. -/
theorem no_conflict_as_floor : ¬ GenuineConflict floorOnly sumIs300 := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨10, 300⟩ ⟨three_hundred_honours_both.2, three_hundred_honours_both.1⟩

end BihLaw.Findings.Bih0738CrossCheck
