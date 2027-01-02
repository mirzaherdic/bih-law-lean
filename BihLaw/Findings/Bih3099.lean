import BihLaw.Defeasible

/-!
# BIH-3099: effect of a disciplinary measure on the conduct grade: the school's rules (Zakon o srednjoj školi čl. 78) vs a fixed grade (rulebook 4/13 čl. 21 st. 3)

Formalized in MH-3030.

**The law** (Srednjobosanski kanton, 11/01, 17/04, 15/12):
* čl. 69: 'U srednjoj školi ocjenjuje se i vladanje učenika.'; the grades; 'Ocjenu vladanja utvrđuje odjeljensko vijeće na prijedlog razrednika.'
* čl. 76 st. 2: the measures, 'opomena' to 'isključenje iz srednje škole'.
* čl. 77 st. 1: 'Izrečena odgojno-disciplinska mjera povlači snižavanje ocjene vladanja učenika.'
* čl. 78: 'Bliže odredbe o … posljedičnom odnosu na ocjenu vladanja učenika … utvrđuje se pravilima škole.'

**The amending law** 15/12 čl. 1 st. (2), outside the law's own articles: 'Bliži propis o napredovanju, vrednovanju i ocjenjivanju učenika donosi Ministarstvo …'

**The rulebook** 4/13 čl. 21 st. 3: 'Ocjenu vladanja smanjuje odjeljensko vijeće …, a posebno kada mu je izrečena odgojno-disciplinska mjera, i to: za ukor razrednika … vrlo dobro (4), za ukor odjeljenskog vijeća …
dobro (3), za ukor direktora škole, vladanje se ocjenjuje ocjenom zadovoljavajuće (2), za ukor nastavničkog vijeća … loše (1)'; st. 4: the grade may be repaired, 'najranije nakon isteka obrazovnog perioda u kojem je donesena'.

Readings taken:
1. **Čl. 78 binds the class council to the grade the school's rules lay down.** It speaks of who makes the rules; that the council then applies them follows from it. An inference.
2. **15/12 does not take the matter away from the school's rules.** For that reading: čl. 78 names this very effect and 15/12 neither names nor changes it. Against: čl. 69 says that conduct too is 'graded' ('ocjenjuje se i vladanje'), so
   'ocjenjivanje učenika' can take it in, and 15/12 is the later law. No words decide; the other reading is the control `not_genuine_if_amending_law_covers_conduct`.
-/

namespace BihLaw.Findings.Bih3099

/-- The reprimands of čl. 76 st. 2 for which the rulebook fixes a grade. -/
inductive Reprimand where
  | classTeacher
  | classCouncil
  | director
  | teachersCouncil
  deriving DecidableEq

/-- The class council grades the conduct of a pupil on whom a reprimand was imposed and is in force. Grades: 5 'uzorno' ('primjerno' in the law) to 1 'loše'. -/
structure Grading where
  reprimand : Reprimand
  /-- The grade the school's rules (čl. 78) attach to that reprimand, if they say anything of it. -/
  schoolRules : Option Nat
  /-- A later period, and the pupil's conduct has changed for the better (rulebook čl. 21 st. 4). -/
  repaired : Bool
  /-- A pupil with difficulties on an individual programme (rulebook čl. 11 st. 1; added in MH-3698). -/
  individualProgramme : Bool

def law (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04, 15/12", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article := article }

/-- Law čl. 78 with čl. 77 st. 1: where the school's rules lay down what the measure does to the grade, and lower it as čl. 77 asks, the grade is the one they lay down. -/
def schoolsRules : Norm Grading Nat where
  source := law "čl. 78"
  scope s := ∃ g, s.schoolRules = some g ∧ 1 ≤ g ∧ g < 5
  deontic := .duty fun s grade => s.schoolRules = some grade

/-- The scale of rulebook čl. 21 st. 3. -/
def scale : Reprimand → Nat
  | .classTeacher => 4
  | .classCouncil => 3
  | .director => 2
  | .teachersCouncil => 1

/-- Rulebook čl. 21 st. 4: a grade repaired in a later period. -/
def repair : Exception Grading where
  source := rulebook "čl. 21 st. 4"
  holds s := s.repaired = true

/-- Rulebook čl. 11 st. 1: 'Načine, postupke i elemente vrednovanja učenika s teškoćama, koji savladavaju individualne programe i posebne kurikulume uključujući i vladanje, nastavnici trebaju uskladiti s teškoćom i ličnošću učenika.'
Added in the cross-check (MH-3698). -/
def adapted : Exception Grading where
  source := rulebook "čl. 11 st. 1"
  holds s := s.individualProgramme = true

/-- Rulebook čl. 21 st. 3: one fixed grade for each reprimand, in every school. -/
def fixedScale : Norm Grading Nat where
  source := rulebook "čl. 21 st. 3"
  scope _ := True
  exceptions := [repair, adapted]
  deontic := .duty fun s grade => grade = scale s.reprimand

/-- A law and a bylaw, neither giving way: nothing reconciles them. -/
theorem unsettled : ¬ Settled schoolsRules fixedScale ∧ ¬ Settled fixedScale schoolsRules :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- A director's reprimand; the school's rules attach the grade good (3) to it; no repair yet. -/
def witness : Grading := ⟨.director, some 3, false, false⟩

theorem law_applies : schoolsRules.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨3, rfl, by decide, by decide⟩

theorem rulebook_applies : fixedScale.applies witness := by
  exact ⟨trivial, by simp [fixedScale, repair, adapted, witness]⟩

/-- The witness in words: a school's rules say that a director's reprimand brings the conduct grade to good (3). The law leaves that effect to those rules, so the class council gives a 3; the rulebook has it give a 2. A pupil has one conduct grade. -/
theorem conflict : GenuineConflict schoolsRules fixedScale :=
  ⟨witness, ⟨law_applies, rulebook_applies, fun c h => by
    have h1 : some 3 = some c := h.1
    have h2 : c = 2 := h.2
    rw [h2] at h1
    exact absurd h1 (by decide)⟩, unsettled⟩

/-- The law's norm is the one to apply: it stands above the rulebook. -/
theorem law_prevails : Prevails schoolsRules fixedScale witness :=
  (superior_beats_posterior (a := schoolsRules) (b := fixedScale) rfl (by decide) (fun h => h) (fun h => h) law_applies rulebook_applies).2

/-! ## Controls -/

/-- 15/12 čl. 1 st. (2), read as giving the Ministry the effect of measures on the conduct grade in place of čl. 78. -/
def amendingLaw : Exception Grading where
  source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o izmjeni Zakona o srednjoj školi",
              gazette := "Službene novine Srednjobosanskog kantona 15/12", article := "čl. 1 st. 2" }
  holds _ := True

/-- On that reading čl. 78 no longer governs the grade and nothing is left to collide. -/
theorem not_genuine_if_amending_law_covers_conduct :
    ¬ GenuineConflict { schoolsRules with exceptions := [amendingLaw] } fixedScale :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inl ⟨amendingLaw, List.mem_singleton.2 rfl, trivial⟩) hg

/-- School rules with the rulebook's own scale meet both. -/
theorem no_collision_if_same_scale (s : Grading) (h : s.schoolRules = some (scale s.reprimand)) :
    ¬ Collide schoolsRules fixedScale s :=
  fun hc => hc.2.2 (scale s.reprimand) ⟨h, rfl⟩

/-- Where the school's rules say nothing of the effect, only the rulebook speaks. -/
theorem no_collision_if_rules_silent (s : Grading) (h : s.schoolRules = none) : ¬ Collide schoolsRules fixedScale s := by
  intro hc
  obtain ⟨g, hg, _⟩ := hc.1.1
  rw [h] at hg
  cases hg

end BihLaw.Findings.Bih3099
