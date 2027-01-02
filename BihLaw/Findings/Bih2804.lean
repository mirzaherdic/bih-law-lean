import BihLaw.Defeasible

/-!
# BIH-2804 (rejected): the stamp for a domestic veterinary medicine that is not subject to special control

Examined in MH-1992. Zakon o lijekovima koji se upotrebljavaju u veterinarstvu, Službene novine Federacije BiH 15/98, 70/08 (amendments applied in `corpus/`, no official consolidated text).
* čl. 39 st. 1: 'Ministarstvo prije stavljanja lijeka u promet izdaje markicu, koja mora biti na svakom pakovanju.' St. 2: the stamp names the legal person 'koje je kontrolisalo lijek' and a control number. St. 3: 'Umjesto markice može se
  koristiti i neki drugi vid jedinstvenog označavanja serije lijeka (npr. čip).'
* čl. 40a st. 1: 'Izdavanje markica ili nekog drugog vida jedinstvenog označavanja, navedenih u članu 39. ovog Zakona, može se vršiti samo na osnovu: - dozvole za uvoz lijekova … Ureda za veterinarstvo, - izvještaja ovlaštenog pravnog lica za
  ispitivanje i kontrolu lijekova o obavljenoj posebnoj kontroli lijeka.'
* čl. 32 st. 2: 'vrši se i posebna kontrola prve serije novog lijeka prije njegovog stavljanja u promet, kao i svake serije lijeka koji sadržava antibiotike, hormone, narkoanalgetike, serume, vakcine i druge proizvode koje odredi Ministarstvo.'
  St. 3: imported medicines too. St. 4: st. 2 does not cover magistral medicines.
* čl. 33 st. 2: the Ministry names the legal persons that do the special control. čl. 44: medicines are imported only on the state permit.

**Both articles can be kept.** The one bound by čl. 39 and by čl. 40a is the Ministry, and čl. 32 st. 2 gives it the power to put other products under special control. Neither article sets a time, except 'prije stavljanja u promet'. So for a
domestic medicine that the law itself does not put under special control the Ministry can do so, have the control done and issue the stamp on its report (`both_kept`, `not_genuine`). That is laborious, and no conflict.
Besides, the first batch of every new medicine has had a special control, and čl. 40a asks for a report on the control 'lijeka', not 'serije': read so, the later batches have their document already (`kept_by_first_report`).

**What this rests on** (inferences; no clause says so):
* the two documents of čl. 40a, listed with dashes and without 'i' or 'ili', are not both needed for a medicine that is not imported. If they were, no domestic medicine could ever have a stamp, and the conflict would be genuine (`genuine_if_both_always`);
* the stamp is for controlled medicines (čl. 39 st. 2; čl. 59 st. 1 item 8: 'koju kontrolisani lijek mora nostiti'), so not for a magistral medicine, made for one prescription, which čl. 32 st. 1 does not name and st. 4 leaves out. If it were, the conflict
  would be genuine for it (`genuine_if_magistral_too`);
* using the power of čl. 32 st. 2 counts as a way to keep čl. 39. If the duty had to be met without it, and only a report on the same batch counted, the conflict would be genuine (`genuine_without_designation`).

**What remains**: as long as the Ministry has not used that power, a batch outside special control has no clear document for its stamp. The law does not say what then.
-/

namespace BihLaw.Findings.Bih2804

/-- A batch that is to be placed on the market. -/
structure Batch where
  imported : Bool
  /-- The permit of the state Veterinary Office. -/
  importPermit : Bool
  /-- Čl. 44: a medicine is imported only on the basis of the permit. -/
  lawfulImport : imported = true → importPermit = true
  /-- 'prve serije novog lijeka' -/
  firstOfNew : Bool
  /-- Antibiotics, hormones, narcoanalgesics, sera, vaccines. -/
  listed : Bool
  magistral : Bool
  /-- There is a report on the special control of an earlier batch of this medicine. -/
  earlierReport : Bool

/-- How the batch is marked. -/
inductive Marking where
  | none
  | stamp
  /-- čl. 39 st. 3 -/
  | other
  deriving Repr, DecidableEq

/-- What the Ministry does before the batch is placed on the market. -/
structure Course where
  /-- It puts the product under special control (čl. 32 st. 2, 'druge proizvode koje odredi Ministarstvo'). -/
  designates : Bool
  /-- The special control is done by the legal person it named (čl. 33 st. 2), with a report. -/
  controlDone : Bool
  marking : Marking
  deriving Repr, DecidableEq

/-- Special control the law itself orders (čl. 32 st. 2, 3, 4). -/
def orderedByLaw (b : Batch) : Prop :=
  b.imported = true ∨ (b.magistral = false ∧ (b.firstOfNew = true ∨ b.listed = true))

/-- A special control is done where the law orders it, or where the Ministry put the product under it; st. 4 leaves magistral medicines out. -/
def hasReport (designationCounts : Bool) (b : Batch) (c : Course) : Prop :=
  c.controlDone = true ∧
    (orderedByLaw b ∨ (designationCounts = true ∧ b.magistral = false ∧ c.designates = true))

/-- How the two dashes of čl. 40a st. 1 are joined. -/
inductive Dashes where
  /-- either document is enough -/
  | anyOne
  /-- the report always, the import permit for an imported medicine -/
  | eachForItsKind
  /-- both for every medicine -/
  | bothAlways
  deriving Repr, DecidableEq

/-- The basis čl. 40a st. 1 asks for. -/
def basis (d : Dashes) (report : Prop) (b : Batch) : Prop :=
  match d with
  | .anyOne => b.importPermit = true ∨ report
  | .eachForItsKind => (b.imported = true → b.importPermit = true) ∧ report
  | .bothAlways => b.importPermit = true ∧ report

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lijekovima koji se upotrebljavaju u veterinarstvu",
    gazette := "Službene novine Federacije BiH 15/98, 70/08", article := article }

/-- The batches čl. 39 is about: every one to be placed on the market, without magistral medicines unless `magistralToo`. -/
def covered (magistralToo : Bool) (b : Batch) : Prop := b.magistral = false ∨ magistralToo = true

/-- Čl. 39 st. 1 with st. 3: the Ministry issues the stamp, or another marking is used instead. -/
def mustMark (magistralToo : Bool) : Norm Batch Course :=
  { source := src "čl. 39 st. 1"
    scope := covered magistralToo
    deontic := .duty fun _ c => c.marking ≠ .none }

/-- Čl. 40a st. 1: the markings 'navedenih u članu 39.' only on the basis of the documents, so its cases are those of čl. 39. A limit on the issuing, hence in the conduct. Only a report on this batch counts here. -/
def onlyOnBasis (magistralToo : Bool) (d : Dashes) (designationCounts : Bool) : Norm Batch Course :=
  { source := src "čl. 40a st. 1"
    scope := covered magistralToo
    deontic := .duty fun b c => c.marking ≠ .none → basis d (hasReport designationCounts b c) b }

/-- The Ministry puts the product under special control, has it done and issues the stamp. -/
def viaSpecialControl : Course := { designates := true, controlDone := true, marking := .stamp }

/-- That course has the documents for every batch that is no magistral medicine, unless both are needed also for domestic medicines. -/
theorem both_kept (d : Dashes) (hd : d ≠ .bothAlways) (b : Batch) (hm : b.magistral = false) :
    viaSpecialControl.marking ≠ .none ∧ basis d (hasReport true b viaSpecialControl) b := by
  have hr : hasReport true b viaSpecialControl := ⟨rfl, .inr ⟨rfl, hm, rfl⟩⟩
  refine ⟨Marking.noConfusion, ?_⟩
  cases d with
  | anyOne => exact .inr hr
  | eachForItsKind => exact ⟨b.lawfulImport, hr⟩
  | bothAlways => exact absurd rfl hd

/-- The rejection: the Ministry can keep both articles in every case. -/
theorem not_genuine (d : Dashes) (hd : d ≠ .bothAlways) :
    ¬ GenuineConflict (mustMark false) (onlyOnBasis false d true) := by
  intro ⟨b, ⟨ha, _, hc⟩, _⟩
  have hm : b.magistral = false := by
    cases ha.1 with
    | inl h => exact h
    | inr h => exact Bool.noConfusion h
  have h := both_kept d hd b hm
  exact hc viaSpecialControl ⟨h.1, fun _ => h.2⟩

/-- The second ground: if the report on an earlier batch of the medicine is a report on the special control 'lijeka', the stamp of a later batch has its basis without any further step. -/
theorem kept_by_first_report (d : Dashes) (hd : d ≠ .bothAlways) (b : Batch) (h : b.earlierReport = true) :
    basis d (b.earlierReport = true) b := by
  cases d with
  | anyOne => exact .inr h
  | eachForItsKind => exact ⟨b.lawfulImport, h⟩
  | bothAlways => exact absurd rfl hd

/-- A later batch of a domestic medicine of none of the listed groups. -/
def secondBatch : Batch :=
  { imported := false, importPermit := false, lawfulImport := fun h => h, firstOfNew := false, listed := false,
    magistral := false, earlierReport := true }

/-- Two norms with the same conditions in one act: nothing orders them. -/
theorem unordered (m : Bool) (d : Dashes) (k : Bool) :
    ¬ Settled (mustMark m) (onlyOnBasis m d k) ∧ ¬ Settled (onlyOnBasis m d k) (mustMark m) :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: both documents needed for every medicine. No domestic medicine can have them. -/
theorem genuine_if_both_always : GenuineConflict (mustMark false) (onlyOnBasis false .bothAlways true) := by
  refine ⟨secondBatch, ⟨Norm.applies_of_no_exceptions rfl (.inl rfl), Norm.applies_of_no_exceptions rfl (.inl rfl), ?_⟩,
    unordered _ _ _⟩
  intro _ ⟨h1, h2⟩
  exact Bool.noConfusion (h2 h1).1

/-- Nothing orders a special control of the second batch. -/
theorem no_report_by_law (c : Course) : ¬ hasReport false secondBatch c := by
  intro ⟨_, h⟩
  rcases h with (h | ⟨_, h | h⟩) | h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h.1

/-- Control: the power of čl. 32 st. 2 left out of account, and only a report on the same batch counted. -/
theorem genuine_without_designation (d : Dashes) :
    GenuineConflict (mustMark false) (onlyOnBasis false d false) := by
  refine ⟨secondBatch, ⟨Norm.applies_of_no_exceptions rfl (.inl rfl), Norm.applies_of_no_exceptions rfl (.inl rfl), ?_⟩,
    unordered _ _ _⟩
  intro c ⟨h1, h2⟩
  have h := h2 h1
  cases d with
  | anyOne =>
    cases h with
    | inl h => exact Bool.noConfusion h
    | inr h => exact no_report_by_law c h
  | eachForItsKind => exact no_report_by_law c h.2
  | bothAlways => exact Bool.noConfusion h.1

/-- A medicine made in a pharmacy for one prescription. -/
def magistralMedicine : Batch := { secondBatch with magistral := true, earlierReport := false }

/-- Control: the stamp asked for a magistral medicine too. Čl. 32 st. 4 keeps it out of the special control, also of the one the Ministry orders. -/
theorem genuine_if_magistral_too (d : Dashes) :
    GenuineConflict (mustMark true) (onlyOnBasis true d true) := by
  refine ⟨magistralMedicine, ⟨Norm.applies_of_no_exceptions rfl (.inr rfl), Norm.applies_of_no_exceptions rfl (.inr rfl), ?_⟩,
    unordered _ _ _⟩
  intro c ⟨h1, h2⟩
  have hr : ¬ hasReport true magistralMedicine c := by
    intro ⟨_, h⟩
    rcases h with (h | h) | h
    · exact Bool.noConfusion h
    · exact Bool.noConfusion h.1
    · exact Bool.noConfusion h.2.1
  have h := h2 h1
  cases d with
  | anyOne =>
    cases h with
    | inl h => exact Bool.noConfusion h
    | inr h => exact hr h
  | eachForItsKind => exact hr h.2
  | bothAlways => exact Bool.noConfusion h.1

end BihLaw.Findings.Bih2804
