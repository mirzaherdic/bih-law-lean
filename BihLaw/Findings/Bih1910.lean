import BihLaw.Defeasible

/-!
# BIH-1910: the head of a body who uses the facsimile personally: records the use at once (FBiH Pravilnik o kancelarijskom poslovanju čl. 54 st. 2) vs the use is not separately recorded (čl. 56 st. 7)

Proved in MH-1396. Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 96/19, 91/23).

* Čl. 54 st. 2: 'Ukoliko rukovodilac organa iz člana 1. ovog pravilnika lično koristi faksimil kao zamjenu za svojeručni potpis, on će odmah izvršiti i
  evidenciju upotrebe faksimila u skladu sa članom 55. ovog pravilnika.'
* Čl. 56 st. 7: 'Ukoliko rukovodilac organa iz člana 1. ovog pravilnika svojeručno koristi faksimil, upotreba faksimila se posebno ne evidentira u skladu
  s odredbama ovog pravilnika, ali je rukovodilac dužan staviti svoj paraf-potpis na arhivski primjerak akta koji ostaje u organu.'
* Čl. 56 st. 8: 'Ako se faksimil stavlja na veći broj različitih akata u okviru istog predmeta, u tom slučaju rukovodilac … upotrebu faksimila evidentira u
  vidu službene zabilješke na spisu'.

**Readings.** (1) 'Evidencija upotrebe faksimila' is the entry in the Book: čl. 56 st. 3 sets the Book up 'za potrebe vođenja evidencije o upotrebi
faksimila'. Čl. 54 st. 2 refers for it to čl. 55, which has no rule on recording; the recording is in čl. 56, so the number is taken as a slip. (2) 'Lično'
and 'svojeručno koristi' are the same fact. (3) 'Posebno ne evidentira' is read as ruling the entry out. If it only frees the head from it, the clash
stays (`genuine_if_exemption`). (4) If the initials of st. 7 were themselves the record that čl. 54 st. 2 wants, nothing would clash
(`no_clash_if_initials_are_the_record`); not followed, because st. 7 sets the initials against recording ('se posebno ne evidentira …, ali').
-/

namespace BihLaw.Findings.Bih1910

open BihLaw

/-- A use of the facsimile that čl. 55 allows (an act that needs the original signature, signed as head of the body, with no rule that demands
signing by hand), in a body that has a facsimile. -/
structure Use where
  /-- the head uses it in person ('lično', 'svojeručno'), not the person authorised under čl. 54 st. 1 -/
  byHead : Bool
  /-- it is put on several different acts within one file (čl. 56 st. 8) -/
  severalActsInFile : Bool
  deriving DecidableEq, Repr

/-- What is done to document the use. -/
structure Conduct where
  /-- an entry in the Knjiga evidencije upotrebe faksimila (čl. 56 st. 3) -/
  bookEntry : Bool
  /-- the head's initials on the archive copy -/
  initials : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

/-- Čl. 56 st. 8 (quoted above): for several acts in one file the head records by an official note on the file instead. -/
def officialNote : Exception Use :=
  { source := src "čl. 56 st. 8", holds := fun u => u.severalActsInFile = true }

/-- Čl. 54 st. 2 (quoted above). Conditions: the head, in person, uses the facsimile in place of the own signature. -/
def recordAtOnce : Norm Use Conduct :=
  { source := src "čl. 54 st. 2"
    scope := fun u => u.byHead = true
    exceptions := [officialNote]
    deontic := .duty fun _ c => c.bookEntry = true }

/-- Čl. 56 st. 7 (quoted above). Conditions: the same. No entry, but initials on the archive copy. -/
def notRecorded : Norm Use Conduct :=
  { source := src "čl. 56 st. 7"
    scope := fun u => u.byHead = true
    exceptions := [officialNote]
    deontic := .duty fun _ c => c.bookEntry = false ∧ c.initials = true }

theorem applies_of {n : Norm Use Conduct} {u : Use} (hs : n.scope u) (he : n.exceptions = [officialNote])
    (h : u.severalActsInFile = false) : n.applies u :=
  ⟨hs, by simp [he, officialNote, h]⟩

/-- Witness: a minister stamps one letter with the own facsimile. Čl. 54 st. 2 wants the use recorded at once; čl. 56 st. 7 says it is not recorded.
Both articles describe exactly this user and this use, so neither is more special, and both stand in one act. -/
theorem conflict : GenuineConflict recordAtOnce notRecorded :=
  ⟨⟨true, false⟩, ⟨applies_of rfl rfl rfl, applies_of rfl rfl rfl, fun _ h => absurd (h.1.symm.trans h.2.1) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 56 st. 7 read only as freeing the head from the entry. -/
def exemption : Norm Use Conduct :=
  { notRecorded with deontic := .permission fun _ c => c.initials = true }

/-- The weaker reading does not help: what čl. 56 st. 7 then allows, initials without an entry, čl. 54 st. 2 forbids. -/
theorem genuine_if_exemption : GenuineConflict recordAtOnce exemption :=
  ⟨⟨true, false⟩, ⟨applies_of rfl rfl rfl, applies_of rfl rfl rfl, ⟨false, true⟩, rfl, by simp⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 54 st. 2 read as met by the initials (not followed). -/
def recordByInitials : Norm Use Conduct :=
  { recordAtOnce with deontic := .duty fun _ c => c.initials = true }

theorem no_clash_if_initials_are_the_record (u : Use) : ¬ Collide recordByInitials notRecorded u :=
  fun h => h.2.2 ⟨false, true⟩ ⟨rfl, rfl, rfl⟩

/-- Control: for several acts in one file čl. 56 st. 8 has its own form of record. -/
theorem no_clash_for_several_acts (b : Bool) : ¬ Collide recordAtOnce notRecorded ⟨b, true⟩ :=
  not_collide_of_defeated_left ⟨officialNote, by simp [recordAtOnce], rfl⟩

end BihLaw.Findings.Bih1910
