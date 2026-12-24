import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0667, cross-check (MH-1104)

Second formalization, written without reading `BihLaw.Findings.Bih0667` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1104 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09) and
`corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/` (21/21 consolidated, with 5/22, 11/22, 16/22, 5/25, 14/25
applied by the project).

**The texts.**

* Okvirni zakon čl. 5 st. 1: "Visoko obrazovanje organizira se u tri ciklusa: … - drugi ciklus … traje jednu ili dvije
  godine, a vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova"; st.
  3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360
  ECTS bodova."
* Zakon TK čl. 121 st. 1 b): the same words ("u zbiru s prvim ciklusom nosi 300 ECTS bodova"); st. 3: "Integrisani
  studijski programi prvog i drugog ciklusa studija traju najmanje pet godina i njihovim završetkom se stiče najmanje 300
  ECTS bodova."; st. 5: the medical group is exempt from st. 1, "za farmaciju sa 300 ECTS bodova a za medicinu sa 360
  ECTS bodova".

**Two readings of čl. 121 st. 3.** The whole claim turns on what 'najmanje 300' does.

* *Permission*: it lets an integrated programme in any field carry more than 300 ECTS points. Then a programme of 330
  outside the medical group is allowed by the canton and excluded by the state law (`conflict`).
* *Floor*: it says only what an integrated programme may not fall below. A programme of exactly 300 meets it and the
  state law together (`no_conflict_as_floor`), so there is no conflict. For this reading: st. 3 allows nothing in terms;
  st. 1 b) of the same article, word for word the state rule, sums the two cycles to 300 and is not displaced by a floor
  it satisfies; and 'najmanje' still has work to do, since st. 5 of the same article has a medical study of 360 points
  beside one of 300.

The text does not decide between them. The theorem `conflict` below holds only on the
permission reading.

**The norms.** Both address the institution that sets up a programme of the first and second cycle. The conduct is the
ECTS points of the two cycles together.

**Priority.** Different legal orders: *specialis* and *posterior* do not reach across them. Neither provision has a
clause giving way to the other. Okvirni zakon čl. 63 st. 1 binds the canton ("Zakoni Republike Srpske i kantonalni
zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona"), and st. 2 leaves to the cantons only
"pitanja … koja nisu regulirana ovim zakonom", which this one is not. Neither norm is settled: a genuine conflict.
Transitional rules (Okvirni zakon čl. 57 and 59, TK čl. 154 and 155) concern cases begun before the laws; the
witness is a present one.
-/

namespace BihLaw.Findings.Bih0667CrossCheck

open BihLaw

/-- A study covering the first and the second cycle at an institution in Tuzlanski kanton. -/
structure Situation where
  /-- "Integrisani studijski programi prvog i drugog ciklusa studija" -/
  integrated : Bool
  /-- "studij medicinske grupe nauka" -/
  medicalGroup : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The ECTS points of the first and second cycle together. -/
abbrev Conduct := Nat

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
    article }

/-- Okvirni zakon čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije." -/
def theologicalState : Exception Situation :=
  { source := okvirni "čl. 65", holds := fun s => s.theological = true }

/-- Zakon TK čl. 160 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole." -/
def theologicalCanton : Exception Situation :=
  { source := tk "čl. 160 st. 1", holds := fun s => s.theological = true }

theorem not_theological {n : Norm Situation Conduct} {e : Exception Situation} {s : Situation}
    (hn : n.exceptions = [e]) (hs : n.scope s) (he : ¬ e.holds s) : n.applies s := by
  refine ⟨hs, ?_⟩
  rw [hn]
  intro x hx
  cases List.mem_singleton.mp hx
  exact he

/-- Okvirni zakon čl. 5 st. 1 al. 2: the second cycle "u zbiru s prvim ciklusom nosi 300 ECTS bodova". The medical
group is exempt (st. 3); it is written here as a condition so that `not_theological` serves the one other exception. -/
def together300 : Norm Situation Conduct :=
  { source := okvirni "čl. 5 st. 1"
    enacted := 20070815
    scope := fun s => s.medicalGroup = false
    exceptions := [theologicalState]
    deontic := .duty fun _ c => c = 300 }

/-- Zakon TK čl. 121 st. 3, read as a permission: an integrated programme may carry any number of points from 300 up. -/
def atLeast300Allowed : Norm Situation Conduct :=
  { source := tk "čl. 121 st. 3"
    scope := fun s => s.integrated = true
    exceptions := [theologicalCanton]
    deontic := .permission fun _ c => 300 ≤ c }

/-- Zakon TK čl. 121 st. 3, read as a floor: an integrated programme must carry at least 300 points. -/
def atLeast300Floor : Norm Situation Conduct :=
  { atLeast300Allowed with deontic := .duty fun _ c => 300 ≤ c }

/-- An integrated programme outside the medical group. -/
def witness : Situation := { integrated := true, medicalGroup := false, theological := false }

theorem collide : Collide atLeast300Allowed together300 witness :=
  ⟨not_theological rfl rfl (by simp [theologicalCanton, witness]),
   not_theological rfl rfl (by simp [theologicalState, witness]),
   330, by simp, by simp⟩

theorem unsettled : ¬ Settled atLeast300Allowed together300 ∧ ¬ Settled together300 atLeast300Allowed :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- On the permission reading only: an integrated engineering programme of five and a half years with 330 ECTS points
satisfies čl. 121 st. 3 and exceeds the 300 of the state law. -/
theorem conflict : GenuineConflict atLeast300Allowed together300 :=
  ⟨witness, collide, unsettled⟩

/-- On the floor reading there is no conflict in any situation: a programme of exactly 300 points meets both. -/
theorem no_conflict_as_floor : ¬ GenuineConflict atLeast300Floor together300 := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h 300 ⟨Nat.le_refl 300, rfl⟩

end BihLaw.Findings.Bih0667CrossCheck
