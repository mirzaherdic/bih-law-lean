import BihLaw.Defects

/-!
# BIH-3989 (rejected): a natural person founding a college in Unsko-sanski kanton, and the founder's registration and existing study programmes (Zakon o visokom obrazovanju čl. 36 st. 1 with čl. 35)

Recorded as an `impossible_duty` (MH-3021), rejected in MH-3216. Zakon o visokom obrazovanju na području Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 26/24.

**The text.**
* čl. 36 st. 1: 'Osnivač visokoškolske ustanove podnosi zahtjev Ministarstvu za osnivanje nove visokoškolske ustanove uz koji obavezno prilaže elaborat o osnivanju, dokaze o urednoj finansijskoj i poslovnoj historiji, dokaz
  o nekažnjavanju, zatim registraciju i dokaz o strukturi postojećih studijskih programa, …'.
* čl. 35 st. 2: a domestic higher education institution registered for at least five years, an institution registered in education for at least ten, a foreign legal person registered for at least ten, or a foreign legal person
  together with a domestic institution, registered for at least five. St. 4: a foreign accredited university that has carried on a registered activity for at least 20 years.
* čl. 35 st. 3: a higher education institution must first have brought a generation of students through at least five study programmes.
* čl. 35 st. 5: a college may be founded by a legal or natural person 'koje ima minimalno deset godina iskustva u obrazovanju ili istraživanju te urednu finansijsku i poslovnu historiju'. St. 6 bars a natural person with
  certain convictions.
* The Minister's rulebook under čl. 36 st. 5 (Službeni glasnik Unsko-sanskog kantona 19/26) čl. 8 st. 2 repeats the list; st. 3 asks each founder of čl. 35 st. 2 and 4 for 'dokaz o registraciji'; st. 5 asks the founder of
  a college for proofs of the experience and the orderly history ('o čemu prilaže dokaze') and names no registration.

**Why the candidate is rejected** (`Reading.whereRequired`). The papers of čl. 36 st. 1 prove that the founder meets čl. 35 (čl. 38 tač. b: 'dokaz o ispunjenosti zakonskih uslova u odnosu na podnosioca zahtjeva'), and čl. 35
has different conditions for different founders. Registration is a condition under st. 2 and 4, study programmes already run under st. 3; for a natural person under st. 5 neither is, so there is nothing these two papers
could prove. Read so, every founder čl. 35 admits can enclose what is asked (`not_impossible`), and the two papers keep their cases (`keeps_registration`, `keeps_programmes`). This is an inference: čl. 36 st. 1 speaks of
every founder and has no words such as 'po potrebi'. BIH-2933 read a certificate of a fact asked for only in some kinds of a thing in the same way.

**Control.** By its letter for every founder, čl. 36 st. 1 could not be met by a natural person who is not registered and runs no programmes (`impossible_if_literal`).

Modelling choices. The Canton as founder of a public institution (čl. 35 st. 1) is left out. Whether a foreign legal person of st. 2 that is itself a higher education institution falls under st. 3 is left open: no programmes
are asked of it here. 'Postojećih' is read as programmes that the founder already runs, the reading least favourable to the rejection.
-/

namespace BihLaw.Findings.Bih3989

/-- The private founders of čl. 35. -/
inductive Founder where
  /-- st. 2: 'domaća visokoškolska ustanova' -/
  | domesticHigherEducation
  /-- st. 2: 'ustanova registrovana za obavljanje djelatnosti u oblasti obrazovanja' -/
  | educationInstitution
  /-- st. 2: 'strano pravno lice' -/
  | foreignLegalPerson
  /-- st. 2: 'strano pravno lice zajedno sa domaćom visokoškolskom ustanovom' -/
  | foreignWithDomestic
  /-- st. 4: 'strani akreditovani univerzitet' -/
  | foreignUniversity
  /-- st. 5: a domestic or foreign legal person, for a college -/
  | collegeLegalPerson
  /-- st. 5: a domestic or foreign natural person, for a college -/
  | collegeNaturalPerson
  deriving DecidableEq, Repr

/-- Registration is a condition for the founder: čl. 35 st. 2 and 4, not st. 5. -/
def Founder.mustBeRegistered : Founder → Bool
  | .collegeLegalPerson => false
  | .collegeNaturalPerson => false
  | _ => true

/-- Study programmes already run are a condition: čl. 35 st. 3. -/
def Founder.mustHaveProgrammes : Founder → Bool
  | .domesticHigherEducation => true
  | _ => false

/-- Years asked for: of registration (st. 2, 4) or of experience (st. 5). -/
def Founder.minYears : Founder → Nat
  | .domesticHigherEducation => 5
  | .foreignWithDomestic => 5
  | .foreignUniversity => 20
  | _ => 10

structure Application where
  founder : Founder
  /-- whole years of registration, or of experience in education or research under st. 5 -/
  years : Nat
  /-- registered for an activity in education -/
  registered : Bool
  /-- study programmes the founder already runs -/
  programmes : Nat
  /-- 'urednu finansijsku i poslovnu historiju' -/
  orderlyHistory : Bool
  /-- barred by čl. 35 st. 6 -/
  barred : Bool
  /-- the institution to be founded is a college -/
  college : Bool
  deriving DecidableEq, Repr

/-- What is enclosed with the application. -/
structure Enclosures where
  /-- the founder's registration -/
  registration : Bool
  /-- proof of the structure of the existing study programmes -/
  programmeStructure : Bool
  /-- everything else čl. 36 st. 1 lists, which any founder can obtain -/
  rest : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- every paper from every founder -/
  | literal
  /-- each paper where čl. 35 makes what it proves a condition -/
  | whereRequired
  deriving DecidableEq, Repr

def RegistrationAsked : Reading → Application → Prop
  | .literal, _ => True
  | .whereRequired, a => a.founder.mustBeRegistered = true

def ProgrammesAsked : Reading → Application → Prop
  | .literal, _ => True
  | .whereRequired, a => a.founder.mustHaveProgrammes = true

/-- A founder čl. 35 admits (quoted above). -/
def Admitted (a : Application) : Prop :=
  a.founder.minYears ≤ a.years ∧ a.barred = false ∧ a.orderlyHistory = true ∧
  (a.founder.mustBeRegistered = true → a.registered = true) ∧
  (a.founder.mustHaveProgrammes = true → 5 ≤ a.programmes) ∧
  (a.founder.mustBeRegistered = false → a.college = true)

/-- The papers can exist: a registration only of who is registered, a structure of existing programmes only where there are some. -/
def Possible (a : Application) (e : Enclosures) : Prop :=
  (e.registration = true → a.registered = true) ∧ (e.programmeStructure = true → 0 < a.programmes)

/-- čl. 36 st. 1 (quoted above). Conditions encoded: an application by a founder čl. 35 admits. Compliant: the papers asked for are enclosed, and only papers that can exist. -/
def enclose (r : Reading) : Norm Application Enclosures :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article := "čl. 36 st. 1" }
    scope := Admitted
    deontic := .duty fun a e => e.rest = true ∧ (RegistrationAsked r a → e.registration = true) ∧
      (ProgrammesAsked r a → e.programmeStructure = true) ∧ Possible a e }

/-- **The rejection.** With each paper asked where čl. 35 makes what it proves a condition, every founder čl. 35 admits can comply. -/
theorem not_impossible : ¬ ImpossibleDuty (enclose .whereRequired) :=
  not_impossibleDuty_of_meetable (n := enclose .whereRequired) rfl fun a h =>
    ⟨⟨a.founder.mustBeRegistered, a.founder.mustHaveProgrammes, true⟩, rfl, fun hr => hr, fun hp => hp,
      h.1.2.2.2.1, fun hp => Nat.lt_of_lt_of_le (by decide) (h.1.2.2.2.2.1 hp)⟩

/-- A founder of st. 2 or 4 still has to enclose its registration. -/
theorem keeps_registration (a : Application) (h : a.founder.mustBeRegistered = true) : RegistrationAsked .whereRequired a := h

/-- A domestic higher education institution still has to prove its existing programmes. -/
theorem keeps_programmes (a : Application) (h : a.founder = .domesticHigherEducation) : ProgrammesAsked .whereRequired a := by
  show a.founder.mustHaveProgrammes = true
  rw [h]; rfl

/-- A researcher with twelve years of work, an orderly history and no bar applies to found a college. -/
def researcher : Application :=
  { founder := .collegeNaturalPerson, years := 12, registered := false, programmes := 0, orderlyHistory := true, barred := false,
    college := true }

theorem researcher_admitted : Admitted researcher :=
  ⟨by decide, rfl, rfl, fun h => Bool.noConfusion h, fun h => Bool.noConfusion h, fun _ => rfl⟩

/-- Control, the reading **not** taken: with every paper asked of every founder, the researcher could not comply. -/
theorem impossible_if_literal : ImpossibleDuty (enclose .literal) :=
  ⟨researcher, Norm.applies_of_no_exceptions rfl researcher_admitted,
    fun _ hc => Bool.noConfusion (hc.2.2.2.1 (hc.2.1 trivial))⟩

end BihLaw.Findings.Bih3989
