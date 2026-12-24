import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0705, cross-check (MH-1114)

Second formalization, written without reading `BihLaw.Findings.Bih0705` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the later amendments applied, up to 19/26).

**State law.** čl. 33 st. 1: "asistent na period od četiri godine bez mogućnosti reizbora; viši asistent na period od pet
godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa"; st. 3: at a college, the assistant
likewise. St. 4: the contract is made "na određeno vrijeme, i to na period na koji je izabran", a new one only with
those elected again to the same or a higher title. čl. 65: not for theological institutions.

**Cantonal law.** čl. 78 st. 1 tač. a, b and st. 3 tač. a repeat these periods. čl. 92 st. 2: "Izuzetno, za vrijeme
trajanja proglašenja stanja prirodne nesreće ili stanja epidemije ili pandemije ili ratnog stanja, asistent i viši
asistent mogu produžiti izborni period, a najduže 36 mjeseci od dana isteka izbornog perioda, o čemu konačnu odluku
donosi senat visokoškoske ustanove." čl. 154 st. 1: not for theological institutions.

**The collision.** The senate's extension, during a proclaimed emergency, of an election period that has run out.

**Readings.**

* An extension is not a re-election: the canton prolongs the same period without a competition. The state law fixes the
  period (four or five years) and ties the contract to it; more time comes only through an election to the same or a
  higher title (st. 4), which the assistant cannot have in the same title and the senior assistant only with a
  third-cycle degree.
* The state law has no exception for emergencies, neither in čl. 33 nor in its final provisions.
* Cantonal čl. 92 st. 1 (periods of leave or public office are not counted) is another case and is left out: the period
  here has run its full length.
* The senate's decision is the conduct judged, so it is not a condition.

**Priority.** Two legal orders. State čl. 63 st. 1 has the cantonal laws brought into line with the state law; st. 2
leaves to them only "pitanja … koja nisu regulirana ovim zakonom". Cantonal čl. 155 applies the state law to "pitanja
koja nisu bliže uređena ovim zakonom", so it does not give way on a question it regulates itself. No reconciling rule
applies.
-/

namespace BihLaw.Findings.Bih0705CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

inductive Title where
  | assistant
  | seniorAssistant
  deriving Repr, DecidableEq

/-- State čl. 33 st. 1, 3: the election period in months. -/
def Title.months : Title → Nat
  | .assistant => 48
  | .seniorAssistant => 60

/-- The states whose proclamation cantonal čl. 92 st. 2 names. -/
inductive Emergency where
  | naturalDisaster
  | epidemic
  | pandemic
  | war
  deriving Repr, DecidableEq

/-- An assistant or senior assistant whose election period runs out, not elected to a higher title. -/
structure Member where
  title : Title
  /-- the institution is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  /-- has obtained a third-cycle degree -/
  thirdCycleDegree : Bool
  /-- the state proclaimed and still in force, if any -/
  proclaimed : Option Emergency
  deriving Repr, DecidableEq

/-- What the senate decides at the end of the period. -/
structure Decision where
  /-- length of the one election period, and of the contract tied to it, in months -/
  periodMonths : Nat
  /-- a new election to the same title -/
  reelected : Bool
  deriving Repr, DecidableEq

/-- čl. 33 st. 1, 4 (with st. 3, čl. 65): the period, and with it the contract, is that of the title; re-election only for
a senior assistant with a third-cycle degree. -/
def statePeriod : Norm Member Decision :=
  { source := stateSrc "čl. 33 st. 1, 4",
    scope := fun _ => True,
    exceptions := [{ source := stateSrc "čl. 65", holds := fun s => s.theological = true }],
    deontic := .duty fun s d => d.periodMonths = s.title.months ∧
      (d.reelected = true → s.title = .seniorAssistant ∧ s.thirdCycleDegree = true) }

/-- čl. 92 st. 2: while one of the named states is proclaimed, the period may be extended, by at most 36 months from its
end. Exception: čl. 154 st. 1. -/
def cantonExtension : Norm Member Decision :=
  { source := cantonSrc "čl. 92 st. 2",
    scope := fun s => s.inCanton = true ∧ s.proclaimed.isSome = true,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .permission fun s d => s.title.months < d.periodMonths ∧ d.periodMonths ≤ s.title.months + 36 ∧
      d.reelected = false }

/-- Every assistant and senior assistant in the canton while an emergency is proclaimed, with or without a third-cycle
degree. -/
theorem collide_of (s : Member) (hc : s.inCanton = true) (ht : s.theological = false)
    (hp : s.proclaimed.isSome = true) : Collide statePeriod cantonExtension s := by
  refine ⟨⟨trivial, ?_⟩, ⟨⟨hc, hp⟩, ?_⟩, ⟨s.title.months + 36, false⟩, ⟨?_, Nat.le_refl _, rfl⟩, fun h => ?_⟩
  · intro e he
    cases List.mem_singleton.1 he
    show ¬ s.theological = true
    simp [ht]
  · intro e he
    cases List.mem_singleton.1 he
    show ¬ s.theological = true
    simp [ht]
  · show s.title.months < s.title.months + 36
    omega
  · have h1 : s.title.months + 36 = s.title.months := h.1
    omega

theorem unsettled : ¬ Settled statePeriod cantonExtension ∧ ¬ Settled cantonExtension statePeriod :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- An assistant in the canton whose four years run out during a proclaimed epidemic. -/
def witness : Member :=
  { title := .assistant, inCanton := true, theological := false, thirdCycleDegree := false,
    proclaimed := some .epidemic }

/-- An assistant's four years end during a proclaimed epidemic: čl. 92 st. 2 of the cantonal law allows the senate to
extend the period by up to 36 months, čl. 33 st. 1 and 4 of the state law end it, and the contract, after four years. -/
theorem conflict : GenuineConflict statePeriod cantonExtension :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled⟩

/-- The same for a senior assistant without a third-cycle degree. -/
theorem senior_collides : Collide statePeriod cantonExtension { witness with title := .seniorAssistant } :=
  collide_of _ rfl rfl rfl

end BihLaw.Findings.Bih0705CrossCheck
