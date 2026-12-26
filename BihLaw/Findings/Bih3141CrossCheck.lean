import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3141, cross-check (MH-2394)

Second formalization, written without reading `BihLaw.Findings.Bih3141` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2394 and the texts in
`corpus/rs/zakon-o-drzavljanstvu-republike-srpske/` (Službeni glasnik Republike Srpske 59/14) and
`corpus/state/zakon-o-drzavljanstvu-bosne-i-hercegovine/` (Službeni glasnik BiH 22/16, official consolidated text).

**The texts.**

* RS čl. 33 st. 1: "Sve odluke o sticanju, odnosno prestanku državljanstva Republike Srpske, osim odluka iz čl. 6, 7, 8, 9, 10,
  29, 30, 37, 38. i 39. ovog zakona, obavezno se dostavljaju Ministarstvu civilnih poslova Bosne i Hercegovine u roku od 21 dan
  od dana njihovog donošenja i te odluke stupaju na snagu 60 dana nakon dostavljanja Ministarstvu civilnih poslova Bosne i
  Hercegovine." St. 2: if the Ministry finds a decision contrary to the state law, the case goes back.
* State čl. 32 st. 2: "Odluka kompetentne vlasti entiteta stupa na snagu dva mjeseca nakon slanja Ministarstvu, ukoliko Ministarstvo
  ne odredi da nisu ispunjeni uslovi iz čl. 9., 10., 11., 12., 13., 14., 21. i 22. … Odluke donesene prema čl. 6., 7. i 8. stupaju na
  snagu nakon registracije od strane nadležnog organa."
* State čl. 31 st. 2: the entities' authorities decide under čl. 6 to 14, 21, 22 and 42.

**Readings.**

* Both sentences fix the one day on which the same decision enters into force. The conduct is the day from which it is treated as in force.
* The periods are counted alike: the day of sending or delivery is not counted, and a period in months ends on the day of the same
  number. Two months are 59 to 62 days, so they equal 60 days only for some dates (`same_day_possible`).
* 'Dostavljanje' may be the receipt by the Ministry or the dispatch to it. The main witness is sent and received on one day, so
  the theorem needs neither reading; `conflict_later_receipt` has a later receipt.
* State čl. 24 st. 1 (citizenship ends on delivery to the person) concerns only the end of citizenship. The main witness is a naturalisation.
-/

set_option maxRecDepth 20000

namespace BihLaw.Findings.Bih3141CrossCheck

open BihLaw

structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def leap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

def monthLength (y m : Nat) : Nat :=
  if m = 2 then (if leap y then 29 else 28)
  else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30
  else 31

def Date.next (d : Date) : Date :=
  if d.day < monthLength d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then { d with month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

/-- `n` days after `d`, `d` itself not counted. -/
def Date.addDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => (d.addDays n).next

/-- Two months after `d`: the day of the same number, or the last day of a shorter month. -/
def Date.addTwoMonths (d : Date) : Date :=
  let y := if d.month ≤ 10 then d.year else d.year + 1
  let m := if d.month ≤ 10 then d.month + 2 else d.month - 10
  { year := y, month := m, day := min d.day (monthLength y m) }

/-- The provision an RS decision rests on, with the state provision for the same case. -/
inductive Ground where
  /-- RS čl. 6 to 10; state čl. 6 to 8 -/
  | descentBirthAdoption
  /-- RS čl. 11; state čl. 9 -/
  | naturalisation
  /-- RS čl. 12; state čl. 10 -/
  | spouse
  /-- RS čl. 13; state čl. 13 -/
  | returnedEmigrant
  /-- RS čl. 15; state čl. 11 -/
  | childOfNaturalised
  /-- RS čl. 16; state čl. 12 -/
  | statelessOrRefugee
  /-- RS čl. 17; state čl. 15, decided by the Council of Ministers (čl. 31 st. 3) -/
  | specialInterest
  /-- RS čl. 28; state čl. 14 -/
  | reacquisition
  /-- RS čl. 20; state čl. 21 -/
  | release
  /-- RS čl. 22; state čl. 22 -/
  | releaseOfChild
  /-- RS čl. 23 to 26 and čl. 19 tač. g; state čl. 31 st. 1 -/
  | renunciationWithdrawalAgreement
  /-- RS čl. 29 and 30 -/
  | changeOrChoiceOfEntity
  /-- RS čl. 37 to 39; state čl. 42 -/
  | transitional
  deriving DecidableEq, Repr

/-- A decision of the RS authority, sent to the Ministry of Civil Affairs. -/
structure Situation where
  ground : Ground
  sent : Date
  delivered : Date
  /-- the Ministry found that the conditions of the state law are not met -/
  ministryObjected : Bool
  deriving DecidableEq, Repr

def rsSrc : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := "čl. 33 st. 1" }

def stateSrc : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 32 st. 2" }

/-- RS čl. 33 st. 1: every decision 'osim odluka iz čl. 6, 7, 8, 9, 10, 29, 30, 37, 38. i 39.' enters into force '60 dana nakon
dostavljanja'. Exception, st. 2: the Ministry finds it contrary to the state law and the case goes back. -/
def rs : Norm Situation Date :=
  { source := rsSrc
    scope := fun s => s.ground ≠ .descentBirthAdoption ∧ s.ground ≠ .changeOrChoiceOfEntity ∧ s.ground ≠ .transitional
    exceptions := [{ source := { rsSrc with article := "čl. 33 st. 2" }, holds := fun s => s.ministryObjected = true }]
    deontic := .duty fun s d => d = s.delivered.addDays 60 }

/-- State čl. 32 st. 2 with čl. 31 st. 2: a decision of the entity's authority under čl. 9 to 14, 21 or 22 enters into force 'dva
mjeseca nakon slanja Ministarstvu'. Exception: 'ukoliko Ministarstvo ne odredi da nisu ispunjeni uslovi'. -/
def state : Norm Situation Date :=
  { source := stateSrc
    scope := fun s => s.ground = .naturalisation ∨ s.ground = .spouse ∨ s.ground = .childOfNaturalised ∨
      s.ground = .statelessOrRefugee ∨ s.ground = .returnedEmigrant ∨ s.ground = .reacquisition ∨
      s.ground = .release ∨ s.ground = .releaseOfChild
    exceptions := [{ source := stateSrc, holds := fun s => s.ministryObjected = true }]
    deontic := .duty fun s d => d = s.sent.addTwoMonths }

/-- A naturalisation (RS čl. 11, state čl. 9) sent and received on 2 March 2026; the Ministry has not objected. -/
def witness : Situation :=
  { ground := .naturalisation, sent := ⟨2026, 3, 2⟩, delivered := ⟨2026, 3, 2⟩, ministryObjected := false }

theorem unsettled : ¬ Settled rs state ∧ ¬ Settled state rs :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem genuine_of_days_ne {s : Situation} (hr : rs.scope s) (hs : state.scope s) (ho : s.ministryObjected = false)
    (hne : s.delivered.addDays 60 ≠ s.sent.addTwoMonths) : GenuineConflictAt rs state s := by
  refine ⟨⟨⟨hr, ?_⟩, ⟨hs, ?_⟩, ?_⟩, unsettled.1, unsettled.2⟩
  · intro e he h
    simp only [rs, List.mem_singleton] at he
    subst he
    simp [ho] at h
  · intro e he h
    simp only [state, List.mem_singleton] at he
    subst he
    simp [ho] at h
  · intro c ⟨h1, h2⟩
    exact hne (h1.symm.trans h2)

/-- The RS authority naturalises a foreigner and sends the decision on 2 March 2026; the Ministry receives it the same day and does
not object. RS čl. 33 st. 1 puts it in force on 1 May (60 days), state čl. 32 st. 2 on 2 May (two months). Both articles govern the
decision: it is none of those RS čl. 33 st. 1 leaves out, and it is one of the entity's decisions under state čl. 9. -/
theorem conflict : GenuineConflict rs state :=
  ⟨witness, genuine_of_days_ne (by simp [rs, witness]) (by simp [state, witness]) rfl (by decide)⟩

theorem witness_days : witness.delivered.addDays 60 = ⟨2026, 5, 1⟩ ∧ witness.sent.addTwoMonths = ⟨2026, 5, 2⟩ := by decide

/-- A release (RS čl. 20, state čl. 21) received three days after it was sent. -/
theorem conflict_later_receipt : GenuineConflictAt rs state
    { ground := .release, sent := ⟨2026, 3, 2⟩, delivered := ⟨2026, 3, 5⟩, ministryObjected := false } :=
  genuine_of_days_ne (by simp [rs]) (by simp [state]) rfl (by decide)

/-- Control: for some dates the two periods end on one day (1 January to 1 March of a leap year). -/
theorem same_day_possible : (⟨2028, 1, 1⟩ : Date).addDays 60 = (⟨2028, 1, 1⟩ : Date).addTwoMonths := by decide

/-- Control: nothing collides once the Ministry has objected. -/
theorem no_conflict_if_objected {s : Situation} (h : s.ministryObjected = true) : ¬ GenuineConflictAt rs state s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h⟩)

end BihLaw.Findings.Bih3141CrossCheck
