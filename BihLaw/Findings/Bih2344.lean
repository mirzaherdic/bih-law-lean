import BihLaw.Defeasible

/-!
# BIH-2344: door of the register server room: a biometric reader among the devices to choose from (FBiH Pravilnik o tehničkoj zaštiti čl. 9 tač. 1) vs biometric entry of employees only by law, or beside another way and with consent (state Zakon o zaštiti ličnih podataka čl. 57b, 11 st. 1)

Formalized in MH-1769.

* Rulebook čl. 9 st. 1 tač. 1: the municipality is to provide 'da se prema mogućnostima na ulaznim vratima ugradi uređaj za autentifikaciju namještenika i državnih službenika
  (čitanje kartica, PIN kod ili biometrijski podatak)'. 'Ili' leaves the choice of device to it, and no condition is attached.
* Data law čl. 57b: 'Dopuštena je obrada biometrijskih podataka zaposlenika u svrhu evidentiranja radnog vremena i radi ulaska i izlaska iz službenih prostorija, ako je
  propisano zakonom ili ako se takva obrada provodi kao alternativa drugom rješenju …, uz uslov da je zaposlenik dao izričitu saglasnost'. Outside these cases the ban of
  čl. 11 st. 1 stands ('biometrijskih podataka u svrhu jedinstvene identifikacije lica … je zabranjena').

**Which cases are free.** A law that prescribes it, read without consent (the reading that frees more), or another way beside it and explicit consent. The rulebook is no law;
the register law only asks for protection from unauthorised persons (čl. 58 st. 2). Čl. 57a st. 1 allows what is necessary to protect property, but čl. 57b is the rule for
employees and doors, and čl. 57a lifts no ban of čl. 11, whose exceptions (st. 2) need consent or a law here.

**Dates.** The state law applies after 210 days from 8. 3. 2025 (čl. 120: 'primjenjuje se nakon isteka 210 dana od dana stupanja na snagu'), so from 5. 10. 2025.
Čl. 116 st. 2: 'Kontrolori podataka i obrađivači koji su započeli obrade ličnih podataka dužni su te obrade uskladiti s ovim zakonom u roku od dvije godine od
njegovog stupanja na snagu.' Read widely, in favour of the controller: processing begun before that day is not measured by the law until 8. 3. 2027 (`alignment`, an
exception). Čl. 116 st. 1 gives the same time for aligning 'odredbe drugih zakona'; a rulebook is no law, and an order to align suspends nothing.

**Priority.** A bylaw of one legal order against a law of another: nothing reconciles them.
-/

namespace BihLaw.Findings.Bih2344

open BihLaw

/-- An employee of the registry service at the door of the server room. -/
structure Door where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- the municipality has the means for a device ('prema mogućnostima') -/
  feasible : Bool
  /-- a law prescribes biometric entry -/
  lawPrescribes : Bool
  /-- another way of entry is offered beside it -/
  otherWay : Bool
  /-- the employee explicitly consented -/
  consents : Bool
  deriving Repr

/-- The device by which the employee is let in. -/
inductive Device where
  | card | pin | biometric
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra",
    gazette := "Službene novine Federacije BiH 68/12, 59/13", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Rulebook čl. 9 st. 1 tač. 1 (quoted above): any of the three devices. -/
def anyDevice : Norm Door Device :=
  { source := rulebook "čl. 9 tač. 1"
    enacted := 20120823
    scope := fun d => d.feasible = true
    deontic := .permission fun _ _ => True }

def exceptions : List (Exception Door) :=
  [{ source := dataLaw "čl. 116 st. 2", holds := fun d => d.begunBefore = true ∧ d.day < 20270308 },
   { source := dataLaw "čl. 57b", holds := fun d => d.lawPrescribes = true },
   { source := dataLaw "čl. 57b", holds := fun d => d.otherWay = true ∧ d.consents = true }]

/-- Data law čl. 11 st. 1 with čl. 57b (quoted above). -/
def noBiometricDoor : Norm Door Device :=
  { source := dataLaw "čl. 57b"
    enacted := 20250308
    scope := fun d => 20251005 ≤ d.day
    exceptions := exceptions
    deontic := .duty fun _ x => x ≠ .biometric }

def witness : Door :=
  { day := 20260601, begunBefore := false, feasible := true, lawPrescribes := false, otherWay := false, consents := false }

/-- The witness in words: in June 2026 a municipality puts a fingerprint reader, and nothing else, on the door of its server room. A registrar does not consent. The
rulebook lets the municipality choose that device; the state law forbids letting the registrar in by it. -/
theorem conflict : GenuineConflict anyDevice noBiometricDoor := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨by simp [noBiometricDoor, witness], ?_⟩, .biometric, trivial, fun h => h rfl⟩,
    unsettled_of_rank_ne (by simp [anyDevice, noBiometricDoor, rulebook, dataLaw]) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [noBiometricDoor, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-! ## Controls -/

/-- With a card beside the reader and the employee's explicit consent nothing collides. -/
theorem no_collision_with_choice (d : Door) (h : d.otherWay = true ∧ d.consents = true) : ¬ Collide anyDevice noBiometricDoor d :=
  fun hc => hc.2.1.2 { source := dataLaw "čl. 57b", holds := fun d => d.otherWay = true ∧ d.consents = true }
    (by simp [noBiometricDoor, exceptions]) h

/-- Consent alone, without another way, is not enough. -/
theorem collide_without_other_way : Collide anyDevice noBiometricDoor { witness with consents := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨by simp [noBiometricDoor, witness], ?_⟩, .biometric, trivial, fun h => h rfl⟩
  intro e he
  simp only [noBiometricDoor, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

end BihLaw.Findings.Bih2344
