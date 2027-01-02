import BihLaw.Defeasible

/-!
# BIH-2851: killing rodents to protect plants: a task of the public plant health service (Zakon o zaštiti zdravlja bilja čl. 60 st. 4 tač. f, čl. 61 st. 1) vs of registered veterinary organisations (Zakon o zaštiti i dobrobiti životinja čl. 15 st. 2)

Formalized in MH-2013. State laws: "ZZZB" 23/03, "ZDŽ" 25/09, 9/18.

* ZZZB čl. 60 st. 4: 'Tehnički zadaci iz oblasti zdravlja bilja naročito su: … f) vršenje dezinfekcije i deratizacije radi zaštite zdravlja bilja'.
* ZZZB čl. 61 st. 1: 'Aktivnosti javne službe iz oblasti zdravlja bilja vrše javne institucije i druga pravna i fizička lica koja zadovoljavaju propisane uslove u vezi sa osobljem, prostorne uslove i uslove koji se odnose na opremu.'
* ZDŽ čl. 15 st. 2: 'Uništavanje glodara (deratizaciju) obavljaju za te poslove registrirane i osposobljene veterinarske organizacije, na način koji će kod životinja uzrokovati što manje bola i mučenja.'
* ZDŽ čl. 15 st. 3: 'Usmrćivanje životinja koje je u suprotnosti s ovim članom smatrat će se mučenjem životinja …'; čl. 42 st. 1 tač. g fines a legal person that kills animals contrary to čl. 15.

**Readings.**
* 'Deratizacija' is one thing in both laws: ZDŽ explains it as the destruction of rodents. Rodents are animals within ZDŽ čl. 1 st. 2.
* Čl. 15 st. 2 says who does the work, without 'samo'. It is taken as reserving it: st. 3 treats killing contrary to the article as cruelty, and st. 1 likewise names who may kill. If it does not reserve the work, nothing collides
  (`no_collision_if_not_reserved`).
* 'Propisane uslove' (čl. 61) are on staff, premises and equipment, and the Uprava prescribes them; being a veterinary organisation (ZVS 34/02 čl. 3 tač. 56: station, clinic, hospital) is none of these. If the service had to meet ZDŽ as
  well, nothing would collide (`no_collision_if_subject_to_welfare_law`).

**Priority.** One rank. ZZZB is earlier (15 August 2003) and, for the rodent control it names in an item of its own, strictly narrower; ZDŽ is later (8 April 2009). Neither names the other. If the tasks of the public service were compared
whole (tests, opinions, passports, disinfection), the conditions would cross and ZDŽ would prevail (`settled_if_compared_whole`). No words decide (`docs/method/conflicts.md`, the rule on a list that names a thing in an item of its own).
-/

namespace BihLaw.Findings.Bih2851

open BihLaw

/-- A technical task, or other work, that somebody is to do. -/
structure Job where
  /-- destruction of rodents ('deratizacija') -/
  rodents : Bool
  /-- done to protect the health of plants -/
  forPlants : Bool
  /-- the provider meets the conditions ZZZB čl. 61 prescribes on staff, premises and equipment -/
  qualified : Bool
  deriving DecidableEq, Repr

/-- Who does the job, if anybody. -/
inductive Doer where
  | nobody
  /-- the provider of plant health services, which is no veterinary organisation -/
  | plantService
  /-- a veterinary organisation registered and trained for the work -/
  | veterinary
  deriving DecidableEq, Repr

def plantSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti zdravlja bilja", gazette := "Službeni glasnik BiH 23/03", article := "čl. 60 st. 4 tač. f, čl. 61 st. 1" }

def welfareSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18", article := "čl. 15 st. 2" }

/-- ZZZB čl. 60 st. 4 tač. f, čl. 61 st. 1 (quoted above). Conditions: rodent control, to protect plants, by a provider that meets the prescribed conditions. Allowed: that the provider does it. -/
def serviceMay : Norm Job Doer :=
  { source := plantSrc, enacted := 20030815
    scope := fun s => s.rodents = true ∧ s.forPlants = true ∧ s.qualified = true
    deontic := .permission fun _ c => c = .plantService }

/-- ZDŽ čl. 15 st. 2 with st. 3 (quoted above). Condition: destruction of rodents, for whatever purpose. Compliant: nobody does it but a registered veterinary organisation. -/
def veterinaryOnly : Norm Job Doer :=
  { source := welfareSrc, enacted := 20090408
    scope := fun s => s.rodents = true
    deontic := .duty fun _ c => c ≠ .plantService }

/-- A plant protection institute, equipped and staffed as prescribed, is to destroy the mice in a store of seed. -/
def witness : Job := { rodents := true, forPlants := true, qualified := true }

theorem collide : Collide serviceMay veterinaryOnly witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .plantService, rfl, fun h => h rfl⟩

/-- The earlier law is the special one, the later the general one. -/
theorem unsettled : ¬ Settled serviceMay veterinaryOnly ∧ ¬ Settled veterinaryOnly serviceMay :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.1, ⟨true, false, true⟩, rfl, fun h => Bool.noConfusion h.2.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a plant protection institute that meets the conditions of ZZZB čl. 61, but is no veterinary organisation, destroys the mice in a store of seed. ZZZB makes that a task it may do; ZDŽ gives every destruction of
rodents to registered veterinary organisations and treats killing contrary to that as cruelty. -/
theorem conflict : GenuineConflict serviceMay veterinaryOnly :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- The first reading not taken: čl. 15 st. 2 names who usually does the work and reserves nothing. -/
def notReserved : Norm Job Doer :=
  { veterinaryOnly with deontic := .permission fun _ c => c = .veterinary }

theorem no_collision_if_not_reserved (s : Job) : ¬ Collide serviceMay notReserved s :=
  fun h => h.2.2

/-- The second reading not taken: the service may do rodent control only as other laws allow, so through a veterinary organisation. -/
def subjectToWelfareLaw : Norm Job Doer :=
  { serviceMay with deontic := .permission fun _ c => c = .veterinary }

theorem no_collision_if_subject_to_welfare_law (s : Job) : ¬ Collide subjectToWelfareLaw veterinaryOnly s :=
  fun ⟨_, _, _, hc, hn⟩ => hn (fun h => Doer.noConfusion (hc.symm.trans h))

/-- The third reading not taken: čl. 61 compared whole, with every task of the public service. -/
def allTasks : Norm Job Doer :=
  { serviceMay with scope := fun s => s.forPlants = true ∧ s.qualified = true }

/-- Then the conditions cross and the later ZDŽ prevails. -/
theorem settled_if_compared_whole : Settled veterinaryOnly allTasks := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact not_moreSpecific_of (a := allTasks) (b := veterinaryOnly) (t := ⟨false, true, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h) p.2.2
  | posterior => exact absurd p.2.2.2.2 (by decide)
  | superior =>
    rcases p.1 with ⟨_, p⟩ | ⟨_, p, _⟩ | p
    · exact absurd p (by decide)
    · exact absurd p (by decide)
    · exact p
  | express =>
    rcases p with p | p
    · exact p
    · exact p.1

end BihLaw.Findings.Bih2851
