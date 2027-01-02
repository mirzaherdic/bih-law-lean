import BihLaw.Defeasible

/-!
# BIH-3100: two grades in one school year: the way the school's rules lay down (Zakon o srednjoj školi čl. 70 st. 2) vs one fixed way (rulebook 4/13 čl. 27 st. 5)

Formalized in MH-3030.

**The law** (Srednjobosanski kanton, 11/01, 17/04, 15/12):
* čl. 70 st. 1: 'Učenik koji u toku obrazovanja pokazuje izuzetne sposobnosti i ima odličan uspjeh, može brže napredovati, odnosno završiti dva razreda u toku jedne školske godine.'
* čl. 70 st. 2: 'Pravilima srednje škole utvrđuje se način bržeg napredovanja, odnosno završetka dvaju razreda u toku jedne školske godine.'
* čl. 108: the teachers' council 'odobrava učenicima završavanje dvaju razreda u toku jedne školske godine'.

**The amending law** 15/12 čl. 1 st. (2), outside the law's own articles: 'Bliži propis o napredovanju, vrednovanju i ocjenjivanju učenika donosi Ministarstvo …'

**The rulebook** 4/13 čl. 27 st. 5: 'Učenik koji u toku obrazovanja pokaže izuzetan uspjeh u prethodnom razredu, s prosječnom ocjenom odličan i ima uzorno vladanje, može brže napredovati, odnosno završiti dva razreda u toku jedne školske
godine, s tim da jedan razred završi redovno, pohađanjem nastave, a sljedeći (stariji) razred pripremanjem i polaganjem ispita, …'

Readings taken:
1. **'s tim da' makes the way a condition of the advancement**: who uses the rulebook's 'može' must do it so.
2. **Čl. 70 st. 2 binds the school to the way its rules lay down.** It speaks of who lays it down; that the school then follows it is an inference.
3. **15/12 does not take the way of faster advancement away from the school's rules.** For: it neither names nor changes čl. 70, and 'napredovanje' stands beside 'vrednovanje i ocjenjivanje', as in rulebook čl. 1 and 3, where it is a pupil's ordinary
   progress. Against: čl. 70 itself says 'brže napredovati', the same word, and 15/12 is the later law. No words decide; the other reading is the control `not_genuine_if_amending_law_covers_advancement`.
-/

namespace BihLaw.Findings.Bih3100

/-- How one grade is completed. -/
inductive Mode where
  /-- 'redovno, pohađanjem nastave' -/
  | attendance
  /-- 'pripremanjem i polaganjem ispita' -/
  | examinations
  deriving DecidableEq

/-- How the two grades are completed: the lower and the next, higher one. -/
structure Way where
  lower : Mode
  higher : Mode
  deriving DecidableEq

/-- A pupil whose completion of two grades in one school year the teachers' council has approved (law čl. 108). The approval settles the 'izuzetne sposobnosti' of čl. 70 st. 1 and the 'izuzetan uspjeh' of the rulebook, which only the council can judge. -/
structure Advancement where
  approved : Bool
  /-- 'odličan uspjeh' (law), 'prosječna ocjena odličan' in the previous grade (rulebook) -/
  excellent : Bool
  /-- 'uzorno vladanje' (rulebook only) -/
  exemplaryConduct : Bool
  /-- The way the school's rules lay down, if they do. -/
  schoolRules : Option Way

def law (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04, 15/12", article := article }

/-- Law čl. 70 st. 2, with the conditions of st. 1: where the school's rules lay the way down, the two grades are completed in that way. -/
def schoolsRules : Norm Advancement Way where
  source := law "čl. 70 st. 2"
  scope s := s.approved = true ∧ s.excellent = true ∧ s.schoolRules.isSome = true
  deontic := .duty fun s way => s.schoolRules = some way

/-- Rulebook čl. 27 st. 5: one grade by attending teaching, the next (higher) one by examinations. -/
def fixedWay : Norm Advancement Way where
  source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
              gazette := "Službene novine Srednjobosanskog kantona 4/13", article := "čl. 27 st. 5" }
  scope s := s.approved = true ∧ s.excellent = true ∧ s.exemplaryConduct = true
  deontic := .duty fun _ way => way = ⟨.attendance, .examinations⟩

/-- A law and a bylaw, neither giving way: nothing reconciles them. -/
theorem unsettled : ¬ Settled schoolsRules fixedWay ∧ ¬ Settled fixedWay schoolsRules :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- An approved pupil with excellent marks and exemplary conduct; the school's rules have both grades completed by examinations. -/
def witness : Advancement := ⟨true, true, true, some ⟨.examinations, .examinations⟩⟩

theorem law_applies : schoolsRules.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem rulebook_applies : fixedWay.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- The witness in words: the school's rules let a gifted pupil complete both grades by examinations. The law leaves the way to those rules; the rulebook has the lower grade completed by attending teaching. The pupil meets the conditions of both. -/
theorem conflict : GenuineConflict schoolsRules fixedWay :=
  ⟨witness, ⟨law_applies, rulebook_applies, fun c h => by
    have h1 : some (⟨.examinations, .examinations⟩ : Way) = some c := h.1
    have h2 : c = ⟨.attendance, .examinations⟩ := h.2
    rw [h2] at h1
    exact absurd h1 (by decide)⟩, unsettled⟩

/-- The law's norm is the one to apply: it stands above the rulebook. -/
theorem law_prevails : Prevails schoolsRules fixedWay witness :=
  (superior_beats_posterior (a := schoolsRules) (b := fixedWay) rfl (by decide) (fun h => h) (fun h => h) law_applies rulebook_applies).2

/-! ## Controls -/

/-- 15/12 čl. 1 st. (2), read as giving the Ministry the way of faster advancement in place of čl. 70 st. 2. -/
def amendingLaw : Exception Advancement where
  source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o izmjeni Zakona o srednjoj školi",
              gazette := "Službene novine Srednjobosanskog kantona 15/12", article := "čl. 1 st. 2" }
  holds _ := True

/-- On that reading čl. 70 st. 2 no longer governs the way and nothing is left to collide. -/
theorem not_genuine_if_amending_law_covers_advancement :
    ¬ GenuineConflict { schoolsRules with exceptions := [amendingLaw] } fixedWay :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inl ⟨amendingLaw, List.mem_singleton.2 rfl, trivial⟩) hg

/-- School rules with the rulebook's own way meet both. -/
theorem no_collision_if_same_way (s : Advancement) (h : s.schoolRules = some ⟨.attendance, .examinations⟩) :
    ¬ Collide schoolsRules fixedWay s :=
  fun hc => hc.2.2 ⟨.attendance, .examinations⟩ ⟨h, rfl⟩

end BihLaw.Findings.Bih3100
