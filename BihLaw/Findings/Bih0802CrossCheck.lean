import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0802, cross-check (MH-3701)

Second formalization, written without reading `BihLaw.Findings.Bih0802` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3701 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-zdravstvenoj-zastiti/`, `corpus/fbih/zakon-o-zdravstvenoj-zastiti/` and
`corpus/fbih/pravilnik-o-priznavanju-pripravnickog-staza-i-strucnog-ispita-obavljenog-u-inostranstvu/`.

**The texts.**

* ŽZH čl. 124 st. 1: "Ministar može vježbenički staž obavljen u inozemstvu zdravstvenih djelatnika srednje stručne
  spreme priznati u cijelosti ili djelomice ako program … bitno ne odstupa od programa koji su važeći na teritoriju
  Federacije." St. 2: "Ministar utvrđuje rješenjem priznavanje …"
* FBiH čl. 146 st. 1: "Federalni ministar može pripravnički staž obavljen u inostranstvu priznati …", under the same
  condition, for every health worker (čl. 137 st. 2 counts those of secondary schools). St. 2: "Federalni ministar
  utvrđuje rješenjem priznavanje …" St. 5: the federal minister regulates by rulebook "uslove i način priznavanja".
* FBiH rulebook 70/12 čl. 5 st. 1: the federal minister recognises the internship of workers with higher education,
  "a nadležni kantonalni ministar zdravstva … za zdravstvene radnike više i srednje stručne spreme".

**Readings.**

* Both laws say 'može' of whether to recognise; once recognition is given, each names who gives it. The situation is an
  internship that meets the condition and is to be recognised; the conduct is the body whose ruling recognises it.
* One recognition is one administrative matter with one body (the same law čl. 20 st. 1): an inference. `no_collision_if_both_rule` proves that two
  rulings side by side would honour both laws.
* The rulebook agrees with the canton, against its own law. FBiH Zakon o upravnom postupku čl. 20 st. 2 lets a body pass
  a matter to another "samo na osnovu izričitog zakonskog ovlaštenja" (čl. 19 st. 2, 3: questions passed to cantonal
  bodies "federalnim zakonom"). 'Uslove i način' is no express authority to do so, so the rulebook is no exception of
  čl. 146. That these words do not suffice is an inference;
  `no_collision_if_rulebook_counts` proves the other reading, and `rulebook_against_law` that the rulebook collides with
  the federal law in the same case.
-/

namespace BihLaw.Findings.Bih0802CrossCheck

open BihLaw

/-- "visoke", "više", "srednje stručne spreme" -/
inductive Education where
  | higher
  | college
  | secondary
  deriving DecidableEq

/-- An internship whose recognition is asked for. -/
structure Internship where
  healthWorker : Bool
  education : Education
  doneAbroad : Bool
  /-- the programme does not depart substantially from those in force in the Federation -/
  programmeComparable : Bool
  /-- the worker belongs to the canton (residence there) -/
  inCanton : Bool
  /-- the internship is to be recognised, in whole or in part -/
  toBeRecognised : Bool

inductive Minister where
  | cantonal
  | federal
  deriving DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article := "čl. 124 st. 1, 2" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 146 st. 1, 2" }

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima i načinu priznavanja pripravničkog staža i stručnog ispita zdravstvenih radnika koji je obavljen i položen u inostranstvu"
    gazette := "Službene novine Federacije BiH 70/12", article := "čl. 5 st. 1" }

/-- The conditions the two laws share. -/
def Common (s : Internship) : Prop :=
  s.healthWorker = true ∧ s.doneAbroad = true ∧ s.programmeComparable = true ∧ s.toBeRecognised = true

/-- ŽZH čl. 124 st. 1, 2: for secondary education the cantonal Minister rules. -/
def cantonal : Norm Internship Minister where
  source := cantonSource
  scope := fun s => Common s ∧ s.inCanton = true ∧ s.education = .secondary
  deontic := .duty fun _ c => c = .cantonal

/-- FBiH čl. 146 st. 1, 2: for every health worker the federal minister rules. -/
def federal : Norm Internship Minister where
  source := federalSource
  scope := Common
  deontic := .duty fun _ c => c = .federal

/-- A nurse from the canton with a secondary school, who did the internship abroad. -/
def witness : Internship :=
  { healthWorker := true, education := .secondary, doneAbroad := true, programmeComparable := true, inCanton := true
    toBeRecognised := true }

/-- A nurse with secondary education, living in the canton, did the internship abroad under a comparable programme. The
canton has its own Minister recognise it by ruling, the Federation the federal minister. Two legal orders, no clause
giving way. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne
    (by simp [cantonal, federal, cantonSource, federalSource]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [cantonal, Common, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [federal, Common, witness])
  · rintro c ⟨h1, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)

/-- Control: for higher education the canton says nothing and nothing collides. -/
theorem higher_ok (s : Internship) (h : s.education = .higher) : ¬ Collide cantonal federal s := by
  rintro ⟨⟨⟨_, _, h'⟩, _⟩, _⟩
  rw [h] at h'; cases h'

/-- The reading not taken: the rulebook takes college and secondary education out of čl. 146. -/
def federalWithRulebook : Norm Internship Minister :=
  { federal with exceptions := [{ source := rulebookSource, holds := fun s => s.education ≠ .higher }] }

/-- Control: if the rulebook could do that, nothing would collide. -/
theorem no_collision_if_rulebook_counts (s : Internship) : ¬ Collide cantonal federalWithRulebook s := by
  rintro ⟨⟨⟨_, _, h⟩, _⟩, ⟨_, hx⟩, _⟩
  exact hx _ (List.mem_singleton.2 rfl) (by simp [h])

/-- The rulebook's own rule for college and secondary education. -/
def rulebook : Norm Internship Minister where
  source := rulebookSource
  scope := fun s => Common s ∧ s.education ≠ .higher
  deontic := .duty fun _ c => c = .cantonal

/-- The rulebook collides with the law it executes in the same case, and the law ranks above it. -/
theorem rulebook_against_law : GenuineConflict rulebook federal := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne
    (by simp [rulebook, federal, rulebookSource, federalSource]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [rulebook, Common, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [federal, Common, witness])
  · rintro c ⟨h1, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)

/-- The reading not taken: each law only asks that its own minister has ruled, whoever else did. The conduct is the set
of ministers who ruled. -/
def cantonalRules : Norm Internship (Minister → Prop) :=
  { source := cantonSource, scope := cantonal.scope, deontic := .duty fun _ ruled => ruled .cantonal }

def federalRules : Norm Internship (Minister → Prop) :=
  { source := federalSource, scope := federal.scope, deontic := .duty fun _ ruled => ruled .federal }

/-- Control: on that reading two rulings side by side honour both laws. -/
theorem no_collision_if_both_rule (s : Internship) : ¬ Collide cantonalRules federalRules s :=
  fun h => h.2.2 (fun _ => True) ⟨trivial, trivial⟩

end BihLaw.Findings.Bih0802CrossCheck
