import BihLaw.Defeasible

/-!
# BIH-2605, cross-check (MH-3980): travel allowance at exactly 80 km

Čl. 3 st. 1 tač. a and tač. b of the Council of Ministers' decision on travel to work (72/17, 61/22, 41/26).
Written without opening the first formalization.
-/

namespace BihLaw.Findings.Bih2605CrossCheck

open BihLaw

/-- One employee's month. -/
structure Month where
  /-- 'Zaposleni u instituciji Bosne i Hercegovine' -/
  employee : Bool
  /-- the distance from the place of work to the place of residence 'u kilometrima (km), cijelim brojem' (čl. 5
  st. 1), rounded by čl. 5 st. 2: 79,5 to 80,4 km are all 80 -/
  km : Nat
  /-- 'dnevno putuje na relaciji mjesto rada-mjesto prebivališta' -/
  travelsDaily : Bool
  /-- 'rad organizovan u smjenama na način da … nije potreban svakodnevni dolazak na posao' (tač. c) -/
  shiftsWithoutDailyArrival : Bool
  /-- the institution organised the transport (čl. 7 st. 1) -/
  transportOrganised : Bool
  /-- comes by an official car he has a right to (čl. 7 st. 2) -/
  officialCar : Bool
  /-- arrivals at work and departures in the month -/
  arrivals : Nat
  /-- working days of the month at 40 hours a week, the limit on the arrivals counted (čl. 3 st. 2) -/
  workingDays : Nat
  /-- working weeks with at least one arrival and departure -/
  weeks : Nat
  /-- the amounts of Tabela 1 and 2 for the distance, in fening (čl. 4) -/
  dailyAmount : Nat
  weeklyAmount : Nat

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini, načinu i postupku ostvarivanja prava na naknadu za prijevoz na posao i prijevoz s posla u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 72/17, 61/22, 41/26"
    article := article }

/-- Čl. 3 st. 3: 'Visina mjesečne naknade … ne može biti veća od 460,00 KM.' -/
def capped (x : Nat) : Nat := min x 46000

/-- 'dnevne naknade za stvarni broj dolazaka na posao i odlazaka sa posla', not more than the working days (st. 2) -/
def byDay (m : Month) : Nat := capped (min m.arrivals m.workingDays * m.dailyAmount)

/-- 'sedmične naknade za svaku radnu sedmicu u kojoj je zaposleni ostvario minimalno jedan dolazak'; 'Broj
sedmičnih naknada na mjesečnom nivou ne može biti veći od 4,5' (counted in halves) -/
def byWeek (m : Month) : Nat := capped (min (2 * m.weeks) 9 * m.weeklyAmount / 2)

/-- Čl. 7: no right where the institution organised the transport (st. 1) or an official car is used (st. 2). -/
def noRight : List (Exception Month) :=
  [{ source := src "čl. 7 st. 1", holds := fun m => m.transportOrganised = true },
   { source := src "čl. 7 st. 2", holds := fun m => m.officialCar = true }]

/-- Tač. a: 'zaposlenom čije je mjesto rada udaljeno do 80 kilometara od mjesta prebivališta: dnevne naknade za
stvarni broj dolazaka na posao i odlazaka sa posla, pod uslovom da dnevno putuje na relaciji mjesto rada- mjesto
prebivališta.' 'Do 80' is read with its end, the usual sense of 'do' before a count; the text does not say. -/
def daily : Norm Month Nat :=
  { source := src "čl. 3 st. 1 tač. a"
    scope := fun m => m.employee = true ∧ m.km ≤ 80 ∧ m.travelsDaily = true
    exceptions := noRight
    deontic := .duty fun m paid => paid = byDay m }

/-- Tač. b: 'zaposlenom iz tačke a) ovog stava koji ne putuje dnevno …, kao i zaposlenom čije je mjesto rada
udaljeno od mjesta prebivališta 80 i više kilometara: sedmične naknade …'. The second group has no condition on
how often one travels. Tač. c is an exception ('izuzetno od tačke b)'). -/
def weekly : Norm Month Nat :=
  { source := src "čl. 3 st. 1 tač. b"
    scope := fun m => m.employee = true ∧ ((m.km ≤ 80 ∧ m.travelsDaily = false) ∨ 80 ≤ m.km)
    exceptions := { source := src "čl. 3 st. 1 tač. c"
                    holds := fun m => m.shiftsWithoutDailyArrival = true } :: noRight
    deontic := .duty fun m paid => paid = byWeek m }

/-- At 80 km, 20 arrivals in a month of four working weeks. Both tables give 30,79 KM for 80 km, as read on the
gazette's pages (corpus note of the act); `collide_for_any_amount` shows that the figure does not matter. -/
def witnessAt (amount : Nat) : Month :=
  { employee := true, km := 80, travelsDaily := true, shiftsWithoutDailyArrival := false
    transportOrganised := false, officialCar := false, arrivals := 20, workingDays := 20, weeks := 4
    dailyAmount := amount, weeklyAmount := amount }

/-- Whatever the tables give for 80 km, as long as it is something and four weeks stay under the monthly limit. -/
theorem collide_for_any_amount {x : Nat} (h0 : 0 < x) (h1 : x < 11500) :
    Collide daily weekly (witnessAt x) := by
  refine ⟨⟨⟨rfl, Nat.le_refl _, rfl⟩, ?_⟩, ⟨⟨rfl, Or.inr (Nat.le_refl _)⟩, ?_⟩, ?_⟩
  · intro e hm
    simp [daily, noRight] at hm
    rcases hm with hm | hm <;> subst hm <;> simp [witnessAt]
  · intro e hm
    simp [weekly, noRight] at hm
    rcases hm with hm | hm | hm <;> subst hm <;> simp [witnessAt]
  · intro c ⟨ha, hb⟩
    have ha' : c = min (20 * x) 46000 := ha
    have hb' : c = min (8 * x / 2) 46000 := hb
    omega

/-- The conditions cross: 50 km daily falls under tač. a alone, 100 km under tač. b alone. -/
theorem unsettled : ¬ Settled daily weekly ∧ ¬ Settled weekly daily := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := { witnessAt 1 with km := 50 }) (by simp [daily, witnessAt])
      (by simp [weekly, witnessAt])
  · exact not_moreSpecific_of (t := { witnessAt 1 with km := 100 }) (by simp [weekly, witnessAt])
      (by simp [daily, witnessAt])

/-- **Conflict.** An employee who lives exactly 80 km from work and travels every day is at 'do 80 kilometara' and
at '80 i više kilometara'. Tač. a gives twenty daily amounts (up to the limit of 460 KM), tač. b four weekly ones
(123,16 KM). -/
theorem conflict : GenuineConflict daily weekly :=
  ⟨witnessAt 3079, collide_for_any_amount (by decide) (by decide), unsettled⟩

/-! ## Controls -/

/-- 'Do 80' read without its end ('manje od 80'): nobody who travels daily falls under both. In favour of it, tač. b
names those of tač. a and those at '80 i više' as two groups. -/
theorem no_collision_if_eighty_left_out (m : Month) :
    ¬ Collide { daily with scope := fun m => m.employee = true ∧ m.km < 80 ∧ m.travelsDaily = true } weekly m := by
  intro ⟨⟨⟨_, h1, h2⟩, _⟩, ⟨⟨_, h3⟩, _⟩, _⟩
  rcases h3 with ⟨_, h⟩ | h
  · rw [h2] at h; cases h
  · omega

/-- At every other distance the two rules do not meet. -/
theorem no_collision_elsewhere {m : Month} (h : m.km ≠ 80) : ¬ Collide daily weekly m := by
  intro ⟨⟨⟨_, h1, h2⟩, _⟩, ⟨⟨_, h3⟩, _⟩, _⟩
  rcases h3 with ⟨_, h3⟩ | h3
  · rw [h2] at h3; cases h3
  · omega

end BihLaw.Findings.Bih2605CrossCheck
