import BihLaw.Findings.Bih3545

/-!
# BIH-3527: a parent's intercourse with their own child: incest, one to five years (RS Krivični zakonik čl. 193) vs two to eight years for a child over 15 (čl. 173 st. 1), at least five for a younger one (čl. 172 st. 2, 3)

Krivični zakonik Republike Srpske (64/17 with the amending acts to 78/26 applied in corpus/). Formalized in MH-2463; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3545`.

The law: 'Ko izvrši obljubu sa srodnikom po krvi u pravoj liniji ili sa bratom, odnosno sestrom, kazniće se kaznom zatvora od jedne do pet godina.' (čl. 193). 'Srodnik po krvi u
pravoj liniji do bilo kojeg stepena, a u pobočnoj liniji zaključno sa četvrtim stepenom, očuh, … ili drugo lice koje izvrši obljubu ili sa njom izjednačenu polnu radnju sa djetetom
koje je navršilo petnaest godina koje mu je povjereno radi učenja, vaspitanja, čuvanja, staranja ili njege …' (čl. 173 st. 1). 'Ako djelo iz stava 1. ovog člana izvrši srodnik po
krvi u pravoj liniji do bilo kojeg stepena …' (čl. 172 st. 2; st. 1: 'sa djetetom mlađim od petnaest godina'). '… ili postoji velika nesrazmjera u zrelosti i uzrastu između
učinioca i žrtve … najmanje osam godina.' (čl. 172 st. 3).

Modelling choices.
* **One offence or two** is the main doubt. Taken here: one, by the test of docs/method/conflicts--fines-and-penalties.md: two only where each description takes in a harm the other
  leaves out. All that čl. 193 names, the intercourse and the blood tie, čl. 172 st. 2 and čl. 173 st. 1 name too (`incest_under_15_within_172`,
  `incest_with_entrusted_child_within_173`). Against it: incest is an offence against marriage and the family (chapter XVI), punished between adults as well, and unlike the FBiH twin
  (BIH-2223) čl. 193 does not name the child. `no_collision_if_two` proves that reading.
* **'Povjereno' binds every person of the list** in čl. 173 st. 1, relatives too, since the relative clause goes with the child. A parent who brings up the child has it for upbringing
  and custody; a parent who has no care of the child falls outside st. 1.
* **The act**: čl. 193 names only 'obljuba', čl. 172 and 173 also acts equated with it.
* **A child under 15.** Whether there is a 'velika nesrazmjera u zrelosti i uzrastu' between a parent and a child is for the court (čl. 172 st. 3); if so, st. 3 with at least eight
  years takes the place of st. 2. `conflict_under_15` proves the conflict for both answers.
* **Specialty.** The list of persons in čl. 173 st. 1 ends with 'ili drugo lice … koje mu je povjereno': one class, compared whole. The conditions cross even when only the blood relatives
  of čl. 193 are compared (`conflict_relatives_alone`), through the equated acts. Only if the persons and the acts are both cut to those of čl. 193 is čl. 173 st. 1 the narrower and
  prevails (`settled_if_relatives_and_intercourse_alone`).
-/

namespace BihLaw.Findings.Bih3527

open Bih3545

/-- A completed intercourse or equated sexual act with another person, by a perpetrator who knew the victim's age and the kinship. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- 'obljuba'; otherwise an act equated with it ('sa njom izjednačena polna radnja'). -/
  intercourse : Bool := true
  /-- The victim is a blood relative in the direct line, a brother or a sister (čl. 193). -/
  closeBlood : Bool := false
  /-- The perpetrator is another person of the lists in čl. 172 st. 2 and 173 st. 1: a more distant blood relative, step-parent, teacher, …, or another in whose care the child is. -/
  otherListed : Bool := false
  /-- The child is entrusted to the perpetrator for teaching, upbringing, keeping, custody or care (čl. 173 st. 1). -/
  entrusted : Bool := false
  /-- Abuse of position towards a dependent child, or use of a mental disorder or helpless state (čl. 173 st. 3). -/
  abuse : Bool := false
  /-- The court finds a great disproportion in maturity and age (čl. 172 st. 3). -/
  disproportion : Bool := false
  /-- Another circumstance of čl. 172 st. 3: force, threat, helplessness, cruelty, several persons, grievous injury or impaired health, pregnancy. -/
  aggravated : Bool := false
  /-- The child died of the act (čl. 172 st. 4). -/
  death : Bool := false

/-- Čl. 193 (quoted above). Conditions: intercourse, and the kinship. Range: one to five years. -/
def incest : Penalty Case :=
  { article := "čl. 193"
    scope := fun s => s.intercourse ∧ s.closeBlood
    min := 12, max := 60 }

/-- Čl. 173 st. 1 (quoted above). Conditions: a child who has turned 15, a person of the list, the child entrusted to them. Exception: st. 3. Range: two to eight years. -/
def care : Penalty Case :=
  { article := "čl. 173 st. 1"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ (s.closeBlood ∨ s.otherListed) ∧ s.entrusted
    exceptions := [⟨kzrs "čl. 173 st. 3", fun s => s.abuse⟩]
    min := 24, max := 96 }

/-- Čl. 173 st. 3, for the acts of st. 1. Range: two to ten years. -/
def careAbused : Penalty Case :=
  { article := "čl. 173 st. 3"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ (s.closeBlood ∨ s.otherListed) ∧ s.entrusted ∧ s.abuse
    min := 24, max := 120 }

/-- Čl. 172 st. 2 (quoted above). Conditions: a child under 15 and a person of the list. Exceptions: the graver forms of st. 3 and death (st. 4). St. 5 and 6 (mistake about age, equal
maturity) concern st. 1 only. Range: five to 15 years. -/
def young : Penalty Case :=
  { article := "čl. 172 st. 2"
    scope := fun s => s.age < 180 ∧ (s.closeBlood ∨ s.otherListed)
    exceptions := [⟨kzrs "čl. 172 st. 3", fun s => s.disproportion ∨ s.aggravated⟩, ⟨kzrs "čl. 172 st. 4", fun s => s.death⟩]
    min := 60, max := 180 }

/-- Čl. 172 st. 3 (quoted above). Conditions: a child under 15 and a circumstance of st. 3. Exception: death (st. 4). Range: eight to thirty years (čl. 46 st. 1). -/
def youngGraver : Penalty Case :=
  { article := "čl. 172 st. 3"
    scope := fun s => s.age < 180 ∧ (s.disproportion ∨ s.aggravated)
    exceptions := [⟨kzrs "čl. 172 st. 4", fun s => s.death⟩]
    min := 96, max := 360 }

/-- A father and his daughter of 16, who lives in his care; no force. -/
def daughter : Case := { age := 198, closeBlood := true, entrusted := true }

/-- The same where the court finds that he abused his position. -/
def dependentDaughter : Case := { daughter with abuse := true }

/-- A brother and a sister, both adults: čl. 193 only. -/
def adults : Case := { age := 360, closeBlood := true }

/-- A teacher and a pupil of 16: čl. 173 only. -/
def pupil : Case := { age := 198, otherListed := true, entrusted := true }

/-- A teacher who abuses the position. -/
def dependentPupil : Case := { pupil with abuse := true }

/-- A father has intercourse with his daughter of 16, who lives in his care, without force. She has turned 15 and is entrusted to him, so čl. 173 st. 1 allows seven years. She is his
blood relative in the direct line, so čl. 193 forbids more than five. Neither is the special one: the first covers a teacher, the second two adults. -/
theorem conflict : GenuineConflict care.allows incest.binds :=
  ⟨daughter, Penalty.genuineAt (t := pupil) (u := adults) (.prison 84)
    (by simp [Norm.applies, Penalty.allows, care, daughter]) (by simp [Norm.applies, Penalty.binds, incest, daughter])
    (by simp [Penalty.Within, care]) (by simp [Penalty.Within, incest])
    (by simp [care, incest, pupil]) (by simp [care, incest, adults])⟩

/-- The other way round: čl. 193 allows 18 months, čl. 173 st. 1 at least two years, without a ground of mitigation. -/
theorem conflict_below_floor : GenuineConflict incest.allows care.binds :=
  ⟨daughter, Penalty.genuineAt (t := adults) (u := pupil) (.prison 18)
    (by simp [Norm.applies, Penalty.allows, incest, daughter]) (by simp [Norm.applies, Penalty.binds, care, daughter])
    (by simp [Penalty.Within, incest]) (by simp [Penalty.Within, care])
    (by simp [care, incest, adults]) (by simp [care, incest, pupil])⟩

/-- If a parent always abuses their position, čl. 173 st. 3 takes the place of st. 1, and seven years is within it too. -/
theorem conflict_if_position_abused : GenuineConflict careAbused.allows incest.binds :=
  ⟨dependentDaughter, Penalty.genuineAt (t := dependentPupil) (u := adults) (.prison 84)
    (by simp [Norm.applies, Penalty.allows, careAbused, dependentDaughter, daughter])
    (by simp [Norm.applies, Penalty.binds, incest, dependentDaughter, daughter])
    (by simp [Penalty.Within, careAbused]) (by simp [Penalty.Within, incest])
    (by simp [careAbused, incest, dependentPupil, pupil]) (by simp [careAbused, incest, adults])⟩

/-! ## A child under 15 -/

/-- A father and his daughter of 12; `d` tells whether the court finds a great disproportion in maturity and age. -/
def youngDaughter (d : Bool) : Case := { age := 144, closeBlood := true, entrusted := true, disproportion := d }

/-- The paragraph of čl. 172 that governs then. -/
def governing : Bool → Penalty Case
  | false => young
  | true => youngGraver

/-- A father has intercourse with his daughter of 12. Whether or not the court finds a great disproportion, čl. 172 (st. 3 or st. 2) allows ten years and čl. 193 at most five. -/
theorem conflict_under_15 : ∀ d, GenuineConflictAt (governing d).allows incest.binds (youngDaughter d)
  | false => Penalty.genuineAt (t := { age := 144, otherListed := true }) (u := adults) (.prison 120)
      (by simp [Norm.applies, Penalty.allows, governing, young, youngDaughter]) (by simp [Norm.applies, Penalty.binds, incest, youngDaughter])
      (by simp [Penalty.Within, governing, young]) (by simp [Penalty.Within, incest])
      (by simp [governing, young, incest]) (by simp [governing, young, incest, adults])
  | true => Penalty.genuineAt (t := { age := 144, disproportion := true }) (u := adults) (.prison 120)
      (by simp [Norm.applies, Penalty.allows, governing, youngGraver, youngDaughter]) (by simp [Norm.applies, Penalty.binds, incest, youngDaughter])
      (by simp [Penalty.Within, governing, youngGraver]) (by simp [Penalty.Within, incest])
      (by simp [governing, youngGraver, incest]) (by simp [governing, youngGraver, incest, adults])

/-- With st. 2 only exactly five years meets both ranges. -/
theorem only_five_years_shared (c : Sentence) (h : young.Within c ∧ incest.Within c) : c = .prison 60 := by
  cases c with
  | fine => simp [Penalty.Within, young] at h
  | prison m => simp only [Penalty.Within, young, incest] at h; congr; omega

/-- With st. 3 no sentence does. -/
theorem no_common_sentence (c : Sentence) : ¬ (youngGraver.Within c ∧ incest.Within c) := by
  cases c with
  | fine => simp [Penalty.Within, youngGraver]
  | prison m => simp only [Penalty.Within, youngGraver, incest]; omega

/-! ## One offence -/

/-- Every incest with a child under 15 meets the description of čl. 172 st. 2, which names the kinship too. -/
theorem incest_under_15_within_172 (s : Case) (h : incest.scope s) (hage : s.age < 180) : young.scope s :=
  ⟨hage, Or.inl h.2⟩

/-- Every incest with an entrusted child of 15 or more meets the description of čl. 173 st. 1, which names the kinship too. -/
theorem incest_with_entrusted_child_within_173 (s : Case) (h : incest.scope s) (h15 : 180 ≤ s.age) (h18 : s.age < 216) (he : s.entrusted) :
    care.scope s :=
  ⟨h15, h18, Or.inl h.2, he⟩

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) :
    ¬ Collide care.allowsIfTwo incest.bindsIfTwo s ∧ ¬ Collide young.allowsIfTwo incest.bindsIfTwo s ∧ ¬ Collide youngGraver.allowsIfTwo incest.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

/-- Čl. 173 st. 1, only for the blood relatives of čl. 193. -/
def careByRelative : Penalty Case := { care with scope := fun s => care.scope s ∧ s.closeBlood }

/-- Still genuine: čl. 173 st. 1 also covers acts equated with intercourse, which čl. 193 does not. -/
theorem conflict_relatives_alone : GenuineConflict careByRelative.allows incest.binds :=
  ⟨daughter, Penalty.genuineAt (t := { daughter with intercourse := false }) (u := adults) (.prison 84)
    (by simp [Norm.applies, Penalty.allows, careByRelative, care, daughter]) (by simp [Norm.applies, Penalty.binds, incest, daughter])
    (by simp [Penalty.Within, careByRelative, care]) (by simp [Penalty.Within, incest])
    (by simp [careByRelative, care, incest, daughter]) (by simp [careByRelative, care, incest, adults])⟩

/-- Čl. 173 st. 1, only for these relatives and only for intercourse. -/
def careByRelativeIntercourse : Penalty Case := { care with scope := fun s => care.scope s ∧ s.closeBlood ∧ s.intercourse }

/-- So divided twice, čl. 173 st. 1 is the narrower rule and its two to eight years prevail. -/
theorem settled_if_relatives_and_intercourse_alone : Settled careByRelativeIntercourse.binds incest.allows :=
  Penalty.settled (t := adults) (fun _ h => ⟨h.2.2, h.2.1⟩) (by simp [careByRelativeIntercourse, care, incest, adults])

end BihLaw.Findings.Bih3527
