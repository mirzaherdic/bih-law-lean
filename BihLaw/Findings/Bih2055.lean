import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2055: place of the specialist training: only authorised health institutions (HBŽ Zakon o zdravstvenoj zaštiti čl. 88 st. 4) vs also faculties of health sciences (FBiH Zakon o zdravstvenoj zaštiti čl. 155 st. 1)

Kanton 10 (Hercegbosanska županija): Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; the amendments applied in `corpus/`, not an official
consolidation). Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13). Formalized in MH-1486.

**The collision.** Federal čl. 155 st. 1 names two places where the training 'može se obavljati': faculties of health sciences and
authorised health institutions. The cantonal law allows it 'samo' in authorised health institutions. The one names what the other
shuts out, so this is not a condition one text adds where the other is silent (BIH-2053, rejected): the federal words 'na
fakultetima zdravstvenog usmjerenja' have no effect left under the cantonal rule.

**A faculty is not an 'ovlaštena zdravstvena ustanova'.** The federal article sets the two side by side; the kinds of health
institutions (cantonal čl. 33, federal čl. 53 and 82) include no faculty; the cantonal law names faculties as the places where health
workers are educated (čl. 76). A hospital that is a faculty's teaching base is itself a health institution, and training
there is outside the claim.

**Authorisation.** Under čl. 155 st. 2 and the rulebook 75/20 (čl. 7, 9 st. 1) a faculty trains only when the federal minister has
approved it for the whole programme or a part. That is a condition of the federal norm here.

**Whom the cantonal rule reaches** (doubt 1 of the candidate). Two readings (`Reach`):
* `workers`: the canton's health workers, wherever they train. The paragraph stands in the article on approving
  their specialisation and names no place.
* `territory`: training done in the canton, the law regulating health care of the canton.
`conflict` is proved on both, with a witness who is a worker of the canton and does the faculty's part of the programme in it. On
`territory` nothing collides when that part is done elsewhere (`no_collision_outside`); no authorised faculty in the canton is known
to this module, so on that reading the case is rare. On `workers` the collision does not depend on the place
(`conflict_outside_on_workers`).

**Transitional clause**, federal čl. 247 st. 4: encoded on the reading less favourable to the finding, as an exception to čl. 155
st. 1 until the special regulation on specialisations is adopted. It has been (75/20, in force since 27 October 2020).

**Why no reconciling rule decides.** Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law. No
priority clause of the Constitution is encoded, as in BIH-0883.

Modelling choices. Health workers only: for associates the rulebook has health institutions alone (čl. 4). Training abroad and in the
rest of the state (rulebook čl. 25) and pharmacists' training in industry (čl. 3 st. 4, BIH-2056) are left out for both norms.
-/

namespace BihLaw.Findings.Bih2055

/-- A part of an approved specialisation or subspecialisation of a health worker, in the Federation. -/
structure Training where
  /-- The trainee is a health worker of the canton. -/
  cantonsWorker : Bool
  /-- The part is done on the canton's territory. -/
  inCanton : Bool
  /-- The federal minister has authorised the faculty for this part (rulebook čl. 9 st. 1). -/
  facultyAuthorised : Bool
  /-- The special regulation on specialisations of federal čl. 247 st. 4 has been adopted. -/
  regulationAdopted : Bool
  deriving DecidableEq, Repr

/-- Where the part is done. -/
inductive Place where
  /-- 'fakultet zdravstvenog usmjerenja' -/
  | faculty
  /-- 'ovlaštena zdravstvena ustanova' -/
  | authorisedInstitution
  | elsewhere
  deriving DecidableEq, Repr

/-- Two readings of whom the cantonal rule reaches (see the module's head). -/
inductive Reach where
  | workers
  | territory
  deriving DecidableEq, Repr

def Reach.covers : Reach → Training → Prop
  | .workers, t => t.cantonsWorker = true
  | .territory, t => t.inCanton = true

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 88 st. 4" }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 88 st. 4: "Specijalizacija i subspecijalizacija mogu se obavljati samo u ovlaštenim zdravstvenim ustanovama za provedbu
specijalizantskog staža." Condition: the rule reaches the training. -/
def cantonalOnlyInstitutions (r : Reach) : Norm Training Place :=
  { source := cantonSource
    enacted := 20051228
    scope := r.covers
    deontic := .duty fun _ p => p = .authorisedInstitution }

/-- Federal čl. 247 st. 4: "Do donošenja posebnog propisa o specijalizacijama zdravstvenih radnika, biće primjenjivane odredbe
odgovarajućih propisa koji su bili u primjeni na teritoriji Federacije na dan stupanja na snagu ovog zakona." -/
def transition : Exception Training :=
  { source := fbihSrc "čl. 247 st. 4"
    holds := fun t => t.regulationAdopted = false }

/-- Federal čl. 155 st. 1: "Specijalizacije i subspecijalizacije mogu se obavljati na fakultetima zdravstvenog usmjerenja i
ovlašćenim zdravstvenim ustanovama." A faculty counts when the minister has authorised it (st. 2; rulebook čl. 9 st. 1). -/
def federalAlsoFaculties : Norm Training Place :=
  { source := fbihSrc "čl. 155 st. 1"
    enacted := 20100810
    scope := fun _ => True
    exceptions := [transition]
    deontic := .permission fun t p => (p = .faculty ∧ t.facultyAuthorised = true) ∨ p = .authorisedInstitution }

/-- Witness: a health worker of the canton does a part of the programme in the canton at an authorised faculty, in 2026. -/
def witness : Training :=
  { cantonsWorker := true, inCanton := true, facultyAuthorised := true, regulationAdopted := true }

theorem collide_of (r : Reach) (t : Training) (hr : r.covers t) (hf : t.facultyAuthorised = true)
    (ha : t.regulationAdopted = true) : Collide (cantonalOnlyInstitutions r) federalAlsoFaculties t := by
  refine ⟨Norm.applies_of_no_exceptions rfl hr, ⟨trivial, ?_⟩, .faculty, Or.inl ⟨rfl, hf⟩, fun h => Place.noConfusion h⟩
  intro e he h
  simp only [federalAlsoFaculties, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (ha.symm.trans h)

theorem unsettled (r : Reach) : ¬ Settled (cantonalOnlyInstitutions r) federalAlsoFaculties ∧
    ¬ Settled federalAlsoFaculties (cantonalOnlyInstitutions r) :=
  unsettled_of_order_ne (by simp [cantonalOnlyInstitutions, federalAlsoFaculties, cantonSource, fbihSrc])
    (fun h => h) (fun h => h)

/-- The witness in words: a doctor employed in the canton has an approved specialisation, and a part of the programme is done in the
canton by a faculty of medicine or pharmacy that the federal minister has authorised for it. Federal čl. 155 st. 1 allows that;
cantonal čl. 88 st. 4 allows training only in authorised health institutions. Two legal orders, neither yields. It holds on both
readings of the cantonal rule's reach. -/
theorem conflict (r : Reach) : GenuineConflict (cantonalOnlyInstitutions r) federalAlsoFaculties :=
  ⟨witness, collide_of r witness (by cases r <;> rfl) rfl rfl, unsettled r⟩

/-- If the cantonal rule follows the canton's workers, it collides also when the faculty is outside the canton. -/
theorem conflict_outside_on_workers :
    GenuineConflictAt (cantonalOnlyInstitutions .workers) federalAlsoFaculties { witness with inCanton := false } :=
  ⟨collide_of .workers _ rfl rfl rfl, unsettled .workers⟩

/-- If it reaches only training in the canton, nothing collides when the faculty is outside. -/
theorem no_collision_outside (t : Training) (h : t.inCanton = false) :
    ¬ Collide (cantonalOnlyInstitutions .territory) federalAlsoFaculties t :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1)

/-- Without an authorised faculty nothing collides. -/
theorem no_collision_unauthorised (r : Reach) (t : Training) (h : t.facultyAuthorised = false) :
    ¬ Collide (cantonalOnlyInstitutions r) federalAlsoFaculties t := by
  intro ⟨_, _, p, hp, hn⟩
  cases hp with
  | inl hp => exact Bool.noConfusion (h.symm.trans hp.2)
  | inr hp => exact hn hp

end BihLaw.Findings.Bih2055
