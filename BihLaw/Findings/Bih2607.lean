import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2607: overtime at night, on a Sunday or on a state holiday: only the overtime allowance of 25% (overtime decision čl. 6 st. 1) vs 30% and 35% (pay law čl. 36 st. 1 tač. c, d)

Formalized in MH-3885.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), čl. 36:
* st. 1: 'U slučaju prekovremenog rada, rada u neradne dane, noćnog ili rada u dane državnih praznika zaposleni … ima pravo na naknadu osnovne plaće, srazmjerno
  vremenu trajanja tog rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25% b) rad u neradne dane 25% c) noćni rad 30% d) rad nedjeljom i rad u dane
  državnih praznika 35%'.
* st. 2 ties item a) to the labour law and the police law; st. 3 leaves to a bylaw 'Obračun i isplata naknade'; st. 4: professional soldiers have their own rule.

Odluka o načinu i postupku ostvarivanja prava na naknadu za prekovremeni rad … (4/09; "decision"):
* čl. 2 st. 2: for overtime 'pripada pravo na naknadu osnovne plate uvećane za 25% …, koja se u pravilu ostvaruje preraspodjelom radnog vremena', 1,25 free hours for an
  hour; st. 3: exceptionally in money, also 'uvećanom za 25%'.
* čl. 6 st. 1: 'Ukoliko zaposleni obavlja poslove duže od radnog vremena (prekovremeni rad) i ostvaruje pravo na naknadu u skladu sa članom 2. ove Odluke, isključuje se
  pravo zaposlenom na naknade za noćni rad, rad u neradne dane, rad nedjeljom i rad u dane državnih praznika.'
* čl. 7 st. 2: the allowances 'ne odnosi se na izabrane i imenovane dužnosnike i rukovodioce institucija'; st. 1: nor on professional soldiers.

**Overlap in the law.** The law does not say whether the percentages are added when one hour falls under two items. The norm asks only what both answers share: for every
item the hour falls under, at least that item's rate. So it does not decide between the sum and the highest rate.

**Readings not taken, each proved as a control.** (1) One item is enough, whichever it is (`no_collision_if_one_item_is_enough`): the law lists the items without
'ili' between the rates and gives the right 'u slučaju … noćnog … rada', with no case left out. (2) St. 3 lets the bylaw settle the overlap
(`no_collision_if_bylaw_settles_overlap`): it names calculation and payment, not which rights there are. Both are inferences.
The decision itself keeps the highest rate for shift work (čl. 6 st. 2), so it does not treat the lowest as the only possible answer.

**Free time or money** is no part of the collision: 1,25 free hours count here as 125 % of the basic pay for the hour (that question is BIH-2606).
-/

namespace BihLaw.Findings.Bih2607

open BihLaw

/-- The groups of persons the two acts tell apart. Police officers are employees here: their law čl. 84 st. 2 sends to the PL for allowances. -/
inductive Status where
  | employee
  /-- elected or appointed officials and heads of institutions (decision čl. 7 st. 2) -/
  | officialOrHead
  | professionalSoldier
  /-- judges, prosecutors and the expert staff whose pay a special law regulates (PL čl. 1) -/
  | judicial
  deriving Repr, DecidableEq

/-- Hours of work in an institution of BiH, all of the same kind. -/
structure Work where
  status : Status
  hours : Nat
  /-- beyond the full working time, in the cases of the labour law čl. 21 or the police law čl. 97, 98, so that decision čl. 2 gives an allowance -/
  overtime : Bool
  /-- between 22 and 6 o'clock -/
  night : Bool
  /-- on a Sunday or a state holiday -/
  sundayOrHoliday : Bool
  /-- on a religious holiday for which the employee has paid leave (decision čl. 3 st. 1) -/
  nonWorkingDay : Bool
  deriving Repr

/-- The items of PL čl. 36 st. 1. -/
inductive Item where
  | a | b | c | d
  deriving Repr, DecidableEq

/-- The hours fall under the item. -/
def Item.covers : Item → Work → Prop
  | .a, w => w.overtime = true
  | .b, w => w.nonWorkingDay = true
  | .c, w => w.night = true
  | .d, w => w.sundayOrHoliday = true

/-- Basic pay for an hour with the item's increase, in per cent of the basic pay for an hour. -/
def Item.rate : Item → Nat
  | .a => 125
  | .b => 125
  | .c => 130
  | .d => 135

/-- PL čl. 36 st. 1 (quoted above). The conduct is what is given for the hours, in per cent of the basic pay for one hour. Conditions: a person in an employment relation in
an institution of BiH (čl. 2 tač. d), except those of čl. 1 and čl. 36 st. 4; the work falls under some item. -/
def law : Norm Work Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 36 st. 1" }
    enacted := 20080701
    scope := fun w => w.status ≠ .professionalSoldier ∧ w.status ≠ .judicial ∧ ∃ i : Item, i.covers w
    deontic := .duty fun w paid => ∀ i : Item, i.covers w → i.rate * w.hours ≤ paid }

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za prekovremeni rad, rad u neradne dane, noćni rad i rad u dane državnih praznika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/09", article }

/-- Decision čl. 6 st. 1 with čl. 2 st. 2, 3 (quoted above): the overtime allowance and no other. Condition: overtime for which čl. 2 gives an allowance.
Čl. 7 takes out soldiers and officials; judges and prosecutors are not under the PL the decision carries out. -/
def decision : Norm Work Nat :=
  { source := decisionSource "čl. 6 st. 1"
    enacted := 20090121
    scope := fun w => w.status ≠ .judicial ∧ w.overtime = true
    exceptions := [{ source := decisionSource "čl. 7 st. 1, 2", holds := fun w => w.status = .professionalSoldier ∨ w.status = .officialOrHead }]
    deontic := .duty fun w paid => paid = 125 * w.hours }

/-- All overtime of an employee at night, on a Sunday or on a state holiday is a case of the collision. -/
theorem collide_of_rule (w : Work) (hs : w.status = .employee) (ho : w.overtime = true) (hh : 0 < w.hours)
    (hk : w.night = true ∨ w.sundayOrHoliday = true) : Collide decision law w := by
  refine ⟨⟨⟨by rw [hs]; decide, ho⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨by rw [hs]; decide, by rw [hs]; decide, .a, ho⟩, ?_⟩
  · intro e he h
    rw [List.mem_singleton.1 he] at h
    have h' : w.status = .professionalSoldier ∨ w.status = .officialOrHead := h
    rw [hs] at h'
    cases h' <;> contradiction
  · intro paid ⟨h1, h2⟩
    have h1' : paid = 125 * w.hours := h1
    cases hk with
    | inl hn =>
      have := h2 .c hn
      have h3 : 130 * w.hours ≤ paid := this
      omega
    | inr hd =>
      have := h2 .d hd
      have h3 : 135 * w.hours ≤ paid := this
      omega

/-- An employee of a ministry who has done the day's full hours is kept at work on a weekday from 22 to 2 o'clock to finish an urgent task. -/
def witness : Work := { status := .employee, hours := 4, overtime := true, night := true, sundayOrHoliday := false, nonWorkingDay := false }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The four hours are overtime and night work. The decision gives the overtime allowance, 125 % of the basic pay for the hours, and excludes the one for night work; the law
gives at least 130 % for night work. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness rfl rfl (by decide) (Or.inl rfl), unsettled⟩

/-- The case of the title with the largest difference: six hours of overtime on a Sunday, 125 % against 135 %. -/
theorem collide_on_sunday :
    Collide decision law { status := .employee, hours := 6, overtime := true, night := false, sundayOrHoliday := true, nonWorkingDay := false } :=
  collide_of_rule _ rfl rfl (by decide) (Or.inr rfl)

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness rfl rfl (by decide) (Or.inl rfl)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Overtime that is neither night, Sunday nor holiday work: 125 % honours both, also on a religious holiday (if the law's percentages are not added). -/
theorem no_collision_otherwise (w : Work) (hn : w.night = false) (hd : w.sundayOrHoliday = false) : ¬ Collide decision law w := by
  intro hc
  apply hc.2.2 (125 * w.hours)
  refine ⟨rfl, ?_⟩
  intro i hi
  cases i with
  | a => exact Nat.le_refl _
  | b => exact Nat.le_refl _
  | c => have h : w.night = true := hi; rw [hn] at h; contradiction
  | d => have h : w.sundayOrHoliday = true := hi; rw [hd] at h; contradiction

/-- Reading not taken: where several items meet, the rate of any one of them is enough. -/
def lawOneItem : Norm Work Nat :=
  { law with deontic := .duty fun w paid => ∃ i : Item, i.covers w ∧ i.rate * w.hours ≤ paid }

theorem no_collision_if_one_item_is_enough (w : Work) : ¬ Collide decision lawOneItem w := by
  intro hc
  exact hc.2.2 (125 * w.hours) ⟨rfl, .a, hc.1.1.2, Nat.le_refl _⟩

/-- Reading not taken: PL čl. 36 st. 3 leaves to the bylaw which allowance is due when overtime falls under another item too. -/
def lawDelegated : Norm Work Nat :=
  { law with exceptions := [{ source := { law.source with article := "čl. 36 st. 3" }, holds := fun w => w.overtime = true }] }

theorem no_collision_if_bylaw_settles_overlap (w : Work) : ¬ Collide decision lawDelegated w :=
  fun h => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h.1.1.2⟩ h

end BihLaw.Findings.Bih2607
