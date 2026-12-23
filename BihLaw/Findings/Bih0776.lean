import BihLaw.Defects

/-!
# BIH-0776: notice of an annulled decision 'u roku od sedam (7) dana od dana donošenja odluke' (HNK Zakon o visokom obrazovanju čl. 49 st. 3): impossible where the decision is annulled after its seventh day

Formalized in MH-783, on a stated reading; the reading that removes the defect is proved to remove it.

Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 4/12,
never amended), čl. 49 st. 3: 'Rektor univerziteta, odnosno, dekan/direktor visoke škole obavezan je poništiti, odnosno,
obustaviti od izvršenja odluku, ako je suprotna Zakonu, i drugim propisima te statutu visokoškolske ustanove. O poništenju,
odnosno, obustavljanju od izvršenja odluke obavezan je rektor ili dekan/direktor, u roku od sedam (7) dana od dana
donošenja odluke, obavijestiti senat, odnosno, upravni odbor, u skladu s njihovom nadležnošću i Ministarstvo.'

**The reading** (`Reading`): from which day the seven days run.
* `.annulledDecision`, the one `defect` rests on: 'odluka' is the decision annulled or suspended. It is the only thing the
  paragraph calls 'odluka', twice before the time limit, the second time in the same sentence; the rector's own act is
  called 'poništenje' and 'obustavljanje'.
* `.annulment`: 'donošenje odluke' is the making of the rector's decision to annul or suspend. It is the more sensible
  rule and the text can bear it, since an annulment is itself made by a decision. `annulment_meetable` proves that the
  duty can then always be met, so on it there is no defect.

Modelling choices.
* Days are counted from a common origin (`Nat`). Situation: a decision, the day it was adopted and the day the rector
  annulled or suspended it, which cannot precede the adoption.
* 'suprotna Zakonu, i drugim propisima te statutu' is read as three alternatives, any of which suffices. The witness is
  contrary to all three, so it is in scope on the cumulative reading too.
* The first sentence sets no time limit for the annulment, nor does any other paragraph, so a late annulment is within
  the duty. Čl. 125 st. 1 tač. b fines a rector who does not suspend an unlawful act and notify the Ministry, and names no
  time limit either.
* Complying: the notice is 'o poništenju, odnosno, obustavljanju', of an annulment or suspension made, so it is given on
  its day or later; and within seven days of the day the reading names. A notice on the seventh day is in time.
* Exception: theological institutions (čl. 136 st. 1).
-/

namespace BihLaw.Findings.Bih0776

open BihLaw

/-- A decision of a body of a higher education institution and what the rector (dean, director) did with it. -/
structure Situation where
  contraryToLaw : Bool
  contraryToRegulations : Bool
  contraryToStatute : Bool
  /-- The rector or dean/director annulled it or suspended its execution. -/
  annulledOrSuspended : Bool
  /-- The day the decision was adopted. -/
  adoptedOn : Nat
  /-- The day of the annulment or suspension (where there is one). -/
  annulledOn : Nat
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  /-- A decision is annulled or suspended only once it has been adopted. -/
  order : adoptedOn ≤ annulledOn

/-- Which 'donošenje odluke' starts the seven days. -/
inductive Reading where
  /-- The adoption of the decision that is annulled or suspended. -/
  | annulledDecision
  /-- The making of the rector's decision to annul or suspend. -/
  | annulment
  deriving Repr, DecidableEq

/-- The day from which the seven days run. -/
def Reading.start : Reading → Situation → Nat
  | .annulledDecision, s => s.adoptedOn
  | .annulment, s => s.annulledOn

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12", article }

/-- Čl. 136 st. 1: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitutions : Exception Situation :=
  { source := src "čl. 136 st. 1", holds := fun s => s.theological = true }

/-- Čl. 49 st. 3, second sentence (quoted above).

Conditions encoded: a decision contrary to the law, other regulations or the statute, which the rector or dean/director
has annulled or suspended. Exception: čl. 136 st. 1. Complying (conduct: the day of the notice): not before the annulment
or suspension it reports, and within seven days of the day the reading names. -/
def notifyAnnulment (r : Reading) : Norm Situation Nat :=
  { source := src "čl. 49 st. 3"
    scope := fun s =>
      (s.contraryToLaw = true ∨ s.contraryToRegulations = true ∨ s.contraryToStatute = true) ∧
        s.annulledOrSuspended = true
    exceptions := [theologicalInstitutions]
    deontic := .duty fun s day => s.annulledOn ≤ day ∧ day ≤ r.start s + 7 }

/-- Witness (hypothetical), days counted from 1 March as day 1: the governing board adopts an unlawful decision on
1 March; it comes to the rector's notice on 15 March, and the rector annuls it on 16 March. -/
def witness : Situation :=
  { contraryToLaw := true, contraryToRegulations := true, contraryToStatute := true, annulledOrSuspended := true,
    adoptedOn := 1, annulledOn := 16, theological := false, order := by decide }

theorem applies_witness (r : Reading) : (notifyAnnulment r).applies witness := by
  refine ⟨⟨Or.inl rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- Every annulment the duty governs that comes after the decision's seventh day leaves no day for the notice. -/
theorem impossibleAt_late (s : Situation) (hs : (notifyAnnulment .annulledDecision).applies s)
    (h : s.adoptedOn + 7 < s.annulledOn) : ImpossibleDutyAt (notifyAnnulment .annulledDecision) s :=
  ⟨hs, fun _ hc => absurd (Nat.le_trans hc.1 hc.2) (Nat.not_le_of_lt h)⟩

/-- The duty governs the witness and no day meets it: the notice would have to be given by 8 March of an annulment made on
16 March. -/
theorem defect : ImpossibleDuty (notifyAnnulment .annulledDecision) :=
  ⟨witness, impossibleAt_late witness (applies_witness _) (by decide)⟩

/-- On the other reading, seven days from the annulment, the duty can always be met: no defect. -/
theorem annulment_meetable : ¬ ImpossibleDuty (notifyAnnulment .annulment) :=
  not_impossibleDuty_of_meetable (n := notifyAnnulment .annulment) rfl fun s _ =>
    ⟨s.annulledOn, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- Control: on the literal reading too, a decision annulled within seven days of its adoption can be notified in time. -/
theorem prompt_meetable (s : Situation) (h : s.annulledOn ≤ s.adoptedOn + 7) :
    ¬ ImpossibleDutyAt (notifyAnnulment .annulledDecision) s :=
  fun hi => hi.2 s.annulledOn ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih0776
