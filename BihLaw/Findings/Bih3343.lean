import BihLaw.Findings.Bih3339

/-!
# BIH-3343: election rally notified 24 hours before (Izborni zakon BiH čl. 7.1b) vs notice five days before (Posavina Zakon o mirnom okupljanju čl. 12 st. 1)

Formalized in MH-2366. The state norm, the situation and conduct types and the general theorems are those of BIH-3339 (`BihLaw/Findings/Bih3339.lean`), where
the reading of the 24 hours as the whole condition is given with its reasons.

**The cantonal law**: Zakon o mirnom okupljanju, Narodne novine Županije Posavske 13/24, in force 24. 10. 2024 (čl. 36).
* čl. 2 st. 1 a): '„mirno okupljanje“ je namjerno i privremeno okupljanje osoba na javnom mjestu na području Županije radi izražavanja zajedničkog mišljenja i
  prenošenja zajedničkih poruka i stajališta pod uvjetima propisanim ovim Zakonom'; b): '„javno mjesto“ je prostor koji je u vidnom i slušnom kontaktu s
  ciljanim predmetom okupljanja'; c): that target is what the organiser named 'kroz program i cilj prilikom dostavljanja obavijesti'.
* čl. 12 st. 1: the organiser sends the notice to the police station 'najkasnije pet dana prije održavanja mirnog okupljanja.' St. 3: 'Iznimno … najkasnije 48 sati
  prije održavanja mirnog okupljanja kada organizator … iz osobito opravdanih razloga obavijest nije mogao dostaviti u roku iz stavka (1)'; čl. 2 st. 1 h) defines
  those reasons as ones he 'ne može predvidjeti u vrijeme organiziranja okupljanja'. St. 4: the police are notified by a complete and timely notice.
* čl. 13 st. 1: no notice 'a) radi održavanja spontanog mirnog okupljanja; b) radi održavanja sastanaka, tribina, okruglih stolova ili okupljanja registriranih
  političkih stranaka, … koji se održavaju u zatvorenom prostoru; c)' for other interests, without income and in a closed space.

**Is a rally a gathering of this law? Yes** (`rally_is_gathering`). It is a deliberate, temporary
gathering at which a party and its supporters express a shared opinion. 'Javno mjesto' is defined by sight and hearing of the target, and the organiser names that target in
the notice, so a rally
counts where it is held near what it is aimed at; the witness is held before the town hall and aimed at those who govern the town and those who vote there.
The law does not mention elections and has no clause for other laws. The definition ends 'pod uvjetima (uslovima) propisanim ovim Zakonom'; read as a
condition, it would take every gathering without a timely notice out of the law and leave the fine for a missing notice without a case.

Modelling choices.
* 'Pet dana' is written as 120 hours. How days are counted does not matter: the conflict holds for every count that asks for more than 24 hours
  (`conflict_any_count`).
* The later notice (48 hours) for reasons the organiser could not foresee is a fact the law defines, no open term. It does not help: 48 hours are more
  than 24 (`conflict_unforeseen`).
* The fine of čl. 30 st. 1 a) punishes who does not send the notice 'sukladno članku 12. stavku (1)', where the five days stand.

**Priority.** A state and a cantonal law: neither the later nor the special rule orders them, and neither yields to the other.
-/

namespace BihLaw.Findings.Bih3343

open BihLaw BihLaw.Findings.Bih3339

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Narodne novine Županije Posavske 13/24", article := article }

/-- The gathering of čl. 2 st. 1 tač. a and b (quoted above): in the canton, deliberate and temporary, on a public place, which is one within sight and hearing of the target, to express shared opinions. -/
def isGathering (g : Gathering) : Prop :=
  g.canton = "Posavski" ∧ g.publicViews = true ∧ g.nearTarget = true

/-- čl. 13 st. 1 item a (quoted above): spontaneous gatherings. -/
def spontaneous : Exception Gathering :=
  { source := cantonalSource "čl. 13 st. 1 tač. a", holds := fun g => g.spontaneous = true }

/-- čl. 13 st. 1, the items on closed spaces (quoted above): meetings of parties and other organisations, and gatherings for other interests. Written wider than
the text, for everything in a closed space, so that nothing doubtful is left in the duty. -/
def closedSpace : Exception Gathering :=
  { source := cantonalSource "čl. 13 st. 1 tač. b i c", holds := fun g => g.closedSpace = true }

/-- The duty to notify (quoted above), with `ordinary` hours in the ordinary case and 48 where the reasons could not be foreseen. -/
def noticeOf (ordinary : Nat) : Norm Gathering Conduct :=
  notify (cantonalSource "čl. 12 st. 1") 20241024 isGathering [spontaneous, closedSpace] (fun g => if g.unforeseenReasons then 48 else ordinary)

def notice : Norm Gathering Conduct := noticeOf 120

/-- Every rally of the state law held in the canton within sight and hearing of its target is a gathering of the cantonal law. -/
theorem rally_is_gathering (g : Gathering) (h : IsRally g) (hc : g.canton = "Posavski") (hn : g.nearTarget = true) : isGathering g :=
  ⟨hc, h.2.2.1, hn⟩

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
  genuine_of_canton rfl "Posavski" rfl (rallyOnSquare "Posavski") (rallyOnSquare_isRally _)
    (applies_outdoors _ _ ⟨rfl, rfl, rfl⟩ rfl rfl) h

/-- The witness in words: a party tells the police 24 hours before that it will hold a rally on the square before the town hall, planned some days ahead and
aimed at the town's voters and authorities, and holds it. IZ čl. 7.1b allows that; under čl. 12 st. 1 the notice had to arrive five days before. -/
theorem conflict : GenuineConflict stateRally notice := conflict_any_count 120 (by decide)

/-- The same rally where the organiser could not foresee the reasons for the delay: 48 hours are still asked for. -/
theorem conflict_unforeseen : GenuineConflictAt stateRally notice { rallyOnSquare "Posavski" with unforeseenReasons := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (rallyOnSquare_isRally "Posavski"), applies_outdoors _ _ ⟨rfl, rfl, rfl⟩ rfl rfl,
      dayBefore, ⟨rfl, Nat.le_refl _⟩, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A meeting in a closed space collides with nothing. -/
theorem no_collision_in_closed_space (g : Gathering) (h : g.closedSpace = true) : ¬ Collide stateRally notice g :=
  not_collide_of_defeated_right ⟨closedSpace, List.Mem.tail _ (List.Mem.head _), h⟩

/-- If the state's 24 hours were only a minimum, nothing would collide. -/
theorem no_conflict_if_minimum : ¬ GenuineConflict stateMinimum notice := Bih3339.no_conflict_if_minimum _ _ _ _ _

end BihLaw.Findings.Bih3343
