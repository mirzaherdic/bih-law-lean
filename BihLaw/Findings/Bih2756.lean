import BihLaw.Defects

/-!
# BIH-2756: bar on new entry after a 'disciplinska mjera trajnog gubitka prava' (FBiH Zakon o advokaturi čl. 44 st. 1, second case): no such measure exists

Formalized in MH-1979 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

**The text.**
* Čl. 44 st. 1: 'Advokat ne može biti ponovo upisan u Imenik advokata ako je osuđen za krivično djelo … ili kome je izrečena disciplinska mjera trajnog gubitka prava na obavljanje advokature.' The two cases are
  alternatives ('ili'), each with its own persons. Only the second is formalized; the sentence as a whole has cases (`whole_sentence_live`).
* Čl. 114 st. 1: 'advokatu se mogu izreći sljedeće disciplinske sankcije: a) opomena, b) javna opomena, c) novčana kazna i d) zabrana obavljanja djelatnosti i brisanje iz Imenika advokata.'
* Čl. 114 st. 6: 'Disciplinska kazna, zabrana obavljanja djelatnosti i brisanje iz Imenika advokata može se izreći u trajanju od šest mjeseci do pet godina.'
* Čl. 127: disciplinary proceedings begun before the law and not finally decided end by the earlier rules. Čl. 129 ends the earlier law (40/02, 29/03, 18/05, 68/05, 42/11).

**The earlier law.** Its text is not in the corpus, so it is no norm of the finding. It was read in MH-1979 in the High Representative's translation of 25/02 (ohr.int) and in the copies of the consolidated text on the site of
the Bar Association and of a law office: its article on disciplinary measures ends with the deletion from the register for the time of the ban, and gives a ban of six months to five years. So it had no permanent measure either.

**The reading.** 'Disciplinska mjera' is taken as a measure of this act, so one of čl. 114 st. 1 (`Reach.thisLaw`, `defect`). A measure imposed under the earlier law changes nothing (`dead_with_earlier_law`; it rests on
the text read outside the corpus). If a measure under any other law counts (a law before 2002, whose text was not found; a foreign bar), the clause can have a case (`live_if_any_law`).
-/

namespace BihLaw.Findings.Bih2756

open BihLaw

/-- The law under which a disciplinary measure was imposed. -/
inductive MeasureLaw where
  | law2025
  | law2002
  | other
  deriving DecidableEq, Repr

inductive Measure where
  | warning
  | publicWarning
  | fine
  /-- Ban with deletion from the register, for a number of months. -/
  | ban (months : Nat)
  /-- Loss of the right without an end. -/
  | permanentLoss
  deriving DecidableEq, Repr

/-- A former lawyer. -/
structure Former where
  /-- Convicted of an offence that makes unworthy (čl. 7). -/
  convicted : Bool
  law : MeasureLaw
  measure : Measure
  deriving DecidableEq, Repr

inductive Reach where
  | thisLaw
  | federationLaws
  | anyLaw
  deriving DecidableEq, Repr

/-- The measures a law provides for. 1/25: čl. 114 st. 1 and 6. The earlier law: see above. Nothing is known here of other laws. -/
def Provided : MeasureLaw → Measure → Prop
  | .law2025, .ban m => 6 ≤ m ∧ m ≤ 60
  | .law2002, .ban m => 6 ≤ m ∧ m ≤ 60
  | .law2025, .permanentLoss => False
  | .law2002, .permanentLoss => False
  | _, _ => True

/-- The laws whose measures čl. 44 st. 1 means. -/
def Meant : Reach → MeasureLaw → Prop
  | .thisLaw, l => l = .law2025
  | .federationLaws, l => l = .law2025 ∨ l = .law2002
  | .anyLaw, _ => True

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 44 st. 1, second case (quoted above). Conditions: a measure of permanent loss was imposed, as a measure the law it was imposed under provides for. Compliant: no new entry (`false`). -/
def bar (r : Reach) : Norm Former Bool :=
  { source := src "čl. 44 st. 1"
    scope := fun s => s.measure = .permanentLoss ∧ Meant r s.law ∧ Provided s.law s.measure
    deontic := .duty fun _ entered => entered = false }

/-- Nobody meets the second case: čl. 114 provides for no permanent loss. -/
theorem defect : DeadRule (bar .thisLaw) := by
  intro s ⟨hm, hl, hp⟩
  have hl : s.law = .law2025 := hl
  rw [hm, hl] at hp
  exact hp

/-! ## Controls -/

/-- The same with the measures of the earlier law, as read outside the corpus. -/
theorem dead_with_earlier_law : DeadRule (bar .federationLaws) := by
  intro s ⟨hm, hl, hp⟩
  rw [hm] at hp
  cases hl with
  | inl h => rw [h] at hp; exact hp
  | inr h => rw [h] at hp; exact hp

/-- If a measure under any other law counts, the clause has a case once such a law provides for a permanent loss. -/
theorem live_if_any_law : ¬ DeadRule (bar .anyLaw) :=
  not_deadRule_of_scope (s := { convicted := false, law := .other, measure := .permanentLoss }) ⟨rfl, trivial, trivial⟩

/-- The whole sentence, both cases. -/
def wholeSentence : Norm Former Bool :=
  { bar .thisLaw with scope := fun s => s.convicted = true ∨ (bar .thisLaw).scope s }

/-- The sentence as a whole is no dead rule: its first case, a conviction, has persons. -/
theorem whole_sentence_live : ¬ DeadRule wholeSentence :=
  not_deadRule_of_scope (s := { convicted := true, law := .law2025, measure := .warning }) (Or.inl rfl)

end BihLaw.Findings.Bih2756
