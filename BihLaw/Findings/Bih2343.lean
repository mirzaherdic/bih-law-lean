import BihLaw.Defeasible

/-!
# BIH-2343: mother without documents: identified by fingerprint for the birth report (FBiH Pravilnik o obrascima prijave rođenja djeteta čl. 5 st. 3) vs biometric identification forbidden without a law or consent (state Zakon o zaštiti ličnih podataka čl. 11 st. 1, 57a st. 1)

Formalized in MH-1769.

* Rulebook čl. 5 st. 3: 'Ako majka djeteta nema bilo koju ispravu iz stava 2. … zdravstvena ustanova treba zatražiti da kantonalno ministarstvo unutrašnjih poslova …
  utvrdi identitet majke putem uzimanja otiska prsta majke ili na drugi način.' The ministry may choose. The purpose is the entry in the register (čl. 1, 2).
* Data law čl. 11 st. 1: processing of 'biometrijskih podataka u svrhu jedinstvene identifikacije lica … je zabranjena'; čl. 4 tač. r: such data are obtained 'posebnom
  tehničkom obradom', 'kao što su fotografije lica ili daktiloskopski podaci'.

**Exceptions of the ban** (čl. 11 st. 2): explicit consent (tač. a); vital interests of a person who cannot consent (tač. c); an important public interest 'na osnovu zakona'
with safeguards (tač. g). The others (labour and social security law, associations, published data, legal claims, medicine, public health, archives) do not fit the
purpose of the rulebook. Čl. 5 st. 3: Part Two does not apply to a competent authority that acts to prevent or prosecute crime.

**Čl. 57a st. 1** also asks for a law, or for need to protect persons, property and secrets, or to identify users of services (then st. 2 wants explicit consent). It
adds conditions (čl. 11 st. 4) and lifts no ban of čl. 11.

**No law for this purpose was found.** The register law does not name fingerprints. The police laws of the cantons let the police establish the identity of a person
without documents by forensic means (Kanton Sarajevo čl. 13 and Bosansko-podrinjski kanton čl. 14 name 'daktiloskopiranje', the others do not), but as a police power
'radi sprečavanja krivičnih djela, prekršaja i održavanja javnog reda i mira' and other police tasks (KS čl. 10), towards the persons whose identity may be
checked (KS čl. 11). A patient reported by a hospital is none of them. If a canton's law reaches her with safeguards, nothing collides (`no_collision_if_law`).

**Dates.** The state law applies after 210 days from 8. 3. 2025 (čl. 120: 'primjenjuje se nakon isteka 210 dana od dana stupanja na snagu'), so from 5. 10. 2025.
Čl. 116 st. 2: 'Kontrolori podataka i obrađivači koji su započeli obrade ličnih podataka dužni su te obrade uskladiti s ovim zakonom u roku od dvije godine od
njegovog stupanja na snagu.' Read widely, in favour of the controller: processing begun before that day is not measured by the law until 8. 3. 2027 (`alignment`, an
exception). Čl. 116 st. 1 gives the same time for aligning 'odredbe drugih zakona'; a rulebook is no law, and an order to align suspends nothing.

**Priority.** A bylaw of one legal order against a law of another: nothing reconciles them.
-/

namespace BihLaw.Findings.Bih2343

open BihLaw

/-- A mother whose identity the cantonal ministry is asked to establish. -/
structure Mother where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- this processing had begun before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- she has no document of čl. 5 st. 2 of the rulebook -/
  withoutDocuments : Bool
  /-- explicit consent to the fingerprint -/
  consents : Bool
  /-- a law provides for it for an important public interest, with safeguards (čl. 11 st. 2 tač. g) -/
  lawWithSafeguards : Bool
  /-- vital interests are at stake and she cannot consent -/
  vitalInterest : Bool
  /-- the ministry acts to prevent or prosecute crime (čl. 5 st. 3) -/
  crimePurpose : Bool
  deriving Repr

/-- How her identity is established. -/
inductive Means where
  | fingerprint
  | otherWay
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
    gazette := "Službene novine Federacije BiH 68/12, 83/14", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Rulebook čl. 5 st. 3 (quoted above): the fingerprint or another way. -/
def mayTakePrint : Norm Mother Means :=
  { source := rulebook "čl. 5 st. 3"
    enacted := 20120816
    scope := fun m => m.withoutDocuments = true
    deontic := .permission fun _ _ => True }

def exceptions : List (Exception Mother) :=
  [{ source := dataLaw "čl. 116 st. 2", holds := fun m => m.begunBefore = true ∧ m.day < 20270308 },
   { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun m => m.consents = true },
   { source := dataLaw "čl. 11 st. 2 tač. c", holds := fun m => m.vitalInterest = true },
   { source := dataLaw "čl. 11 st. 2 tač. g", holds := fun m => m.lawWithSafeguards = true },
   { source := dataLaw "čl. 5 st. 3", holds := fun m => m.crimePurpose = true }]

/-- Data law čl. 11 st. 1 (quoted above). -/
def noBiometrics : Norm Mother Means :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun m => 20251005 ≤ m.day
    exceptions := exceptions
    deontic := .duty fun _ x => x ≠ .fingerprint }

def witness : Mother :=
  { day := 20260601, begunBefore := false, withoutDocuments := true, consents := false, lawWithSafeguards := false, vitalInterest := false
    crimePurpose := false }

/-- The witness in words: in June 2026 a woman without any document gives birth in a hospital of a canton whose ministry has not taken prints of mothers before. She does
not consent to a fingerprint and is suspected of nothing. The rulebook lets the ministry identify her by it; the state law forbids it. -/
theorem conflict : GenuineConflict mayTakePrint noBiometrics := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨by simp [noBiometrics, witness], ?_⟩, .fingerprint, trivial, fun h => h rfl⟩,
    unsettled_of_rank_ne (by simp [mayTakePrint, noBiometrics, rulebook, dataLaw]) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [noBiometrics, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl <;> simp [witness]

/-! ## Controls -/

/-- Where a law with safeguards provides for the fingerprint, nothing collides. -/
theorem no_collision_if_law (m : Mother) (h : m.lawWithSafeguards = true) : ¬ Collide mayTakePrint noBiometrics m :=
  fun hc => hc.2.1.2 { source := dataLaw "čl. 11 st. 2 tač. g", holds := fun m => m.lawWithSafeguards = true }
    (by simp [noBiometrics, exceptions]) h

/-- Nor where she explicitly consents. -/
theorem no_collision_if_consent (m : Mother) (h : m.consents = true) : ¬ Collide mayTakePrint noBiometrics m :=
  fun hc => hc.2.1.2 { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun m => m.consents = true } (by simp [noBiometrics, exceptions]) h

end BihLaw.Findings.Bih2343
