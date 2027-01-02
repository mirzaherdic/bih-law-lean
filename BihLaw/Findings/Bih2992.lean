import BihLaw.Findings.Bih2991

/-!
# BIH-2992: a member's fee in the Srednjobosanski kanton Commission for appeals: at most 320 KM a month (decree 4/26 čl. 10 st. 1) against 100 KM for each case (decision 7/26 čl. 8 st. 2)

The acts, the decree's exceptions and the priority between the two bylaws are those of `BihLaw/Findings/Bih2991.lean`.

**The decree.**
* čl. 9 st. 1: "Za učešće u radu radnih tijela, članovima radnih tijela pripada naknada samo pod uslovom da su zadatke … obavljali izvan redovnog radnog vremena."
* čl. 10 st. 1: "Član stalnog radnog tijela Vlade ostvaruje pravo na mjesečnu naknadu za rad u visini do 320 KM …, pod uslovima da je u toku mjeseca održana
  najmanje jedna sjednica radnog tijela i da je toj sjednici prisustvovao."
* čl. 10 st. 2: "Izuzetno, za stalno radno tijelo Vlade osnovano u skladu sa posebnim propisom naknada za rad ostvaruje se po završenom predmetu."
* čl. 10 st. 3: a 'član/zamjenik člana koordinacionog tijela' in a project's team has up to 320 KM a quarter.

**The decision**, čl. 8 st. 2: "Predsjednik i članovi Komisije za rad u Komisiji imaju pravo na naknadu u neto iznosu od po 100 KM za svakog člana, po urađenom predmetu."

**Is the Commission a body 'osnovano u skladu sa posebnim propisom'?** This decides the pair, and no words do for certain.
* *Not such a body* (`ceiling False`, the reading of `conflict`): čl. 3 item 1 sets the bodies founded 'u skladu sa Zakonom o Vladi', among them those for 'donošenja rješenja u
  upravnom postupku', apart from those founded 'u skladu s posebnim zakonima'. The Commission decides appeals in administrative procedure, and the
  decision rests on the Zakon o Vladi (preamble).
* *Such a body* (`ceiling True`, `no_collision_if_special`): 'propis' in čl. 10 st. 2 is wider than 'zakon' in čl. 3; payment by completed case suits a body that decides cases; and the
  Government itself named čl. 10 as the basis of a fee by the case, which only st. 2 knows. The FBiH Zakon o upravnom postupku čl. 224 st. 1, which sends such appeals to
  a cantonal body, may be the special regulation.
The reading is a parameter of the norm, so that it shows in the theorems; the finding stays a candidate.

**Other choices.** One member, one month. The conduct is the sum paid for the month. The decision gives a right to 100 KM for each case, so it allows up to that sum; the decree's
'do 320 KM' is a ceiling. Both are read as net.
-/

namespace BihLaw.Findings.Bih2992

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih2991

/-- One member of a working body in one month. -/
structure Month where
  body : Body
  /-- At least one session was held in the month. -/
  sessionHeld : Bool
  /-- The member attended it. -/
  attended : Bool
  /-- The tasks were done outside working hours (čl. 9 st. 1; the decision's Commission always works so, čl. 8 st. 1). -/
  outsideHours : Bool
  /-- A coordination body in a project's team (čl. 10 st. 3). -/
  coordination : Bool
  /-- A body other than the Commission, founded under a special regulation (čl. 10 st. 2). -/
  otherSpecial : Bool
  /-- Cases completed in the month in which the member took part. -/
  cases : Nat

/-- Decree čl. 10 st. 1 with čl. 9 st. 1 (quoted above). Conditions encoded: a permanent body of the Government, a session held and attended, work outside working hours. Exceptions: čl. 10
st. 2 and 3, čl. 13 st. 2, čl. 15. `special`: whether the Commission is a body of st. 2. Compliant: at most 320 KM for the month. -/
def ceiling (special : Prop) : Norm Month (Qty .fening) :=
  decreeNorm "čl. 10 st. 1"
    (fun s => s.body.ofGovernment = true ∧ s.body.permanent = true ∧ s.sessionHeld = true ∧ s.attended = true ∧ s.outsideHours = true)
    ({ source := decreeSrc "čl. 10 st. 2", holds := fun s => s.otherSpecial = true ∨ (s.body.isCommission = true ∧ special) } ::
     { source := decreeSrc "čl. 10 st. 3", holds := fun s => s.coordination = true } :: decreeExceptions Month.body)
    (atMost fun _ => km 320)

/-- Decision čl. 8 st. 2 (quoted above). Condition encoded: a member (or the president) of the Commission. Allowed: 100 KM for each completed case. -/
def perCase : Norm Month (Qty .fening) :=
  decisionNorm "čl. 8 st. 2" (fun s => s.body.isCommission = true) (mayUpTo fun s => km (100 * s.cases))

/-- A month of the Commission with `n` completed cases, a session held and attended. -/
def month (n : Nat) : Month := ⟨commission, true, true, true, false, false, n⟩

theorem ceiling_not_narrower (r : Prop) : ¬ MoreSpecific (ceiling r) perCase :=
  not_moreSpecific_of (t := { month 1 with body := otherBody }) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion (show false = true from h))

theorem ceiling_applies (n : Nat) : (ceiling False).applies (month n) := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · rintro (h | ⟨_, h⟩)
    · cases h
    · exact h
  rcases List.mem_cons.1 he with rfl | he
  · intro h; cases h
  · exact not_excepted (body := Month.body) (s := month n) rfl e he

/-- From four cases a month on, the two collide. -/
theorem collide_from_four (n : Nat) (h : 4 ≤ n) : Collide perCase (ceiling False) (month n) := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ceiling_applies n, clash_mayUpTo_atMost ?_⟩
  show 320 * 100 + 0 < 100 * n * 100 + 0
  omega

/-- The witness: in one month the Commission holds a session, the member attends it, and four cases are completed outside working hours. The decision gives
400 KM; the decree allows a member of a permanent body of the Government 320 KM for the month. The decision is later, but issued under the decree: no reconciling
rule decides. It rests on the reading that the Commission is no body 'osnovano u skladu sa posebnim propisom'. -/
theorem conflict : GenuineConflict perCase (ceiling False) :=
  ⟨month 4, collide_from_four 4 (by decide), unsettled_shared (ceiling_not_narrower False)⟩

/-- Up to three cases a month nothing collides, on either reading. -/
theorem no_collision_up_to_three (r : Prop) (s : Month) (h : s.cases ≤ 3) : ¬ Collide perCase (ceiling r) s := by
  rintro ⟨_, _, hc⟩
  refine not_clash_mayUpTo_atMost ?_ hc
  show 100 * s.cases * 100 + 0 ≤ 320 * 100 + 0
  omega

/-! ## The readings that remove the conflict -/

/-- If the Commission is a body of čl. 10 st. 2, the ceiling never governs it: no collision. -/
theorem no_collision_if_special : ¬ GenuineConflict perCase (ceiling True) := by
  rintro ⟨s, ⟨hp, hc, _⟩, _⟩
  exact hc.2 _ (List.mem_cons_self ..) (Or.inr ⟨hp.1, trivial⟩)

/-- Decree and decision as equals: the later decision prevails. -/
theorem settled_without_hierarchy : Settled perCase (equalRank (ceiling False)) := settled_equalRank (ceiling_not_narrower False)

/-- The pay law (12/25) čl. 38 st. 2 read as leaving the amount to the decision whatever the decree says. -/
theorem settled_if_amount_left_to_the_act : Settled perCase (givesWay (ceiling False)) := settled_givesWay (ceiling_not_narrower False)

end BihLaw.Findings.Bih2992
