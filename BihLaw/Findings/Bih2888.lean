import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2888 (rejected): a collector that keeps no record of its old and trophy weapons: 500–4.000 KM (ŽZH Zakon o oružju i streljivu čl. 82 st. 1 tač. p) vs 1.000–15.000 KM (čl. 83 st. 1 tač. j)

Formalized in MH-2039.

**The law**: Zakon o oružju i streljivu, Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21. Čl. 82 and 83 stand as in 5/17; 2/21 čl. 14 changed only st. 3 of čl. 75.
* čl. 82 st. 1: 'Novčanom kaznom od 500,00 KM do 4.000,00 KM kaznit će se za prekršaj pravna osoba ako: … p) ne vodi propisanu evidenciju (članak 75. stavak (2)).'; st. 2: the responsible person, 100 to 2.000 KM.
* čl. 83 st. 1: 'Novčanom kaznom od 1.000,00 KM do 15.000,00 KM kaznit će se za prekršaj pravna osoba: … j) koja postupi protivno odredbama članka 75.'; st. 2: the responsible person, 100 to 500 KM.
* čl. 75: quoted at `Breach75`.

**Why it is settled.** Tač. p names one breach, of one paragraph, by one kind of person; tač. j names the breach of the article's provisions as a class. Every case of tač. p is a case of tač. j, and tač. j has others: the
records of clubs, repairers, ranges and dealers (st. 1, 3 to 5), and the permanent keeping and the handing over of every record (st. 6). So tač. p is the special rule and its fine prevails (`settled`, `not_genuine`). Each item keeps a
use. The same holds if only the collector's own duties are compared (`settled_for_collectors`): tač. j still has the collector who made the record and did not keep it or hand it over.

**This is an inference**: no clause orders the items. The reading not taken cuts tač. j down to st. 2 alone; then the items have the same case and the conflict is genuine (`genuine_if_paragraph_alone`).
-/

namespace BihLaw.Findings.Bih2888

/-- A legal person (or its responsible person, for st. 2 of the two articles) with the duties of čl. 75. -/
structure Keeper where
  legalPerson : Bool
  /-- Sports shooting organisation, hunting organisation, or another legal person that acquired weapons for its activity (st. 1). -/
  ownWeapons : Bool
  /-- Holds an approval to collect old and trophy weapons (st. 2). -/
  collector : Bool
  /-- Authorised to repair and convert weapons (st. 3). -/
  repairer : Bool
  /-- Authorised to run a civilian shooting range (st. 4). -/
  range : Bool
  /-- Authorised dealer (st. 5). -/
  dealer : Bool
  recordOwn : Bool
  recordCollection : Bool
  recordRepairs : Bool
  recordRange : Bool
  recordTrade : Bool
  /-- The records made are kept permanently and, when the legal person ends, handed to the police administration (st. 6). -/
  recordsPreserved : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article }

/-- čl. 75 st. 2: 'Pravna i fizička osoba kojoj je izdano odobrenje za sakupljanje starog i trofejnog oružja obvezna je voditi evidenciju o sakupljenom starom i trofejnom oružju.' -/
def NoCollectionRecord (s : Keeper) : Prop := s.collector = true ∧ s.recordCollection = false

/-- The duties of čl. 75 that bind a collector as such: st. 2, and st. 6 for its record. -/
def CollectorBreach (s : Keeper) : Prop :=
  NoCollectionRecord s ∨ (s.collector = true ∧ s.recordCollection = true ∧ s.recordsPreserved = false)

/-- Acting contrary to the provisions of čl. 75:
* st. 1 (clubs, hunting organisations, other legal persons): 'obvezni su o tom oružju i streljivu, te o oružju i streljivu koje daju na korištenje voditi evidenciju.'
* st. 2: above.
* st. 3 'Pravna osoba i obrtnik ovlašteni za popravljanje i prepravljanje oružja obvezni su voditi evidencije …'; st. 4 the same for 'vođenje civilnih strelišta'; st. 5 'Ovlašteni trgovac oružjem obvezan je voditi evidencije …'
* st. 6 'Evidencije iz stavka (1), (2), (3), (4) i (5) ovoga članka čuvaju se trajno, a u slučaju … prestanka postojanja pravne osobe ili obrta, evidencije se predaju nadležnoj Policijskoj upravi.'
St. 7 speaks to the minister only. -/
def Breach75 (s : Keeper) : Prop :=
  CollectorBreach s ∨ (s.ownWeapons = true ∧ s.recordOwn = false) ∨ (s.repairer = true ∧ s.recordRepairs = false) ∨ (s.range = true ∧ s.recordRange = false) ∨
    (s.dealer = true ∧ s.recordTrade = false) ∨
    ((s.ownWeapons = true ∨ s.repairer = true ∨ s.range = true ∨ s.dealer = true) ∧ s.recordsPreserved = false)

/-- čl. 82 st. 1 tač. p (quoted above). Conditions: a legal person with an approval to collect that keeps no record. Compliant: 500 to 4.000 KM. -/
def noRecord : Norm Keeper FineKM :=
  { source := src "čl. 82 st. 1 tač. p"
    enacted := 20170418
    scope := fun s => s.legalPerson = true ∧ NoCollectionRecord s
    deontic := .duty fun _ c => 500 ≤ c ∧ c ≤ 4000 }

/-- čl. 83 st. 1 tač. j (quoted above). Conditions: a legal person that acts contrary to any provision of čl. 75. Allowed: 1.000 to 15.000 KM. -/
def anyBreach : Norm Keeper FineKM :=
  { source := src "čl. 83 st. 1 tač. j"
    enacted := 20170418
    scope := fun s => s.legalPerson = true ∧ Breach75 s
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 15000 }

/-- A museum with an approval to collect old weapons and no record of them. -/
def museum : Keeper :=
  { legalPerson := true, ownWeapons := false, collector := true, repairer := false, range := false, dealer := false, recordOwn := false, recordCollection := false,
    recordRepairs := false, recordRange := false, recordTrade := false, recordsPreserved := true }

/-- A museum that made the record and did not keep it: čl. 83 st. 1 tač. j only. -/
def recordLost : Keeper := { museum with recordCollection := true, recordsPreserved := false }

/-- The ranges do collide: 10.000 KM is allowed by čl. 83 and above the ceiling of čl. 82. -/
theorem collide : Collide anyBreach noRecord museum :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [anyBreach, Breach75, CollectorBreach, NoCollectionRecord, museum]),
    Norm.applies_of_no_exceptions rfl (by simp [noRecord, NoCollectionRecord, museum]),
    10000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem more_specific : MoreSpecific noRecord anyBreach :=
  ⟨fun _ h => ⟨h.1, Or.inl (Or.inl h.2)⟩,
    recordLost, by simp [anyBreach, Breach75, CollectorBreach, recordLost, museum], by simp [noRecord, NoCollectionRecord, recordLost, museum]⟩

/-- *Lex specialis* within the act: the collector without a record is fined under čl. 82 st. 1 tač. p. -/
theorem settled : Settled noRecord anyBreach :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict noRecord anyBreach :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The collector's duties alone, and the responsible person -/

/-- čl. 83 st. 1 tač. j for the collector's own duties. -/
def collectorsBreach : Norm Keeper FineKM := { anyBreach with scope := fun s => s.legalPerson = true ∧ CollectorBreach s }

theorem settled_for_collectors : Settled noRecord collectorsBreach :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2⟩,
      recordLost, by simp [collectorsBreach, CollectorBreach, recordLost, museum], by simp [noRecord, NoCollectionRecord, recordLost, museum]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The responsible person for the same misdemeanour: čl. 82 st. 2, 100 to 2.000 KM. -/
def noRecordResponsible : Norm Keeper FineKM :=
  { noRecord with source := src "čl. 82 st. 2", deontic := .permission fun _ c => 100 ≤ c ∧ c ≤ 2000 }

/-- čl. 83 st. 2, 100 to 500 KM. -/
def anyBreachResponsible : Norm Keeper FineKM :=
  { anyBreach with source := src "čl. 83 st. 2", deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 500 }

theorem settled_responsible : Settled noRecordResponsible anyBreachResponsible :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The reading not taken -/

/-- čl. 83 st. 1 tač. j cut down to čl. 75 st. 2. -/
def paragraphAlone : Norm Keeper FineKM := { anyBreach with scope := fun s => s.legalPerson = true ∧ NoCollectionRecord s }

theorem genuine_if_paragraph_alone : GenuineConflict paragraphAlone noRecord :=
  ⟨museum,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [paragraphAlone, NoCollectionRecord, museum]), collide.2.1, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2888
