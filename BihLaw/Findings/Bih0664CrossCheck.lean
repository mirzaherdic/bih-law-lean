import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0664, cross-check (MH-1104)

Second formalization, written without reading `BihLaw.Findings.Bih0664` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1104 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09) and
`corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/` (21/21 consolidated, with 5/22, 11/22, 16/22, 5/25, 14/25
applied by the project).

**The texts.**

* Okvirni zakon čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od
  četiri godine bez mogućnosti reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo
  ako postigne stepen trećeg ciklusa; …"; st. 4: the contract is "na period na koji je izabran" and a new one follows
  only for a person "koji je izabran u isto ili više akademsko zvanje".
* Zakon TK čl. 74 st. 1 a), b): the same periods; st. 5: "Ako nije stekao uslove za izbor u više zvanje asistentu će se,
  na njegov zahtjev, period na koji je izabran produžiti za dvije godine."; st. 6: "… višem asistentu će se, na njegov
  zahtjev, period na koji je izabran produžiti za pet godina."

**Reading.** St. 5 and 6 do not re-elect: they lengthen "period na koji je izabran" itself, the quantity čl. 33 st. 1
fixes. The state law has no extension; it closes the only other way of staying in the title (no re-election for the
assistant, re-election of the senior assistant "isključivo" with a third-cycle degree). An extension is therefore not a
matter it leaves open (čl. 63 st. 2). The suspension of periods during maternity leave, long illness and the like (TK
čl. 91, 92) is another matter; the witnesses had none. St. 5 also reaches the assistant at a high school (state čl. 33
st. 3, the same four years); the model keeps to the university, the case of the articles cited.

**The norms.** Both bind the institution that elects and employs. The conduct is the length, in months, of the period
for which one election holds the person in the title.

**Priority.** Different legal orders: *specialis* and *posterior* do not reach across them. Neither provision has a
clause giving way to the other. Okvirni zakon čl. 63 st. 1 binds the canton ("Zakoni Republike Srpske i kantonalni
zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona"), and st. 2 leaves to the cantons only
"pitanja … koja nisu regulirana ovim zakonom", which this one is not. Neither norm is settled: a genuine conflict.
Transitional rules (Okvirni zakon čl. 57 and 59, TK čl. 154 and 155) concern cases begun before the laws; the
witness is a present one.
-/

namespace BihLaw.Findings.Bih0664CrossCheck

open BihLaw

inductive Title where
  | asistent
  | visiAsistent
  | other
  deriving DecidableEq, Repr

/-- One election to a title at a university in Tuzlanski kanton. -/
structure Situation where
  /-- the title is held at a university ("na univerzitetu") -/
  university : Bool
  title : Title
  /-- by the end of the period the person met the conditions for the higher title ("stekao uslove za izbor u više
  zvanje") -/
  meetsHigherTitle : Bool
  /-- "na njegov zahtjev" -/
  requested : Bool
  /-- the person holds a third-cycle degree -/
  thirdCycleDegree : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The length in months of the period for which the election holds. -/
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

/-- Okvirni zakon čl. 33 st. 1 al. 1: "asistent na period od četiri godine bez mogućnosti reizbora". -/
def assistantFourYears : Norm Situation Conduct :=
  { source := okvirni "čl. 33 st. 1"
    enacted := 20070815
    scope := fun s => s.university = true ∧ s.title = .asistent
    exceptions := [theologicalState]
    deontic := .duty fun _ c => c = 4 * 12 }

/-- Zakon TK čl. 74 st. 5: "Ako nije stekao uslove za izbor u više zvanje asistentu će se, na njegov zahtjev, period na
koji je izabran produžiti za dvije godine." With st. 1 a) (four years) the period is six years. -/
def assistantExtended : Norm Situation Conduct :=
  { source := tk "čl. 74 st. 5"
    scope := fun s => s.university = true ∧ s.title = .asistent ∧ s.meetsHigherTitle = false ∧ s.requested = true
    exceptions := [theologicalCanton]
    deontic := .duty fun _ c => c = 4 * 12 + 2 * 12 }

/-- Okvirni zakon čl. 33 st. 1 al. 2: "viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako
postigne stepen trećeg ciklusa". A re-election would open a new period; one election holds for five years. -/
def seniorFiveYears : Norm Situation Conduct :=
  { source := okvirni "čl. 33 st. 1"
    enacted := 20070815
    scope := fun s => s.university = true ∧ s.title = .visiAsistent
    exceptions := [theologicalState]
    deontic := .duty fun _ c => c = 5 * 12 }

/-- Zakon TK čl. 74 st. 6: "… višem asistentu će se, na njegov zahtjev, period na koji je izabran produžiti za pet
godina." With st. 1 b) (five years) the period is ten years. -/
def seniorExtended : Norm Situation Conduct :=
  { source := tk "čl. 74 st. 6"
    scope := fun s => s.university = true ∧ s.title = .visiAsistent ∧ s.meetsHigherTitle = false ∧ s.requested = true
    exceptions := [theologicalCanton]
    deontic := .duty fun _ c => c = 5 * 12 + 5 * 12 }

/-- An assistant without a second-cycle degree at the end of the four years, who asked for the extension. -/
def witness : Situation :=
  { university := true, title := .asistent, meetsHigherTitle := false, requested := true
    thirdCycleDegree := false, theological := false }

/-- A senior assistant without a doctorate at the end of the five years, who asked for the extension. -/
def seniorWitness : Situation := { witness with title := .visiAsistent }

theorem clash_of_ne {a b : Nat} (h : a ≠ b) (s : Situation) :
    Deontic.Clash (S := Situation) (C := Conduct) (.duty fun _ c => c = a) (.duty fun _ c => c = b) s :=
  fun _ hc => h (hc.1.symm.trans hc.2)

theorem collide : Collide assistantFourYears assistantExtended witness :=
  ⟨not_theological rfl ⟨rfl, rfl⟩ (by simp [theologicalState, witness]),
   not_theological rfl ⟨rfl, rfl, rfl, rfl⟩ (by simp [theologicalCanton, witness]),
   clash_of_ne (by decide) witness⟩

theorem senior_collide : Collide seniorFiveYears seniorExtended seniorWitness :=
  ⟨not_theological rfl ⟨rfl, rfl⟩ (by simp [theologicalState, witness, seniorWitness]),
   not_theological rfl ⟨rfl, rfl, rfl, rfl⟩ (by simp [theologicalCanton, witness, seniorWitness]),
   clash_of_ne (by decide) seniorWitness⟩

theorem unsettled : ¬ Settled assistantFourYears assistantExtended ∧ ¬ Settled assistantExtended assistantFourYears :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a university assistant at the end of the four years has not met the conditions for senior assistant and
asks for the extension. The state law holds the election to four years, without re-election; the canton obliges the
university to make it six. -/
theorem conflict : GenuineConflict assistantFourYears assistantExtended :=
  ⟨witness, collide, unsettled⟩

/-- A senior assistant without a doctorate asks for the extension: five years under the state law, ten under the
canton's. -/
theorem conflict_senior : GenuineConflict seniorFiveYears seniorExtended :=
  ⟨seniorWitness, senior_collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without a request the period is not extended. -/
theorem no_collide_without_request :
    ¬ Collide assistantFourYears assistantExtended { witness with requested := false } :=
  fun h => absurd h.2.1.1.2.2.2 (by decide)

end BihLaw.Findings.Bih0664CrossCheck
