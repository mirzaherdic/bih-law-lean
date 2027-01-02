import BihLaw.Defects

/-!
# BIH-2729: notice of an impediment at least three days before the training, where the impediment arises later (FBiH training programme for 2026, point 22.5)

Formalized in MH-3080.

* Point 22.5 (`čl. 22 st. 5`): 'U slučaju opravdane spriječenosti, edukator je dužan o tome obavijestiti Federalno ministarstvo najkasnije tri dana prije održavanja edukacije.'
* Point 22.6 (`čl. 22 st. 6`): 'Izostanak odabranog edukatora s edukacije bez prethodne ili blagovremene najave predstavlja osnov za gubitak statusa edukatora i skidanje s Liste certifikovanih
  edukatora.'

**What makes compliance impossible.** The notice is 'o tome', of the impediment, so it cannot come before the educator knows or can foresee it. The last day is three days before the
training. Where the impediment shows only after that day, no day is left. No article writes the first premise; it follows from what a notice is.

**The reading** (`Reading`). `.asWritten`: the duty holds in every case of a justified impediment. `.knownInTime`: only where the impediment is known while the three days can still be kept;
then it can always be met (`knownInTime_meetable`). The first is taken: point 22.5 has no such condition, and the second leaves the educator who falls ill the day before with no duty to
say so (as in BIH-1999). The second is the more sensible rule, so the finding depends on the reading.

Point 22.6 softens the sanction, not the duty: a notice on the eve is 'prethodna', so the absence need not cost the status.

'Opravdane' is an open term: the programme does not say what justifies an absence. Days are calendar days; working days would only make the time longer.
-/

namespace BihLaw.Findings.Bih2729

/-- An educator chosen for a training, who will not be able to hold it. Days are counted on one calendar. -/
structure Impediment where
  /-- chosen by the Ministry to hold the training (points 21.1, 22.3) -/
  chosen : Bool
  /-- cannot hold it on its day -/
  prevented : Bool
  /-- the day of the training -/
  training : Nat
  /-- the first day on which the educator knows or can foresee the impediment -/
  knownFrom : Nat
  deriving Repr

def programmeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu",
    gazette := "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026",
    article := "čl. 22 st. 5" }

/-- 'Opravdane': whether the impediment justifies the absence. -/
def justified : OpenTerm Impediment :=
  { term := "opravdane spriječenosti"
    source := programmeSource
    decidedBy := "the Federal Ministry of Labour and Social Policy, which keeps the list of educators"
    why := "the programme gives no grounds and no criteria" }

inductive Reading where
  | asWritten
  | knownInTime
  deriving Repr, DecidableEq

/-- Point 22.5 (quoted above). Conditions: a chosen educator, prevented on the day of the training, for a reason that justifies it, known by that day; on `.knownInTime` also known three days
before. Conduct: the day of the notice. Compliant: not before the impediment is known and at the latest three days before the training. -/
def notify (r : Reading) : Norm Impediment Nat :=
  { source := programmeSource
    enacted := 20260225
    scope := fun i => i.chosen = true ∧ i.prevented = true ∧ justified.Holds i ∧ i.knownFrom ≤ i.training ∧
      (r = .knownInTime → i.knownFrom + 3 ≤ i.training)
    deontic := .duty fun i day => i.knownFrom ≤ day ∧ day + 3 ≤ i.training }

/-- Where the duty holds, it cannot be met exactly when the impediment shows in the last three days. -/
theorem impossible_iff (i : Impediment) (hs : (notify .asWritten).scope i) :
    ImpossibleDutyAt (notify .asWritten) i ↔ i.training < i.knownFrom + 3 := by
  constructor
  · intro hi
    have hc : ¬ (i.knownFrom ≤ i.knownFrom ∧ i.knownFrom + 3 ≤ i.training) := hi.2 i.knownFrom
    omega
  · intro h
    refine ⟨Norm.applies_of_no_exceptions rfl hs, fun day hc => ?_⟩
    have hc : i.knownFrom ≤ day ∧ day + 3 ≤ i.training := hc
    omega

/-- The training is on day 10; the educator falls ill on day 9, without an earlier sign. -/
def witness : Impediment := { chosen := true, prevented := true, training := 10, knownFrom := 9 }

/-- An educator falls ill the day before the training. The notice was due two days before the illness. If the Ministry holds the illness to justify the absence, the duty governs the case and no
day of notice meets it. -/
theorem defect (h : Determined [justified] witness) : ImpossibleDuty (notify .asWritten) :=
  ⟨witness, (impossible_iff witness
    ⟨rfl, rfl, h justified (List.mem_cons_self ..), by decide, fun e => Reading.noConfusion e⟩).2 (by decide)⟩

/-- Control: on the other reading the duty can always be met. -/
theorem knownInTime_meetable : ¬ ImpossibleDuty (notify .knownInTime) :=
  not_impossibleDuty_of_meetable (n := notify .knownInTime) rfl fun i h =>
    ⟨i.knownFrom, Nat.le_refl _, h.1.2.2.2.2 rfl⟩

/-- Control: an impediment known three days ahead can be announced in time. -/
theorem met_if_known (i : Impediment) (h : i.knownFrom + 3 ≤ i.training) : ¬ ImpossibleDutyAt (notify .asWritten) i :=
  fun hi => hi.2 i.knownFrom ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih2729
