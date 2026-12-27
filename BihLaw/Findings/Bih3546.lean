import BihLaw.Findings.Bih3545

/-!
# BIH-3546: forcing another sexual act on a child over 15 in the perpetrator's care: up to three years (RS Krivični zakonik čl. 171) vs six months to five years (čl. 173 st. 4)

Krivični zakonik Republike Srpske (64/17 with the amending acts to 78/26 applied in corpus/). Formalized in MH-2463; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3545`.

The law: 'Ko pod uslovima iz čl. 165, 166, 167. i 168. ovog zakonika izvrši neku drugu polnu radnju kazniće se kaznom zatvora do tri godine.' (čl. 171). 'Ako je pod uslovima
iz st. 1, 2. i 3. ovog člana izvršena neka druga polna radnja, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet godina.' (čl. 173 st. 4). The conditions referred to:
force or a threat to life or body (čl. 165), blackmail by another grave evil (čl. 166), use of a state that makes the victim unable to resist (čl. 167), inducing a subordinate or
dependent person by abuse of position (čl. 168); a child of 15 or more entrusted to the perpetrator (čl. 173 st. 1), immaturity, recklessness or a great disproportion in maturity
or age (st. 2), abuse of position or of a helpless state (st. 3).

Modelling choices.
* 'Čl. 165, 166, 167. i 168.' and 'st. 1, 2. i 3.' are read as alternatives: no act meets all of them, and čl. 173 st. 3 presupposes st. 1 'ili' 2.
* 'Do tri godine' starts at three months (čl. 46 st. 1).
* **One offence**: both paragraphs punish the same sexual act on the same child; the other reading is `no_collision_if_two`.
* **Does chapter XV alone govern children?** No clause says so. For it: čl. 171 grades nothing by the child, and the forced act would otherwise carry the lower maximum. Against it:
  čl. 171 takes over the conditions of čl. 165, whose st. 2 names the child older than 15. Nothing collides on that reading (`not_genuine_if_chapter_governs`), nor if čl. 173 st. 4
  left out forced acts (`not_genuine_if_only_without_force`). The two readings exclude each other and lead to different sentences, which shows that the text leaves the question open.
* **Specialty**: the conditions cross, also when only force (čl. 165) and only the entrusted child (čl. 173 st. 1) are compared (`conflict_alternatives`).
-/

namespace BihLaw.Findings.Bih3546

open Bih3545

/-- Another sexual act, neither intercourse nor equated with it, on another person, by a perpetrator who knew the victim's age and the other facts. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- Forced, by force or a threat to attack directly the life or body (čl. 165 st. 1). -/
  force : Bool := false
  /-- By a threat of exposure or another grave evil (čl. 166). -/
  blackmail : Bool := false
  /-- By using a mental disorder, helplessness or another state in which the victim cannot resist (čl. 167 st. 1, čl. 173 st. 3). -/
  helplessness : Bool := false
  /-- A subordinate or dependent person is induced by abuse of position (čl. 168, čl. 173 st. 3). -/
  positionAbused : Bool := false
  /-- The child is entrusted to the perpetrator (čl. 173 st. 1). -/
  entrusted : Bool := false
  /-- The child's immaturity or recklessness is used, or there is a great disproportion in maturity or age (čl. 173 st. 2). -/
  immaturityOrDisproportion : Bool := false

/-- Čl. 171 (quoted above). Conditions: those of čl. 165, 166, 167 or 168. Range: up to three years. -/
def lewd : Penalty Case :=
  { article := "čl. 171"
    scope := fun s => s.force ∨ s.blackmail ∨ s.helplessness ∨ s.positionAbused
    min := 3, max := 36 }

/-- Čl. 173 st. 4 (quoted above). Conditions: a child who has turned 15 (st. 1; 'starijim od petnaest godina', st. 2) in a case of st. 1 or 2; st. 3 is a graver form of these
and adds no case. Range: six months to five years. -/
def abuse : Penalty Case :=
  { article := "čl. 173 st. 4"
    scope := fun s => s.age < 216 ∧ ((180 ≤ s.age ∧ s.entrusted) ∨ (180 < s.age ∧ s.immaturityOrDisproportion))
    min := 6, max := 60 }

/-- A teacher by force touches a pupil of 16 in their charge. -/
def pupil : Case := { age := 198, force := true, entrusted := true }

/-- The pupil is not forced, blackmailed or induced by abuse of the position: čl. 173 st. 4 only. -/
def withoutForce : Case := { age := 198, entrusted := true }

/-- An adult victim, forced: čl. 171 only. -/
def adult : Case := { age := 360, force := true }

/-- A teacher by force touches a pupil of 16 in their charge. The pupil has turned 15 and is entrusted to them, so čl. 173 st. 4 allows four years. The act is done under the
conditions of čl. 165, so čl. 171 forbids more than three. Neither is the special one: the first covers a pupil who is not forced, the second an adult. -/
theorem conflict : GenuineConflict abuse.allows lewd.binds :=
  ⟨pupil, Penalty.genuineAt (t := withoutForce) (u := adult) (.prison 48)
    (by simp [Norm.applies, Penalty.allows, abuse, pupil]) (by simp [Norm.applies, Penalty.binds, lewd, pupil])
    (by simp [Penalty.Within, abuse]) (by simp [Penalty.Within, lewd])
    (by simp [abuse, lewd, withoutForce]) (by simp [abuse, lewd, adult])⟩

/-- The other way round: čl. 171 allows four months, čl. 173 st. 4 at least six, without a ground of mitigation. -/
theorem conflict_below_floor : GenuineConflict lewd.allows abuse.binds :=
  ⟨pupil, Penalty.genuineAt (t := adult) (u := withoutForce) (.prison 4)
    (by simp [Norm.applies, Penalty.allows, lewd, pupil]) (by simp [Norm.applies, Penalty.binds, abuse, pupil])
    (by simp [Penalty.Within, lewd]) (by simp [Penalty.Within, abuse])
    (by simp [abuse, lewd, adult]) (by simp [abuse, lewd, withoutForce])⟩

/-- Čl. 171, only under the conditions of čl. 165. -/
def lewdByForce : Penalty Case := { lewd with scope := fun s => s.force }

/-- Čl. 173 st. 4, only under the conditions of st. 1. -/
def abuseInCare : Penalty Case := { abuse with scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted }

/-- Compared alternative by alternative the conditions still cross. -/
theorem conflict_alternatives : GenuineConflict abuseInCare.allows lewdByForce.binds :=
  ⟨pupil, Penalty.genuineAt (t := withoutForce) (u := adult) (.prison 48)
    (by simp [Norm.applies, Penalty.allows, abuseInCare, abuse, pupil]) (by simp [Norm.applies, Penalty.binds, lewdByForce, lewd, pupil])
    (by simp [Penalty.Within, abuseInCare, abuse]) (by simp [Penalty.Within, lewdByForce, lewd])
    (by simp [abuseInCare, lewdByForce, withoutForce]) (by simp [abuseInCare, lewdByForce, adult])⟩

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) : ¬ Collide abuse.allowsIfTwo lewd.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 171 read as leaving to chapter XV every act that čl. 173 st. 4 punishes. -/
def lewdOutsideChapter : Penalty Case := { lewd with exceptions := [⟨kzrs "čl. 173 st. 4", abuse.scope⟩] }

theorem not_genuine_if_chapter_governs : ¬ GenuineConflict abuse.allows lewdOutsideChapter.binds := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact hl.2 _ (List.Mem.head _) ha.1

/-- Čl. 173 st. 4 read as covering only acts outside čl. 171. -/
def abuseWithoutForce : Penalty Case := { abuse with exceptions := [⟨kzrs "čl. 171", lewd.scope⟩] }

theorem not_genuine_if_only_without_force : ¬ GenuineConflict abuseWithoutForce.allows lewd.binds := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact ha.2 _ (List.Mem.head _) hl.1

end BihLaw.Findings.Bih3546
