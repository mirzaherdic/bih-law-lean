import BihLaw.Defeasible

/-!
# BIH-4167 (rejected): an adult of 22 tried for an offence committed at 15: an educational measure may be imposed (Brčko law on children in criminal proceedings čl. 69 st. 1) vs no trial allowed (čl. 68)

Decided in MH-3667: no genuine conflict. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 44/11).

* Čl. 68: 'Punoljetnom licu koje je navršilo 21 godinu života ne može se suditi za krivično djelo koje je učinilo kao mlađi maloljetnik.'
* Čl. 69 st. 1: 'Punoljetnom licu koje je krivično djelo učinilo kao maloljetnik, a u vrijeme suđenja nije navršilo 23 godine života, može se izreći odgovarajuća vaspitna mjera (posebna obaveza, mjera pojačanog nadzora nadležnog organa starateljstva i zavodska mjera upućivanja u vaspitno-popravni dom), a iz razloga predviđenih članom 50 ovog zakona i kazna maloljetničkog zatvora.'
* Čl. 10 st. 2: 'Odredbe ovog zakona primjenjuju se i na punoljetna lica kada im se sudi za krivična djela koja su učinila kao maloljetnici, a ispunjeni su uslovi koje predviđa ovaj zakon, …'

**The reading taken.** Čl. 69 lays down which sanction may be imposed on an adult at a trial ('u vrijeme suđenja'); čl. 68 lays down when there may be none. Čl. 10 st. 2 applies the law, čl. 69
with it, to adults only 'kada im se sudi' and where the conditions the law lays down are met, and čl. 68 is one of these conditions. So it is written here as an exception of čl. 69 st. 1, sourced to
čl. 10 st. 2 with čl. 68 (`not_genuine`). Čl. 69 st. 1 keeps the older minors tried before 23 and the younger ones tried before 21 (`art69_keeps_its_field`). Čl. 191 st. 3 points the same way: for a trial before
the age of 23 it names only whoever acted 'kao stariji maloljetnik'. An inference: čl. 69 has no 'osim' for čl. 68.

**The reading not taken.** The two articles side by side, čl. 69 st. 1 as a power of its own: then the conditions cross and the conflict is genuine (`conflict_side_by_side`).
-/

namespace BihLaw.Findings.Bih4167

/-- An adult who committed an offence as a minor. -/
structure Adult where
  /-- completed years at the time of the offence -/
  ageAtOffence : Nat
  /-- completed years at the time of the trial -/
  ageAtTrial : Nat
  /-- the grounds of čl. 50 for juvenile imprisonment (criminally responsible, more than five years prescribed, grave consequences and a high degree of responsibility) -/
  art50Grounds : Bool
  deriving Repr

inductive Outcome where
  | notTried
  | educationalMeasure
  | juvenilePrison
  deriving Repr, DecidableEq

/-- Čl. 3 st. 1: fourteen, not yet sixteen, at the time of the offence. -/
def YoungerMinor (age : Nat) : Prop := 14 ≤ age ∧ age < 16

/-- Čl. 2 st. 3: 'navršilo 14 godina, a nije navršilo 18 godina života' at the time of the offence. -/
def Minor (age : Nat) : Prop := 14 ≤ age ∧ age < 18

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- Čl. 68 (quoted above): no trial. -/
def art68 : Norm Adult Outcome :=
  { source := src "čl. 68"
    scope := fun a => YoungerMinor a.ageAtOffence ∧ 21 ≤ a.ageAtTrial
    deontic := .duty fun _ o => o = .notTried }

/-- Čl. 69 st. 1 by its own words alone; juvenile imprisonment only for older minors (čl. 50). -/
def art69Alone : Norm Adult Outcome :=
  { source := src "čl. 69 st. 1"
    scope := fun a => Minor a.ageAtOffence ∧ 18 ≤ a.ageAtTrial ∧ a.ageAtTrial < 23
    deontic := .permission fun a o =>
      o = .educationalMeasure ∨ (16 ≤ a.ageAtOffence ∧ a.art50Grounds = true ∧ o = .juvenilePrison) }

/-- Čl. 69 st. 1 applied as čl. 10 st. 2 says: only where the law allows the trial, which čl. 68 excludes. -/
def art69 : Norm Adult Outcome :=
  { art69Alone with
    exceptions := [{ source := src "čl. 10 st. 2, čl. 68"
                     holds := fun a => YoungerMinor a.ageAtOffence ∧ 21 ≤ a.ageAtTrial }] }

theorem not_genuine : ¬ GenuineConflict art69 art68 :=
  fun ⟨_, ⟨h69, h68, _⟩, _⟩ => h69.2 _ (List.Mem.head _) h68.1

/-- Older minors tried before 23, and younger minors tried before 21, stay under čl. 69 st. 1. -/
theorem art69_keeps_its_field (a : Adult) (h : art69Alone.scope a)
    (hk : 16 ≤ a.ageAtOffence ∨ a.ageAtTrial < 21) : art69.applies a := by
  refine ⟨h, fun e he hx => ?_⟩
  cases he with
  | head =>
    cases hk with
    | inl h16 => exact Nat.not_le_of_lt hx.1.2 h16
    | inr h21 => exact Nat.not_le_of_lt h21 hx.2
  | tail _ h' => cases h'

/-! ## Controls -/

/-- A person who has turned 22 is brought to trial for an offence committed at 15. -/
def witness : Adult := { ageAtOffence := 15, ageAtTrial := 22, art50Grounds := false }

theorem conflict_side_by_side : GenuineConflict art69Alone art68 :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, by decide⟩,
      .educationalMeasure, Or.inl rfl, fun h => by cases h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with ageAtOffence := 17 }) ⟨⟨by decide, by decide⟩, by decide, by decide⟩
        (fun h => absurd h.1.2 (by decide)))
      (not_moreSpecific_of (t := { witness with ageAtTrial := 24 }) ⟨⟨by decide, by decide⟩, by decide⟩
        (fun h => absurd h.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih4167
