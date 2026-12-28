import BihLaw.Defeasible

/-!
# BIH-2886, cross-check (MH-2744)

The ban on the activity for misdemeanours of weapons dealers in Županija Zapadnohercegovačka: "obvezno se izriče" (Zakon
o oružju i streljivu čl. 80 st. 4, 81 st. 4; čl. 79 st. 3 "izriče se"), against FBiH Zakon o prekršajima čl. 32 st. 3
and 4, under which the court may impose it.

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih2886CrossCheck

open BihLaw

/-- Who is found liable. -/
inductive Offender where
  | craftsman
  | company
  deriving DecidableEq

/-- The misdemeanours whose articles order the ban. -/
inductive Point where
  /-- Čl. 79 st. 1: acquires, holds or sells weapons, ammunition or powder contrary to čl. 72. -/
  | p79
  /-- Čl. 80 st. 1 tač. a: category B weapons without a valid document, or to someone without one. -/
  | p80a
  /-- Čl. 81 st. 1 tač. a to d: ammunition, lending, sales reports, components. -/
  | p81
  /-- Any other misdemeanour of the act (čl. 82 to 84): no ban. -/
  | other
  deriving DecidableEq

/-- A ruling on a misdemeanour under the weapons law. -/
structure Ruling where
  /-- A court rules, not an authority by misdemeanour order (FBiH čl. 29 st. 3). -/
  court : Bool
  liable : Bool
  offender : Offender
  point : Point
  /-- Has the approval for trade in weapons and ammunition (čl. 70). -/
  trader : Bool
  /-- "uz novčanu kaznu": a fine is imposed, no reprimand or suspended sentence (FBiH čl. 25, 27). -/
  fined : Bool
  /-- Committed while performing the activity (FBiH čl. 32 st. 3). -/
  inActivity : Bool
  /-- The court has found ("ako sud utvrdi") that further work in the activity could lead to new misdemeanours. This is
  what the ruling says, not whether the danger exists. -/
  dangerFound : Bool

/-- The ban on the activity in the ruling, in months; `none`: no ban. -/
abbrev Ban := Option Nat

/-- The order to impose the ban, for a company or craftsman with the approval for the arms trade (čl. 70, 73 st. 1):

* čl. 80 st. 4: "Za prekršaje iz stavka (1) točka a) ovog članka pravnoj osobi i obrtniku iz članka 70. ovog Zakona
  obvezno se izriče sigurnosna mjera zabrane obavljanja djelatnosti";
* čl. 81 st. 4: the same for čl. 81 st. 1 and "obrtniku iz članka 73. stavak (1)";
* čl. 79 st. 3: "Za prekršaje iz stavka (1) ovoga članka uz novčanu kaznu izriče se sigurnosna mjera zabrane obavljanja
  djelatnosti".

The act gives no length, so any ban meets it; the length then comes from FBiH čl. 32 and is no part of the conflict. -/
def canton : Norm Ruling Ban where
  source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
              gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21",
              article := "čl. 80 st. 4; čl. 81 st. 4; čl. 79 st. 3" }
  enacted := 20170418
  scope := fun s => s.liable = true ∧ s.fined = true ∧ s.trader = true ∧ s.point ≠ .other
  deontic := .duty fun _ c => c.isSome = true

/-- FBiH Zakon o prekršajima čl. 32.

* St. 3: "Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj
  vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv,
  djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti", for three months to one year.
* St. 4: "Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se
  ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja."

So the court may always leave the ban out. A craftsman (obrtnik) is a natural person. The responsible person of a
company (st. 1 and 2) is left out of the model. `overrides`: čl. 113 st. 2, "U slučaju da su drugi zakoni u Federaciji u
suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon"; čl. 12 st. 2 binds the canton to the measures of this law "i
u granicama koje određuje ovaj zakon". Across legal orders the clause says which norm to apply and settles nothing. -/
def federal : Norm Ruling Ban where
  source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
              gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 3 i 4" }
  enacted := 20140814
  scope := fun s => s.court = true ∧ s.liable = true ∧ (s.offender = .craftsman → s.inActivity = true)
  overrides := fun src => src.rank = .law ∧ src.jurisdiction ≠ .state
  deontic := .permission fun s c => c = none ∨ ∃ m, c = some m ∧
    match s.offender with
    | .craftsman => s.dangerFound = true ∧ 3 ≤ m ∧ m ≤ 12
    | .company => m ≤ 6

/-- A craftsman with an arms shop sold a category B hunting rifle to a customer whose permit had expired (čl. 73 st. 1,
čl. 80 st. 1 tač. a). The court fines them and finds no danger of new misdemeanours. -/
def witness : Ruling :=
  { court := true, liable := true, offender := .craftsman, point := .p80a, trader := true, fined := true,
    inActivity := true, dangerFound := false }

/-- The same misdemeanour of a company. -/
def witnessCompany : Ruling := { witness with offender := .company }

theorem unsettled : ¬ Settled federal canton ∧ ¬ Settled canton federal :=
  unsettled_of_order_ne (by simp [federal, canton]) (fun h => h) (fun h => h)

/-- In the witness case the federal law lets the court fine the craftsman and leave the ban out (it may not even impose
it, without the finding on danger); the cantonal law orders the ban. -/
theorem conflict : GenuineConflict federal canton :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [federal, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [canton, witness]), none, Or.inl rfl, by simp [canton]⟩, unsettled⟩

/-- The same for a company, under st. 4. -/
theorem conflict_company : GenuineConflict federal canton :=
  ⟨witnessCompany, ⟨Norm.applies_of_no_exceptions rfl (by simp [federal, witness, witnessCompany]),
    Norm.applies_of_no_exceptions rfl (by simp [canton, witness, witnessCompany]), none, Or.inl rfl,
    by simp [canton]⟩, unsettled⟩

/-- Čl. 32 st. 3 as a limit of the power: no ban on a natural person without the finding on danger. -/
def federalLimit : Norm Ruling Ban :=
  { federal with
    scope := fun s => federal.scope s ∧ s.offender = .craftsman
    deontic := .duty fun s c => c = none ∨ (s.dangerFound = true ∧ ∃ m, c = some m ∧ 3 ≤ m ∧ m ≤ 12) }

/-- For the craftsman the two are contrary duties: no ruling honours both. -/
theorem conflict_as_limit : GenuineConflict federalLimit canton := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [federalLimit, federal, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [canton, witness]), ?_⟩,
    unsettled_of_order_ne (by simp [federalLimit, federal, canton]) (fun h => h) (fun h => h)⟩
  intro c h
  obtain ⟨h1, h2⟩ := h
  cases h1 with
  | inl h1 => subst h1; simp [canton] at h2
  | inr h1 => exact absurd h1.1 (by simp [witness])

/-- Reading not taken: 'može' only gives the power, and another law may say when it must be used. Then the federal law
does not itself allow the court to leave the ban out. -/
def federalPowerOnly : Norm Ruling Ban :=
  { federal with
    deontic := .permission fun s c => c.isSome = true ∧
      match s.offender with
      | .craftsman => s.dangerFound = true
      | .company => True }

/-- Control: on that reading the permission collides with nothing, for a company or where danger was found. The limit on
a natural person (`conflict_as_limit`) collides on this reading too. -/
theorem no_conflict_if_power_only : ¬ GenuineConflict federalPowerOnly canton := by
  intro ⟨s, hg, _⟩
  obtain ⟨c, hp, hn⟩ := hg.2.2
  exact hn (by have := hp.1; simp [canton, this])

end BihLaw.Findings.Bih2886CrossCheck
