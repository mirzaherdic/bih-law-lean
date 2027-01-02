import BihLaw.Defeasible

/-!
# BIH-4131: an inspector who finds a misdemeanour of a federal social protection institution for which the minimum fine is enough: must file a request (FBiH Zakon o ustanovama socijalne zaštite čl. 82 st. 1) vs the request only where a misdemeanour order cannot be issued (FBiH Zakon o prekršajima čl. 53 st. 2)

Formalized in MH-3662. Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine ("the Law"): Službene novine Federacije BiH 64/22
(12. 8. 2022), in force 20. 8. 2022 (čl. 94). Zakon o prekršajima (ZP): 63/14, in force 14. 8. 2014, 19/25; 19/25 changed none of
čl. 3, 53, 54, 113.

* Law čl. 82 st. 1: 'Ako nadležni federalni i kantonalni inspektori posumnjaju da je povredom propisa učinjen prekršaj ili krivično djelo obavezni su,
  uz rješenje za čije su donošenje nadležni, bez odgađanja, a najkasnije u roku od 15 dana od dana završetka inspekcijskog nadzora, … podnijeti zahtjev
  za pokretanje prekršajnog, odnosno prijavu za pokretanje krivičnog postupka.'
* ZP čl. 53 st. 1: proceedings start '1) izdavanjem prekršajnog naloga ili 2) podnošenjem zahtjeva za pokretanje prekršajnog postupka sudu'. St. 2:
  'Zahtjev za pokretanje prekršajnog postupka podnijet će se samo u slučajevima kada ne postoje uvjeti za izdavanje prekršajnog naloga određeni u
  članu 54. ovog zakona.'
* ZP čl. 54 st. 1: the authorised body 'izdat će prekršajni nalog' for a misdemeanour of its competence found in one of the listed ways ('neposrednim
  opažanjem … prilikom inspekcije', 'pregledom dokumentacije'). St. 2: only for a fixed or computed fine, or 'kada ovlašteni organ odluči izreći
  minimalnu novčanu kaznu'.
* ZP čl. 3 st. 1 tač. 1 b: an authorised body is also 'nadležni inspekcijski organi'.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
* Law čl. 86 st. 9: 'Na sva pitanja koja se odnose na inspekcijski nadzor nad federalnim ustanovama socijalne zaštite primjenjuju se odredbe Zakona o
  inspekcijama Federacije Bosne i Hercegovine'. Unlike st. 2, 3 and 6 it does not add 'koja nisu uređena ovim zakonom'.
* Zakon o inspekcijama Federacije Bosne i Hercegovine (73/14, 19/17) čl. 62 st. 1 tač. 16: 'Inspektor je ovlašten: … izdati prekršajni nalog i podnijeti
  zahtjev za pokretanje prekršajnog postupka'. Čl. 2 tač. 4 c names both among the repressive tasks.

Modelling choices (as in BIH-2506, whose article has the same words).
* Conduct: how proceedings are started, both ways at once included. 'request' is one filed within the 15 days.
* Only the misdemeanour limb of čl. 82 st. 1 is modelled; a report of a criminal offence meets nothing in the ZP.
* The fines of čl. 83 to 85 are ranges (2.000 to 10.000 KM; 500 to 1.500 KM for the responsible person). So the order is open only where the body decides on the minimum. That decision is the body's under the ZP, and the Law does not
  take it away: a fact of the situation. Read as conduct instead, the conflict remains (`conflict_as_power`).
* **The request is meant.** ZP čl. 53 st. 1 uses the very words of čl. 82 st. 1 for the second way only. That the Law means proceedings in any form is the
  reading not taken (`no_collision_if_any_form`).
* **The inspections law gives powers and no choice between them.** Its čl. 62 authorises both steps and does not say when each is taken; the duty of
  čl. 82 st. 1 takes nothing from a power and the power nothing from the duty. Read as a choice that stands beside the duty, it would remove the
  collision (`no_conflict_if_inspections_law_gives_the_choice`).

**Priority.** The Law is later and narrower; the clause of ZP čl. 113 st. 2 is aimed at contrary laws of the Federation and points to the ZP. The rules
point opposite ways (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law": a federal law later than 63/14). If the
clause did not reach later laws, the Law would prevail (`settled_if_clause_not_prospective`).
-/

namespace BihLaw.Findings.Bih4131

/-- An inspection body that deals with a misdemeanour of its competence. -/
structure Inspection where
  /-- by the federal or cantonal inspectors of čl. 78 of the Law, over a federal institution of čl. 4 -/
  underThisLaw : Bool
  /-- the inspectors suspect that a misdemeanour was committed (Law čl. 82 st. 1) -/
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

/-- Law čl. 82 st. 1 (quoted above). Conditions: inspectors under the Law, who suspect a misdemeanour. Compliant: the request is filed. -/
def mustRequest : Norm Inspection Step :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 64/22", article := "čl. 82 st. 1" }
    enacted := 20220820
    scope := fun s => s.underThisLaw = true ∧ s.suspected = true
    deontic := .duty fun _ c => Requests c }

/-- ZP čl. 53 st. 2 with čl. 54 (quoted above). Condition: an authorised body deals with a suspected misdemeanour. Compliant: a request only where the
conditions for an order are not met. It overrides contrary laws of the Federation (čl. 113 st. 2). -/
def requestOnlyWithoutOrder : Norm Inspection Step :=
  { source := zpSource "čl. 53 st. 2"
    enacted := 20140814
    scope := fun s => s.suspected = true
    overrides := fun src => src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun s c => Requests c → ¬ OrderPossible s }

/-- An inspector sees that a federal institution keeps no record of the persons placed there (Law čl. 83 tač. d) and decides that the minimum fine is
enough. -/
def witness : Inspection :=
  { underThisLaw := true, suspected := true, established := true, fineFitsOrder := true }

theorem collide : Collide mustRequest requestOnlyWithoutOrder witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => h.2 h.1 ⟨rfl, rfl⟩⟩

theorem clause_for_misdemeanour_law : PrevailsBy .express requestOnlyWithoutOrder mustRequest :=
  Or.inr ⟨show mustRequest.source.act ≠ "Zakon o prekršajima" by decide, rfl, rfl⟩

theorem later_special_law : PrevailsBy .posterior mustRequest requestOnlyWithoutOrder :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled mustRequest requestOnlyWithoutOrder ∧ ¬ Settled requestOnlyWithoutOrder mustRequest :=
  ⟨fun h => h.2 .express clause_for_misdemeanour_law, fun h => h.2 .posterior later_special_law⟩

/-- The witness in words: the misdemeanour was seen during the inspection and the minimum fine is found enough, so an order can be issued and the ZP
forbids the request. The Law obliges the same inspector to file it. No step keeps both, and the priority rules point opposite ways. -/
theorem conflict : GenuineConflict mustRequest requestOnlyWithoutOrder :=
  ⟨witness, collide, unsettled⟩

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
    .order, rfl, fun h => by rcases h with h | h <;> exact Step.noConfusion h⟩, fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
    fun h => h.2 .express (Or.inr ⟨show mustRequest.source.act ≠ "Zakon o prekršajima" by decide, rfl, rfl⟩)⟩

/-- Control: where the conditions for an order are not met (more than the minimum fine, or only a suspicion), the request keeps both laws. -/
theorem no_collision_without_order (s : Inspection) (h : ¬ OrderPossible s) :
    ¬ Collide mustRequest requestOnlyWithoutOrder s :=
  fun ⟨_, _, hc⟩ => hc .request ⟨Or.inl rfl, fun _ => h⟩

/-- The reading not taken: čl. 82 st. 1 only orders that proceedings be started, in whichever form the ZP gives. -/
def mustStartAnyForm : Norm Inspection Step :=
  { mustRequest with deontic := .duty fun _ c => c ≠ .nothing }

theorem no_collision_if_any_form (s : Inspection) : ¬ Collide mustStartAnyForm requestOnlyWithoutOrder s :=
  fun ⟨_, _, hc⟩ => hc .order ⟨fun h => Step.noConfusion h, fun h => by rcases h with h | h <;> exact Step.noConfusion h⟩

/-- The reading not taken: čl. 86 st. 9 of the Law brings in the inspections law for every question of inspection, and its čl. 62 leaves the inspector the
choice of an order where one is possible. -/
def withInspectionsLawChoice : Norm Inspection Step :=
  { mustRequest with
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
                                 gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 62 st. 1 tač. 16" }
                     holds := OrderPossible }] }

/-- On that reading nothing collides: where an order is possible the duty to file is lifted, and elsewhere the request keeps both laws. -/
theorem no_conflict_if_inspections_law_gives_the_choice : ¬ GenuineConflict withInspectionsLawChoice requestOnlyWithoutOrder :=
  fun ⟨_, hc, _⟩ => hc.2.2 .request ⟨Or.inl rfl, fun _ => hc.1.2 _ (List.mem_singleton.mpr rfl)⟩

/-- The other reading not taken: ZP čl. 113 st. 2 does not bind a later legislator. -/
def withoutClause : Norm Inspection Step := { requestOnlyWithoutOrder with overrides := fun _ => False }

/-- On that reading the later Law prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled mustRequest withoutClause := by
  refine ⟨⟨.posterior, rfl, later_special_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 { witness with underThisLaw := false } rfl).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih4131
