import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1601 (rejected): the report on the state of space after the FBiH Spatial Plan: after two years (law čl. 11 st. 2) and after four (decree čl. 23 st. 5)

Formalized in MH-1170.

* Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine čl. 11 st. 2: "O stanju prostora na teritoriju
  Federacije i kantona radi se, po isteku dvije godine od donošenja Prostornog plana Federacije, Izvještaj o stanju u prostoru".
* Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata čl. 23 st. 5: "U skladu sa članom 11. Zakona o prostornom planiranju i
  korištenju zemljišta, nakon četiri godine radi se Izvještaj o stanju u prostoru."
* The same decree, čl. 23 st. 3: "obaveza izrade: izvještaja o stanju u prostoru iz člana 11. Zakona … i novih programa mjera za provođenje
  plana svake dvije godine".

**Why both can be honoured.** Each provision asks that a report be made at a time; neither forbids a report at another time. The decree itself
has the reports of čl. 11 made every two years (st. 3), so it knows more than one, and the second of them falls after four years. A report after
two years and another after four follow all three provisions.

* Conduct: the times, in months from the adoption of the plan, at which a report is made. The provisions say 'po isteku' and 'nakon'; the
  model asks for a report exactly at the end of the period, the strictest reading, so the compatibility does not depend on a later report
  counting for an earlier one.
* **The reading not taken**: st. 5 as fixing the time of the *only* report, so that none is made before four years. Then the decree collides with
  its law (`conflict_if_only_report`); but it would also contradict st. 3 of its own article (`only_report_breaks_st3`).
-/

namespace BihLaw.Findings.Bih1601

open BihLaw

/-- An adopted spatial plan. -/
structure Plan where
  /-- it is the 'Prostorni plan Federacije' (law čl. 11 st. 2) -/
  federal : Bool
  /-- its period, in months (240 for the Federation's: law čl. 9 st. 7, čl. 21a st. 1) -/
  period : Nat

/-- When reports on the state of space are made. -/
structure Reports where
  /-- a report is made this many months after the adoption of the plan -/
  madeAt : Nat → Prop

/-- Law čl. 11 st. 2 (quoted above). Condition: the plan is the Spatial Plan of the Federation. -/
def law : Norm Plan Reports :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article := "čl. 11 st. 2" },
    scope := fun p => p.federal = true,
    deontic := .duty fun _ r => r.madeAt 24 }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
    gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article }

/-- Decree čl. 23 st. 5, first sentence (quoted above). It governs every spatial plan (čl. 10 to 26). -/
def decree : Norm Plan Reports :=
  { source := decreeSrc "čl. 23 st. 5",
    scope := fun _ => True,
    deontic := .duty fun _ r => r.madeAt 48 }

/-- Decree čl. 23 st. 3 (quoted above): reports every two years while the plan runs. -/
def everyTwoYears (p : Plan) (r : Reports) : Prop := ∀ n, 0 < n → 24 * n ≤ p.period → r.madeAt (24 * n)

/-- A report at the end of every second year follows the law and both paragraphs of the decree, for every plan. -/
theorem compatible (p : Plan) :
    ∃ r : Reports, r.madeAt 24 ∧ r.madeAt 48 ∧ everyTwoYears p r :=
  ⟨⟨fun m => ∃ n, m = 24 * n⟩, ⟨1, rfl⟩, ⟨2, rfl⟩, fun n _ _ => ⟨n, rfl⟩⟩

/-- The two provisions collide in no case. -/
theorem not_genuine : ¬ GenuineConflict law decree := by
  intro ⟨p, ⟨_, _, h⟩, _⟩
  obtain ⟨r, h2, h4, _⟩ := compatible p
  exact h r ⟨h2, h4⟩

/-- The reading not taken: the report after four years is the only one, so none is made earlier. -/
def decreeOnly : Norm Plan Reports :=
  { decree with deontic := .duty fun _ r => r.madeAt 48 ∧ ∀ m, m < 48 → ¬ r.madeAt m }

/-- On that reading the decree would collide with its law. -/
theorem conflict_if_only_report : GenuineConflict law decreeOnly :=
  ⟨⟨true, 240⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h1, _, h2⟩ => h2 24 (by decide) h1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- And st. 3 of the same article could not be followed beside st. 5 for any plan of two years or more. -/
theorem only_report_breaks_st3 (p : Plan) (hp : 24 ≤ p.period) (r : Reports) :
    ¬ (everyTwoYears p r ∧ ∀ m, m < 48 → ¬ r.madeAt m) :=
  fun ⟨h1, h2⟩ => h2 24 (by decide) (h1 1 (by decide) hp)

end BihLaw.Findings.Bih1601
