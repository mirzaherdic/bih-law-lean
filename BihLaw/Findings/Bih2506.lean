import BihLaw.Defeasible

/-!
# BIH-2506: an inspector of social and child protection who finds a misdemeanour for which the minimum fine is enough: must file a request (FBiH law on material support to families with children čl. 41 st. 1) vs the request only where a misdemeanour order cannot be issued (FBiH Zakon o prekršajima čl. 53 st. 2)

Formalized in MH-1867. Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine ("the Law"): Službene novine Federacije
BiH 52/22 (1. 7. 2022, in force on the eighth day, čl. 50), 58/24, which did not touch čl. 41. Zakon o prekršajima (ZP): 63/14, in force
14. 8. 2014, 19/25; 19/25 changed none of čl. 3, 53, 54, 113.

* Law čl. 41 st. 1: 'Ako nadležni federalni ili kantonalni inspektori posumnjaju da je povredom propisa učinjen prekršaj ili krivično djelo obavezni su,
  uz rješenje za čije su donošenje nadležni, bez odgađanja, a najkasnije u roku od 15 dana od dana završetka inspekcijskog nadzora, … podnijeti zahtjev
  za pokretanje prekršajnog, odnosno prijavu za pokretanje krivičnoa postupka.'
* ZP čl. 53 st. 1: proceedings start '1) izdavanjem prekršajnog naloga ili 2) podnošenjem zahtjeva za pokretanje prekršajnog postupka sudu'. St. 2:
  'Zahtjev za pokretanje prekršajnog postupka podnijet će se samo u slučajevima kada ne postoje uvjeti za izdavanje prekršajnog naloga određeni u
  članu 54. ovog zakona.'
* ZP čl. 54 st. 1: the authorised body 'izdat će prekršajni nalog' for a misdemeanour of its competence found in one of the listed ways ('neposrednim
  opažanjem … prilikom inspekcije', 'pregledom dokumentacije'). St. 2: only for a fixed or computed fine, or 'kada ovlašteni organ odluči izreći
  minimalnu novčanu kaznu'.
* ZP čl. 3 st. 1 tač. 1 b: an authorised body is also 'nadležni inspekcijski organi'.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

Modelling choices.
* Conduct: how proceedings are started, both ways at once included. 'request' is one filed within the 15 days.
* Only the misdemeanour limb of čl. 41 st. 1 is modelled; a report of a criminal offence meets nothing in the ZP.
* The fines of čl. 43 and 44 are ranges, so the order is open only where the body decides on the minimum. That decision is the body's
  under the ZP, and the Law does not take it away: a fact of the situation.
* **The request is meant.** ZP čl. 53 st. 1 uses the very words of čl. 41 for the second way only. That čl. 41 means proceedings in any form, which its reference to the
  inspections law (čl. 37, 39; Zakon o inspekcijama čl. 62 st. 1 tač. 16: 'izdati prekršajni nalog i podnijeti zahtjev') may support, is the reading not
  taken (`no_collision_if_any_form`).

**Priority.** The Law is later and narrower; the clause of ZP čl. 113 st. 2 is aimed at contrary laws of the Federation and points to the ZP. The rules
point opposite ways (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law": a federal law later than 63/14). If the clause did
not reach later laws, the Law would prevail (`settled_if_clause_not_prospective`).
-/

namespace BihLaw.Findings.Bih2506

/-- An inspection body that deals with a misdemeanour of its competence. -/
structure Inspection where
  /-- by the federal or cantonal inspectors of čl. 38 of the Law, on the application of the Law -/
  underFamilyLaw : Bool
  /-- the inspectors suspect that a misdemeanour was committed (Law čl. 41 st. 1) -/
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

/-- Law čl. 41 st. 1 (quoted above). Conditions: inspectors under the Law, who suspect a misdemeanour. Compliant: the request is filed. -/
def mustRequest : Norm Inspection Step :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 41 st. 1" }
    enacted := 20220709
    scope := fun s => s.underFamilyLaw = true ∧ s.suspected = true
    deontic := .duty fun _ c => Requests c }

/-- ZP čl. 53 st. 2 with čl. 54 (quoted above). Condition: an authorised body deals with a suspected misdemeanour. Compliant: a request only where the
conditions for an order are not met. It overrides contrary laws of the Federation (čl. 113 st. 2). -/
def requestOnlyWithoutOrder : Norm Inspection Step :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 53 st. 2" }
    enacted := 20140814
    scope := fun s => s.suspected = true
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun s c => Requests c → ¬ OrderPossible s }

/-- A cantonal inspector sees that a centre for social work does not keep the prescribed records (Law čl. 43 st. 1 tač. d) and decides that the
minimum fine is enough. -/
def witness : Inspection :=
  { underFamilyLaw := true, suspected := true, established := true, fineFitsOrder := true }

theorem collide : Collide mustRequest requestOnlyWithoutOrder witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => h.2 h.1 ⟨rfl, rfl⟩⟩

theorem clause_for_misdemeanour_law : PrevailsBy .express requestOnlyWithoutOrder mustRequest :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

theorem later_family_law : PrevailsBy .posterior mustRequest requestOnlyWithoutOrder :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled mustRequest requestOnlyWithoutOrder ∧ ¬ Settled requestOnlyWithoutOrder mustRequest :=
  ⟨fun h => h.2 .express clause_for_misdemeanour_law, fun h => h.2 .posterior later_family_law⟩

/-- The witness in words: the inspector saw the misdemeanour during the inspection and finds the minimum fine enough, so an order can be issued and
the ZP forbids the request. The Law obliges the same inspector to file it. No step keeps both, and the priority rules point opposite ways. -/
theorem conflict : GenuineConflict mustRequest requestOnlyWithoutOrder :=
  ⟨witness, collide, unsettled⟩

/-- Control: where the conditions for an order are not met (more than the minimum fine, or only a suspicion), the request keeps both laws. -/
theorem no_collision_without_order (s : Inspection) (h : ¬ OrderPossible s) :
    ¬ Collide mustRequest requestOnlyWithoutOrder s :=
  fun ⟨_, _, hc⟩ => hc .request ⟨Or.inl rfl, fun _ => h⟩

/-- The reading not taken: čl. 41 st. 1 only orders that proceedings be started, in whichever form the ZP gives. -/
def mustStartAnyForm : Norm Inspection Step :=
  { mustRequest with deontic := .duty fun _ c => c ≠ .nothing }

theorem no_collision_if_any_form (s : Inspection) : ¬ Collide mustStartAnyForm requestOnlyWithoutOrder s :=
  fun ⟨_, _, hc⟩ => hc .order ⟨fun h => Step.noConfusion h, fun h => by rcases h with h | h <;> exact Step.noConfusion h⟩

/-- The other reading not taken: ZP čl. 113 st. 2 does not bind a later legislator. -/
def withoutClause : Norm Inspection Step := { requestOnlyWithoutOrder with overrides := fun _ => False }

/-- On that reading the later Law prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled mustRequest withoutClause := by
  refine ⟨⟨.posterior, rfl, later_family_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 { witness with underFamilyLaw := false } rfl).1 (by decide)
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

end BihLaw.Findings.Bih2506
