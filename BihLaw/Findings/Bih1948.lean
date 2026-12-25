import BihLaw.Defeasible

/-!
# BIH-1948 (rejected): electronic register: the entry copied 'u istovjetnom tekstu' (FBiH rulebook on the electronic register base čl. 38 st. 1) and stored in Latin script (čl. 92), for an entry in Cyrillic

Rejected in MH-1403. Pravilnik o organizaciji i funkcionisanju jedinstvene strukture elektronske baze podataka matičnog registra u oblasti matičnih knjiga
(Službene novine Federacije BiH 31/22; the additions of 103/24 are not in the corpus).

* Čl. 38 st. 1: the registrar 'dužan je sve upisane podatke u istovjetnom tekstu odmah, a najkasnije u roku od pet dana od dana upisa, unijeti elektronski u
  matični registar općine, odnosno grada.'
* Čl. 92: 'Podaci se snimaju u originalnom latiničnom pismu, u skladu sa međunarodnim UNICODE standardom, …'.
* Čl. 2 st. 1 tač. al: verification is 'proces provjere istovjetnosti i vjerodostojnosti podataka upisanih u matični registar na osnovu podataka iz pisanog
  izvornika'. Čl. 37 st. 4: 'U slučaju bilo kakvog nepodudaranja podataka (različiti podaci) …'.
* Čl. 89 st. 1: the interface is in Latin script, 'dok izvodi … moraju biti dostupni u ćiriličnom i latiničnom pismu … na osnovu podataka iz izvornika'.

**Reading followed.** What must be identical is the data: čl. 2 tač. al speaks of 'istovjetnost podataka', and čl. 37 st. 4 explains a mismatch as different
data. The script is not part of the data, since čl. 89 has the same data printed in either script. A Cyrillic entry written over in Latin letters meets both
provisions (`not_genuine`).

**Reading not followed.** 'Istovjetan tekst' covers the script too: a genuine conflict for a Cyrillic entry (`genuine_if_script_counts`).
-/

namespace BihLaw.Findings.Bih1948

open BihLaw

inductive Script where
  | latin
  | cyrillic
  deriving DecidableEq, Repr

/-- An entry in the paper register; law on registers čl. 38 st. 1 allows either script. -/
structure PaperEntry where
  script : Script
  deriving DecidableEq, Repr

/-- The copy in the electronic register. -/
structure Copy where
  script : Script
  /-- every item says the same as in the paper entry -/
  sameData : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o organizaciji i funkcionisanju jedinstvene strukture elektronske baze podataka matičnog registra u oblasti matičnih knjiga",
    gazette := "Službene novine Federacije BiH 31/22", article }

/-- Čl. 38 st. 1 as read here: all data, the same as in the paper entry. The five days are left out: both norms leave them alone. -/
def identical : Norm PaperEntry Copy :=
  { source := src "čl. 38 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c.sameData = true }

/-- Čl. 92 read strictly: Latin script only. -/
def latinOnly : Norm PaperEntry Copy :=
  { source := src "čl. 92"
    scope := fun _ => True
    deontic := .duty fun _ c => c.script = .latin }

/-- **BIH-1948 is no conflict**: the same data in Latin letters meet both, whatever the script of the paper entry. -/
theorem not_genuine : ¬ GenuineConflict identical latinOnly :=
  fun ⟨_, hg⟩ => hg.1.2.2 ⟨.latin, true⟩ ⟨rfl, rfl⟩

/-- Čl. 38 st. 1 read as covering the script too (not followed). -/
def identicalInScript : Norm PaperEntry Copy :=
  { identical with deontic := .duty fun p c => c.sameData = true ∧ c.script = p.script }

/-- What the other reading gives. Witness: a birth entered in Cyrillic. -/
theorem genuine_if_script_counts : GenuineConflict identicalInScript latinOnly :=
  ⟨⟨.cyrillic⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => absurd (h.1.2.symm.trans h.2) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1948
