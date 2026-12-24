import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0773, cross-check (MH-1132)

Second formalization, written without reading `BihLaw.Findings.Bih0773` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**State.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):

* čl. 5 st. 1: "Visoko obrazovanje organizira se u tri ciklusa: - prvi ciklus … stečenog nakon najmanje tri i
  najviše četiri godine redovnog studija nakon sticanja svjedočanstva o završenoj srednjoj školi, koji se vrednuje
  sa najmanje 180 odnosno 240 ECTS bodova, - drugi ciklus … traje jednu ili dvije godine, a vrednuje se sa 60
  odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova, i - treći ciklus … traje tri
  godine i vrednuje se sa 180 ECTS bodova."
* st. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu."
* st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje
  do 360 ECTS bodova."
* čl. 63 st. 1: cantonal laws "uskladit će se s odredbama ovog zakona"; st. 2 leaves to the cantons only questions
  "koja nisu regulirana ovim zakonom". So the act binds in the canton, and it regulates the cycles itself.
* čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."

**Canton.** Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu (4/12):

* čl. 103 st. 1 repeats the cycles; st. 2: "Jedan semestar studija vrednuje se sa 30 ETCS bodova."
* st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje
  sa 360 ECTS bodova, te izuzetno i drugi studiji o čemu odlučuje visokoškolska ustanova."
* čl. 136 excludes the theological institutions in the state act's words.

**Readings.** 'Izuzetno' sets no criterion of its own: the clause leaves the exemption to the institution's
decision ('o čemu odlučuje visokoškolska ustanova'), so the condition is that the decision was taken. The exemption
is from st. 1 only, so st. 2 (30 points a semester) still limits what is allowed. čl. 11 of the state act (freedom
to innovate ways of acquiring higher education 'u okviru svojih licenci') says nothing about the cycles and is no
exception to čl. 5. The years of the first cycle are those of full-time study ('redovnog studija'), which is a
condition of the situation here; part-time study is left out of the state duty.
-/

namespace BihLaw.Findings.Bih0773CrossCheck

open BihLaw

inductive Cycle where
  | first | second | third
  deriving Repr, DecidableEq

/-- A study programme of a higher education institution in Hercegovačko-neretvanski kanton. -/
structure Study where
  cycle : Cycle
  /-- "redovni studij" -/
  fullTime : Bool
  /-- "studij medicinske grupe nauka" -/
  medicalGroup : Bool
  /-- offered by a "teološki fakultet, visoka teološka škola ili akademija" -/
  theological : Bool
  /-- the institution has decided to exempt the study (čl. 103 st. 3 of the cantonal act) -/
  exemptedByInstitution : Bool
  /-- ECTS points of the first cycle the study builds on (second cycle only) -/
  firstCycleEcts : Nat

/-- How the study is organised. -/
structure Organisation where
  years : Nat
  ects : Nat

def state (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12", article }

/-- The structure of čl. 5 st. 1 of the state act. First cycle: three years with at least 180 points or four with
at least 240. Second: one year with 60 or two with 120, 300 with the first cycle. Third: three years with 180. -/
def InCycles (s : Study) (o : Organisation) : Prop :=
  match s.cycle with
  | .first => (o.years = 3 ∧ 180 ≤ o.ects) ∨ (o.years = 4 ∧ 240 ≤ o.ects)
  | .second => ((o.years = 1 ∧ o.ects = 60) ∨ (o.years = 2 ∧ o.ects = 120)) ∧ s.firstCycleEcts + o.ects = 300
  | .third => o.years = 3 ∧ o.ects = 180

/-- State čl. 5 st. 1: every full-time study is organised in the cycles. Exceptions: st. 3 (the medical group in
the first cycle) and čl. 65 (theological institutions). -/
def cycles : Norm Study Organisation :=
  { source := state "čl. 5 st. 1"
    scope := fun s => s.fullTime = true
    exceptions := [
      { source := state "čl. 5 st. 3", holds := fun s => s.medicalGroup = true ∧ s.cycle = .first },
      { source := state "čl. 65", holds := fun s => s.theological = true }]
    deontic := .duty InCycles }

/-- Canton čl. 103 st. 3, second alternative: 'izuzetno i drugi studiji' (other than the medical group in the first
cycle) are exempt from st. 1 where the institution so decides. What is then allowed is any duration, valued at 30
points a semester (st. 2). Exception: čl. 136. -/
def otherStudies : Norm Study Organisation :=
  { source := hnk "čl. 103 st. 3"
    scope := fun s => ¬ (s.medicalGroup = true ∧ s.cycle = .first) ∧ s.exemptedByInstitution = true
    exceptions := [{ source := hnk "čl. 136", holds := fun s => s.theological = true }]
    deontic := .permission fun _ o => o.ects = 60 * o.years }

/-- A full-time first-cycle study of architecture which the institution has exempted. -/
def witness : Study :=
  { cycle := .first, fullTime := true, medicalGroup := false, theological := false,
    exemptedByInstitution := true, firstCycleEcts := 0 }

/-- A university in Mostar decides to exempt its full-time architecture study and runs it as one first cycle of
five years and 300 points. The cantonal clause allows it ('drugi studiji'); the state act caps the first cycle at
four years, and exempts only the medical group. The norms are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict otherStudies cycles := by
  refine ⟨witness, ⟨⟨⟨by simp [witness], rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ⟨5, 300⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [otherStudies, cycles, state, hnk]) (fun h => h) (fun h => h)⟩
  · simp [otherStudies, witness]
  · simp [cycles, witness]
  · simp [InCycles, witness]

/-- Control: the medical group in the first cycle is outside the state duty, so it is no part of the conflict. -/
theorem medical_outside (s : Study) (hm : s.medicalGroup = true) (hc : s.cycle = .first) :
    ¬ cycles.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self _ _, hm, hc⟩

end BihLaw.Findings.Bih0773CrossCheck
