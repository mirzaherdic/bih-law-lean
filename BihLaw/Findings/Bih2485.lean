import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-2485: the next candidate from the reserve list (state Zakon o državnoj službi čl. 29 st. 5), when the list is no longer kept (čl. 28 st. 5)

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation to
93/17, with 18/24 applied in `corpus/`). Formalized in MH-1858; the cantonal counterparts are BIH-1426 and BIH-1404.

* Čl. 28 st. 5: 'Rezervna lista uspješnih kandidata čuva se do isteka probnog rada postavljenog državnog službenika.'
* Čl. 29 st. 1: 'Nakon preuzimanja dužnosti, državni službenik prolazi period probnog rada. Period probnog rada … ukupno traje dvanaest
  mjeseci, osim ako ovim zakonom nije drugačije utvrđeno.'
* Čl. 29 st. 2: 'Neposredno nadređeni državni službenik određuje se kao supervizor odgovoran za davanje ocjene rada na kraju probnog perioda. …'
* Čl. 29 st. 3: 'Ako je ocjena rada: … b) nezadovoljavajuća, institucija razrješava dužnosti državnog službenika …'
* Čl. 29 st. 4: 'Izuzetno od stava 3. ovog člana, rukovodilac institucije na obrazložen zahtjev državnog službenika može produžiti probni
  rad za još šest mjeseci.'
* Čl. 29 st. 5: 'Ukoliko je državni službenik razriješen dužnosti u skladu sa stavom 3. b) ovog člana ili iz bilo kog drugog zakonskog
  razloga, slijedeći uspješni kandidat sa rezervne liste iz člana 28. stav 3. ovog zakona postavlja se na upražnjeno radno mjesto
  državnog službenika.' The list stood in čl. 28 st. 3 when this was written; it is st. 5 today.

**The clash of times.** The grade is given at the end of the probation and the dismissal follows it, so the usual dismissal for an
unsatisfactory probation comes when the list is no longer kept; a dismissal for another legal reason may come years later.

**The reading.** The next candidate is appointed 'sa rezervne liste' only while that list is kept. Two other readings remove the defect:
the time binds the body only to keep the document (`meetable_if_list_usable_later`); st. 5 speaks only of dismissals during
the probation (`meetable_if_only_while_kept`), against 'iz bilo kog drugog zakonskog razloga' and against st. 3, where the grade comes at
the end. A dismissal on the last day of the probation still finds the list (`last_day_met`): unlike BIH-1404, the case claimed here comes later.
-/

namespace BihLaw.Findings.Bih2485

open BihLaw
open BihLaw.Findings.Bih0409 (plusMonths)

/-- The ground of the dismissal (čl. 29 st. 5). -/
inductive Ground where
  /-- 'u skladu sa stavom 3. b) ovog člana': an unsatisfactory probation -/
  | probation
  /-- 'iz bilo kog drugog zakonskog razloga' -/
  | otherLegal
  deriving DecidableEq

/-- A civil servant appointed after a public competition, who was on probation, and was dismissed. Persons without a probation (čl. 29
st. 6) are left out: for them čl. 28 st. 5 gives the list no end. -/
structure Situation where
  ground : Ground
  /-- the post the servant held is vacant ('upražnjeno radno mjesto'), so not abolished -/
  vacant : Bool
  /-- successful candidates on the reserve list (čl. 28 st. 5) -/
  reserve : Nat
  /-- the day the servant took up the duty -/
  tookDuty : Date
  /-- the probation was prolonged by six months (čl. 29 st. 4) -/
  prolonged : Bool
  /-- the day of the dismissal -/
  dismissed : Date
  dismissed_valid : dismissed.Valid
  dismissed_after : tookDuty ≤ dismissed

/-- The first day after the probation (čl. 29 st. 1 and 4). -/
def afterProbation (s : Situation) : Date := plusMonths s.tookDuty (if s.prolonged then 18 else 12)

/-- Čl. 28 st. 5: the list is kept on day `d`, until the probation has run out. A dismissal during the probation does not end the list
earlier: that only helps compliance. -/
def listKept (s : Situation) (d : Date) : Prop := d < afterProbation s

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- Čl. 29 st. 5 (quoted above).

Conditions encoded: a servant dismissed after an unsatisfactory probation or for any other legal reason (either ground suffices); the post
is vacant; someone is on the reserve list, so that its being empty is not what makes the duty impossible. No exception is written elsewhere.

Complying (conduct: the day the next candidate from the list is appointed): a calendar day, not before the dismissal that makes the post
vacant, on which the list of čl. 28 st. 5 is still kept. -/
def appointNext : Norm Situation Date :=
  { source := src "čl. 29 st. 5",
    scope := fun s => (s.ground = .probation ∨ s.ground = .otherLegal) ∧ s.vacant = true ∧ 0 < s.reserve,
    deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d ∧ listKept s d }

/-- Whatever the ground, a dismissal after the probation finds no list. -/
theorem impossible_after_probation (s : Situation) (ha : appointNext.applies s) (hd : afterProbation s ≤ s.dismissed) :
    ImpossibleDutyAt appointNext s := by
  refine ⟨ha, fun d hc => ?_⟩
  have h1 : s.dismissed ≤ d := hc.2.1
  have h2 : d < afterProbation s := hc.2.2
  simp only [Date.lt_def, Date.le_def] at h1 h2 hd
  omega

/-- The witness: the servant took up the duty on 1 March 2025; the twelve months ended on 28 February 2026; the grade given at their end
was unsatisfactory and the dismissal followed on 10 March 2026. Two candidates are on the reserve list. -/
def witness : Situation :=
  { ground := .probation, vacant := true, reserve := 2, tookDuty := ⟨2025, 3, 1⟩, prolonged := false, dismissed := ⟨2026, 3, 10⟩,
    dismissed_valid := by decide, dismissed_after := by decide }

/-- The last day the list is kept in the witness is 28 February 2026. -/
theorem witness_list_end : listKept witness ⟨2026, 2, 28⟩ ∧ ¬ listKept witness ⟨2026, 3, 1⟩ :=
  ⟨by unfold listKept; decide, by unfold listKept; decide⟩

/-- The duty governs the witness and no day meets it. -/
theorem defect : ImpossibleDuty appointNext :=
  ⟨witness, impossible_after_probation witness (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, by decide⟩) (by decide)⟩

/-- A satisfactory probation, and a dismissal two years later for another legal reason. -/
def later : Situation :=
  { witness with ground := .otherLegal, dismissed := ⟨2028, 3, 10⟩, dismissed_valid := by decide, dismissed_after := by decide }

theorem impossible_later : ImpossibleDutyAt appointNext later :=
  impossible_after_probation later (Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, by decide⟩) (by decide)

/-- Control: dismissed on the last day of the probation, the servant can be replaced from the list that day. -/
def lastDay : Situation :=
  { witness with dismissed := ⟨2026, 2, 28⟩, dismissed_valid := by decide, dismissed_after := by decide }

theorem last_day_met : ¬ ImpossibleDutyAt appointNext lastDay :=
  fun h => h.2 ⟨2026, 2, 28⟩ ⟨by decide, by decide, by unfold listKept; decide⟩

/-- A reading not taken: the time binds the body to keep the document, and a candidate may be called from it later. -/
def appointFromOldList : Norm Situation Date :=
  { appointNext with deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d }

theorem meetable_if_list_usable_later : ¬ ImpossibleDuty appointFromOldList :=
  not_impossibleDuty_of_meetable (n := appointFromOldList) rfl fun s _ => ⟨s.dismissed, s.dismissed_valid, Nat.le_refl _⟩

/-- The other reading not taken: st. 5 governs only dismissals made while the list is kept. -/
def appointWhileKept : Norm Situation Date :=
  { appointNext with scope := fun s => appointNext.scope s ∧ listKept s s.dismissed }

theorem meetable_if_only_while_kept : ¬ ImpossibleDuty appointWhileKept :=
  not_impossibleDuty_of_meetable (n := appointWhileKept) rfl fun s h => ⟨s.dismissed, s.dismissed_valid, Nat.le_refl _, h.1.2⟩

end BihLaw.Findings.Bih2485
