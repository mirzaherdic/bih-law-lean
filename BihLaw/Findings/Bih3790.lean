import BihLaw.Findings.Bih3339

/-!
# BIH-3790: election rally in the open in Republika Srpska notified 24 hours before (Izborni zakon BiH čl. 7.1b) vs a report five days before (RS Zakon o javnom okupljanju čl. 9 st. 2, 4)

Formalized in MH-2477. The state norm, the situation and conduct types and the reading of the 24 hours as the whole condition are those of BIH-3339
(`BihLaw/Findings/Bih3339.lean`), where the reasons are given. Its field `canton` names here the territory: Republika Srpska.

**The law of the entity**: Zakon o javnom okupljanju, Službeni glasnik Republike Srpske 118/08 (the National Assembly's adopted text), in force 24. 12. 2008 (čl. 37: eighth
day after publication on 16. 12. 2008).
* čl. 8 st. 1: 'Mirno okupljanje i javni protest je svako organizovano okupljanje građana koje se održava radi javnog izražavanja političkih, socijalnih i drugih uvjerenja i
  interesa.'
* čl. 9 st. 1: the organiser 'dužan je da podnese prijavu za održavanje mirnog okupljanja kada je to ovim zakonom određeno'; st. 2: 'najkasnije pet dana prije početka'; st. 4:
  'Izuzetno …, iz naročito opravdanih razloga, … najkasnije 48 sati prije početka'.
* čl. 11: 'Izuzetno od odredbi člana 9. …, ne prijavljuju se: sastanci, tribine, okrugli stolovi ili okupljanja registrovanih političkih partija, … koji se održavaju u zatvorenim
  prostorijama.'
* čl. 13 st. 1 tač. b: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … nije blagovremeno i uredno prijavljen'; st. 2: at the latest 24 hours before.

**Is a rally a gathering of this law? Yes** (`rally_is_gathering`): an organised gathering for the public expression of political convictions. 'Kada je to ovim zakonom
određeno' is read with čl. 11: what it does not free is reported; no other article lists the cases, and čl. 31 st. 1 tač. a treats the report of čl. 9 st. 1 as obligatory.
The law does not mention elections and has no clause for other laws.

Modelling choices.
* 'Pet dana' is written as 120 hours; the conflict holds for every count of more than 30 hours (`conflict_any_count`).
* The witness reports 30 hours before, so that the police still have time for the ban of čl. 13. The theorem rests on the time limit alone; the ban follows from it.
* 'Naročito opravdani razlozi' are not defined. They need no determination: 48 hours are more than 30 too (`conflict_special_reasons`).

**Priority.** A state law and an entity law: neither the later nor the special rule orders them, and neither yields to the other.
-/

namespace BihLaw.Findings.Bih3790

open BihLaw BihLaw.Findings.Bih3339

def entitySource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službeni glasnik Republike Srpske 118/08", article := article }

/-- čl. 8 st. 1 (quoted above): in the entity, an organised gathering to express convictions publicly. -/
def isGathering (g : Gathering) : Prop :=
  g.canton = "Republika Srpska" ∧ g.publicViews = true

/-- čl. 11 (quoted above). Written wider than the text, for everything in a closed space, so that nothing doubtful is left in the duty. -/
def closedSpace : Exception Gathering :=
  { source := entitySource "čl. 11", holds := fun g => g.closedSpace = true }

/-- čl. 9 st. 1, 2, 4 (quoted above), with `ordinary` hours in the ordinary case and 48 where there are particularly justified reasons. -/
def noticeOf (ordinary : Nat) : Norm Gathering Conduct :=
  notify (entitySource "čl. 9 st. 1, 2, 4") 20081224 isGathering [closedSpace] (fun g => if g.unforeseenReasons then 48 else ordinary)

def notice : Norm Gathering Conduct := noticeOf 120

theorem rally_is_gathering (g : Gathering) (h : IsRally g) (hc : g.canton = "Republika Srpska") : isGathering g :=
  ⟨hc, h.2.2.1⟩

theorem applies_outdoors (ordinary : Nat) (g : Gathering) (h : isGathering g) (ho : g.closedSpace = false) : (noticeOf ordinary).applies g := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => exact fun hh => Bool.false_ne_true (ho.symm.trans hh)
  | tail _ h => cases h

/-- Held after a notice 30 hours before, without an approval. -/
def thirtyHours : Conduct := { held := true, noticeHours := 30, approved := false }

/-- For every way of counting the days that asks for more than 30 hours. -/
theorem conflict_any_count (ordinary : Nat) (h : 30 < ordinary) : GenuineConflict stateRally (noticeOf ordinary) :=
  ⟨rallyOnSquare "Republika Srpska",
    ⟨Norm.applies_of_no_exceptions rfl (rallyOnSquare_isRally _), applies_outdoors _ _ ⟨rfl, rfl⟩ rfl, thirtyHours, ⟨rfl, by decide⟩,
      fun hh => absurd (hh rfl) (Nat.not_le.mpr h)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness in words: a party tells the police 30 hours before that it will hold a rally on the square before the town hall, planned some days ahead, and holds it. IZ
čl. 7.1b allows that; under čl. 9 st. 2 the notice had to arrive five days before. -/
theorem conflict : GenuineConflict stateRally notice := conflict_any_count 120 (by decide)

/-- The same rally with particularly justified reasons for the delay: 48 hours are still asked for. -/
theorem conflict_special_reasons : GenuineConflictAt stateRally notice { rallyOnSquare "Republika Srpska" with unforeseenReasons := true } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (rallyOnSquare_isRally "Republika Srpska"), applies_outdoors _ _ ⟨rfl, rfl⟩ rfl, thirtyHours, ⟨rfl, by decide⟩,
      fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A meeting in a closed space collides with nothing. -/
theorem no_collision_in_closed_space (g : Gathering) (h : g.closedSpace = true) : ¬ Collide stateRally notice g :=
  not_collide_of_defeated_right ⟨closedSpace, List.Mem.head _, h⟩

/-- If the state's 24 hours were only a minimum, nothing would collide. -/
theorem no_conflict_if_minimum : ¬ GenuineConflict stateMinimum notice := Bih3339.no_conflict_if_minimum _ _ _ _ _

end BihLaw.Findings.Bih3790
