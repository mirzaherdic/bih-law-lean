import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1330: a school in Kanton Sarajevo that uses an unapproved textbook in place of the chosen one: fined 2.000–7.000 KM (Zakon o udžbenicima čl. 34 st. 1 tač. a) vs 2.000–5.000 KM (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 133 st. 3 tač. b); its head 1.000–3.000 KM (čl. 34 st. 3) vs 500–1.500 KM (čl. 133 st. 4): settled for the later school law

Formalized in MH-997, on the shape of BIH-1290 (Zapadnohercegovački kanton).

Modelling choices.
* Situation: a school's use of textbooks in one subject and class. Conduct: the fine, in KM.
* The two offences are described differently and their conditions cross: čl. 34 st. 1 a punishes not using the chosen textbook
  (also when no textbook is used), čl. 133 st. 3 b using an unapproved one (also beside the chosen one). So *lex specialis*
  points to neither, and only *lex posterior* orders them.
* Dates: the textbook law entered into force on the day after 1. 8. 2019 (čl. 39), the school law on the eighth day after
  11. 7. 2024 (čl. 141). That the textbook law applies from the school year 2025/2026 does not make it the later act: its
  legislator spoke in 2019, last in 2021 (33/21).
* The school law's repeal clause (čl. 140) names only the former school laws; it orders nothing here.
* Čl. 133 st. 1: a fine follows only when the irregularity is not put right in the time the inspector sets 'iz neopravdanih
  razloga', an open term.
-/

namespace BihLaw.Findings.Bih1330

/-- A school's use of textbooks in one subject and class. -/
structure Use where
  /-- The chosen, approved textbook is in use (textbook law čl. 34 st. 1 a with čl. 5 st. 2). -/
  chosenUsed : Bool
  /-- A textbook the competent body has not approved is in use (school law čl. 133 st. 3 b with čl. 30). -/
  unapprovedUsed : Bool
  /-- The time the inspector set has passed and the irregularity is not put right (school law čl. 133 st. 1). -/
  leftUncorrected : Bool
  deriving Repr

/-- Conduct: the fine imposed, in KM. -/
abbrev FineKM := Nat

def textbookSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o udžbenicima u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/19, 34/20, 33/21", article }

def schoolSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- School law čl. 133 st. 1: 'Ukoliko se u predviđenom roku ne isprave uočene nepravilnosti iz neopravdanih razloga
primijenit će se novčane kazne kako slijedi.' -/
def noJustification : OpenTerm Use :=
  { term := "iz neopravdanih razloga", source := schoolSrc "čl. 133 st. 1"
    decidedBy := "the education inspector, under the misdemeanour court's review"
    why := "the law gives no criteria for a justified reason" }

/-- Textbook law čl. 34 st. 1 a: 'kazniće se za prekršaj škola ako: a) ne koristi izabrani udžbenik iz člana 5. st. (2) i (4)
ovog zakona'; st. 3: the head of the school 'za prekršaje iz st. (1) i (2) ovog člana'.

Conditions encoded: the chosen textbook is not in use. Allowed: any fine in the range. -/
def textbookFine (article : String) (lo hi : Nat) : Norm Use FineKM :=
  { source := textbookSrc article
    enacted := 20190802
    scope := fun s => s.chosenUsed = false
    deontic := .permission fun _ c => lo ≤ c ∧ c ≤ hi }

/-- School law čl. 133 st. 3 b: 'kaznit će se za prekršaj škola ili dom učenika ako: … b) se u školi upotrebljavaju udžbenici koja
nije odobrio nadležni organ (član 30. ovog zakona)'; st. 4: the responsible person 'za prekršaje iz stava (3)'.

Conditions encoded: an unapproved textbook in use, not put right in the time set, without justification (st. 1).
Compliant: a fine in the range. -/
def schoolFine (article : String) (lo hi : Nat) : Norm Use FineKM :=
  { source := schoolSrc article
    enacted := 20240719
    scope := fun s => s.unapprovedUsed = true ∧ s.leftUncorrected = true ∧ noJustification.Holds s
    deontic := .duty fun _ c => lo ≤ c ∧ c ≤ hi }

/-- The fines on the school. -/
def textbookSchool := textbookFine "čl. 34 st. 1 tač. a" 2000 7000
def schoolSchool := schoolFine "čl. 133 st. 3 tač. b" 2000 5000
/-- The fines on its head. -/
def textbookHead := textbookFine "čl. 34 st. 3" 1000 3000
def schoolHead := schoolFine "čl. 133 st. 4" 500 1500

/-- An unapproved textbook in place of the chosen one, left so after the inspector's time limit. -/
def witness : Use := { chosenUsed := false, unapprovedUsed := true, leftUncorrected := true }

/-- The ranges do collide: 6.000 KM is allowed by the textbook law and above the school law's ceiling. -/
theorem collide_school (h : Determined [noJustification] witness) :
    Collide schoolSchool textbookSchool witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (.head _)⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨6000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- 2.000 KM for the head is allowed by the textbook law and above the school law's ceiling. -/
theorem collide_head (h : Determined [noJustification] witness) : Collide schoolHead textbookHead witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (.head _)⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨2000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The textbook law's offence is not the narrower one: a school that uses no textbook at all commits only it. -/
theorem textbook_not_special (a b : String) (l h l' h' : Nat) :
    ¬ MoreSpecific (textbookFine a l h) (schoolFine b l' h') :=
  not_moreSpecific_of (t := { chosenUsed := false, unapprovedUsed := false, leftUncorrected := true }) rfl
    (fun h => absurd h.1 (by decide))

/-- Nor is the school law's: an unapproved textbook may be used beside the chosen one. -/
theorem school_not_special (a b : String) (l h l' h' : Nat)
    (hd : noJustification.Holds { chosenUsed := true, unapprovedUsed := true, leftUncorrected := true }) :
    ¬ MoreSpecific (schoolFine b l' h') (textbookFine a l h) :=
  not_moreSpecific_of (t := { chosenUsed := true, unapprovedUsed := true, leftUncorrected := true }) ⟨rfl, rfl, hd⟩
    (fun h => Bool.noConfusion h)

/-- *Lex posterior* points to the school law and nothing points to the textbook law, whatever the ranges. -/
theorem settled_ranges (a b : String) (l h l' h' : Nat) : Settled (schoolFine b l' h') (textbookFine a l h) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide :
    "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo" ≠ "Zakon o udžbenicima u Kantonu Sarajevo"),
    (by decide : 0 < 20190802), (by decide : 20190802 < 20240719)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact textbook_not_special a b l h l' h' hp.2.2
  | posterior => exact absurd (show 20240719 < 20190802 from hp.2.2.2.2) (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd (show Rank.Above .law .law from h) (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The rejection of BIH-1330: the school law's ranges are the ones to apply, to the school and to its head. -/
theorem settled : Settled schoolSchool textbookSchool ∧ Settled schoolHead textbookHead :=
  ⟨settled_ranges .., settled_ranges ..⟩

theorem not_genuine (s : Use) :
    ¬ GenuineConflictAt schoolSchool textbookSchool s ∧ ¬ GenuineConflictAt schoolHead textbookHead s :=
  ⟨not_genuine_of_settled (.inl settled.1), not_genuine_of_settled (.inl settled.2)⟩

end BihLaw.Findings.Bih1330
