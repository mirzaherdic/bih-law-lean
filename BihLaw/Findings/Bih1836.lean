import BihLaw.Defeasible

/-!
# BIH-1836: annulled entry in a register: crossed out with two lines (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 45, 68 st. 3) vs data in the registers may not be crossed out (FBiH Zakon o matičnim knjigama čl. 53)

Formalized in MH-1344. The instruction (51/13, in force 4. 7. 2013; tač. 45 st. 1 and 68 as published) is a bylaw under čl. 79 st. 1 tač. 1) of
the law (37/12, in force 11. 5. 2012; čl. 19, 51 and 53 as published).

* Instruction tač. 45: 'Poništavanje osnovnog upisa iz tač. 43 i 44. ovog uputstva matičar vrši precrtavanjem tog upisa dvjema unakrsnim
  linijama, a u rubriku "Naknadni upisi i zabilješke" stavlja zabilješku …' (tač. 43: annulled by the registry service on the party's request;
  tač. 44: annulled by the inspector).
* Instruction tač. 68 st. 3: 'Na osnovu rješenja iz stava 1. ove tačke matičar će izvršiti poništenje naknadnih upisa tako što će sa dvije
  unakrsne linije precrtati sve rubrike osnovnog upisa, a u rubriku "Naknadni upisi i zabilješke" upisati …' (st. 1: the later ones of several
  entries of one person).
* Law čl. 53: 'Podaci upisani u matične knjige ne smiju se precrtavati, brisati i prepravljati, već se mogu mijenjati samo na način utvrđen ovim
  zakonom.'
* Law čl. 19 st. 4 (full adoption): 'istovremeno se poništava raniji upis činjenice rođenja djeteta - usvojenika koje matičar vrši zabilješkom'.

**The ban covers an annulled entry.** The data of such an entry stay 'upisani u matične knjige', and čl. 53 makes no exception for them. Čl. 51
st. 1 still uses them: the entry left valid may be updated 'podacima iz poništenih upisa'. On the reading that the ban protects only valid data
nothing collides (`apart_if_only_valid`).

**The law's own way of marking is a note.** Where it says how an entry is annulled (čl. 19 st. 4) it says 'zabilješkom'; čl. 51 orders the
annulment and leaves the marking open. A note alone therefore meets the law (`law_met_by_note`).

Tač. 19 st. 2 allows crossing out in the cases of the instruction, an exception čl. 53 does not make (BIH-1835).

Modelling choice. A situation is a basic entry with the ground of its annulment, if a final decision has annulled it.
-/

namespace BihLaw.Findings.Bih1836

open BihLaw

/-- Why a final decision annulled the entry. -/
inductive Ground where
  /-- the party's justified request (tač. 43) -/
  | request
  /-- the inspector's decision (tač. 44) -/
  | inspector
  /-- a later one of several entries of one person (tač. 68 st. 1, law čl. 51 st. 1) -/
  | laterEntry
  /-- full adoption (law čl. 19 st. 4) -/
  | adoption
  deriving DecidableEq, Repr

/-- A basic entry in a register; `annulled` is none while it is valid. -/
structure Entry where
  annulled : Option Ground
  deriving DecidableEq, Repr

/-- What the registrar does with the page. -/
structure Marking where
  /-- the entry is crossed out ('precrtati') -/
  crossesOut : Bool
  /-- data are erased or written over ('brisati', 'prepravljati') -/
  erasesOrOverwrites : Bool
  /-- a note on the annulment is written in the column for later entries and notes -/
  makesNote : Bool
  deriving DecidableEq, Repr

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Instruction tač. 45 st. 1 (quoted above). Condition encoded: the entry was annulled under tač. 43 or 44. Compliant: it is crossed out and a
note is made. -/
def crossOutAnnulled : Norm Entry Marking :=
  { source := instruction "čl. 45 st. 1"
    enacted := 20130704
    scope := fun e => e.annulled = some .request ∨ e.annulled = some .inspector
    deontic := .duty fun _ c => c.crossesOut = true ∧ c.makesNote = true }

/-- Instruction tač. 68 st. 3 (quoted above). Condition encoded: the entry is a later one annulled by the decision of st. 1. -/
def crossOutLater : Norm Entry Marking :=
  { crossOutAnnulled with
    source := instruction "čl. 68 st. 3"
    scope := fun e => e.annulled = some .laterEntry }

/-- Law čl. 53 (quoted above). Condition: data entered in a register, so every entry; no exception for an annulled one. -/
def noCrossingOut : Norm Entry Marking :=
  { source := law "čl. 53 st. 1"
    enacted := 20120511
    scope := fun _ => True
    deontic := .duty fun _ c => c.crossesOut = false ∧ c.erasesOrOverwrites = false }

/-- Law čl. 19 st. 4 (quoted above). Condition: the earlier entry of the birth is annulled on a full adoption. Compliant: a note is made. -/
def annulByNote : Norm Entry Marking :=
  { source := law "čl. 19 st. 4"
    enacted := 20120511
    scope := fun e => e.annulled = some .adoption
    deontic := .duty fun _ c => c.makesNote = true }

/-- The second entry of one person in the register of births, annulled by a decision. -/
def secondEntry : Entry := { annulled := some .laterEntry }

/-- The witness in words: a person was entered twice in the register of births of one municipality, and a final decision annuls the later entry.
Tač. 68 st. 3 makes the registrar cross out all its columns; čl. 53 forbids crossing out data entered in the registers. A bylaw against its law:
no reconciling rule decides. -/
theorem conflict : GenuineConflict crossOutLater noCrossingOut :=
  ⟨secondEntry,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.1.symm.trans hb.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an entry annulled on the party's request (tač. 43, 45). -/
theorem conflict_on_request : GenuineConflict crossOutAnnulled noCrossingOut :=
  ⟨⟨some .request⟩,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.1.symm.trans hb.1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is to be applied. -/
theorem law_prevails : Prevails noCrossingOut crossOutLater secondEntry :=
  (superior_beats_posterior (a := noCrossingOut) (b := crossOutLater) (s := secondEntry) rfl (by unfold Rank.Above; decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- The law's two articles never collide: an entry annulled by a note alone meets both. -/
theorem law_met_by_note (e : Entry) : ¬ Collide annulByNote noCrossingOut e :=
  fun ⟨_, _, h⟩ => h ⟨false, false, true⟩ ⟨rfl, rfl, rfl⟩

/-- Čl. 53 under a reading **not** taken: only the data of a valid entry are protected. -/
def onlyValid : Norm Entry Marking :=
  { noCrossingOut with scope := fun e => e.annulled = none }

theorem apart_if_only_valid (e : Entry) : ¬ Collide crossOutLater onlyValid e ∧ ¬ Collide crossOutAnnulled onlyValid e := by
  refine ⟨fun ⟨ha, hb, _⟩ => ?_, fun ⟨ha, hb, _⟩ => ?_⟩
  · exact Option.noConfusion (hb.1.symm.trans ha.1)
  · cases ha.1 with
    | inl h => exact Option.noConfusion (hb.1.symm.trans h)
    | inr h => exact Option.noConfusion (hb.1.symm.trans h)

/-- Control: for a valid entry the instruction orders no crossing out. -/
theorem apart_valid : ¬ Collide crossOutLater noCrossingOut ⟨none⟩ :=
  fun ⟨ha, _, _⟩ => Option.noConfusion ha.1

end BihLaw.Findings.Bih1836
