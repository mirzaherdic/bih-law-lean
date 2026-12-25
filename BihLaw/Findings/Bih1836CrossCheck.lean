import BihLaw.Defeasible

/-!
# BIH-1836, second formalization (MH-1700): how an annulled entry is marked in the register

Written without sight of the first module. Texts read in `corpus/`: Zakon o matičnim knjigama (37/12, 80/14);
Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) tač. 1–5, 8, 14–28, 37–71, 82–85, 194–199.

* **Law**, čl. 53: "Podaci upisani u matične knjige ne smiju se precrtavati, brisati i prepravljati, već se mogu mijenjati
  samo na način utvrđen ovim zakonom."
* **Instruction**, tač. 45: "Poništavanje osnovnog upisa iz tač. 43 i 44. ovog uputstva matičar vrši precrtavanjem tog upisa
  dvjema unakrsnim linijama, a u rubriku "Naknadni upisi i zabilješke" stavlja zabilješku". Tač. 68 st. 3: "Na osnovu
  rješenja iz stava 1. ove tačke matičar će izvršiti poništenje naknadnih upisa tako što će sa dvije unakrsne linije
  precrtati sve rubrike osnovnog upisa, a u rubriku "Naknadni upisi i zabilješke" upisati sljedeće …"

**Are the data of an annulled entry still 'podaci upisani u matične knjige'?** Yes. Čl. 53 does not speak of valid data only.
The law uses the data of annulled entries: under čl. 51 st. 1 the first entry is updated 'podacima iz poništenih upisa'. The
reading not adopted, that čl. 53 protects only data in force, is `no_collision_if_only_valid_data`.

**Does the law provide for the crossing out?** Čl. 51 has the later entries annulled by a decision and does not say how that is
marked. Where the law does say it, for the entry of an adopted child (čl. 19 st. 4), the annulment 'matičar vrši zabilješkom':
by a note. A note alone meets čl. 53 (`note_alone_complies`).

**No clause gives way.** Tač. 4 says the law and the instruction 'međusobno dopunjuju'; čl. 79 st. 1 tač. 1) empowers the
minister to regulate the keeping of registers, without leave to depart from the law.
-/

namespace BihLaw.Findings.Bih1836CrossCheck

/-- The decision that annuls the entry. -/
inductive Ground where
  /-- tač. 43: the registry service, on a justified request of the party -/
  | partyRequest
  /-- tač. 44: the inspector -/
  | inspector
  /-- tač. 68 st. 1 (čl. 51 st. 1 of the law): the registry service, for a person entered several times -/
  | multipleEntries
  deriving DecidableEq

/-- An entry of a register and the decision on it. -/
structure Entry where
  /-- a basic entry, not one in the column for later entries and notes -/
  basic : Bool
  /-- a decision annuls the entry -/
  annulled : Bool
  ground : Ground
  /-- the decision is final ('pravosnažno') -/
  final : Bool
  /-- the person has an earlier entry in the same register of the same municipality or city -/
  laterThanFirst : Bool

/-- What the registrar does. -/
structure Marking where
  /-- crossed lines drawn through the entry -/
  crossLines : Nat
  erased : Bool
  overwritten : Bool
  noteMade : Bool

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uputstvo o načinu vođenja matičnih knjiga"
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
    article := article }

/-- Two crossed lines and the note. -/
def crossedOut : Deontic Entry Marking := .duty fun _ c => c.crossLines = 2 ∧ c.noteMade = true

/-- Tač. 45 st. 1. Conditions: a basic entry, annulled by a decision under tač. 43 or by the inspector's under tač. 44; the
decision is final (tač. 43 st. 2: 'kada rješenje postane pravosnažno'; for every decision tač. 40 st. 1). -/
def annulledOnRequestOrByInspector : Norm Entry Marking :=
  { source := instruction "čl. 45 st. 1"
    enacted := 20130704
    scope := fun s => s.basic = true ∧ s.annulled = true ∧
      s.final = true ∧ (s.ground = .partyRequest ∨ s.ground = .inspector)
    deontic := crossedOut }

/-- Tač. 68 st. 3. Conditions: a decision under st. 1 on a person entered several times in one register of one municipality
or city (tač. 67); the entry is a later one, annulled by it; what is crossed out are the columns of the basic entry;
the decision is final (tač. 40 st. 1). -/
def annulledLaterEntry : Norm Entry Marking :=
  { source := instruction "čl. 68 st. 3"
    enacted := 20130704
    scope := fun s => s.basic = true ∧ s.annulled = true ∧ s.final = true ∧ s.ground = .multipleEntries ∧
      s.laterThanFirst = true
    deontic := crossedOut }

/-- Čl. 53 st. 1. Condition: data entered in a register; every `Entry` holds such data. No exception. -/
def noCrossingOut : Norm Entry Marking :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o matičnim knjigama"
        gazette := "Službene novine Federacije BiH 37/12, 80/14"
        article := "čl. 53 st. 1" }
    enacted := 20120511
    scope := fun _ => True
    deontic := .duty fun _ c => c.crossLines = 0 ∧ c.erased = false ∧ c.overwritten = false }

theorem clash (s : Entry) : Deontic.Clash crossedOut noCrossingOut.deontic s :=
  fun _ hc => absurd (Eq.trans (Eq.symm hc.1.1) hc.2.1) (by decide)

/-- Wherever tač. 45 applies, it collides with čl. 53. -/
theorem conflict_everywhere (s : Entry) (h : annulledOnRequestOrByInspector.scope s) :
    GenuineConflictAt annulledOnRequestOrByInspector noCrossingOut s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, clash s⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Wherever tač. 68 st. 3 applies, it collides with čl. 53. -/
theorem conflict_everywhere_later (s : Entry) (h : annulledLaterEntry.scope s) :
    GenuineConflictAt annulledLaterEntry noCrossingOut s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, clash s⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On a party's request the registry service annuls a basic entry of birth, and its decision is final. -/
def witness : Entry :=
  { basic := true, annulled := true, ground := .partyRequest, final := true, laterThanFirst := false }

/-- **Tač. 45 of the instruction against čl. 53 of the law.** In the witness the entry was annulled by a final decision
(tač. 43), so tač. 45 has the registrar cross it out with two lines. Its data are entered in the register, and čl. 53
forbids crossing them out. -/
theorem conflict : GenuineConflict annulledOnRequestOrByInspector noCrossingOut :=
  ⟨witness, conflict_everywhere witness ⟨rfl, rfl, rfl, .inl rfl⟩⟩

/-- The second of two entries of one person in the register of births of one municipality, annulled for that reason. -/
def secondEntry : Entry :=
  { basic := true, annulled := true, ground := .multipleEntries, final := true, laterThanFirst := true }

/-- **Tač. 68 st. 3 of the instruction against čl. 53 of the law**, on the second entry of one person. -/
theorem conflict_later_entry : GenuineConflict annulledLaterEntry noCrossingOut :=
  ⟨secondEntry, conflict_everywhere_later secondEntry ⟨rfl, rfl, rfl, rfl, rfl⟩⟩

/-! ## Controls -/

/-- An annulment marked by a note alone, as in čl. 19 st. 4, meets čl. 53. -/
theorem note_alone_complies (s : Entry) :
    ∃ c : Marking, c.noteMade = true ∧ c.crossLines = 0 ∧ c.erased = false ∧ c.overwritten = false ∧
      ¬ Collide { noCrossingOut with deontic := .duty fun _ c => c.noteMade = true } noCrossingOut s :=
  ⟨⟨0, false, false, true⟩, rfl, rfl, rfl, rfl, fun h => h.2.2 ⟨0, false, false, true⟩ ⟨rfl, rfl, rfl, rfl⟩⟩

/-- The reading not adopted: čl. 53 protects only the data of entries in force. -/
theorem no_collision_if_only_valid_data (s : Entry) :
    ¬ Collide annulledOnRequestOrByInspector { noCrossingOut with scope := fun s => s.annulled = false } s ∧
      ¬ Collide annulledLaterEntry { noCrossingOut with scope := fun s => s.annulled = false } s := by
  constructor <;> intro h <;> exact absurd (Eq.trans (Eq.symm h.1.1.2.1) h.2.1.1) (by decide)

end BihLaw.Findings.Bih1836CrossCheck
