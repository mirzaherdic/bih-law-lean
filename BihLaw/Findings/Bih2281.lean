import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2281: powers over primary schools, which the canton must transfer (FBiH 49/06 čl. 58 st. 2 with 8 st. 3) or may keep (FBiH Constitution čl. V.2)

Formalized in MH-1704.

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09; "49/06", in force
7. 9. 2006):
* čl. 58 st. 2: 'Federacija BiH i kantoni dužni su uskladiti svoje zakone sa ovim zakonom, te izvršiti prijenos poslova i nadležnosti, kao i
  odgovornosti dodijeljenih jedinicama lokalne samouprave ovim zakonom u roku od šest mjeseci od dana njegovog stupanja na snagu.'
* čl. 8 st. 3, the 14th indent: 'osnivanje, upravljanje, finansiranje i unapređenje ustanova osnovnog obrazovanja;'

Ustav Federacije Bosne i Hercegovine:
* čl. III.4 tač. b: the cantons are competent for 'utvrđivanje obrazovne politike, uključujući donošenje propisa o obrazovanju i osiguranje
  obrazovanja'.
* čl. V.2 st. 1: 'Svaki kanton može prenijeti svoje ovlaštenje na općinu i grad na svojoj teritoriji ili na federalnu vlast.'
* čl. V.2 st. 2: 'Svaki kanton može na općinu i grad na svojoj teritoriji prenijeti ovlaštenja u vezi sa obrazovanjem, …, a dužan je to
  učiniti ako u pogledu nacionalnog sastava većinsko stanovništvo te općine, odnosno grada nije većinsko stanovništvo u kantonu kao cjelini.'

**Readings.**
* 'Može' in čl. V.2 leaves the canton the choice, keeping the power included: st. 2 names the one case in which it is 'dužan'.
* Founding, running and financing primary schools is a power 'u vezi sa obrazovanjem' (V.2 st. 2) and part of 'osiguranje obrazovanja'
  (III.4 b). On the reading that it is a local matter outside both, the Constitution's choice does not reach it (`no_conflict_if_local`).
* The six months are the time for performing the duty, not its end: a canton that has not transferred still owes it. The collision does not
  need this: it stands within the six months too, for a canton that decides to keep the power.
* Čl. 59 (the transfer starts together with the funds) says when the transfer begins, not that the canton may refuse it. Čl. 8 st. 1 leaves
  out matters given to another authority from the residual clause ('svim pitanjima od lokalnog značaja'), not from the list of st. 3, and
  čl. 58 st. 2 has no such words: no exception and no `yields`.

**Priority.** The Constitution is the higher act. That names the norm to apply (`constitution_prevails`) and settles nothing.
-/

namespace BihLaw.Findings.Bih2281

open BihLaw

/-- A power, as the two acts name it. -/
inductive Power where
  /-- 'osnivanje, upravljanje, finansiranje i unapređenje ustanova osnovnog obrazovanja' -/
  | primarySchools
  /-- 'donošenje propisa o obrazovanju', which 49/06 does not give to the municipality -/
  | educationRules
  deriving Repr, DecidableEq

/-- A canton's power in one of its municipalities or cities. -/
structure Case where
  power : Power
  /-- the majority population of the municipality is also the majority in the canton (V.2 st. 2) -/
  sameMajority : Bool
  deriving Repr

inductive Conduct where
  | transfers
  | keeps
  deriving Repr, DecidableEq

def srcConstitution (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Constitution čl. V.2 st. 1 and 2 (quoted above). Conditions: a power of the canton in education (both powers of the type), in a
municipality whose majority is the canton's majority. Either conduct is allowed. -/
def cantonMay : Norm Case Conduct :=
  { source := srcConstitution "čl. V.2 st. 1, 2"
    scope := fun c => c.sameMajority = true
    deontic := .permission fun _ _ => True }

/-- 49/06 čl. 58 st. 2 with čl. 8 st. 3 (quoted above). Condition: the power is one 49/06 gives to the municipality. -/
def cantonMust : Norm Case Conduct :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 58 st. 2, čl. 8 st. 3" }
    enacted := 20060907
    scope := fun c => c.power = .primarySchools
    deontic := .duty fun _ x => x = .transfers }

/-- The witness: primary schools in a municipality whose majority is also the canton's. -/
def schools : Case := { power := .primarySchools, sameMajority := true }

theorem collide : Collide cantonMay cantonMust schools :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .keeps, trivial, by intro h; cases h⟩

/-- The canton keeps the founding and financing of primary schools: the Constitution leaves it that choice, the law forbids it. -/
theorem conflict : GenuineConflict cantonMay cantonMust :=
  ⟨schools, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norm to apply is the Constitution's. -/
theorem constitution_prevails : Prevails cantonMay cantonMust schools :=
  (superior_beats_posterior (a := cantonMay) (b := cantonMust) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Where the majorities differ the Constitution obliges the canton too (V.2 st. 2). -/
def cantonObliged : Norm Case Conduct :=
  { source := srcConstitution "čl. V.2 st. 2"
    scope := fun c => c.sameMajority = false
    deontic := .duty fun _ x => x = .transfers }

theorem agree_if_majorities_differ (c : Case) : ¬ Collide cantonObliged cantonMust c :=
  fun h => h.2.2 .transfers ⟨rfl, rfl⟩

/-- The reading not taken: primary schools are a local matter, no power of the canton that čl. V.2 speaks of. -/
def cantonMayRulesOnly : Norm Case Conduct :=
  { cantonMay with scope := fun c => c.sameMajority = true ∧ c.power = .educationRules }

theorem no_conflict_if_local : ¬ GenuineConflict cantonMayRulesOnly cantonMust := by
  intro ⟨_, hg⟩
  have a := hg.1.1.1.2
  have b : _ = Power.primarySchools := hg.1.2.1.1
  rw [b] at a
  cases a

end BihLaw.Findings.Bih2281
