import BihLaw.Findings.Bih3339

/-!
# BIH-3791: election rally in the open in Brčko District notified 24 hours before (Izborni zakon BiH čl. 7.1b) vs notice five days before (Brčko Zakon o mirnom okupljanju čl. 11 st. 1, 3)

Formalized in MH-2477. The state norm, the situation and conduct types and the reading of the 24 hours as the whole condition are those of BIH-3339
(`BihLaw/Findings/Bih3339.lean`), where the reasons are given. Its field `canton` names here the territory: Brčko District.

**The law of the District**: Zakon o mirnom okupljanju, Službeni glasnik Brčko distrikta BiH 29/20.
* čl. 2 a): '„mirno okupljanje“ je namjerno i privremeno okupljanje lica na javnom mjestu na području Distrikta radi izražavanja zajedničkog mišljenja i prenošenja zajedničkih
  poruka i stavova pod uslovima propisanim ovim zakonom'; b): '„javno mjesto“ je prostor koji je u vidnom i slušnom kontaktu s ciljanim predmetom okupljanja'.
* čl. 11 st. 1: 'Organizator mirnog okupljanja dostavlja Policiji obavještenje … najkasnije pet dana prije održavanja mirnog okupljanja.' St. 3: 'Izuzetno … najkasnije 48 sati
  prije …, kada organizator … iz naročito opravdanih razloga obavještenje nije mogao dostaviti u roku'; čl. 2 f): reasons the organiser 'ne može predvidjeti'.
* čl. 12 st. 1: no notice 'a) radi održavanja spontanog mirnog okupljanja; b) radi održavanja sastanaka, … ili okupljanja registrovanih političkih stranaka, … koji se održavaju u
  zatvorenom prostoru; c)' for other interests, without income and in a closed space.
* čl. 13 st. 2: a telephone call may count as the notice; it changes the form, not the time.

**Is a rally a gathering of this law? Yes** (`rally_is_gathering`), where it is held within sight and hearing of what it is aimed at. The law does not mention elections and has no
clause for other laws. 'Pod uslovima propisanim ovim zakonom' is not read as a condition: it would take every gathering without a timely notice out of the law.

Modelling choices.
* 'Pet dana' is written as 120 hours; the conflict holds for every count of more than 30 hours (`conflict_any_count`), and for unforeseen reasons (`conflict_unforeseen`).
* The fine of čl. 29 st. 1 a) is for not giving notice 'u skladu s članom 11 stavom 1', where the five days stand, so a late notice falls under it. The duty stands without the fine.
  A late notice is no ground for a ban (čl. 15 st. 1).

**Priority.** A state law and a law of the District: neither the later nor the special rule orders them. Čl. 1 st. 4 of the Statute has the District's laws agree with the state's: that
says which rule to apply and does not settle the pair. `enacted` is left out: the day of issue 29/20 was not read, and it decides nothing here.
-/

namespace BihLaw.Findings.Bih3791

open BihLaw BihLaw.Findings.Bih3339

def districtSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/20", article := article }

/-- čl. 2 a and b (quoted above): in the District, to express a common opinion, in a place within sight and hearing of the target. -/
def isGathering (g : Gathering) : Prop :=
  g.canton = "Brčko distrikt" ∧ g.publicViews = true ∧ g.nearTarget = true

/-- čl. 12 st. 1 a (quoted above). -/
def spontaneous : Exception Gathering :=
  { source := districtSource "čl. 12 st. 1 tač. a", holds := fun g => g.spontaneous = true }

/-- čl. 12 st. 1 b and c (quoted above). Written wider than the text, for everything in a closed space, so that nothing doubtful is left in the duty. -/
def closedSpace : Exception Gathering :=
  { source := districtSource "čl. 12 st. 1 tač. b i c", holds := fun g => g.closedSpace = true }

/-- čl. 11 st. 1 and 3 (quoted above), with `ordinary` hours in the ordinary case and 48 where the reasons could not be foreseen. -/
def noticeOf (ordinary : Nat) : Norm Gathering Conduct :=
  notify (districtSource "čl. 11 st. 1, 3") 0 isGathering [spontaneous, closedSpace] (fun g => if g.unforeseenReasons then 48 else ordinary)

def notice : Norm Gathering Conduct := noticeOf 120

theorem rally_is_gathering (g : Gathering) (h : IsRally g) (hc : g.canton = "Brčko distrikt") (hn : g.nearTarget = true) : isGathering g :=
  ⟨hc, h.2.2.1, hn⟩

theorem applies_outdoors (ordinary : Nat) (g : Gathering) (h : isGathering g) (hs : g.spontaneous = false) (ho : g.closedSpace = false) :
    (noticeOf ordinary).applies g := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => exact fun hh => Bool.false_ne_true (hs.symm.trans hh)
  | tail _ h => cases h with
    | head => exact fun hh => Bool.false_ne_true (ho.symm.trans hh)
    | tail _ h => cases h

/-- Held after a notice 30 hours before, without an approval. -/
def thirtyHours : Conduct := { held := true, noticeHours := 30, approved := false }

/-- For every way of counting the days that asks for more than 30 hours. -/
theorem conflict_any_count (ordinary : Nat) (h : 30 < ordinary) : GenuineConflict stateRally (noticeOf ordinary) :=
  ⟨rallyOnSquare "Brčko distrikt",
    ⟨Norm.applies_of_no_exceptions rfl (rallyOnSquare_isRally _), applies_outdoors _ _ ⟨rfl, rfl, rfl⟩ rfl rfl, thirtyHours, ⟨rfl, by decide⟩,
      fun hh => absurd (hh rfl) (Nat.not_le.mpr h)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness in words: a party tells the police 30 hours before that it will hold a rally on the square before the town hall, planned some days ahead, and holds it. IZ
čl. 7.1b allows that; under čl. 11 st. 1 the notice had to arrive five days before. -/
theorem conflict : GenuineConflict stateRally notice := conflict_any_count 120 (by decide)

/-- The same rally where the reasons for the delay could not be foreseen: 48 hours are still asked for. -/
theorem conflict_unforeseen : GenuineConflictAt stateRally notice { rallyOnSquare "Brčko distrikt" with unforeseenReasons := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (rallyOnSquare_isRally "Brčko distrikt"), applies_outdoors _ _ ⟨rfl, rfl, rfl⟩ rfl rfl, thirtyHours, ⟨rfl, by decide⟩,
      fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A meeting in a closed space collides with nothing. -/
theorem no_collision_in_closed_space (g : Gathering) (h : g.closedSpace = true) : ¬ Collide stateRally notice g :=
  not_collide_of_defeated_right ⟨closedSpace, List.Mem.tail _ (List.Mem.head _), h⟩

/-- If the state's 24 hours were only a minimum, nothing would collide. -/
theorem no_conflict_if_minimum : ¬ GenuineConflict stateMinimum notice := Bih3339.no_conflict_if_minimum _ _ _ _ _

end BihLaw.Findings.Bih3791
