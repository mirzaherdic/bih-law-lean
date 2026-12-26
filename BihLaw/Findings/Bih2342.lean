import BihLaw.Defeasible

/-!
# BIH-2342: entry, correction and change of register data: outside the data protection law (FBiH Zakon o matičnim knjigama čl. 69) vs every controller keeps a record of its processing (state Zakon o zaštiti ličnih podataka čl. 5 st. 1, 32 st. 1)

Formalized in MH-1769.

* Register law čl. 69: 'Primjena Zakona o zaštiti ličnih podataka odnosi se samo na slučajeve izdavanja, korištenja i čuvanja ličnih podataka iz matičnih knjiga, a
  upis, ispravka i promjena podataka u matičnim knjigama … obavljaju se isključivo na način utvrđen u članu 2. stav 3. ovog zakona u okviru provedenog upravnog
  postupka.' It names the law without a gazette, so it is read as the law of that title in force.
* Data law čl. 5 st. 1: it applies to automated processing and to data in a filing system ('zbirka ličnih podataka'); čl. 4 tač. c: processing is also 'prikupljanje,
  evidentiranje, … izmjena'; čl. 4 tač. h, i, čl. 6 st. 1: the controller may be an executive body at any level.
* Čl. 32 st. 1: 'Svaki kontrolor podataka … vodi evidenciju aktivnosti obrade za koje je odgovoran.' St. 5 frees an organisation with fewer than 250 employees, but
  not 'ako obrada nije povremena'.

**Restriction by a special law.** Čl. 25 st. 1 lets a special law restrict 'obim prava i obaveza iz člana 7, čl. 14. do 24. ovog zakona i člana 36.' under conditions.
Čl. 32 is not on that list, so whether čl. 69 meets the conditions does not matter here. For the duty to inform (čl. 15 st. 1), which is on it, it does
(`collide_information`).

**Dates.** The state law applies after 210 days from 8. 3. 2025 (čl. 120: 'primjenjuje se nakon isteka 210 dana od dana stupanja na snagu'), so from 5. 10. 2025.
Čl. 116 st. 2: 'Kontrolori podataka i obrađivači koji su započeli obrade ličnih podataka dužni su te obrade uskladiti s ovim zakonom u roku od dvije godine od
njegovog stupanja na snagu.' Read widely, in favour of the controller: processing begun before that day is not measured by the law until 8. 3. 2027 (`alignment`, an
exception). Čl. 116 st. 1 tells lawmakers to align other laws in the same time. It says
neither that the unaligned provision prevails nor that the state law waits, so it suspends nothing.

**Priority.** Two legal orders: no rule of one order reconciles them.
-/

namespace BihLaw.Findings.Bih2342

open BihLaw

/-- What is done with register data. -/
inductive Activity where
  | entry | correction | change | issuing | use | keeping
  deriving DecidableEq, Repr

/-- Processing of register data by a municipal registry service. -/
structure Processing where
  /-- the day, YYYYMMDD -/
  day : Nat
  activity : Activity
  /-- the processing had begun before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- wholly automated, or of data in a filing system (čl. 5 st. 1) -/
  inFilingSystem : Bool
  /-- number of employees (čl. 32 st. 5) -/
  employees : Nat
  /-- occasional processing (čl. 32 st. 5) -/
  occasional : Bool
  /-- likely high risk, special categories or criminal data (čl. 32 st. 5) -/
  risky : Bool
  deriving Repr

/-- What the registry service does. -/
structure Conduct where
  /-- it enters or changes the data as čl. 2 st. 3 of the register law says -/
  asRegisterLaw : Bool
  /-- the activity is in the record of processing activities -/
  inRecord : Bool
  /-- the person is given the information of čl. 15 st. 1 -/
  informs : Bool
  deriving Repr

def registerLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Čl. 69 (quoted above): for entry, correction and change the way of čl. 2 st. 3 is all that is asked; the data law does not apply. -/
def outside : Norm Processing Conduct :=
  { source := registerLaw "čl. 69"
    enacted := 20120511
    scope := fun p => p.activity = .entry ∨ p.activity = .correction ∨ p.activity = .change
    deontic := .permission fun _ c => c.asRegisterLaw = true }

/-- Čl. 116 st. 2 (quoted above). -/
def alignment : Exception Processing :=
  { source := dataLaw "čl. 116 st. 2", holds := fun p => p.begunBefore = true ∧ p.day < 20270308 }

/-- Čl. 32 st. 5: small organisations. -/
def small : Exception Processing :=
  { source := dataLaw "čl. 32 st. 5", holds := fun p => p.employees < 250 ∧ p.occasional = true ∧ p.risky = false }

/-- Čl. 32 st. 1 with čl. 5 st. 1 (quoted above). -/
def keepRecord : Norm Processing Conduct :=
  { source := dataLaw "čl. 32 st. 1"
    enacted := 20250308
    scope := fun p => 20251005 ≤ p.day ∧ p.inFilingSystem = true
    exceptions := [alignment, small]
    deontic := .duty fun _ c => c.inRecord = true }

/-- A registry service starts a new electronic birth register in 2026 and enters a birth in it. -/
def witness : Processing :=
  { day := 20260601, activity := .entry, begunBefore := false, inFilingSystem := true, employees := 60, occasional := false, risky := false }

theorem collide_of (p : Processing) (ha : outside.scope p) (hb : keepRecord.scope p) (h1 : ¬ alignment.holds p) (h2 : ¬ small.holds p) :
    Collide outside keepRecord p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, ⟨hb, ?_⟩, ⟨true, false, false⟩, rfl, by simp⟩
  intro e he
  simp only [keepRecord, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h1
  · exact h2

theorem unsettled : ¬ Settled outside keepRecord ∧ ¬ Settled keepRecord outside :=
  unsettled_of_order_ne (by simp [outside, keepRecord, registerLaw, dataLaw]) (fun h => h) (fun h => h)

/-- The witness in words: a municipal registry service with 60 employees starts a new electronic birth register in June 2026 and enters births in it every day. Čl. 69
says that the data law does not apply to entry, so the service may leave it out of its record of processing. The state law wants every activity recorded. -/
theorem conflict : GenuineConflict outside keepRecord :=
  ⟨witness, collide_of _ (Or.inl rfl) (by simp [keepRecord, witness]) (by simp [alignment, witness]) (by simp [small, witness]), unsettled⟩

/-! ## Controls -/

/-- From 8. 3. 2027 registers begun earlier collide too, also if čl. 116 st. 1 were read as suspending the state law against older laws until then. -/
theorem conflict_after_alignment (p : Processing) (hd : 20270308 ≤ p.day) (ha : outside.scope p) (hf : p.inFilingSystem = true)
    (ho : p.occasional = false) : GenuineConflictAt outside keepRecord p :=
  ⟨collide_of p ha ⟨by omega, hf⟩ (fun h => by have := h.2; omega) (fun h => by have h2 := h.2.1; rw [ho] at h2; cases h2), unsettled⟩

/-- Until then a register begun earlier collides with nothing. -/
theorem no_collision_while_aligning (p : Processing) (h : alignment.holds p) : ¬ Collide outside keepRecord p :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) h

/-- Issuing, use and keeping are left to the data law. -/
theorem no_collision_for_issuing (p : Processing) (h : p.activity = .issuing) : ¬ Collide outside keepRecord p := by
  intro hc
  have := hc.1.1
  simp [outside, h] at this

/-- Čl. 15 st. 1: the person is informed when the data are collected. `restricted`: čl. 69 is a valid restriction under čl. 25 st. 1. -/
def inform (restricted : Prop) : Norm Processing Conduct :=
  { source := dataLaw "čl. 15 st. 1"
    enacted := 20250308
    scope := fun p => 20251005 ≤ p.day ∧ p.inFilingSystem = true
    exceptions := [alignment, { source := dataLaw "čl. 25 st. 1", holds := fun _ => restricted }]
    deontic := .duty fun _ c => c.informs = true }

/-- The duty to inform collides only if čl. 69 is no valid restriction. -/
theorem collide_information (restricted : Prop) : Collide outside (inform restricted) witness ↔ ¬ restricted := by
  constructor
  · intro hc hr
    exact hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) hr
  · intro hr
    refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨by simp [inform, witness], ?_⟩, ⟨true, false, false⟩, rfl, by simp⟩
    intro e he
    simp only [inform, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [alignment, witness]
    · exact hr

end BihLaw.Findings.Bih2342
