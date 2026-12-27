import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3552 (rejected): when provisions cease to apply after the Constitutional Court of BiH set a time limit for alignment (Pravila čl. 61 st. 6 vs st. 5)

Decided in MH-2437, as BIH-1086 (a reference to the wrong paragraph that the article itself excludes).

* Pravila čl. 61 st. 3: annulled provisions 'prestaju važiti narednog dana od dana objavljivanja odluke Ustavnog suda u "Službenom glasniku BiH"'. St. 4:
  'Izuzetno, Ustavni sud može odlukom kojom se utvrđuje nesaglasnost … odrediti rok za usaglašavanje koji ne može biti duži od šest mjeseci.' St. 5: 'Ako se u
  ostavljenom roku iz stava (4) ovog člana ne otkloni utvrđena nesaglasnost, Ustavni sud će svojom odlukom utvrditi da nesaglasne odredbe prestaju važiti.'
  St. 6: 'Narednog dana od dana objavljivanja odluke iz stava (4) ovog člana u "Službenom glasniku BiH" prestaju važiti nesaglasne odredbe.'

Text: the consolidated text 94/14 with 47/23 and 41/24 applied by the project.

**The decision st. 6 means** (`Reading`).
* `ofParagraph5`, taken: the decision by which the Court finds that the provisions cease to apply. St. 6 gives the day on which they do, st. 5 names the decision
  that says they do and gives no day, and st. 3 has the same rule for the ordinary case. With the printed number the article would undo itself: the
  provisions would be gone before the time limit, the decision of st. 5 would always come too late (`paragraph5_idle`), and the exception of st. 4
  ('Izuzetno') would end in the result of st. 3.
* `asPrinted`: the decision of st. 4, which sets the time limit. That collides (`conflict_as_printed`).
-/

namespace BihLaw.Findings.Bih3552

/-- A provision of the Rules. Čl. VI st. 2 tač. b of the Constitution is their authority. -/
def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravila Ustavnog suda Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    article }

/-- The provisions were found unconstitutional, a time limit was set and the fault has not been removed in it. The last condition stands here and not in one
norm, so that neither paragraph looks special for it. Days are counted on one calendar. -/
structure Course where
  /-- Day the decision of st. 4 is published. -/
  first : Nat
  /-- Last day of the time limit. -/
  limit : Nat
  /-- Day the decision of st. 5 is published, if it is. -/
  second : Option Nat
  runs : first < limit
  /-- St. 5: that decision comes only after the time limit. -/
  after : ∀ d, second = some d → limit < d

inductive Reading where
  | ofParagraph5
  | asPrinted
  deriving Repr, DecidableEq

/-- The day the decision meant by st. 6 is published. -/
def Course.decision (s : Course) : Reading → Option Nat
  | .ofParagraph5 => s.second
  | .asPrinted => some s.first

/-- Pravila čl. 61 st. 6 (quoted above). Condition encoded: the decision it means is published. Conduct: the first day on which the provisions no longer apply,
if there is one. Compliant: the day after the publication. -/
def ceases (r : Reading) : Norm Course (Option Nat) :=
  { source := rules "čl. 61 st. 6"
    scope := fun s => (s.decision r).isSome = true
    deontic := .duty fun s c => c = (s.decision r).map (· + 1) }

/-- Pravila čl. 61 st. 5 with st. 4 (quoted above). Compliant: the provisions do not cease to apply before the time limit has passed; until then nobody may find
that they do. That they apply meanwhile is an inference from the time limit and the later decision. -/
def notBeforeLimit : Norm Course (Option Nat) :=
  { source := rules "čl. 61 st. 5"
    scope := fun _ => True
    deontic := .duty fun s c => ∀ d, c = some d → s.limit < d }

/-- With the reference read as st. 5 both paragraphs are met by the same day: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict (ceases .ofParagraph5) notBeforeLimit := by
  rintro ⟨s, ⟨_, _, hc⟩, _⟩
  refine hc (s.second.map (· + 1)) ⟨rfl, fun d hd => ?_⟩
  cases h : s.second with
  | none => rw [h] at hd; cases hd
  | some e =>
    rw [h] at hd
    have he := s.after e h
    have : e + 1 = d := Option.some.inj hd
    omega

/-- With the printed reference the provisions are gone before the decision of st. 5 can be published, whenever that is. -/
theorem paragraph5_idle (s : Course) (d : Nat) (h : s.second = some d) : s.first + 1 < d := by
  have := s.after d h
  have := s.runs
  omega

/-- The decision is published on day 1 with a time limit to day 180. -/
def sixMonths : Course := { first := 1, limit := 180, second := none, runs := by decide, after := fun _ h => nomatch h }

/-- Control: as printed, st. 6 ends the provisions on day 2 and st. 5 not before day 181. -/
theorem conflict_as_printed : GenuineConflict (ceases .asPrinted) notBeforeLimit := by
  refine ⟨sixMonths, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun _ => trivial, fun _ => rfl⟩) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h1, h2⟩
  exact absurd (h2 2 h1) (by decide)

end BihLaw.Findings.Bih3552
