import BihLaw.Defeasible

/-!
# BIH-4476, cross-check (MH-3973)

Second formalization, made from the claim and the articles alone. From which day an unemployed
mother in Zapadnohercegovački kanton has the monthly support, when she asks for it within 60 days of
the birth but in a later month.
-/

namespace BihLaw.Findings.Bih4476CrossCheck

/-- A request. Days are numbered from a fixed day on. -/
structure Request where
  citizen : Bool
  residentInFederation : Bool
  residentInCanton : Bool
  /-- the canton's condition of residence (čl. 30 st. 4 to 6) is met -/
  cantonResidenceMet : Bool
  employed : Bool
  /-- čl. 18 of the Federation's law: the records show no employment -/
  recordShowsUnemployed : Bool
  /-- the day of the birth -/
  birth : Nat
  /-- the day of the request -/
  request : Nat
  /-- its day of the month: 1 to 31 -/
  dayOfMonth : Nat

/-- The first day of the month in which the request is made. -/
def Request.monthStart (s : Request) : Nat := s.request + 1 - s.dayOfMonth

def cantonLaw : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25"
    article := "čl. 30 st. 2" }

def familyLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24"
    article := "čl. 20 st. 1" }

/-- The request comes within 60 days of the birth: čl. 20 st. 2 of the Federation's law ('u roku od
60 dana od dana porođaja') and čl. 30 st. 3 of the canton's ('u roku od 60 dana od dana poroda'). -/
def inTime (s : Request) : Prop := s.birth ≤ s.request ∧ s.request ≤ s.birth + 60

/-- Čl. 30 st. 2: 'Pravo na isplatu novčane potpore iz stavka (1) … teče od prvoga u tekućem mjesecu
u kojem je podnesen zahtjev.' Conditions: a mother not in employment (st. 1), the request in time
(st. 3), the residence of st. 4 to 6, citizen and resident of the canton (čl. 4 st. 1).
Conduct: the day from which she is given the support; nothing is due for days before the birth (`max`, corrected
after the comparison with the first module). -/
def fromMonthOfRequest : Norm Request Nat :=
  { source := cantonLaw
    scope := fun s => s.citizen = true ∧ s.residentInCanton = true ∧ s.cantonResidenceMet = true ∧
      s.employed = false ∧ inTime s
    deontic := .duty fun s day => day = max s.monthStart s.birth }

/-- Čl. 20 st. 1: 'Korisniku prava … koji ispunjava uslove iz člana 18. … pravo na novčanu pomoć će se
priznati od dana rođenja djeteta.' St. 3 has the first day of the month of the request only for a
request 'po isteku roka od 60 dana', so within 60 days st. 1 stands alone. Čl. 9 st. 1, 17 st. 1:
citizen, residence in the Federation, not in employment. -/
def fromBirth : Norm Request Nat :=
  { source := familyLaw
    scope := fun s => s.citizen = true ∧ s.residentInFederation = true ∧ s.employed = false ∧
      s.recordShowsUnemployed = true ∧ inTime s
    deontic := .duty fun s day => day = s.birth }

/-- Day 1 is 1 March. The child is born on 10 March (day 10), the request made on 20 April
(day 51), 41 days later. -/
def witness : Request :=
  { citizen := true, residentInFederation := true, residentInCanton := true
    cantonResidenceMet := true, employed := false, recordShowsUnemployed := true
    birth := 10, request := 51, dayOfMonth := 20 }

/-- The Federation's law gives her the support from 10 March, the canton's from 1 April. -/
theorem conflict : GenuineConflict fromMonthOfRequest fromBirth := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide, by decide⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide, by decide⟩
  · intro c ⟨h, h'⟩
    have h1 : c = 32 := h
    have h2 : c = 10 := h'
    omega
  · exact unsettled_of_order_ne
      (by simp [fromMonthOfRequest, fromBirth, cantonLaw, familyLaw]) id id

/-- A request in the month of the birth gives the same first day under both laws. -/
theorem same_day_in_month_of_birth (s : Request) (h : s.monthStart ≤ s.birth) :
    max s.monthStart s.birth = s.birth := Nat.max_eq_right h

/-- The mother loses days exactly when the month of the request begins after the birth. -/
theorem later_iff (s : Request) (h : inTime s) :
    s.birth < s.monthStart ↔ s.birth + s.dayOfMonth ≤ s.request := by
  have := h.1
  unfold Request.monthStart
  omega

/-! ## Controls: readings not taken -/

/-- If čl. 30 st. 2 spoke only of the day of payment ('pravo na isplatu') and čl. 20 st. 1 only of
the recognition ('priznati'), both could be kept. -/
structure TwoDays where
  recognised : Nat
  paidFrom : Nat

/-- Not taken: a monthly support is recognised in order to be paid, čl. 20 is headed 'Isplata
prava', and neither law separates the two days. -/
theorem compatible_if_payment_apart (s : Request) :
    ∃ c : TwoDays, c.recognised = s.birth ∧ c.paidFrom = s.monthStart := ⟨⟨_, _⟩, rfl, rfl⟩

/-- The same if the canton's support were a further right beside the federal one (čl. 10 st. 3). -/
theorem compatible_if_separate (s : Request) :
    ∃ federal cantonal : Nat, federal = s.birth ∧ cantonal = s.monthStart := ⟨_, _, rfl, rfl⟩

end BihLaw.Findings.Bih4476CrossCheck
