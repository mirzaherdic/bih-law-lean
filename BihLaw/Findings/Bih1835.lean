import BihLaw.Defeasible

/-!
# BIH-1835: wrong datum noticed before the basic entry is closed: crossed out with one line (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 47) vs data in the registers may not be crossed out (FBiH Zakon o matičnim knjigama čl. 53)

Formalized in MH-1344. The instruction (51/13, in force 4. 7. 2013; tač. 47 and 48 as published) is a bylaw of the Federal Minister of the
Interior under čl. 79 st. 1 tač. 1) of the law (37/12, in force 11. 5. 2012; čl. 46 and 53 as published).

* Instruction tač. 47: 'Ispravka pogrešno upisanog podatka vrši se tako što se taj podatak treba staviti u zagradu i precrtati jednom linijom,
  a zatim na slobodnom prostoru iste rubrike upisati pravi podatak, a kod pogrešno upisanog rednog broja upisa vrši se tako što se pogrešno
  upisani broj stavlja u zagradu …' It stands in part V, 'Ispravka grešaka prije zaključenja osnovnog upisa'.
* Instruction tač. 48: where data in many columns are wrong, 'matičar će sve rubrike tog upisa dijagonalno precrtati'.
* Law čl. 53: 'Podaci upisani u matične knjige ne smiju se precrtavati, brisati i prepravljati, već se mogu mijenjati samo na način utvrđen
  ovim zakonom.'
* Law čl. 46 st. 1: 'Greške koje je matičar primijetio prije zaključenja upisa u matičnu knjigu, koje se odnose na podatke iz rješenja ili javnih
  isprava na osnovu kojih je izvršen upis, matičar sam ispravlja o čemu se sastavlja zabilješka.'

**Data are 'upisani' before the entry is closed.** Čl. 46 speaks of mistakes noticed before the closing in data 'na osnovu kojih je izvršen
upis': the writing is done, the closing comes later. Čl. 41 likewise has the 'izvršeni upis' read aloud before it is signed. Čl. 53 has no
condition about the closing. On the other reading nothing collides (`apart_if_only_closed`).

**One legible line is still crossing out.** Čl. 53 forbids 'precrtavati' beside 'brisati' and 'prepravljati', so it is not only about making the
old text unreadable. Tač. 47 uses the same verb.

**The law's own way needs no crossing out.** Čl. 46 asks for a correction and a note. A correction with the right datum and a note, the wrong one
left as it is, meets both articles of the law (`law_met_by_note`). So čl. 46 is no exception to čl. 53.

**No clause orders them for the instruction.** Tač. 19 st. 2 repeats the ban and lets data be crossed out 'samo u slučajevima koji su
predviđeni ovim uputstvom'. That exception is the instruction's own; čl. 53 allows changes only 'na način utvrđen ovim zakonom'.

**Changed after the cross-check** (MH-1700). Tač. 47 sends to tač. 46, which is on the 'greške predviđene u članu 46. Zakona': mistakes in data from
the decisions or public documents of the entry. That condition (`fromDocuments`) was missing; the conflict is the same with it.
-/

namespace BihLaw.Findings.Bih1835

open BihLaw

/-- What was written wrongly. -/
inductive Wrong where
  /-- a datum in one column -/
  | datum
  /-- data in so many columns that they cannot be corrected one by one (tač. 48) -/
  | manyColumns
  /-- the serial number of the entry, not a datum on the person -/
  | serialNumber
  deriving DecidableEq, Repr

/-- A mistake in a basic entry, noticed by the registrar. -/
structure Mistake where
  wrong : Wrong
  /-- the basic entry is already closed ('zaključen') -/
  closed : Bool
  /-- it is in data from the decisions or public documents the entry was made from (law čl. 46 st. 1) -/
  fromDocuments : Bool
  deriving DecidableEq, Repr

/-- What the registrar does with the page. -/
structure Correction where
  /-- a written datum is crossed out ('precrtati') -/
  crossesOut : Bool
  /-- a written datum is erased or written over ('brisati', 'prepravljati') -/
  erasesOrOverwrites : Bool
  /-- the right datum is written in the free space or in new columns -/
  writesRight : Bool
  /-- a note is made on the correction -/
  makesNote : Bool
  deriving DecidableEq, Repr

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Instruction tač. 47 (quoted above). Conditions encoded: a wrongly entered datum (a wrong serial number is only bracketed); the basic entry
is not closed (title of part V); the mistake is one of law čl. 46 (tač. 46). Compliant: the datum is crossed out, the right one written, a note made (tač. 46, 47). -/
def crossOutDatum : Norm Mistake Correction :=
  { source := instruction "čl. 47 st. 1"
    enacted := 20130704
    scope := fun m => m.wrong = .datum ∧ m.closed = false ∧ m.fromDocuments = true
    deontic := .duty fun _ c => c.crossesOut = true ∧ c.writesRight = true ∧ c.makesNote = true }

/-- Instruction tač. 48 (quoted above). Conditions encoded: wrong data in many columns; the basic entry is not closed. -/
def crossOutColumns : Norm Mistake Correction :=
  { crossOutDatum with
    source := instruction "čl. 48 st. 1"
    scope := fun m => m.wrong = .manyColumns ∧ m.closed = false }

/-- Law čl. 53 (quoted above). Condition encoded: data entered in a register. The article has no exception and no condition about the closing.
Compliant: nothing is crossed out, erased or written over. -/
def noCrossingOut : Norm Mistake Correction :=
  { source := law "čl. 53 st. 1"
    enacted := 20120511
    scope := fun m => m.wrong ≠ .serialNumber
    deontic := .duty fun _ c => c.crossesOut = false ∧ c.erasesOrOverwrites = false }

/-- Law čl. 46 st. 1 (quoted above): the registrar corrects the mistake and makes a note. -/
def correctWithNote : Norm Mistake Correction :=
  { source := law "čl. 46 st. 1"
    enacted := 20120511
    scope := fun m => m.wrong ≠ .serialNumber ∧ m.closed = false ∧ m.fromDocuments = true
    deontic := .duty fun _ c => c.writesRight = true ∧ c.makesNote = true }

/-- A place of birth copied wrongly from the document, noticed before the entry is closed. -/
def wrongBirthplace : Mistake := { wrong := .datum, closed := false, fromDocuments := true }

/-- The witness in words: the registrar writes a wrong place of birth and notices it before closing the basic entry. Tač. 47 makes them cross
the word out; čl. 53 forbids crossing out data entered in the registers. A bylaw against its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict crossOutDatum noCrossingOut :=
  ⟨wrongBirthplace,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Wrong.noConfusion h),
      fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.1.symm.trans hb.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an entry with wrong data in many columns (tač. 48). -/
theorem conflict_columns : GenuineConflict crossOutColumns noCrossingOut :=
  ⟨⟨.manyColumns, false, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Wrong.noConfusion h),
      fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.1.symm.trans hb.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is to be applied. -/
theorem law_prevails : Prevails noCrossingOut crossOutDatum wrongBirthplace :=
  (superior_beats_posterior (a := noCrossingOut) (b := crossOutDatum) (s := wrongBirthplace) rfl (by unfold Rank.Above; decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (fun h => Wrong.noConfusion h)) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩)).2

/-- The law's two articles never collide: the right datum and a note, with nothing crossed out, meet both. -/
theorem law_met_by_note (m : Mistake) : ¬ Collide correctWithNote noCrossingOut m :=
  fun ⟨_, _, h⟩ => h ⟨false, false, true, true⟩ ⟨⟨rfl, rfl⟩, rfl, rfl⟩

/-- Čl. 53 under a reading **not** taken: data are 'upisani' only once the basic entry is closed. -/
def onlyClosed : Norm Mistake Correction :=
  { noCrossingOut with scope := fun m => m.wrong ≠ .serialNumber ∧ m.closed = true }

theorem apart_if_only_closed (m : Mistake) : ¬ Collide crossOutDatum onlyClosed m :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.1.symm.trans hb.1.2)

/-- Control: a wrong serial number is only bracketed, and nothing collides. -/
theorem apart_serial_number (closed docs : Bool) : ¬ Collide crossOutDatum noCrossingOut ⟨.serialNumber, closed, docs⟩ :=
  fun ⟨_, hb, _⟩ => hb.1 rfl

end BihLaw.Findings.Bih1835
