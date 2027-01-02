import BihLaw.Defeasible

/-!
# BIH-2606, second formalization (MH-3979)

Written from the claim and the articles alone. The state pay law gives an employee who works overtime a right to the basic pay for that time,
increased by 25% (čl. 36 st. 1 tač. a). The Council of Ministers' decision has that right met, as a rule, by 1,25 free hours for each hour and lets
money be paid only exceptionally (čl. 2 st. 2, 3).

What the result rests on:

* **The law's 'naknada osnovne plaće' is money.** It is a share of the basic pay, increased by a percentage; čl. 36 st. 3 speaks of its 'obračun i
  isplata'; the same words for night, Sunday and holiday work are paid in money by the decision itself (čl. 3 to 5). Where a law means free hours
  too, it says so: 'pravo na naknadu u novcu ili slobodnim satima' (law on police officers čl. 97 st. 5). If free hours counted as the
  compensation, they would keep both (`no_collision_if_free_hours_count`). An inference.
* **The Council may set the manner, not replace the right**: čl. 30 st. 2 'način i postupak ostvarivanja prava', čl. 36 st. 3 'obračun i isplata'.
* **Čl. 36 st. 2** applies item a) 'u skladu s odgovarajućim odredbama' of the labour law and the law on police officers. Their rules on overtime
  (labour law čl. 21, police law čl. 98) say when it may be ordered and for how long, not that free hours replace pay. Police officers under čl. 97
  st. 5 are left out of the model's common ground.
* **'U pravilu … ostvaruje' means in place of money**: st. 3 allows money only 'izuzetno'. If both could be given, nothing would collide
  (`no_collision_if_both_may_be_given`).
* **The exception of st. 3** needs both a post that often demands much overtime and free hours that cannot be arranged in a reasonable time. The model
  takes it wider than the article: any delay beyond the next working days counts. The witness is outside it on both counts, so the open words 'u
  razumnom roku' and 'češće' decide nothing.
* The collective agreement 14/25 čl. 28 repeats the decision's rule (st. 1, 2); it is no clause of either norm and is not used.
-/

namespace BihLaw.Findings.Bih2606CrossCheck

/-- One employee's overtime of one occasion. -/
structure Situation where
  /-- Employed in an institution financed from the budget of the institutions of BiH (law čl. 1, 2 tač. a, d). -/
  budgetEmployee : Bool
  /-- Staff of judicial institutions whose pay a special law regulates (law čl. 1). -/
  judicialSpecialLaw : Bool
  /-- A professional member of the armed forces (law čl. 36 st. 4; decision čl. 7 st. 1). -/
  military : Bool
  /-- An elected or appointed official or the head of an institution (decision čl. 7 st. 2). -/
  officialOrHead : Bool
  /-- A police officer in the special conditions of the law on police officers čl. 97 (compensation in money or free hours). -/
  policeSpecialConditions : Bool
  /-- Lawful overtime: beyond full working time, in the cases of the labour law čl. 21 or the police law čl. 98. -/
  lawfulOvertime : Bool
  /-- Whole hours of effective overtime. -/
  hours : Nat
  /-- The basic pay for one hour, in fening. -/
  hourlyBasicPay : Nat
  /-- The nature of the post often demands much overtime (decision čl. 2 st. 3). -/
  postOftenNeedsOvertime : Bool
  /-- The free hours can be taken in the next working days. -/
  freeHoursAvailableAtOnce : Bool
  deriving Repr, DecidableEq

/-- What the employee is given for the overtime. Quarters of an hour and hundredths of a fening keep the amounts whole. -/
structure Conduct where
  freeQuarterHours : Nat
  /-- Money paid, in hundredths of a fening. -/
  paid : Nat
  deriving Repr, DecidableEq

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

def overtimeDecision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o načinu i postupku ostvarivanja prava na naknadu za prekovremeni rad, rad u neradne dane, noćni rad i rad u dane državnih praznika u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/09", article }

/-- Basic pay for the hours worked, increased by 25%. -/
def due (s : Situation) : Nat := 125 * s.hours * s.hourlyBasicPay

/-- Čl. 2 st. 3: "Izuzetno, ukoliko priroda posla na radnom mjestu zaposlenog češće zahtijeva obimniji prekovremeni rad, te se u razumnom roku ne mogu
stvoriti uslovi za korištenje slobodnih sati …, zaposlenom se može isplatiti novčana naknada". Taken wider than written (see above). -/
def moneyExceptionally : Exception Situation :=
  { source := overtimeDecision "čl. 2 st. 3"
    holds := fun s => s.postOftenNeedsOvertime = true ∧ s.freeHoursAvailableAtOnce = false }

/-- Čl. 7 st. 1, 2: the rights of čl. 2 to 5 do not extend to professional soldiers, "izabrane i imenovane dužnosnike i rukovodioce institucija". -/
def exempt : Exception Situation :=
  { source := overtimeDecision "čl. 7", holds := fun s => s.military = true ∨ s.officialOrHead = true }

/-- Čl. 2 st. 2: "Zaposlenom koji obavlja poslove duže od radnog vremena (prekovremeni rad) pripada pravo na naknadu osnovne plate uvećane za 25%
razmjerno efektivnom vremenu trajanja tog rada, koja se u pravilu ostvaruje preraspodjelom radnog vremena i to da za svaki efektivni sat
prekovremenog rada zaposlenom pripada pravo na 1,25 slobodnih sati." Five quarters of an hour for an hour, and no money. -/
def freeHours : Norm Situation Conduct :=
  { source := overtimeDecision "čl. 2 st. 2"
    scope := fun s =>
      s.budgetEmployee = true ∧ s.judicialSpecialLaw = false ∧ s.lawfulOvertime = true ∧ s.policeSpecialConditions = false
    exceptions := [moneyExceptionally, exempt]
    deontic := .duty fun s c => c.freeQuarterHours = 5 * s.hours ∧ c.paid = 0 }

/-- Čl. 36 st. 4: "Za profesionalna vojna lica primjenjuje se član 62. stav (3) Zakona o službi u Oružanim snagama Bosne i Hercegovine." -/
def soldiers : Exception Situation :=
  { source := payLaw "čl. 36 st. 4", holds := fun s => s.military = true }

/-- Čl. 36 st. 1: "U slučaju prekovremenog rada … zaposleni u institucijama Bosne i Hercegovine ima pravo na naknadu osnovne plaće, srazmjerno vremenu
trajanja tog rada, uvećanom za procenat kako slijedi: a) prekovremeni rad 25%". St. 3: "Obračun i isplata naknade …". The institution pays at least
that; for work also at night or on a holiday the other items may add to it. -/
def paidOvertime : Norm Situation Conduct :=
  { source := payLaw "čl. 36 st. 1 tač. a", enacted := 20080701
    scope := fun s =>
      s.budgetEmployee = true ∧ s.judicialSpecialLaw = false ∧ s.lawfulOvertime = true ∧ s.policeSpecialConditions = false
    exceptions := [soldiers]
    deontic := .duty fun s c => due s ≤ c.paid }

theorem unsettled : ¬ Settled freeHours paidOvertime ∧ ¬ Settled paidOvertime freeHours :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem freeHours_applies {s : Situation} (h : freeHours.scope s) (he : s.freeHoursAvailableAtOnce = true) (hm : s.military = false)
    (ho : s.officialOrHead = false) : freeHours.applies s := by
  refine ⟨h, ?_⟩
  intro e hmem hs
  simp only [freeHours, List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with rfl | rfl
  · simp [moneyExceptionally, he] at hs
  · simp [exempt, hm, ho] at hs

theorem paidOvertime_applies {s : Situation} (h : paidOvertime.scope s) (hm : s.military = false) : paidOvertime.applies s := by
  refine ⟨h, ?_⟩
  intro e hmem hs
  simp only [paidOvertime, List.mem_cons, List.not_mem_nil, or_false] at hmem
  subst hmem
  simp [soldiers, hm] at hs

/-- A civil servant in an office post who seldom works overtime stays four hours longer once, by day on a working day, because the work suddenly
piled up; the free hours can be taken the same week. Basic pay 10,00 KM an hour. -/
def witness : Situation :=
  { budgetEmployee := true, judicialSpecialLaw := false, military := false, officialOrHead := false, policeSpecialConditions := false
    lawfulOvertime := true, hours := 4, hourlyBasicPay := 1000, postOftenNeedsOvertime := false, freeHoursAvailableAtOnce := true }

/-- The decision gives five free hours and no money, since no exception of st. 3 is met; the law gives the pay for four hours increased by 25%,
50,00 KM. Both speak of the overtime of an employee of an institution. -/
theorem conflict : GenuineConflict freeHours paidOvertime := by
  refine ⟨witness, ⟨freeHours_applies ⟨rfl, rfl, rfl, rfl⟩ rfl rfl rfl, paidOvertime_applies ⟨rfl, rfl, rfl, rfl⟩ rfl, ?_⟩, unsettled⟩
  rintro c ⟨⟨_, h0⟩, h1⟩
  have h1' : due witness ≤ c.paid := h1
  rw [h0] at h1'
  exact absurd h1' (by decide)

/-- Control: free hours of the same value count as the law's compensation (an hour off is an hour paid without work). -/
def freeHoursCount : Norm Situation Conduct :=
  { paidOvertime with
    deontic := .duty fun s c => due s ≤ c.paid + 25 * c.freeQuarterHours * s.hourlyBasicPay }

theorem no_collision_if_free_hours_count (s : Situation) : ¬ Collide freeHours freeHoursCount s := by
  rintro ⟨_, _, h⟩
  refine h ⟨5 * s.hours, 0⟩ ⟨⟨rfl, rfl⟩, ?_⟩
  show 125 * s.hours * s.hourlyBasicPay ≤ 0 + 25 * (5 * s.hours) * s.hourlyBasicPay
  rw [Nat.zero_add, ← Nat.mul_assoc]
  exact Nat.le_refl _

/-- Control: the decision's free hours given beside the money. -/
def freeHoursBesideMoney : Norm Situation Conduct :=
  { freeHours with deontic := .duty fun s c => c.freeQuarterHours = 5 * s.hours }

theorem no_collision_if_both_may_be_given (s : Situation) : ¬ Collide freeHoursBesideMoney paidOvertime s :=
  fun ⟨_, _, h⟩ => h ⟨5 * s.hours, due s⟩ ⟨rfl, Nat.le_refl _⟩

end BihLaw.Findings.Bih2606CrossCheck
