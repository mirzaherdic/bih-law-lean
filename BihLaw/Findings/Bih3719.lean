import BihLaw.Defeasible

/-!
# BIH-3719: a second trainee contract after a failed exam (Zakon o radu u Kantonu Sarajevo čl. 4 st. 3) vs a trainee only at the first job in the occupation (FBiH Zakon o radu čl. 32 st. 2)

Formalized in MH-2460.

* KS čl. 4 st. 2 and 3: who does not pass the trainee exam in time may repeat it within three months; 'Pripravnik koji ne položi pripravnički ispit u smislu prethodnog
  stava, može u svojstvu pripravnika sa istim ili drugim poslodavcem zaključiti novi ugovor o radu na određeno vrijeme.'
* FBiH čl. 32 st. 1: 'Radi stručnog osposobljavanja za samostalan rad, poslodavac može zaključiti ugovor o radu sa pripravnikom.' St. 2: 'Pripravnikom se smatra lice sa
  završenom srednjom ili višom školom, odnosno fakultetom koje prvi put zasniva radni odnos u tom zanimanju, a koje je prema zakonu, obavezno položiti stručni ispit
  ili mu je za rad u zanimanju potrebno prethodno radno iskustvo.' St. 4: a trainee has 70 % of the salary.
* FBiH čl. 171 st. 1 tač. 11 fines an employer who 'zaključi ugovor o radu s pripravnikom ili utvrdi pripravniku plaću, suprotno članu 32. ovog zakona'.

**Does a definition forbid anything?** St. 2 says with whom the contract of st. 1 may be made, and tač. 11 punishes a trainee contract contrary to čl. 32. Read together
they forbid a trainee contract with somebody who is no trainee. An inference: if st. 2 only explained a word, nothing would collide (`no_conflict_if_definition_only`).

**First job in the occupation.** The first trainee contract is a contract of employment (st. 1), so after it the person does not enter employment in that
occupation 'prvi put'. In another occupation the person may (`no_collision_in_other_occupation`). An ordinary contract is open under both laws (`ordinary_contract_lawful`).

'Ako zakonom nije drugačije određeno' stands in st. 3, on the duration, not in st. 2.

**Does the cantonal law still govern?** Open, and no theorem decides it. It carries out the FBiH law 43/99, which 26/16 čl. 183 ended. For its survival: 26/16
čl. 181 has the cantons adopt 'odnosno uskladiti' their regulations and ends none; no act list that was read shows a repeal (some issues were not checked), and the
canton's labour ministry lists the law. Against: its basis is gone. Every norm of it here takes `governs`; with `false` nothing collides (`no_conflict_if_ended`).

**Priority.** Two legal orders: neither *posterior* nor *specialis* orders them, and neither article gives way to the other law.
-/

namespace BihLaw.Findings.Bih3719

open BihLaw

/-- A person who once was a trainee and is offered a new contract. -/
structure Case where
  /-- Finished secondary school, higher school or faculty. -/
  schooled : Bool
  /-- Has had an employment contract as a trainee and failed the exam and its repetition (KS čl. 4 st. 2). -/
  failedAgain : Bool
  /-- The new contract is for the occupation of the first one. -/
  sameOccupation : Bool
  /-- Has worked in the occupation of the new contract before, other than as that trainee. -/
  otherEarlierJob : Bool
  /-- Must by law pass a professional exam. -/
  examByLaw : Bool
  /-- Needs previous work experience for the occupation. -/
  experienceNeeded : Bool

inductive Contract where
  | asTrainee
  | ordinary
  | none
  deriving DecidableEq

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 19/00", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

/-- 'Prvi put zasniva radni odnos u tom zanimanju'. -/
def FirstInOccupation (s : Case) : Prop :=
  ¬ (s.failedAgain = true ∧ s.sameOccupation = true) ∧ s.otherEarlierJob = false

/-- FBiH čl. 32 st. 2: who is a trainee. -/
def Trainee (s : Case) : Prop :=
  s.schooled = true ∧ FirstInOccupation s ∧ (s.examByLaw = true ∨ s.experienceNeeded = true)

/-- KS čl. 4 st. 3 (quoted above). Condition: a trainee who failed the repeated exam. Allowed: a new fixed-term contract as a trainee. In force 22. 9. 2000. -/
def secondTry (governs : Bool) : Norm Case Contract :=
  { source := cantonal "čl. 4 st. 3"
    enacted := 20000922
    scope := fun s => governs = true ∧ s.failedAgain = true
    deontic := .permission fun _ c => c = .asTrainee }

/-- FBiH čl. 32 st. 1 and 2 with čl. 171 st. 1 tač. 11: a trainee contract only with a trainee. -/
def onlyTrainees : Norm Case Contract :=
  { source := federal "čl. 32 st. 2"
    enacted := 20160414
    scope := fun _ => True
    deontic := .duty fun s c => c = .asTrainee → Trainee s }

/-- A year as a trainee, two failed exams, the same occupation again. -/
def failed : Case :=
  { schooled := true, failedAgain := true, sameOccupation := true, otherEarlierJob := false, examByLaw := true, experienceNeeded := false }

/-- The witness in words: a person worked in Sarajevo for a year as a trainee and failed the exam and its repetition. Another employer offers a second trainee
contract in the same occupation. The cantonal law allows it; under the federal law the person no longer enters employment in the occupation for the first time and is no trainee. -/
theorem conflict : GenuineConflict (secondTry true) onlyTrainees :=
  ⟨failed, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      .asTrainee, rfl, fun h => (h rfl).2.1.1 ⟨rfl, rfl⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- A new occupation, never worked in before: the person is a trainee again under both laws. -/
theorem no_collision_in_other_occupation (s : Case) (hs : s.schooled = true) (ho : s.sameOccupation = false) (he : s.otherEarlierJob = false)
    (hx : s.examByLaw = true ∨ s.experienceNeeded = true) : ¬ Collide (secondTry true) onlyTrainees s := by
  rintro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨hs, ⟨fun h => Bool.false_ne_true (ho.symm.trans h.2), he⟩, hx⟩

/-- An ordinary contract with full salary is lawful under the federal law whoever the person is. -/
theorem ordinary_contract_lawful (s : Case) : Contract.ordinary = .asTrainee → Trainee s :=
  fun h => Contract.noConfusion h

/-- Čl. 32 st. 2 read as a mere explanation of a word: it forbids no contract. -/
def definitionOnly : Norm Case Contract :=
  { onlyTrainees with deontic := .duty fun _ _ => True }

theorem no_conflict_if_definition_only : ¬ GenuineConflict (secondTry true) definitionOnly :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

/-- If the cantonal law ended with the federal law 43/99, nothing collides. -/
theorem no_conflict_if_ended : ¬ GenuineConflict (secondTry false) onlyTrainees :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

end BihLaw.Findings.Bih3719
