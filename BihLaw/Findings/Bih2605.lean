import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2605: travel allowance at exactly 80 km for someone who travels daily: a daily amount for each arrival (transport decision čl. 3 st. 1 tač. a) vs a weekly amount, at most 4,5 a month (tač. b)

Formalized in MH-3885. The boundary shape of BIH-0075 ('do' beside 'jednaka ili veća od') and BIH-1663 ('do 15' beside 'najmanje 15'), both certified, and of BIH-2432.

Odluka o visini, načinu i postupku ostvarivanja prava na naknadu za prijevoz na posao i prijevoz s posla u institucijama Bosne i Hercegovine (Službeni glasnik BiH 72/17, 61/22, 41/26):
* čl. 3 st. 1 tač. a: 'zaposlenom čije je mjesto rada udaljeno do 80 kilometara od mjesta prebivališta: dnevne naknade za stvarni broj dolazaka na posao i odlazaka sa posla, pod
  uslovom da dnevno putuje na relaciji mjesto rada- mjesto prebivališta.'
* tač. b: 'zaposlenom iz tačke a) ovog stava koji ne putuje dnevno …, kao i zaposlenom čije je mjesto rada udaljeno od mjesta prebivališta 80 i više kilometara: sedmične naknade za
  svaku radnu sedmicu u kojoj je zaposleni ostvario minimalno jedan dolazak na posao i odlazak sa posla. Broj sedmičnih naknada na mjesečnom nivou ne može biti veći od 4,5.'
* tač. c: 'izuzetno od tačke b)', staff in shifts that need no daily arrival get daily amounts.
* st. 3: at most 460,00 KM a month. Čl. 5 st. 1, 2: the distance is a whole number of kilometres, rounded.
* čl. 7: nothing for those with organised transport or an official car they use for it.
* Tables 1 and 2 (41/26, 54/26): 30,79 KM for 80 km, a day's and a week's amount alike.

**'Do 80 kilometara' is read as including 80**, the ordinary meaning of 'do' with a number and the project's reading. The decision does not say otherwise, and has no second 'do' with
a number to compare. Against it speaks the neighbour '80 i više': read as below 80 the two items never meet (`apart_if_exclusive`). The finding rests on this reading.
Since distances are rounded, 80 stands for every distance from 79,5 to under 80,5 km.
-/

namespace BihLaw.Findings.Bih2605

open BihLaw

/-- An employee of an institution of BiH in one month. -/
structure Month where
  /-- from the workplace to the residence, in whole kilometres (čl. 5) -/
  km : Nat
  /-- 'dnevno putuje' -/
  daily : Bool
  /-- works in shifts that need no daily arrival (tač. c) -/
  shifts : Bool
  /-- organised transport, or an official car used for the journey (čl. 7) -/
  otherwiseCarried : Bool
  /-- arrivals at work, not more than the month's working days (st. 2) -/
  arrivals : Nat
  /-- working weeks with at least one arrival -/
  weeks : Nat
  /-- amount of Table 1 for the distance, in fening -/
  dayAmount : Nat
  /-- amount of Table 2 for the distance, in fening -/
  weekAmount : Nat
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o visini, načinu i postupku ostvarivanja prava na naknadu za prijevoz na posao i prijevoz s posla u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 72/17, 61/22, 41/26", article }

/-- Čl. 7 st. 1, 2. -/
def carried : Exception Month := { source := source "čl. 7", holds := fun m => m.otherwiseCarried = true }

/-- Tač. c, 'izuzetno od tačke b)'. -/
def shiftWork : Exception Month := { source := source "čl. 3 st. 1 tač. c", holds := fun m => m.shifts = true }

/-- The month's allowance by item a), in half fening so that half a weekly amount stays whole: a daily amount for each arrival, at most 460 KM (st. 3). -/
def byDay (m : Month) : Nat := min (2 * (m.dayAmount * m.arrivals)) 92000

/-- By item b), in half fening: a weekly amount for each week, at most 4,5, and at most 460 KM. -/
def byWeek (m : Month) : Nat := min (m.weekAmount * min (2 * m.weeks) 9) 92000

/-- Čl. 3 st. 1 tač. a (quoted above). Conditions: 'do 80 kilometara', read inclusive; daily travel. The conduct is the month's allowance in half fening. -/
def itemA : Norm Month Nat :=
  { source := source "čl. 3 st. 1 tač. a"
    enacted := 20170824
    scope := fun m => m.km ≤ 80 ∧ m.daily = true
    exceptions := [carried]
    deontic := .duty fun m paid => paid = byDay m }

/-- Čl. 3 st. 1 tač. b (quoted above). Conditions: an employee of item a) who does not travel daily, or '80 i više kilometara', travelling daily or not. -/
def itemB : Norm Month Nat :=
  { source := source "čl. 3 st. 1 tač. b"
    enacted := 20170824
    scope := fun m => (m.km ≤ 80 ∧ m.daily = false) ∨ 80 ≤ m.km
    exceptions := [carried, shiftWork]
    deontic := .duty fun m paid => paid = byWeek m }

/-- An employee with ordinary hours who lives `km` from work, travels daily and came on 20 days in five working weeks. The amounts are those for 80 km. -/
def commuter (km : Nat) : Month :=
  { km, daily := true, shifts := false, otherwiseCarried := false, arrivals := 20, weeks := 5, dayAmount := 3079, weekAmount := 3079 }

/-- Item a) gives 20 daily amounts, cut to 460,00 KM; item b) 4,5 weekly amounts, 138,555 KM. -/
theorem amounts : byDay (commuter 80) = 92000 ∧ byWeek (commuter 80) = 27711 := by decide

theorem collide : Collide itemA itemB (commuter 80) := by
  refine ⟨⟨⟨by decide, rfl⟩, ?_⟩, ⟨Or.inr (by decide), ?_⟩, ?_⟩
  · intro e he h
    rw [List.mem_singleton.1 he] at h
    have h' : false = true := h
    contradiction
  · intro e he h
    rcases List.mem_cons.1 he with rfl | he
    · have h' : false = true := h
      contradiction
    · rw [List.mem_singleton.1 he] at h
      have h' : false = true := h
      contradiction
  · intro paid ⟨h1, h2⟩
    have h1' : paid = byDay (commuter 80) := h1
    have h2' : paid = byWeek (commuter 80) := h2
    rw [amounts.1] at h1'
    rw [amounts.2] at h2'
    omega

/-- At 10 km only item a) governs, at 100 km only item b): neither is narrower. -/
theorem incomparable : ¬ MoreSpecific itemA itemB ∧ ¬ MoreSpecific itemB itemA :=
  ⟨not_moreSpecific_of (t := commuter 10) ⟨(by decide : 10 ≤ 80), rfl⟩
      (by
        intro h
        cases h with
        | inl h => exact absurd (show true = false from h.2) (by decide)
        | inr h => exact absurd (show 80 ≤ 10 from h) (by decide)),
    not_moreSpecific_of (t := commuter 100) (Or.inr (by decide : 80 ≤ 100)) (fun h => absurd (show 100 ≤ 80 from h.1) (by decide))⟩

/-- An employee lives 80 km from work, travels every day and came on 20 days: 460,00 KM by item a), 138,56 KM by item b), and one monthly allowance is paid. One act, neither item
narrower, no clause between them (that of item c is for shift work only). -/
theorem conflict : GenuineConflict itemA itemB :=
  ⟨commuter 80, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The collision is at exactly 80 km and nowhere else, and only for those who travel daily. -/
theorem only_at_eighty (m : Month) (h : Collide itemA itemB m) : m.km = 80 ∧ m.daily = true := by
  have ha : m.km ≤ 80 ∧ m.daily = true := h.1.1
  have hb : (m.km ≤ 80 ∧ m.daily = false) ∨ 80 ≤ m.km := h.2.1.1
  refine ⟨?_, ha.2⟩
  cases hb with
  | inl hb => rw [ha.2] at hb; exact absurd hb.2 (by decide)
  | inr hb => omega

/-- Staff in shifts get daily amounts by item c); item b) does not govern them. -/
theorem no_collision_in_shifts (m : Month) (h : m.shifts = true) : ¬ Collide itemA itemB m :=
  not_collide_of_defeated_right ⟨shiftWork, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

/-- Reading not taken: 'do 80 kilometara' as below 80, in item a) and in the group item b) takes from it. -/
def itemABelow : Norm Month Nat := { itemA with scope := fun m => m.km < 80 ∧ m.daily = true }

def itemBBelow : Norm Month Nat := { itemB with scope := fun m => (m.km < 80 ∧ m.daily = false) ∨ 80 ≤ m.km }

theorem apart_if_exclusive (m : Month) : ¬ Collide itemABelow itemBBelow m := by
  intro h
  have ha : m.km < 80 ∧ m.daily = true := h.1.1
  have hb : (m.km < 80 ∧ m.daily = false) ∨ 80 ≤ m.km := h.2.1.1
  cases hb with
  | inl hb => rw [ha.2] at hb; exact absurd hb.2 (by decide)
  | inr hb => omega

end BihLaw.Findings.Bih2605
