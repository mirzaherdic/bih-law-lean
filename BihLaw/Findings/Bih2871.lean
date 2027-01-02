import BihLaw.Defeasible

/-!
# BIH-2871: artificial insemination and disinfection by a veterinary technician: on a veterinarian's order (FBiH Zakon o veterinarstvu čl. 111 st. 3), or only by a veterinarian (state law čl. 52 st. 4)

Formalized in MH-2016 from Službene novine Federacije BiH 46/00 and Službeni glasnik BiH 34/02.

Modelling choices.
* **The assistant.** State čl. 52 st. 4 makes one exception, emergency help. But čl. 3 tač. 57 defines the 'veterinarski asistent', who 'pod kontrolom veterinara, obavlja pojedinačne veterinarske poslove', and čl. 45 tač. 13
  has assistants trained; if čl. 52 st. 4 reached them too, they could do nothing. So the definition is written as an exception of the ban, for a task done under a veterinarian's control. That is an inference, in favour of
  agreement between the laws.
* **The conflict remains.** FBiH čl. 111 st. 3 asks for the veterinarian's order and the rules of the profession, not for control: st. 4 writes 'prema uputstvima i pod nadzorom' for the aides and st. 3 does not, and a
  technician gets a licence for independent work after the exam (čl. 113 st. 3, čl. 115 st. 4). So the witness works on an order and without control. Without the exception the laws also collide for a technician under
  control (`conflict_without_assistants`).
* **The doubt: 'obavljati djelatnost'.** If čl. 52 st. 4 only said who may carry on the activity, and not whose hands do each task, nothing would collide (`no_collision_if_only_running_the_activity`). Against that: čl. 62
  st. 4 says that in veterinary organisations, which carry on the activity, a veterinarian performs it, and čl. 52 st. 4 excepts emergency help, which is a single intervention (čl. 3 tač. 9).
* **Priority**: two legal orders. State čl. 99 orders the entities to bring 46/00 into line within a year and is no clause by which 46/00 gives way.
-/

namespace BihLaw.Findings.Bih2871

open BihLaw

inductive Worker where
  | veterinarian
  /-- 'veterinarski tehničar'. -/
  | technician
  | other
  deriving DecidableEq, Repr

inductive Task where
  /-- State čl. 51 tač. 7: '… i osjemenjivanje'. -/
  | insemination
  /-- State čl. 51 tač. 35: 'izvođenje dezinfekcije, dezinsekcije i deratizacije'. -/
  | disinfection
  deriving DecidableEq, Repr

/-- A worker of a veterinary organisation that meets the conditions (state čl. 39) is to do a task. -/
structure Case where
  worker : Worker
  task : Task
  /-- 'prema nalogu doktora veterinarske medicine'. -/
  ordered : Bool
  /-- 'prema pravilima struke'. -/
  byProfessionalRules : Bool
  /-- 'pod kontrolom veterinara' (state čl. 3 tač. 57). -/
  underControl : Bool
  /-- 'hitna veterinarska pomoć': removes an immediate danger to the animal's life (state čl. 3 tač. 9). -/
  emergencyHelp : Bool
  /-- The worker has the permit and the registration of state čl. 52 st. 3 for supplying medicines and disinfectants. -/
  supplierPermit : Bool
  deriving Repr

/-- FBiH čl. 111 st. 3: 'Poslove tehničke prirode, umjetno osjemenjivanje, dezinfekciju, dezinsekciju i deratizaciju, … obavljaju veterinarski tehničari, prema nalogu doktora veterinarske medicine i prema pravilima
struke.' Conduct: whether the worker does the task. -/
def technicianMay : Norm Case Bool :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu"
                gazette := "Službene novine Federacije BiH 46/00", article := "čl. 111 st. 3" }
    enacted := 20001110
    scope := fun s => s.worker = .technician ∧ s.ordered = true ∧ s.byProfessionalRules = true
    deontic := .permission fun _ done => done = true }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 34/02", article }

/-- Čl. 52 st. 4: '… osim pružanja hitne veterinarske pomoći.' -/
def emergency : Exception Case :=
  { source := stateLaw "čl. 52 st. 4", holds := fun s => s.emergencyHelp = true }

/-- Čl. 52 st. 3: persons with a permit for supplying medicines 'mogu provoditi dezinfekciju, dezinsekciju i deratizaciju'. -/
def suppliers : Exception Case :=
  { source := stateLaw "čl. 52 st. 3", holds := fun s => s.task = .disinfection ∧ s.supplierPermit = true }

/-- Čl. 3 tač. 57: 'veterinarski asistent je fizičko lice, koje pod kontrolom veterinara, obavlja pojedinačne veterinarske poslove' (an inference, see above). -/
def assistants : Exception Case :=
  { source := stateLaw "čl. 3 tač. 57", holds := fun s => s.underControl = true }

/-- State čl. 52 st. 4: 'Veterinarske djelatnosti iz člana 51. može obavljati jedino veterinar, osim pružanja hitne veterinarske pomoći.' Both tasks are in čl. 51 (tač. 7, 35). -/
def onlyVeterinarian : Norm Case Bool :=
  { source := stateLaw "čl. 52 st. 4, čl. 51 st. 1 tač. 7, 35"
    enacted := 20021130
    scope := fun s => s.worker ≠ .veterinarian
    exceptions := [emergency, suppliers, assistants]
    deontic := .duty fun _ done => done = false }

/-- A technician with a licence inseminates a cow on a veterinarian's order; no veterinarian controls the work. -/
def witness : Case :=
  { worker := .technician, task := .insemination, ordered := true, byProfessionalRules := true, underControl := false
    emergencyHelp := false, supplierPermit := false }

/-- **BIH-2871.** Witness: a veterinarian orders the insemination of a cow, and a technician of the same organisation does it alone, by the rules of the profession. The FBiH law gives this work to technicians on an
order. The technician is no veterinarian, the work is among the activities of čl. 51, it is no emergency help, and nobody controls it, so the state law forbids it. -/
theorem conflict : GenuineConflict technicianMay onlyVeterinarian := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨fun h => Worker.noConfusion h, fun e he hs => ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  simp only [onlyVeterinarian, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion hs
  · exact Task.noConfusion hs.1
  · exact Bool.noConfusion hs

/-- The same for disinfection, by a technician without the permit of čl. 52 st. 3. -/
theorem conflict_disinfection :
    Collide technicianMay onlyVeterinarian { witness with task := .disinfection } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨fun h => Worker.noConfusion h, fun e he hs => ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩
  simp only [onlyVeterinarian, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion hs
  · exact Bool.noConfusion hs.2
  · exact Bool.noConfusion hs

/-! ## Controls -/

/-- Under a veterinarian's control nothing collides: the technician then works as an assistant. -/
theorem no_collision_under_control (s : Case) (h : s.underControl = true) : ¬ Collide technicianMay onlyVeterinarian s :=
  not_collide_of_defeated_right
    ⟨assistants, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl)), h⟩

/-- Čl. 52 st. 3 and 4 as written, without the inference from the definition of the assistant. -/
def literalBan : Norm Case Bool := { onlyVeterinarian with exceptions := [emergency, suppliers] }

/-- Then the laws collide also for a technician under control. -/
theorem conflict_without_assistants : GenuineConflictAt technicianMay literalBan { witness with underControl := true } := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨fun h => Worker.noConfusion h, fun e he hs => ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  simp only [literalBan, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.noConfusion hs
  · exact Task.noConfusion hs.1

/-- The reading not taken: čl. 52 st. 4 says who may carry on the activity and nothing of an employee's single task. -/
def onlyRunning : Norm Case Bool := { onlyVeterinarian with deontic := .duty fun _ _ => True }

theorem no_collision_if_only_running_the_activity (s : Case) : ¬ Collide technicianMay onlyRunning s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih2871
