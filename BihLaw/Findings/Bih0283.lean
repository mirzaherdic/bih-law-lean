import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0283: shortcomings of a secondary school being founded: removed within the 'primjeren rok' the minister set by decision, so the commission examines the evidence and the minister decides (Zakon o srednjem obrazovanju čl. 31 st. 5, 7) vs the request is deemed withdrawn if they are not removed within 30 days of delivery of that decision (čl. 31 st. 6)

Formalized in MH-646.

Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25, original), čl. 31 ('Provjera ispunjenosti
uvjeta za rad'): the founder requests the decision that the conditions for work are met (st. 1); the Ministry forms an
expert commission (st. 2); the minister decides (st. 4). st. 5: 'Ako se utvrdi da srednja škola u osnivanju ne
ispunjava uvjete navedene u zakonu, pedagoškim standardima i normativima te drugim aktima, ministar će rješenjem
odrediti primjeren rok za otklanjanje utvrđenih nedostataka i o tome obavijestiti osnivača.' st. 6: 'Smatra se da je
osnivač odustao od zahtjeva ukoliko u roku od 30 dana od dana dostavljanja rješenja iz stava (5) ovog člana ne otkloni
utvrđene nedostatke.' st. 7: 'Komisija iz stava (2) ovog člana će u roku kraćem od 15 dana razmotriti dostavljene
dokaze o otklanjanju utvrđenih nedostataka i utvrditi da li su ispunjeni uvjeti za početak rada i dalji rad srednje
škole u osnivanju i o tome obavijestiti ministra, koji će na osnovu dostavljenog izvještaja donijeti rješenje u skladu
sa zakonom.'

Modelling choices.
* Situation: the period (days from delivery) the minister set by the decision under st. 5, and the day (from
  delivery) on which the founder removed the shortcomings and delivered the evidence.
* Conduct: whether the commission examines the evidence and the minister decides on the request on the merits
  (st. 7), `true`, or the request is treated as withdrawn, `false`.
* **st. 5 with st. 7.** A period set 'za otklanjanje utvrđenih nedostataka' is the time in which the founder may remove
  them; evidence of removal delivered within it is examined and decided on under st. 7 ('će … razmotriti', 'će …
  donijeti rješenje'). Encoded as one duty whose conditions are: a period set by the decision under st. 5 that is
  'primjeren', and removal within it.
* **st. 6** is a legal fiction: the founder is deemed to have withdrawn the request, so there is no request left to
  decide on the merits. Encoded as a duty not to decide on the merits where the shortcomings were not removed within
  30 days of delivery of the decision.
* Open term: 'primjeren rok', determined by the minister in the decision under st. 5 (no appeal; an administrative
  dispute, st. 8). The theorem takes the determination as a hypothesis (`Determined`). Without it the minister could
  not set more than 30 days lawfully only on the reading that st. 6 caps the period by implication; the act writes
  such a cap expressly where it means one (čl. 24 st. 6: 'Rok za otklanjanje nedostataka iz stava (5) ovog člana ne
  može biti duži od 30 dana'), and čl. 31 has none.
* Priority: one article of one act, no clause on priority, no posterior; the conditions cross (removal on day 20 of a
  60-day period falls under st. 5/7 only, a period of 20 days with no removal under st. 6 only), so specialis does not
  decide (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0283

/-- A founder's request under čl. 31 after the minister's decision under st. 5 was delivered. -/
structure Request where
  /-- The period set by the decision under st. 5, in days from its delivery. -/
  periodDays : Nat
  /-- The shortcomings were removed and the evidence delivered. -/
  removed : Bool
  /-- The day, counted from delivery of the decision, on which they were removed. -/
  removalDay : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25",
    article := article }

/-- The minister's determination that the period set is appropriate (čl. 31 st. 5). -/
def appropriate : OpenTerm Request :=
  { term := "primjeren rok",
    source := lawSource "čl. 31 st. 5"
    decidedBy := "the minister of education, in the decision under čl. 31 st. 5 (administrative dispute, st. 8)"
    why := "the law gives no criteria for the period and, unlike čl. 24 st. 6, no maximum" }

/-- čl. 31 st. 5 with st. 7: 'ministar će rješenjem odrediti primjeren rok za otklanjanje utvrđenih nedostataka'; 'Komisija
… će u roku kraćem od 15 dana razmotriti dostavljene dokaze o otklanjanju utvrđenih nedostataka … ministra, koji će na
osnovu dostavljenog izvještaja donijeti rješenje u skladu sa zakonom.'

Conditions encoded: a period set by the decision under st. 5 that is appropriate (open term), and the shortcomings
removed within it. Compliant: the evidence is examined and the request decided on the merits. -/
def removalInTime : Norm Request Bool :=
  { source := lawSource "čl. 31 st. 5"
    scope := fun s => appropriate.Holds s ∧ s.removed = true ∧ s.removalDay ≤ s.periodDays
    deontic := .duty fun _ decides => decides = true }

/-- čl. 31 st. 6: 'Smatra se da je osnivač odustao od zahtjeva ukoliko u roku od 30 dana od dana dostavljanja rješenja iz
stava (5) ovog člana ne otkloni utvrđene nedostatke.'

Conditions encoded: the shortcomings not removed within 30 days of delivery of the decision under st. 5 (not removed,
or removed after day 30). Compliant: the request is treated as withdrawn, not decided on the merits. -/
def deemedWithdrawn : Norm Request Bool :=
  { source := lawSource "čl. 31 st. 6"
    scope := fun s => s.removed = false ∨ 30 < s.removalDay
    deontic := .duty fun _ decides => decides = false }

/-- Witness: the commission finds that a secondary school being founded has no gymnasium; building one takes months, and
the minister, by decision under st. 5, sets 120 days as the appropriate period. The founder completes the gymnasium on
day 90 and delivers the evidence. -/
def witness : Request := { periodDays := 120, removed := true, removalDay := 90 }

/-- Removal on day 20 of a 60-day period: under st. 5/7 only. -/
def early : Request := { periodDays := 60, removed := true, removalDay := 20 }

/-- A 20-day period with no removal: under st. 6 only. -/
def lapsed : Request := { periodDays := 20, removed := false, removalDay := 0 }

/-- Removal on day 20 of a 60-day period falls under st. 5/7 and not st. 6 (once that period is determined appropriate). -/
theorem removalInTime_not_moreSpecific (h : Determined [appropriate] early) :
    ¬ MoreSpecific removalInTime deemedWithdrawn :=
  not_moreSpecific_of (t := early) ⟨h appropriate (List.Mem.head _), rfl, by decide⟩
    (fun hs => by
      cases hs with
      | inl h => exact Bool.noConfusion h
      | inr h => exact absurd h (by decide))

/-- A 20-day period with no removal falls under st. 6 and not st. 5/7. -/
theorem deemedWithdrawn_not_moreSpecific : ¬ MoreSpecific deemedWithdrawn removalInTime :=
  not_moreSpecific_of (t := lapsed) (Or.inl rfl) (fun ⟨_, hr, _⟩ => Bool.noConfusion hr)

/-- In the witness, once the minister has determined 120 days appropriate: under the decision and st. 7 the commission
must examine the evidence delivered on day 90 and the minister decide; under st. 6 the founder was deemed to have
withdrawn the request on day 31, so there is nothing to decide. No conduct honours both. One article, crossing
conditions (`h_early`: the 60-day period of `early` determined appropriate too), no clause on priority: genuine. -/
theorem conflict (h : Determined [appropriate] witness)
    (h_early : Determined [appropriate] early) : GenuineConflict removalInTime deemedWithdrawn :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨h appropriate (List.Mem.head _), rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl (Or.inr (by decide)),
      fun c ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩,
    unsettled_within_act_of_incomparable rfl (removalInTime_not_moreSpecific h_early)
      deemedWithdrawn_not_moreSpecific
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: removal within 30 days of delivery collides with nothing (st. 6 does not apply). -/
theorem no_collision_within_thirty :
    ¬ Collide removalInTime deemedWithdrawn { witness with removalDay := 25 } := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  cases hs with
  | inl h => exact Bool.noConfusion h
  | inr h => exact absurd h (by decide)

/-- Control: a period of 30 days or less: removal after day 30 is outside it, so st. 5/7 does not apply. -/
theorem no_collision_thirty_day_period :
    ¬ Collide removalInTime deemedWithdrawn { periodDays := 30, removed := true, removalDay := 40 } := by
  intro ⟨⟨⟨_, _, hd⟩, _⟩, _⟩
  exact absurd hd (by decide)

end BihLaw.Findings.Bih0283
