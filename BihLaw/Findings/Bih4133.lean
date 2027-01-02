import BihLaw.Defeasible

/-!
# BIH-4133: a social care inspector who finds a misdemeanour for which the minimum fine is enough: has the right and duty to file a request (Posavski kanton Zakon o socijalnoj zaštiti čl. 152 st. 1 tač. 2) vs the request only where a misdemeanour order cannot be issued (FBiH Zakon o prekršajima čl. 53 st. 2)

Formalized in MH-3662. Posavski kanton, Zakon o socijalnoj zaštiti ("the Law"): Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25; the amending laws did not touch čl. 150 and 152. Zakon o prekršajima (ZP): Službene novine Federacije
BiH 63/14, 19/25; 19/25 changed none of čl. 3, 53, 54, 113.

* Law čl. 152 st. 1 tač. 2: 'Inspektor u provedbi inspekcijskih poslova ima pravo i dužnost: … podnijeti zahtjev za
  pokretanje prekršajnog postupka ako ocijeni da je povrijeđen zakon ili drugi propis iz djelatnosti socijalne zaštite, a ta povreda povlači odgovornost za
  prekršaj …'
* Law čl. 150 st. 2 tač. 2: 'U provedbi inspekcijskog nadzora inspektor je ovlašten rješenjem naložiti ove mjere: … podnijeti prijavu nadležnom državnom tijelu
  zbog kaznenog djela, odnosno izreći zakonom ili drugim propisom utvrđenu prekršajnu kaznu'.
* ZP čl. 53 st. 1: proceedings start '1) izdavanjem prekršajnog naloga ili 2) podnošenjem zahtjeva za pokretanje prekršajnog postupka sudu'. St. 2:
  'Zahtjev za pokretanje prekršajnog postupka podnijet će se samo u slučajevima kada ne postoje uvjeti za izdavanje prekršajnog naloga određeni u
  članu 54. ovog zakona.'
* ZP čl. 54 st. 1: the authorised body 'izdat će prekršajni nalog' for a misdemeanour of its competence found in one of the listed ways ('neposrednim
  opažanjem … prilikom inspekcije', 'pregledom dokumentacije'). St. 2: only for a fixed or computed fine, or 'kada ovlašteni organ odluči izreći
  minimalnu novčanu kaznu'.
* ZP čl. 3 st. 1 tač. 1 b: an authorised body is also 'nadležni inspekcijski organi'.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

Modelling choices.
* Conduct: how proceedings are started, both ways at once included.
* **'Ako ocijeni'** leaves the inspector to judge whether the law was broken and the breach is a misdemeanour, not whether to file: once judged so, it
  is a condition of the duty (`suspected`).
* **'Pravo i dužnost'** is read as a duty. Read as a list of powers it would collide with the ZP too, which forbids the request (`conflict_if_power`).
* The fines of čl. 161 to 163 are ranges (čl. 161 st. 1: 500 to 2.000 KM). So the order is open only where the inspector decides on the minimum: a fact of the situation. Read as conduct instead, the
  conflict remains (`conflict_as_power`).
* **The request is meant.** ZP čl. 53 st. 1 uses the very words of čl. 152 st. 1 tač. 2 for the second way only (`no_collision_if_any_form` is the other reading).
* **The open question: čl. 150 st. 2 tač. 2.** Unlike the laws of BIH-2395, 2506, 4130 and 4131, this Law itself lets the inspector impose the misdemeanour
  penalty. If that is the other answer to the same breach, the duty to file is for the cases where the inspector does not impose the penalty, and
  nothing collides (`no_conflict_if_penalty_is_the_other_way`). For it: a penalty imposed and a request for the same breach would prosecute it twice,
  and a duty to file in every case would leave the power no use of its own. Against it: čl. 152 has no exception and names every breach that is a
  misdemeanour; the power is exercised by a ruling ('rješenjem'), which is no misdemeanour order of ZP čl. 54 and 55. No words decide, so the
  finding stays a candidate; `conflict` is the letter of čl. 152.

**Priority.** Two legal orders and no yielding clause. ZP čl. 113 st. 2 names the norm to apply; across legal orders the canton's rule stays a finding
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih4133

/-- An inspection body that deals with a misdemeanour of its competence. -/
structure Inspection where
  /-- by an inspector of čl. 145 of the Law, over the work of social protection -/
  underThisLaw : Bool
  /-- the inspector judges that the law was broken and that the breach is a misdemeanour (Law čl. 152 st. 1 tač. 2) -/
  suspected : Bool
  /-- the misdemeanour was established in one of the ways of ZP čl. 54 st. 1 -/
  established : Bool
  /-- the fine is fixed or computed, or the body decided to impose the minimum (ZP čl. 54 st. 2) -/
  fineFitsOrder : Bool
  deriving Repr

inductive Step where
  | order
  | request
  | orderAndRequest
  | nothing
  deriving Repr, DecidableEq

/-- A request for proceedings is filed. -/
def Requests (c : Step) : Prop := c = .request ∨ c = .orderAndRequest

/-- The conditions of ZP čl. 54 for a misdemeanour order. -/
def OrderPossible (s : Inspection) : Prop := s.established = true ∧ s.fineFitsOrder = true

def zpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Law čl. 152 st. 1 tač. 2 (quoted above). Conditions: an inspector under the Law, who judges that a misdemeanour was committed. Compliant: the request
is filed. -/
def mustRequest : Norm Inspection Step :=
  { source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o socijalnoj zaštiti",
                gazette := "Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25", article := "čl. 152 st. 1 tač. 2" }
    enacted := 20040729
    scope := fun s => s.underThisLaw = true ∧ s.suspected = true
    deontic := .duty fun _ c => Requests c }

/-- ZP čl. 53 st. 2 with čl. 54 (quoted above). Condition: an authorised body deals with a suspected misdemeanour. Compliant: a request only where the
conditions for an order are not met. It overrides contrary laws of the Federation (čl. 113 st. 2), which settles nothing across legal orders. -/
def requestOnlyWithoutOrder : Norm Inspection Step :=
  { source := zpSource "čl. 53 st. 2"
    enacted := 20140814
    scope := fun s => s.suspected = true
    overrides := fun src => src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun s c => Requests c → ¬ OrderPossible s }

/-- An inspector sees that a home for social protection does not keep the prescribed records (Law čl. 161 st. 1 tač. 2) and decides that the minimum fine
of 500 KM is enough. -/
def witness : Inspection :=
  { underThisLaw := true, suspected := true, established := true, fineFitsOrder := true }

theorem collide : Collide mustRequest requestOnlyWithoutOrder witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => h.2 h.1 ⟨rfl, rfl⟩⟩

/-- The witness in words: the inspector saw the misdemeanour and finds the minimum fine enough, so an order can be issued and the ZP forbids the request.
The Law makes it the same inspector's duty to file it. No step keeps both. Two legal orders, neither norm yielding: genuine. -/
theorem conflict : GenuineConflict mustRequest requestOnlyWithoutOrder :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 'Pravo i dužnost' read as a power only: the inspector may file the request. -/
def mayRequest : Norm Inspection Step :=
  { mustRequest with deontic := .permission fun _ c => c = .request }

/-- The ZP forbids what that power allows, so this reading does not remove the conflict. -/
theorem conflict_if_power : GenuineConflict mayRequest requestOnlyWithoutOrder :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .request, rfl, fun h => h (Or.inl rfl) ⟨rfl, rfl⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- ZP čl. 54 st. 1 and 2, if the choice of the minimum fine is the body's own conduct and no fact: once the misdemeanour is established, the body
may proceed by order and without a request. -/
def orderPower : Norm Inspection Step :=
  { source := zpSource "čl. 54 st. 1, 2"
    enacted := 20140814
    scope := fun s => s.suspected = true ∧ s.established = true
    overrides := requestOnlyWithoutOrder.overrides
    deontic := .permission fun _ c => c = .order }

/-- So the conflict does not hang on reading that choice as a fact: the duty to file takes the choice away. -/
theorem conflict_as_power : GenuineConflict orderPower mustRequest :=
  ⟨{ witness with fineFitsOrder := false }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .order, rfl, fun h => by rcases h with h | h <;> exact Step.noConfusion h⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the conditions for an order are not met (more than the minimum fine, or only a suspicion), the request keeps both laws. -/
theorem no_collision_without_order (s : Inspection) (h : ¬ OrderPossible s) :
    ¬ Collide mustRequest requestOnlyWithoutOrder s :=
  fun ⟨_, _, hc⟩ => hc .request ⟨Or.inl rfl, fun _ => h⟩

/-- The reading not taken: čl. 152 st. 1 tač. 2 only orders that proceedings be started, in whichever form the ZP gives. -/
def mustStartAnyForm : Norm Inspection Step :=
  { mustRequest with deontic := .duty fun _ c => c ≠ .nothing }

theorem no_collision_if_any_form (s : Inspection) : ¬ Collide mustStartAnyForm requestOnlyWithoutOrder s :=
  fun ⟨_, _, hc⟩ => hc .order ⟨fun h => Step.noConfusion h, fun h => by rcases h with h | h <;> exact Step.noConfusion h⟩

/-- The reading on which the finding stays open: where the inspector can impose the misdemeanour penalty (čl. 150 st. 2 tač. 2), that takes the place of the request. -/
def withPenaltyPower : Norm Inspection Step :=
  { mustRequest with
    exceptions := [{ source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o socijalnoj zaštiti",
                                 gazette := "Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25", article := "čl. 150 st. 2 tač. 2" }
                     holds := OrderPossible }] }

/-- On that reading nothing collides: where an order is possible the duty to file is lifted, and elsewhere the request keeps both laws. -/
theorem no_conflict_if_penalty_is_the_other_way : ¬ GenuineConflict withPenaltyPower requestOnlyWithoutOrder :=
  fun ⟨_, hc, _⟩ => hc.2.2 .request ⟨Or.inl rfl, fun _ => hc.1.2 _ (List.mem_singleton.mpr rfl)⟩

end BihLaw.Findings.Bih4133
