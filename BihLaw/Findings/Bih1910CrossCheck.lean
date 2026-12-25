import BihLaw.Defeasible

/-!
# BIH-1910, second formalization (MH-1738): does the head who uses the facsimile personally record the use?

Written without sight of the first module. Read in `corpus/`: Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i
Hercegovine (96/19, 91/23), čl. 1–3, 51 st. 6, 53–61, 92, 97–100 and Obrazac broj 13.

* **Čl. 54 st. 2**: "Ukoliko rukovodilac organa iz člana 1. ovog pravilnika lično koristi faksimil kao zamjenu za svojeručni potpis,
  on će odmah izvršiti i evidenciju upotrebe faksimila u skladu sa članom 55. ovog pravilnika."
* **Čl. 56 st. 7**: "Ukoliko rukovodilac organa iz člana 1. ovog pravilnika svojeručno koristi faksimil, upotreba faksimila se posebno
  ne evidentira u skladu s odredbama ovog pravilnika, ali je rukovodilac dužan staviti svoj paraf-potpis na arhivski primjerak akta
  koji ostaje u organu."
* **Čl. 56 st. 8**: "Ako se faksimil stavlja na veći broj različitih akata u okviru istog predmeta, u tom slučaju rukovodilac organa …
  upotrebu faksimila evidentira u vidu službene zabilješke na spisu". It takes that case out of st. 7.

**The record.** 'Evidencija o upotrebi faksimila' is the record čl. 56 st. 3 sets up (the Book, form 13). Čl. 54 st. 2 sends to
čl. 55, which says when the facsimile may be used and nothing on recording; čl. 56 has the rules on recording. The wrong number
does not change what the head is told to do: 'izvršiti evidenciju'. The initials of st. 7 are not that record: st. 7 sets them
against it ('ali').

**One condition, two wordings.** 'Lično' and 'svojeručno' both say that the head, not the authorised person, applies it. Only čl. 54
st. 2 adds 'kao zamjenu za svojeručni potpis', but by čl. 53 st. 1 and čl. 55 st. 1 a facsimile has no other use. The
condition is written into both norms, so that these words do not make čl. 54 st. 2 look like a special rule.
-/

namespace BihLaw.Findings.Bih1910CrossCheck

/-- Who puts the facsimile on the act (čl. 54 st. 1). -/
inductive User where
  /-- rukovodilac organa -/
  | head
  /-- lice ovlašteno za upotrebu faksimila -/
  | authorisedPerson
  deriving DecidableEq

/-- One use of a facsimile on an official act. -/
structure Use where
  /-- the body is one of čl. 1 -/
  bodyOfArticle1 : Bool
  user : User
  /-- it stands in for the handwritten signature (čl. 53 st. 1, čl. 55 st. 1) -/
  replacesSignature : Bool
  /-- it goes on several different acts of one case (čl. 56 st. 8) -/
  severalActsOfOneCase : Bool

/-- What the head does about the use. -/
structure Conduct where
  /-- the use is entered in the record of the use of the facsimile -/
  recorded : Bool
  /-- the entry is made at once -/
  atOnce : Bool
  /-- the head initials the archive copy -/
  initialsArchiveCopy : Bool

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

/-- The head of a body of čl. 1 personally uses the facsimile in place of the signature. -/
def HeadsOwnUse (s : Use) : Prop :=
  s.bodyOfArticle1 = true ∧ s.user = .head ∧ s.replacesSignature = true

/-- Čl. 56 st. 8: several different acts of one case; the head records the use by an official note. -/
def severalActs : Exception Use :=
  { source := rulebook "čl. 56 st. 8", holds := fun s => s.severalActsOfOneCase = true }

/-- Čl. 54 st. 2: 'on će odmah izvršiti i evidenciju upotrebe faksimila'. St. 8 only gives this record another form, so it is
no exception here. -/
def recordsAtOnce : Norm Use Conduct :=
  { source := rulebook "čl. 54 st. 2"
    scope := HeadsOwnUse
    deontic := .duty fun _ c => c.recorded = true ∧ c.atOnce = true }

/-- Čl. 56 st. 7: 'upotreba faksimila se posebno ne evidentira …, ali je rukovodilac dužan staviti svoj paraf-potpis'. -/
def notRecorded : Norm Use Conduct :=
  { source := rulebook "čl. 56 st. 7"
    scope := HeadsOwnUse
    exceptions := [severalActs]
    deontic := .duty fun _ c => c.recorded = false ∧ c.initialsArchiveCopy = true }

/-- One act, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled recordsAtOnce notRecorded ∧ ¬ Settled notRecorded recordsAtOnce :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The minister of a federal ministry personally stamps the facsimile on a single act in place of the signature. -/
def witness : Use :=
  { bodyOfArticle1 := true, user := .head, replacesSignature := true, severalActsOfOneCase := false }

theorem witness_scope : HeadsOwnUse witness := ⟨rfl, rfl, rfl⟩

theorem witness_not_recorded_applies : notRecorded.applies witness := by
  refine ⟨witness_scope, ?_⟩
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h => cases h

/-- **Čl. 54 st. 2 against čl. 56 st. 7.** For the witness's single act the first has the use recorded at once and the second has it
not recorded. -/
theorem conflict : GenuineConflict recordsAtOnce notRecorded := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_scope, witness_not_recorded_applies, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.1.symm.trans h2.1)

/-! ## The milder reading of čl. 56 st. 7, and controls -/

/-- St. 7 read as a mere release from recording: leaving the use unrecorded is allowed. -/
def needNotRecord : Norm Use Conduct :=
  { notRecorded with deontic := .permission fun _ c => c.recorded = false ∧ c.initialsArchiveCopy = true }

/-- The conflict does not depend on reading 'ne evidentira se' as a prohibition: what st. 7 would allow, čl. 54 st. 2 forbids. -/
theorem conflict_if_only_release : GenuineConflict recordsAtOnce needNotRecord := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_scope, witness_not_recorded_applies, ?_⟩, ?_⟩
  · exact ⟨⟨false, false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Several acts of one case: čl. 56 st. 8 has the use recorded, so st. 7 gives way and nothing collides. -/
theorem no_collision_for_several_acts (s : Use) (h : s.severalActsOfOneCase = true) :
    ¬ Collide recordsAtOnce notRecorded s :=
  not_collide_of_defeated_right ⟨severalActs, List.Mem.head _, h⟩

/-- Use by the authorised person is outside both. -/
theorem no_collision_for_authorised_person (s : Use) (h : s.user = .authorisedPerson) :
    ¬ Collide recordsAtOnce notRecorded s :=
  fun hc => User.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih1910CrossCheck
