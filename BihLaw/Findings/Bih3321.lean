import BihLaw.Findings.Bih3339

/-!
# BIH-3321: election rally notified 24 hours before (Izborni zakon BiH čl. 7.1b) vs notice five days before (USK Zakon o slobodi mirnog okupljanja čl. 13 st. 1)

Formalized in MH-2379. The state norm, the situation and conduct types and the general theorems are those of BIH-3339 (`BihLaw/Findings/Bih3339.lean`), where
the reading of the 24 hours as the whole condition is given with its reasons.

**The cantonal law**: Zakon o slobodi mirnog okupljanja, Službeni glasnik Unsko-sanskog kantona 4/24, in force 20. 2. 2024 (čl. 35).
* čl. 2 a): '„mirno okupljanje“ je namjerno i privremeno okupljanje lica na javnom mjestu na području Kantona radi nenasilnog izražavanja mišljenja i
  prenošenja zajedničkih poruka i stavova pod uslovima propisanim ovim Zakonom'; b): '„javno mjesto“ je prostor koji je u vidnom i slušnom kontaktu s ciljanim
  predmetom okupljanja'.
* čl. 13 st. 1: 'Organizator mirnog okupljanja dostavlja nadležnom organu obavještenje … najkasnije pet dana prije održavanja mirnog okupljanja.' St. 3:
  'Izuzetno … najkasnije 48 sati prije održavanja mirnog okupljanja kada organizator … iz naročito opravdanih razloga obavještenje nije mogao dostaviti u
  roku'; čl. 2 f) defines those reasons as ones he 'iz objektivnih razloga nije mogao predvidjeti u vrijeme organizovanja'.
* čl. 14 st. 1: no notice 'a) radi održavanja spontanog mirnog okupljanja; b) radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja
  registrovanih političkih stranaka, … koji se održavaju u zatvorenom prostoru; c)' for other interests, without income and in a closed space.

**Is a rally a gathering of this law? Yes** (`rally_is_gathering`), where it is held within sight and hearing of what it is aimed at, as 'javno mjesto' is
defined; the witness is held before the town hall and aimed at those who govern the town and those who vote there. The law does not mention elections and has
no clause for other laws (čl. 3 only calls in the law on administrative procedure for what it does not regulate). The definition ends 'pod uslovima propisanim
ovim Zakonom'; read as a condition, it would take every gathering without a timely notice out of the law and leave the fine without a case.

Modelling choices.
* 'Pet dana' is written as 120 hours. How days are counted does not matter: the conflict holds for every count that asks for more than 24 hours
  (`conflict_any_count`).
* The later notice (48 hours) for reasons the organiser could not foresee is a fact the law defines, no open term. It does not help: 48 hours are more
  than 24 (`conflict_unforeseen`).
* The fine of čl. 31 st. 1 a) punishes who does not send the notice '(član 13. stav (1) ovog Zakona)', where the five days stand, and čl. 13 st. 4 counts the
  police as notified only by a 'potpuno i blagovremeno obavještenje'. So a late notice is fined like none. The duty stands without the fine.

**Priority.** A state and a cantonal law: neither the later nor the special rule orders them, and neither yields to the other.
-/

namespace BihLaw.Findings.Bih3321

open BihLaw BihLaw.Findings.Bih3339

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o slobodi mirnog okupljanja",
    gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article := article }

/-- The gathering of čl. 2 tač. a and b (quoted above): in the canton, deliberate and temporary, to express opinions without violence and convey shared messages, in a place within sight and hearing of the target. -/
def isGathering (g : Gathering) : Prop :=
  g.canton = "Unsko-sanski" ∧ g.publicViews = true ∧ g.nearTarget = true ∧ g.nonviolent = true

/-- čl. 14 st. 1 tač. a (quoted above): spontaneous gatherings. -/
def spontaneous : Exception Gathering :=
  { source := cantonalSource "čl. 14 st. 1 tač. a", holds := fun g => g.spontaneous = true }

/-- čl. 14 st. 1 tač. b and c (quoted above): meetings of parties and other organisations, and gatherings for other interests, in a closed space. Written wider
than the text, for everything in a closed space, so that nothing doubtful is left in the duty. -/
def closedSpace : Exception Gathering :=
  { source := cantonalSource "čl. 14 st. 1 tač. b i c", holds := fun g => g.closedSpace = true }

/-- The duty to notify (quoted above), with `ordinary` hours in the ordinary case and 48 where the reasons could not be foreseen. -/
def noticeOf (ordinary : Nat) : Norm Gathering Conduct :=
  notify (cantonalSource "čl. 13 st. 1") 20240220 isGathering [spontaneous, closedSpace] (fun g => if g.unforeseenReasons then 48 else ordinary)

def notice : Norm Gathering Conduct := noticeOf 120

/-- Every non-violent rally of the state law held in the canton within sight and hearing of its target is a gathering of the cantonal law. -/
theorem rally_is_gathering (g : Gathering) (h : IsRally g) (hc : g.canton = "Unsko-sanski") (hn : g.nearTarget = true) (hv : g.nonviolent = true) :
    isGathering g :=
  ⟨hc, h.2.2.1, hn, hv⟩

theorem applies_outdoors (ordinary : Nat) (g : Gathering) (h : isGathering g) (hs : g.spontaneous = false) (ho : g.closedSpace = false) :
    (noticeOf ordinary).applies g := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => exact fun hh => Bool.false_ne_true (hs.symm.trans hh)
  | tail _ h => cases h with
    | head => exact fun hh => Bool.false_ne_true (ho.symm.trans hh)
    | tail _ h => cases h

/-- For every way of counting the days that asks for more than 24 hours. -/
theorem conflict_any_count (ordinary : Nat) (h : 24 < ordinary) : GenuineConflict stateRally (noticeOf ordinary) :=
  genuine_of_canton rfl "Unsko-sanski" rfl (rallyOnSquare "Unsko-sanski") (rallyOnSquare_isRally _)
    (applies_outdoors _ _ ⟨rfl, rfl, rfl, rfl⟩ rfl rfl) h

/-- The witness in words: a party tells the police 24 hours before that it will hold a rally on the square before the town hall, planned some days ahead and
aimed at the town's voters and authorities, and holds it. IZ čl. 7.1b allows that; under čl. 13 st. 1 the notice had to arrive five days before. -/
theorem conflict : GenuineConflict stateRally notice := conflict_any_count 120 (by decide)

/-- The same rally where the organiser could not foresee the reasons for the delay: 48 hours are still asked for. -/
theorem conflict_unforeseen : GenuineConflictAt stateRally notice { rallyOnSquare "Unsko-sanski" with unforeseenReasons := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (rallyOnSquare_isRally "Unsko-sanski"), applies_outdoors _ _ ⟨rfl, rfl, rfl, rfl⟩ rfl rfl,
      dayBefore, ⟨rfl, Nat.le_refl _⟩, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A meeting in a closed space collides with nothing. -/
theorem no_collision_in_closed_space (g : Gathering) (h : g.closedSpace = true) : ¬ Collide stateRally notice g :=
  not_collide_of_defeated_right ⟨closedSpace, List.Mem.tail _ (List.Mem.head _), h⟩

/-- If the state's 24 hours were only a minimum, nothing would collide. -/
theorem no_conflict_if_minimum : ¬ GenuineConflict stateMinimum notice := Bih3339.no_conflict_if_minimum _ _ _ _ _

end BihLaw.Findings.Bih3321
