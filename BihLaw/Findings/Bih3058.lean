import BihLaw.Defeasible

/-!
# BIH-3058: first residence of a pupil: filed through a mission abroad (state Zakon o strancima čl. 82 st. 2, 3) vs filed in person at the Service's premises (rulebook on foreigners čl. 29 st. 2, 29a st. 2)

Formalized in MH-2121.

**The law**, čl. 82 st. 2: 'Po pravilu, zahtjev za odobrenje prvog privremenog boravka stranac podnosi izvan BiH posredstvom DKP-a BiH.' St. 3: 'Zahtjev za odobrenje prvog privremenog boravka na teritoriji BiH stranac podnosi nadležnoj organizacionoj jedinici Službe samo ako je: a) u BiH ušao s vizom za dugoročni
boravak (Viza D); ili b) državljanin države bezviznog režima.' An application filed against st. 3 is rejected (čl. 85 st. 1 tač. a). The articles on the residence of pupils (čl. 54, 54a) say nothing on the place of filing.

**The rulebook**, čl. 29 st. 2 (primary) and čl. 29a st. 2 (secondary school), for a minor foreigner: 'Zahtjev za odobrenje ili produženje privremenog boravka … podnosi jedan od roditelja …, zakonski zastupnik ili staratelj. Zahtjev se podnosi lično u prostorijama organizacione jedinice Službe.'

**Two collisions.** In `conflict` the application is now filed for a pupil who needs a visa and has no Visa D: the law closes the Service's unit, the rulebook names only it. In `conflict_abroad` the parent uses the way the law opens to every foreigner, the mission.

**What can be said against it.**
* *The general rule on filing abroad.* Rulebook čl. 25 st. 2: 'Ako se zahtjev podnosi u inostranstvu, zahtjev se podnosi u prostorijama DKP-a BiH.' It names no ground of residence, and čl. 29 and 29a st. 1 ask for the evidence of čl. 27, which has rules for an application filed through a mission (st. 5, and st. 13, added by 57/24 together with
  the present čl. 29 and 29a). If čl. 25 st. 2
  stays in force beside čl. 29 st. 2, which then speaks of applications filed in BiH, nothing collides (`no_collision_if_general_rule_kept`). Against that: čl. 29 st. 2 speaks of the application for approval without a limit to BiH, and for those filed in BiH čl. 25 st. 1 already names the Service's premises, so the
  sentence would add little. No words decide.
* *A Visa D first.* A pupil who obtains one (law čl. 30 st. 1, 2) files at the Service and keeps both texts (`no_collision_with_visa_d`). So the duty conflict is about an application made without it; the permission of st. 2 does not depend on it.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih3058

open BihLaw

/-- An application for temporary residence on the ground of schooling. -/
structure Application where
  /-- the first approval, not an extension -/
  first : Bool
  /-- for a minor -/
  minor : Bool
  /-- secondary school (rulebook čl. 29a), otherwise primary school (čl. 29) -/
  secondary : Bool
  /-- the pupil entered BiH with a Visa D -/
  enteredWithVisaD : Bool
  /-- a national of a state of the visa-free regime -/
  visaFree : Bool
  /-- made while the pupil is abroad -/
  fromAbroad : Bool
  deriving Repr

/-- Where the application is filed. -/
inductive Place where
  /-- through a diplomatic or consular mission (DKP) -/
  | mission
  /-- at the premises of an organizational unit of the Service -/
  | service
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebook (secondary : Bool) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := if secondary then "čl. 29a st. 2" else "čl. 29 st. 2" }

/-- Law čl. 82 st. 3 (quoted above): a first application is filed at the Service only after entry with a Visa D or by a visa-free national. Compliant for everybody else: not at the Service. -/
def notAtService : Norm Application Place :=
  { source := law "čl. 82 st. 3"
    scope := fun s => s.first = true ∧ ¬ (s.enteredWithVisaD = true ∨ s.visaFree = true)
    deontic := .duty fun _ c => c ≠ .service }

/-- Law čl. 82 st. 2 (quoted above): a first application may be filed through a mission. 'Po pravilu': the rule, from which st. 3 opens another way; read here only as what the applicant is allowed to do. -/
def throughMission : Norm Application Place :=
  { source := law "čl. 82 st. 2"
    scope := fun s => s.first = true
    deontic := .permission fun _ c => c = .mission }

/-- Rulebook čl. 29 st. 2 (`k = false`) and čl. 29a st. 2 (`k = true`), quoted above: the application for a minor pupil, first or for an extension, is filed at the Service's premises. -/
def atService (k : Bool) : Norm Application Place :=
  { source := rulebook k
    scope := fun s => s.minor = true ∧ s.secondary = k
    deontic := .duty fun _ c => c = .service }

/-- A minor pupil abroad who needs a visa and has no Visa D. -/
def pupil (k : Bool) : Application :=
  { first := true, minor := true, secondary := k, enteredWithVisaD := false, visaFree := false, fromAbroad := true }

theorem collide (k : Bool) : Collide notAtService (atService k) (pupil k) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [pupil]⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun _ h => h.1 h.2⟩

theorem ranks_ne (k : Bool) : Rank.law ≠ (atService k).source.rank := by
  show Rank.law ≠ Rank.bylaw
  decide

/-- The witness in words: a parent applies for the first residence of a child enrolled in a school in BiH; the child is a national of a state that needs a visa, is still abroad and has no Visa D. The law forbids filing at the Service's unit; the rulebook has the application filed there. -/
theorem conflict (k : Bool) : GenuineConflict notAtService (atService k) :=
  ⟨pupil k, collide k, unsettled_of_rank_ne (ranks_ne k) (fun h => h) (fun h => h)⟩

/-- The same parent files through the mission, as the law allows; the rulebook does not. -/
theorem conflict_abroad (k : Bool) : GenuineConflict throughMission (atService k) :=
  ⟨pupil k, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .mission, rfl, fun h => Place.noConfusion h⟩,
    unsettled_of_rank_ne (ranks_ne k) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (k : Bool) : Prevails notAtService (atService k) (pupil k) :=
  (superior_beats_posterior (a := notAtService) (b := atService k) rfl (by show Rank.Above Rank.law Rank.bylaw; decide) (fun h => h) (fun h => h)
    (collide k).1 (collide k).2.1).2

/-- The other reading: rulebook čl. 25 st. 2 stays in force for applications made abroad. -/
def atServiceInBiH (k : Bool) : Norm Application Place :=
  { atService k with
    exceptions := [{ source := { rulebook k with article := "čl. 25 st. 2" }, holds := fun s => s.fromAbroad = true }] }

/-- Control: on that reading the pupil abroad files through the mission under both texts. -/
theorem no_collision_if_general_rule_kept (k : Bool) (s : Application) (h : s.fromAbroad = true) :
    ¬ Collide notAtService (atServiceInBiH k) s ∧ ¬ Collide throughMission (atServiceInBiH k) s :=
  ⟨fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) h, fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) h⟩

/-- Control: with a Visa D, or for a visa-free national, filing at the Service keeps both duties. -/
theorem no_collision_with_visa_d (k : Bool) (s : Application) (h : s.enteredWithVisaD = true ∨ s.visaFree = true) :
    ¬ Collide notAtService (atService k) s :=
  fun hc => hc.1.1.2 h

/-- Control: an extension is outside čl. 82 st. 3. -/
theorem no_collision_extension (k : Bool) (s : Application) (h : s.first = false) : ¬ Collide notAtService (atService k) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1)

end BihLaw.Findings.Bih3058
