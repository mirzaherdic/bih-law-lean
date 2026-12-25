import BihLaw.Defeasible

/-!
# BIH-1984 (rejected): sheets of the registers are printed on one side (FBiH Pravilnik o obrascima matičnih knjiga čl. 6 st. 2); the second page of the sheet holds the column for later entries (čl. 6 st. 3)

Formalized in MH-1423. Pravilnik o obrascima matičnih knjiga i drugim aktima iz matičnih knjiga (Službene novine Federacije BiH 86/12, 25/13, 36/13, 45/13,
66/13, 8/15); both paragraphs as written by 36/13 čl. 1, read on the gazette page (36/13, p. 2; Bosnian text).

* St. 2: 'Listovi izvornika matičnih knjiga se štampaju jednostrano, osim posebne matične knjige državljana kod Obrazac broj 2 i Obrazac broj 2A koji se
  štampaju jednostrano.'
* St. 3: 'Jedna stranica lista matične knjige rođenih, matične knjige vjenčanih, matične knjige umrlih i posebne matične knjige državljana kod Obrasca broj 2B,
  predstavlja rubrike u koje se upisuju podaci u okviru osnovnog upisa, a druga stranica predstavlja samo rubriku za "Naknadni upisi i zabilješke".'

**A slip of the amendment.** The first 'jednostrano' stands for 'dvostrano'. The act itself shows it: (1) an exception that says the same as its rule
('osim … koji se štampaju jednostrano') is empty, and has a meaning only if the rule is 'dvostrano'; (2) st. 3, written by the same article of 36/13, gives two
pages with content to every sheet but those of Obrazac 2 and 2A, exactly the two that st. 2 excepts; (3) the word before 36/13 was 'dvostrano'
('riječ "dvostrano" zamjenjuje se riječju "jednostrano"'), and the amendment added the exception for the two forms it wanted on one side. Read so, the
paragraphs say the same thing of the same sheets (`agree`).

**The words as printed** (`conflict_if_printed`) do contradict each other: no sheet printed on one side has content on both pages.
-/

namespace BihLaw.Findings.Bih1984

open BihLaw

/-- The sheet to be printed, by its form. -/
inductive Sheet where
  | births | marriages | deaths
  /-- citizens, Obrazac 2 -/
  | citizens2
  /-- citizens, Obrazac 2A -/
  | citizens2A
  /-- citizens, Obrazac 2B -/
  | citizens2B
  deriving DecidableEq, Repr

/-- What is printed on the two pages of the sheet. -/
structure Printing where
  /-- the columns of the basic entry, on one page -/
  first : Bool
  /-- the column 'Naknadni upisi i zabilješke', on the other -/
  second : Bool
  deriving DecidableEq, Repr

/-- The sheets st. 2 does not except; also those st. 3 lists. -/
def Sheet.ordinary (s : Sheet) : Prop := s ≠ .citizens2 ∧ s ≠ .citizens2A

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima matičnih knjiga i drugim aktima iz matičnih knjiga",
    gazette := "Službene novine Federacije BiH 86/12, 25/13, 36/13, 45/13, 66/13, 8/15", article }

/-- How the first 'jednostrano' of st. 2 is read. -/
inductive Reading where
  /-- as the slip for 'dvostrano' -/
  | corrected
  /-- as printed -/
  | printed

/-- St. 2, the rule for the sheets outside its exception (quoted above). -/
def sides (r : Reading) : Norm Sheet Printing :=
  { source := src "čl. 6 st. 2"
    scope := Sheet.ordinary
    deontic := .duty fun _ p => match r with
      | .corrected => p.first = true ∧ p.second = true
      | .printed => ¬ (p.first = true ∧ p.second = true) }

/-- St. 3 (quoted above). Condition encoded: births, marriages, deaths and Obrazac 2B. Compliant: content on both pages. -/
def twoPages : Norm Sheet Printing :=
  { source := src "čl. 6 st. 3"
    scope := fun s => s = .births ∨ s = .marriages ∨ s = .deaths ∨ s = .citizens2B
    deontic := .duty fun _ p => p.first = true ∧ p.second = true }

/-- The two paragraphs speak of the same sheets. -/
theorem same_sheets (s : Sheet) : (sides .printed).scope s ↔ twoPages.scope s := by
  show (s ≠ .citizens2 ∧ s ≠ .citizens2A) ↔ (s = .births ∨ s = .marriages ∨ s = .deaths ∨ s = .citizens2B)
  cases s <;> decide

/-- Corrected, they agree. -/
theorem agree (s : Sheet) : ¬ Collide (sides .corrected) twoPages s :=
  fun ⟨_, _, hc⟩ => hc ⟨true, true⟩ ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict (sides .corrected) twoPages :=
  fun ⟨s, h⟩ => agree s h.1

/-- As printed they would clash with nothing to decide, so the rejection rests on the slip. -/
theorem conflict_if_printed : GenuineConflict (sides .printed) twoPages :=
  ⟨.births,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ h => h.1 h.2⟩,
    unsettled_within_act rfl rfl same_sheets (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1984
