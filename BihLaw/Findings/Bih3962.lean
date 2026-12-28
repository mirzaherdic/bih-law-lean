import BihLaw.Defects

/-!
# BIH-3962 (rejected): the ruling on a note of reserved priority must name the last day of a time limit that runs from its own delivery (Brčko Zakon o registru zemljišta čl. 72)

Decided in MH-2777. Z = Zakon o registru zemljišta i prava na zemljištu (11/01 …); P = Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine (28/18, 6/21), applied through Z čl. 90 st. 1.

* Z čl. 72: the note lapses after one year (a pledge) or 60 days (the other cases) 'od dana dostavljanja rješenja o upisu. U odluci kojom se udovoljava prijedlogu naznačiće se dan u kojem rok ističe.'
* Z čl. 119 st. 2: 'Rješenje o upisu dostavlja se nakon njegovog provođenja u zemljišnoj knjizi'; st. 3: rulings are delivered in person.

**The duty can be met: the day is written on the copy when it is handed over.** Grounds:
* Z čl. 71 st. 2: 'Odluka … izdaje se samo u jednom primjerku na kojem se potvrđuje da je zabilješka izvršena.' There is one copy, and the court writes on it after the ruling is made and carried out. Later entries go on it too (čl. 73 st. 1 'zabilježiće se na primjerku
  odluke', čl. 75 st. 2 'Na odluci će se zabilježiti brisanje');
* čl. 72 says that the day is to be named in the ruling, not that it is to be named when the ruling is made;
* P čl. 91 st. 1: delivery 'preko ovlaštenog službenog lica suda ili neposredno u sudu' is allowed beside the post. Whoever hands over the copy for the court knows the day and can count from it.

This is an inference: no article says who fills in the day, or when. `defect_if_named_when_made` is the strict reading, in which the day must stand in the text when the ruling is made.
-/

namespace BihLaw.Findings.Bih3962

open BihLaw

/-- A ruling that allows the note. Days are counted from any fixed day. -/
structure Ruling where
  /-- the days of the time limit: 60, or those of the year that runs (365 or 366) for a pledge -/
  limit : Nat
  /-- the day the note is carried out in the land book -/
  carriedOut : Nat
  /-- how many days later the delivery may still take place, as far as the court can know when it makes the ruling -/
  uncertainty : Nat
  deriving DecidableEq, Repr

/-- The days on which the delivery may fall: after the carrying out (čl. 119 st. 2). -/
def Ruling.mayBeDelivered (r : Ruling) (day : Nat) : Prop :=
  r.carriedOut ≤ day ∧ day ≤ r.carriedOut + r.uncertainty

/-- How the copy is delivered (P čl. 91 st. 1). -/
inductive Way where
  | post
  /-- by an authorised official of the court, or at the court -/
  | byTheCourt
  deriving DecidableEq, Repr

/-- What the court does: how it delivers, whether it writes the last day only on handing over, and which day it writes for each possible day of delivery. -/
structure Conduct where
  way : Way
  onHandingOver : Bool
  named : Nat → Nat

/-- What the court can do: write the day on handing over only if it hands over itself; and a day written earlier cannot depend on the delivery. -/
def Conduct.Feasible (c : Conduct) : Prop :=
  (c.onHandingOver = true → c.way = .byTheCourt) ∧ (c.onHandingOver = false → ∀ d e, c.named d = c.named e)

inductive Reading where
  /-- the day may be written on the copy up to its delivery -/
  | upToDelivery
  /-- the day must stand in the ruling when it is made -/
  | whenMade
  deriving DecidableEq, Repr

def Reading.admits : Reading → Conduct → Prop
  | .upToDelivery, _ => True
  | .whenMade, c => c.onHandingOver = false

/-- Čl. 72, last sentence (quoted above). Condition: a note of reserved priority is allowed (`Ruling`), with one of the two time limits. Complying: the named day is the last day of the limit, on whichever day the copy is delivered; a day right only by luck is not enough. -/
def nameLastDay (r : Reading) : Norm Ruling Conduct :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o registru zemljišta i prava na zemljištu",
                gazette := "Službeni glasnik Brčko distrikta BiH 11/01, 1/03, 14/03, 19/07, 2/08 (čl. 161–224 repealed by 2/12)", article := "čl. 72" }
    scope := fun s => s.limit = 60 ∨ s.limit = 365 ∨ s.limit = 366
    deontic := .duty fun s c => c.Feasible ∧ r.admits c ∧ ∀ d, s.mayBeDelivered d → c.named d = d + s.limit }

/-- In every case the court can comply: it hands the copy over itself and writes the day then. -/
theorem not_impossible : ¬ ImpossibleDuty (nameLastDay .upToDelivery) :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨⟨.byTheCourt, true, fun d => d + s.limit⟩, ⟨fun _ => rfl, fun h => Bool.noConfusion h⟩, trivial, fun _ _ => rfl⟩

/-- Control, the reading not taken: if the day must be named when the ruling is made and the delivery may still fall on two different days, no named day is right for both. -/
theorem defect_if_named_when_made : ImpossibleDuty (nameLastDay .whenMade) := by
  refine ⟨⟨60, 0, 1⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩
  rintro c ⟨⟨_, hf⟩, hw, h⟩
  have h0 := h 0 ⟨Nat.le_refl _, by decide⟩
  have h1 := h 1 ⟨by decide, by decide⟩
  have := hf hw 0 1
  omega

/-- Control: even in the strict reading the duty can be met where the day of delivery is certain, as with a party who is waiting at the court. -/
theorem meetable_if_day_certain (s : Ruling) (h : s.uncertainty = 0) :
    ∃ c : Conduct, c.Feasible ∧ Reading.whenMade.admits c ∧ ∀ d, s.mayBeDelivered d → c.named d = d + s.limit :=
  ⟨⟨.byTheCourt, false, fun _ => s.carriedOut + s.limit⟩, ⟨fun h => Bool.noConfusion h, fun _ _ _ => rfl⟩, rfl, by
    intro d hd
    have h1 := hd.1
    have h2 := hd.2
    show s.carriedOut + s.limit = d + s.limit
    omega⟩

end BihLaw.Findings.Bih3962
