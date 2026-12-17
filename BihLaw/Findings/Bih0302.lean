import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0302: conduct grade after a reprimand of the director or of the teachers' council: 'задовољава' (RS Pravilnik o ocjenjivanju učenika u nastavi i polaganju ispita u srednjoj školi 24/19, čl. 26 st. 1 tač. 3) vs 'лоше' for the same reprimand (čl. 26 st. 1 tač. 4)

Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (Republika Srpska; Službeni glasnik
Republike Srpske 24/19; the Ministry's own copy, unamended), under Zakon o srednjem obrazovanju i vaspitanju čl. 78
st. 11. Formalized in MH-147.

čl. 26 st. 1: 'Оцјена из владања се смањује у случају када је ученику изречена васпитнодисциплинска мјера за повреду
обавезе ученика и неоправданог изостајања са наставе и других облика васпитно-образовног рада, и то: …
3) за укор директора или наставничког вијећа школе или неоправдано изостајање са наставе од 16 до 21 часа и за теже
повреде обавеза, владање се оцјењује описном оцјеном задовољава,
4) за укор директора или наставничког вијећа школе или неоправдано изостајање са наставе од 21 до 26 часова и за теже
повреде обавеза, владање се оцјењује описном оцјеном лоше, …'
čl. 24 st. 1: the five conduct grades (примјерно, врлодобро, добро, задовољава, лоше); čl. 25 and law čl. 75 st. 10:
the class council sets the final conduct grade, the teachers' council verifies it. Law čl. 82 st. 2 tač. 3, 4: 'ukor
direktora', 'ukor nastavničkog vijeća'; law čl. 83 st. 2 tač. 6: 'izazivanje tuče ili učešće u tuči' is a graver
breach.

Modelling choices.
* Situation: a pupil at the time the conduct grade is set, with the facts the points test: a disciplinary measure was
  imposed (the lead-in of st. 1); the measure is a reprimand of the director or of the teachers' council; the number
  of unexcused lessons; a graver breach of duty was committed.
* Conduct: the conduct grade given (one grade, čl. 24 st. 1, law čl. 75 st. 9).
* 'X или Y и за Z' has three parses (`Parse`): (X or Y) and Z; X or (Y and Z); X, Y or Z each enough. The norms are
  written for each parse, and the conflict is proved for every one (`conflict_every_parse`); `conflict` states the
  narrowest, (X or Y) and Z. On every parse the reprimand case is word for word the same in both points.
* 'од 16 до 21' and 'од 21 до 26' are read as inclusive ranges (they share 21, a second collision the witness does
  not need).
* No exception and no priority clause; both points are of one paragraph of one act, so no posterior. Specialis does
  not decide: the conditions cross (16 unexcused lessons fall under tač. 3 only, 25 under tač. 4 only).
* Doubts weighed: čl. 24 st. 3 lets the class council decide 'О свим елементима и показатељима утврђивања владања',
  the elements of the grade, not which of two fixed outcomes to apply; st. 1 says 'владање се оцјењује описном оцјеном
  …', a fixed outcome. An escalation reading (tač. 4 for a second reprimand) has no words in the text.
-/

namespace BihLaw.Findings.Bih0302

/-- The five conduct grades (čl. 24 st. 1). -/
inductive Grade where
  | primjerno
  | vrlodobro
  | dobro
  | zadovoljava
  | lose
  deriving Repr, DecidableEq

/-- How 'за укор … или неоправдано изостајање … и за теже повреде обавеза' is parsed. -/
inductive Parse where
  /-- (reprimand or absences) and a graver breach. -/
  | bothWithBreach
  /-- reprimand, or (absences and a graver breach). -/
  | absencesWithBreach
  /-- reprimand, absences or a graver breach, each enough. -/
  | anyOne
  deriving Repr, DecidableEq

/-- The trigger of a point under a parse: `x` the reprimand, `y` the absences in the point's band, `z` a graver
breach. -/
def Parse.eval : Parse → Bool → Bool → Bool → Bool
  | .bothWithBreach, x, y, z => (x || y) && z
  | .absencesWithBreach, x, y, z => x || (y && z)
  | .anyOne, x, y, z => x || y || z

/-- A pupil when the conduct grade is set. -/
structure Pupil where
  /-- A disciplinary measure was imposed ('када је ученику изречена васпитнодисциплинска мјера'). -/
  measureImposed : Bool
  /-- The measure is a reprimand of the director or of the teachers' council ('укор директора или наставничког
  вијећа школе'). -/
  reprimand : Bool
  /-- Unexcused lessons ('неоправдано изостајање са наставе'). -/
  unexcused : Nat
  /-- A graver breach of duty ('теже повреде обавеза'; law čl. 83 st. 2). -/
  graverBreach : Bool
  deriving Repr

def act : String := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act, gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- čl. 26 st. 1 tač. 3: "за укор директора или наставничког вијећа школе или неоправдано изостајање са наставе од 16
до 21 часа и за теже повреде обавеза, владање се оцјењује описном оцјеном задовољава".

Conditions encoded: a measure imposed; the trigger under parse `p`, with absences of 16 to 21 lessons. Compliant: the
grade 'задовољава'. -/
def satisfactory (p : Parse) : Norm Pupil Grade :=
  { source := src "čl. 26 st. 1 tač. 3"
    scope := fun x => x.measureImposed = true ∧
      p.eval x.reprimand (decide (16 ≤ x.unexcused ∧ x.unexcused ≤ 21)) x.graverBreach = true
    deontic := .duty fun _ g => g = .zadovoljava }

/-- čl. 26 st. 1 tač. 4: "за укор директора или наставничког вијећа школе или неоправдано изостајање са наставе од 21
до 26 часова и за теже повреде обавеза, владање се оцјењује описном оцјеном лоше".

Conditions encoded: a measure imposed; the trigger under parse `p`, with absences of 21 to 26 lessons. Compliant: the
grade 'лоше'. -/
def poor (p : Parse) : Norm Pupil Grade :=
  { source := src "čl. 26 st. 1 tač. 4"
    scope := fun x => x.measureImposed = true ∧
      p.eval x.reprimand (decide (21 ≤ x.unexcused ∧ x.unexcused ≤ 26)) x.graverBreach = true
    deontic := .duty fun _ g => g = .lose }

/-- Witness: a pupil who started a fight (law čl. 83 st. 2 tač. 6, a graver breach) and was given a reprimand of the
director (law čl. 82 st. 2 tač. 3); three unexcused lessons. -/
def witness : Pupil := { measureImposed := true, reprimand := true, unexcused := 3, graverBreach := true }

theorem collide (p : Parse) : Collide (satisfactory p) (poor p) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, ?_⟩
  · cases p <;> rfl
  · cases p <;> rfl
  · intro g ⟨h1, h2⟩
    exact Grade.noConfusion (h1.symm.trans h2)

/-- A pupil under tač. 3 only: 16 unexcused lessons, no reprimand of the director or the council; a graver breach
except on the parse where it alone would be enough. -/
def onlyThird (p : Parse) : Pupil :=
  { measureImposed := true, reprimand := false, unexcused := 16, graverBreach := p != .anyOne }

/-- A pupil under tač. 4 only: 25 unexcused lessons, as above. -/
def onlyFourth (p : Parse) : Pupil := { onlyThird p with unexcused := 25 }

theorem not_third_le_fourth (p : Parse) : ¬ MoreSpecific (satisfactory p) (poor p) :=
  not_moreSpecific_of (t := onlyThird p) ⟨rfl, by cases p <;> rfl⟩
    (fun h => by cases p <;> exact Bool.noConfusion h.2)

theorem not_fourth_le_third (p : Parse) : ¬ MoreSpecific (poor p) (satisfactory p) :=
  not_moreSpecific_of (t := onlyFourth p) ⟨rfl, by cases p <;> rfl⟩
    (fun h => by cases p <;> exact Bool.noConfusion h.2)

/-- On every parse: the pupil who started a fight and got the director's reprimand, with three unexcused lessons,
falls under tač. 3 and tač. 4 alike (a measure imposed, the reprimand, a graver breach); tač. 3 fixes 'задовољава',
tač. 4 'лоше', and only one grade is given. The points are of one paragraph; their conditions cross through the
absence bands, and there is no priority clause, so no rule settles them. -/
theorem conflict_every_parse (p : Parse) : GenuineConflict (satisfactory p) (poor p) :=
  ⟨witness, collide p,
    unsettled_within_act_of_incomparable rfl (not_third_le_fourth p) (not_fourth_le_third p)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The witness in words: a pupil of an RS secondary school starts a fight (a graver breach, law čl. 83 st. 2 tač. 6)
and is given a reprimand of the director (law čl. 82 st. 2 tač. 3); he has three unexcused lessons. When the class
council sets his conduct grade, čl. 26 st. 1 tač. 3 (a reprimand of the director, and a graver breach) requires
'задовољава', and tač. 4, whose trigger is word for word the same, requires 'лоше'. No grade honours both. Stated on
the narrowest parse; `conflict_every_parse` gives the others. -/
theorem conflict : GenuineConflict (satisfactory .bothWithBreach) (poor .bothWithBreach) :=
  conflict_every_parse .bothWithBreach

end BihLaw.Findings.Bih0302
