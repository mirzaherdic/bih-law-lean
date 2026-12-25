import BihLaw.Defeasible

/-!
# BIH-1835, second formalization (MH-1700): a wrong datum noticed before the basic entry is closed

Written without sight of the first module. Texts read in `corpus/`: Zakon o matičnim knjigama (37/12, 80/14);
Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) tač. 1–5, 8, 14–28, 37–71, 82–85, 194–199.

* **Law**, čl. 53: "Podaci upisani u matične knjige ne smiju se precrtavati, brisati i prepravljati, već se mogu mijenjati
  samo na način utvrđen ovim zakonom." Čl. 46 st. 1: "Greške koje je matičar primijetio prije zaključenja upisa u matičnu
  knjigu, koje se odnose na podatke iz rješenja ili javnih isprava na osnovu kojih je izvršen upis, matičar sam ispravlja o
  čemu se sastavlja zabilješka."
* **Instruction**, tač. 47: "Ispravka pogrešno upisanog podatka vrši se tako što se taj podatak treba staviti u zagradu i
  precrtati jednom linijom, a zatim na slobodnom prostoru iste rubrike upisati pravi podatak, … a u rubriku "Napomena" treba
  upisati odgovarajuću zabilješku prema tački 46. ovog uputstva."

**Is a datum 'upisan' before the entry is closed?** Yes. Čl. 53 makes no difference between open and closed entries, čl. 46
itself says the entry 'je izvršen' on the basis of the documents, and tač. 47 calls the datum 'pogrešno upisani podatak'.

**Does čl. 46 allow the crossing out?** Čl. 53 lets data be changed 'na način utvrđen ovim zakonom', and čl. 46 is such a way.
It provides a correction and a note, and says nothing of crossing out. Čl. 53 sets the change ('već') against crossing out,
so the permitted change is one without it. The law's rule can be followed: `law_can_be_followed` corrects the error with no line
drawn. The reading not adopted, čl. 46 as an exception to the whole of čl. 53, is `no_collision_if_art46_excepts`.

**No clause gives way.** Tač. 4 says the law and the instruction 'međusobno dopunjuju'; čl. 79 st. 1 tač. 1) empowers the
minister to regulate 'način vođenja matičnih knjiga', without leave to depart from the law.
-/

namespace BihLaw.Findings.Bih1835CrossCheck

/-- What was entered wrongly. -/
inductive Wrong where
  /-- a datum in a column of the entry -/
  | datum
  /-- the entry's serial number, for which tač. 47 has another rule: brackets, no line -/
  | serialNumber
  deriving DecidableEq

/-- An error in a register. -/
structure Error where
  wrong : Wrong
  /-- the registrar noticed it before the basic entry was closed -/
  beforeClosing : Bool
  /-- it concerns data from the decisions or public documents the entry was made from (čl. 46 st. 1) -/
  fromUnderlyingDocuments : Bool
  /-- so many columns are wrong that they cannot be corrected (tač. 48: another rule) -/
  tooManyColumns : Bool

/-- What the registrar does in the register. -/
structure Correction where
  bracketed : Bool
  /-- lines drawn through the datum -/
  linesThrough : Nat
  erased : Bool
  overwritten : Bool
  correctDatumWritten : Bool
  noteMade : Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14"
    article := article }

/-- Tač. 47 st. 1 with tač. 46, both under the heading 'Ispravka grešaka prije zaključenja osnovnog upisa'.

Conditions: a wrongly entered datum (not the serial number); before closing; an error 'predviđen[a] u članu 46. Zakona'
(tač. 46), so one in data from the underlying documents. Exception: tač. 48. -/
def crossOutOnce : Norm Error Correction :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Uputstvo o načinu vođenja matičnih knjiga"
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
        article := "čl. 47 st. 1" }
    enacted := 20130704
    scope := fun s => s.wrong = .datum ∧ s.beforeClosing = true ∧ s.fromUnderlyingDocuments = true
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .bylaw
            act := "Uputstvo o načinu vođenja matičnih knjiga"
            gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
            article := "čl. 48 st. 1" }
         holds := fun s => s.tooManyColumns = true }]
    deontic := .duty fun _ c => c.bracketed = true ∧ c.linesThrough = 1 ∧ c.correctDatumWritten = true ∧ c.noteMade = true }

/-- Čl. 53 st. 1, the prohibition. Condition: data entered in a register; every `Error` is in such data. No exception. The
second half ('samo na način utvrđen ovim zakonom') is `lawCorrection`. -/
def noCrossingOut : Norm Error Correction :=
  { source := lawSource "čl. 53 st. 1"
    enacted := 20120511
    scope := fun _ => True
    deontic := .duty fun _ c => c.linesThrough = 0 ∧ c.erased = false ∧ c.overwritten = false }

/-- Čl. 46 st. 1: the registrar corrects the error himself and makes a note. -/
def lawCorrection : Norm Error Correction :=
  { source := lawSource "čl. 46 st. 1"
    enacted := 20120511
    scope := fun s => s.beforeClosing = true ∧ s.fromUnderlyingDocuments = true
    deontic := .duty fun _ c => c.correctDatumWritten = true ∧ c.noteMade = true }

/-- A bylaw against its law: neither text gives way. -/
theorem unsettled : ¬ Settled crossOutOnce noCrossingOut ∧ ¬ Settled noCrossingOut crossOutOnce :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever tač. 47 applies, it collides with čl. 53. -/
theorem conflict_everywhere (s : Error) (h : crossOutOnce.applies s) : GenuineConflictAt crossOutOnce noCrossingOut s :=
  ⟨⟨h, Norm.applies_of_no_exceptions rfl trivial,
    fun _ hc => absurd (Eq.trans (Eq.symm hc.1.2.1) hc.2.1) (by decide)⟩, unsettled⟩

/-- Copying the date of birth from the notice of birth, the registrar writes a wrong day and sees it before closing. -/
def witness : Error :=
  { wrong := .datum, beforeClosing := true, fromUnderlyingDocuments := true, tooManyColumns := false }

/-- **Tač. 47 of the instruction against čl. 53 of the law.** In the witness one datum of an open entry differs from the
document it was taken from. Tač. 47 has it crossed out with one line; čl. 53 forbids crossing out data entered in a register. -/
theorem conflict : GenuineConflict crossOutOnce noCrossingOut := by
  refine ⟨witness, conflict_everywhere witness ⟨⟨rfl, rfl, rfl⟩, ?_⟩⟩
  intro e he
  simp only [crossOutOnce, List.mem_singleton] at he
  subst he
  exact fun h => by cases h

/-! ## Controls -/

/-- The law's two rules can be followed together: the right datum and a note, and no line. -/
theorem law_can_be_followed (s : Error) : ¬ Collide lawCorrection noCrossingOut s :=
  fun h => h.2.2 ⟨false, 0, false, false, true, true⟩ ⟨⟨rfl, rfl⟩, rfl, rfl, rfl⟩

/-- Tač. 47 does not have a wrong serial number crossed out, so that case is outside the finding. -/
theorem serial_number_outside (s : Error) (hs : s.wrong = .serialNumber) : ¬ Collide crossOutOnce noCrossingOut s := by
  intro h
  have := h.1.1.1
  rw [hs] at this
  cases this

/-- The reading not adopted: čl. 46 takes the errors it covers out of čl. 53 altogether. -/
theorem no_collision_if_art46_excepts (s : Error) :
    ¬ Collide crossOutOnce
      { noCrossingOut with exceptions := [{ source := lawSource "čl. 46 st. 1", holds := lawCorrection.scope }] } s :=
  fun h => h.2.1.2 _ (.head _) h.1.1.2

end BihLaw.Findings.Bih1835CrossCheck
