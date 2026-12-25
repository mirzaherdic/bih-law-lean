import BihLaw.Findings.Bih2220

/-!
# BIH-2223: incest with one's own child: one to ten years (KZ čl. 222a st. 2) vs three to 12 years (čl. 210c st. 2 for a child under 15, čl. 203 st. 4 without consent)

Krivični zakon Federacije Bosne i Hercegovine (KZ; 36/03 with the amending acts to 58/25 applied in corpus/). Formalized in MH-1616; ranges, mitigation and concurrence
as in `BihLaw.Findings.Bih2220`.

The law: 'Ko izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom …' (čl. 222a st. 1). 'Ko djelo iz stava
(1) ovog člana učini s djetetom, kaznit će se kaznom zatvora od jedne do deset godina.' (st. 2). 'Ako djelo iz stava (1) ovog člana učini srodnik po krvi u pravoj liniji do
bilo kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom … učinitelj će se kazniti kaznom zatvora od tri do 12 godina.' (čl. 210c st. 2; st. 1: 's djetetom mlađim
od 15 godina'). 'Ko krivično djelo iz stava (1) ovog člana učini prema članu porodice ili bliskoj osobi … ili prema djetetu starijem od 15 godina … kaznit će se kaznom
zatvora od tri do 12 godina.' (čl. 203 st. 4; st. 1: 'bez njezina pristanka').

Modelling choices.
* **One offence or two** is the main doubt. Taken here: one. Čl. 222a st. 2 and čl. 210c st. 2 both name the kinship and both name the child, so for a victim under 15 neither
  takes in a harm the other leaves out: every incest with a child under 15 fulfils čl. 210c st. 2 (`incest_under_15_within_210c`). Two sentences would punish the kinship
  twice and the childhood twice. Against it: incest is an offence against the family (chapter XX), also between consenting adults (st. 1), and the KZ has no clause that one gives
  way. `no_collision_if_two` proves that reading.
* The pair with čl. 203 st. 4 (`conflict_without_consent`) is weaker: the lack of consent is a harm čl. 222a does not name.
* A relative in the direct line, a brother or a sister is a 'član porodice' (čl. 203 st. 4) and a blood relative of čl. 210c st. 2.
-/

namespace BihLaw.Findings.Bih2223

open Bih2220

/-- A completed intercourse with another person by a perpetrator who knew the victim's age, the kinship and, where it was missing, that there was no consent. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- The victim is a blood relative in the direct line, a brother or a sister (čl. 222a st. 1). -/
  closeBlood : Bool := false
  /-- The perpetrator is another of the persons of čl. 210c st. 2 (a cousin, a step-parent, a teacher, …). -/
  otherListed : Bool := false
  /-- No consent (čl. 203 st. 1, 7). -/
  noConsent : Bool := false
  /-- Another circumstance of čl. 203 st. 4 than the victim's age and this kinship. -/
  otherCircumstance : Bool := false
  /-- Forced, in the manner of čl. 203 st. 3. -/
  force : Bool := false
  /-- A circumstance of čl. 210c st. 4: force, a threat, the child's helplessness, cruelty, several persons, grievous injury or impaired health, pregnancy. -/
  aggravated : Bool := false
  /-- The victim died of the act. -/
  death : Bool := false

/-- Čl. 222a st. 2 (quoted above). Conditions: the kinship of st. 1 and a child (under 18: čl. 2 st. 12). Range: one to ten years. -/
def incest : Penalty Case :=
  { article := "čl. 222a st. 2"
    scope := fun s => s.closeBlood ∧ s.age < 216
    min := 12, max := 120 }

/-- Čl. 210c st. 2 (quoted above). Conditions: a child under 15 and a listed perpetrator. Exceptions: the circumstances of st. 4, death (st. 5). Range: three to 12 years. -/
def childAbuse : Penalty Case :=
  { article := "čl. 210c st. 2"
    scope := fun s => s.age < 180 ∧ (s.closeBlood ∨ s.otherListed)
    exceptions := [⟨kz "čl. 210c st. 4", fun s => s.aggravated ∨ s.force⟩, ⟨kz "čl. 210c st. 5", fun s => s.death⟩]
    min := 36, max := 144 }

/-- Čl. 203 st. 4 (quoted above). Conditions: no consent and a family member, a child older than 15 or another circumstance of st. 4. Exceptions: force (st. 5), death
(st. 6). Range: three to 12 years. -/
def rape : Penalty Case :=
  { article := "čl. 203 st. 4"
    scope := fun s => s.noConsent ∧ (s.closeBlood ∨ (180 < s.age ∧ s.age < 216) ∨ s.otherCircumstance)
    exceptions := [⟨kz "čl. 203 st. 5", fun s => s.force⟩, ⟨kz "čl. 203 st. 6", fun s => s.death⟩]
    min := 36, max := 144 }

/-- A parent and their child of 12; no force. -/
def ownChild : Case := { age := 144, closeBlood := true }

/-- A parent and their child of 16 who agrees: čl. 222a st. 2 only. -/
def olderChild : Case := { age := 198, closeBlood := true }

/-- A teacher and a child of 12: čl. 210c st. 2 only. -/
def teacher : Case := { age := 144, otherListed := true }

/-- A parent and their child of 16 who refuses; no force. -/
def refusingChild : Case := { age := 198, closeBlood := true, noConsent := true }

/-- A stranger and a child of 16 who refuses: čl. 203 st. 4 only. -/
def stranger : Case := { age := 198, noConsent := true }

theorem incest_applies : incest.allows.applies ownChild := by simp [Norm.applies, Penalty.allows, incest, ownChild]
theorem childAbuse_applies : childAbuse.binds.applies ownChild := by simp [Norm.applies, Penalty.binds, childAbuse, ownChild]

/-- A parent has intercourse with their child of 12. The victim is a blood relative in the direct line and a child, so čl. 222a st. 2 allows two years. The child is under 15
and the perpetrator a blood relative, so čl. 210c st. 2 forbids less than three. Neither paragraph is the special one: the first covers one's own child of 16, the second
a teacher. -/
theorem conflict : GenuineConflict incest.allows childAbuse.binds :=
  Penalty.genuine (s := ownChild) (t := olderChild) (u := teacher) 24 incest_applies childAbuse_applies
    (by simp [Penalty.Within, incest]) (by simp [Penalty.Within, childAbuse])
    (by simp [incest, childAbuse, olderChild]) (by simp [incest, childAbuse, teacher])

/-- The same case the other way round: čl. 210c st. 2 allows 11 years, čl. 222a st. 2 at most ten. -/
theorem conflict_above_ceiling : GenuineConflict childAbuse.allows incest.binds :=
  Penalty.genuine (s := ownChild) (t := teacher) (u := olderChild) 132 childAbuse_applies incest_applies
    (by simp [Penalty.Within, childAbuse]) (by simp [Penalty.Within, incest])
    (by simp [incest, childAbuse, teacher]) (by simp [incest, childAbuse, olderChild])

/-- A parent has intercourse with their child of 16, who refuses. Čl. 222a st. 2 allows two years; without consent čl. 203 st. 4 forbids less than three. -/
theorem conflict_without_consent : GenuineConflict incest.allows rape.binds :=
  Penalty.genuine (s := refusingChild) (t := olderChild) (u := stranger) 24
    (by simp [Norm.applies, Penalty.allows, incest, refusingChild]) (by simp [Norm.applies, Penalty.binds, rape, refusingChild])
    (by simp [Penalty.Within, incest]) (by simp [Penalty.Within, rape])
    (by simp [incest, rape, olderChild]) (by simp [incest, rape, stranger])

/-- Every incest with a child under 15 meets the description of čl. 210c st. 2 too: that paragraph names both the kinship and the child. -/
theorem incest_under_15_within_210c (s : Case) (h : incest.scope s) (hage : s.age < 180) : childAbuse.scope s :=
  ⟨hage, Or.inl h.1⟩

/-! ## Control: the reading not taken -/

theorem no_collision_if_two (s : Case) :
    ¬ Collide incest.allowsIfTwo childAbuse.bindsIfTwo s ∧ ¬ Collide incest.allowsIfTwo rape.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

end BihLaw.Findings.Bih2223
