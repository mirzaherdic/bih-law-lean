import BihLaw.Patterns.Numeric

/-!
# BIH-3188: exactly eight years of experience of a candidate for a post that requires three: 1 point ('do 8 godina') vs 2 points ('od 8 do 12 godina') (Poslovnik VSTV čl. 54d st. 3 tač. a)

Formalized in MH-2198; the same shape as BIH-0742.

Čl. 54d st. 1: 'Od 11 bodova koji se mogu dodijeliti kandidatu za dosadašnje radno iskustvo, najviše 3 boda dodjeljuje se uzimajući u obzir dužinu staža nakon položenog pravosudnog ispita.' St. 3: 'Dosadašnje radno iskustvo kandidata …
boduje se na sljedeći način: a) za kandidate koji su se prijavili na pozicije za koje je potrebno najmanje 3 godine radnog iskustva: 1) radno iskustvo do 8 godina – 1 bod; 2)radno iskustvo od 8 do 12 godina – 2 boda; 3)radno iskustvo
preko 12 godina – 3 boda.' Tač. b (at least 5 years): 'do 10', 'od 10 do 15', 'preko 15'. Tač. c (at least 8 years): 'do 13', 'od 13 do 18', 'preko 18'.

**Ends.** 'Do' and 'od' include the number they name. The list supports this for 'do': its last step begins 'preko 12 godina', so a candidate with exactly twelve years gets points only if 'od 8 do 12' includes twelve, and the same 'do'
stands in the first step. The reading not taken, 'do 8 godina' as less than eight, leaves no collision (`apart_if_exclusive`).

**One number of points.** The three steps grade one fact, the length of service, and rise with it. Added up, the two steps would give 3 points at eight years, as many as above twelve; so they are alternatives.

**Priority.** One paragraph of one act. The steps cross (four years: the first only; ten: the second only), and no clause orders them.

**Measure.** Service after the bar exam in whole months. The witness has exactly eight years, not a day more.
-/

namespace BihLaw.Findings.Bih3188

open BihLaw BihLaw.Patterns

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

/-- A candidate whose earlier experience is graded. -/
structure Candidate where
  /-- years of experience the post requires at least -/
  required : Nat
  /-- service after the bar exam -/
  service : Qty .month
  deriving DecidableEq, Repr

def years (n : Nat) : Qty .month := ⟨12 * n⟩

/-- A step of čl. 54d st. 3: posts that require at least `req` years, a band of service, the points given. -/
def step (article : String) (req : Nat) (band : Band .month) (points : Nat) : ClassRule Candidate .month .count :=
  { source := rules ("čl. 54d st. 3 " ++ article)
    conditions := fun c => c.required = req
    measure := Candidate.service
    band := band
    outcome := ⟨points⟩ }

/-- 'do x godina – 1 bod', `x` included. -/
def first (article : String) (req x : Nat) := step article req { upper := .atMost (years x) } 1

/-- 'od x do y godina – 2 boda', both included. -/
def second (article : String) (req x y : Nat) := step article req { lower := .atLeast (years x), upper := .atMost (years y) } 2

/-- Čl. 54d st. 3 tač. a podtač. 1 (quoted above). Conditions: a post that requires at least three years; service up to eight years. Compliant: 1 point. -/
def upToEight := first "tač. a podtač. 1" 3 8

/-- Čl. 54d st. 3 tač. a podtač. 2 (quoted above). Conditions: a post that requires at least three years; service from eight to twelve years. Compliant: 2 points. -/
def eightToTwelve := second "tač. a podtač. 2" 3 8 12

/-- Two steps collide at the number of years they share. -/
theorem collide_at_shared_end (l₁ l₂ : String) (req : Nat) {x y : Nat} (h : x ≤ y) :
    Collide (first l₁ req x).toNorm (second l₂ req x y).toNorm { required := req, service := years x } :=
  ClassRule.collide
    (ClassRule.applies_of rfl ⟨trivial, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of rfl ⟨Nat.le_refl _, Nat.mul_le_mul_left 12 h⟩ (fun _ he => nomatch he))
    (fun h => absurd (congrArg Qty.val h) (show (1 : Nat) ≠ 2 by decide))

/-- Witness: a candidate for judge of a municipal court (at least three years) with exactly eight years of service since the bar exam. 'Do 8 godina' gives 1 point, 'od 8 do 12 godina' 2. The commission gives one number of points. -/
theorem conflict : GenuineConflict upToEight.toNorm eightToTwelve.toNorm :=
  genuine_of_one_act (collide_at_shared_end _ _ 3 (by decide)) rfl
    (t₁ := { required := 3, service := years 4 }) (t₂ := { required := 3, service := years 10 })
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at ten years for posts that require five, and at thirteen for posts that require eight. -/
theorem other_posts :
    Collide (first "tač. b podtač. 1" 5 10).toNorm (second "tač. b podtač. 2" 5 10 15).toNorm ⟨5, years 10⟩ ∧
    Collide (first "tač. c podtač. 1" 8 13).toNorm (second "tač. c podtač. 2" 8 13 18).toNorm ⟨8, years 13⟩ :=
  ⟨collide_at_shared_end _ _ 5 (by decide), collide_at_shared_end _ _ 8 (by decide)⟩

/-- The two steps meet at eight years only. -/
theorem overlap_only_at_eight (c : Candidate) (ha : upToEight.toNorm.scope c) (hb : eightToTwelve.toNorm.scope c) : c.service = years 8 := by
  have h₁ : c.service.val ≤ 12 * 8 := ha.2.2
  have h₂ : 12 * 8 ≤ c.service.val := hb.2.1
  rw [Qty.ext_iff']
  show c.service.val = 12 * 8
  omega

/-- Control: with 'do 8 godina' read as less than eight years nothing collides. -/
theorem apart_if_exclusive (c : Candidate) :
    ¬ Collide (step "tač. a podtač. 1" 3 { upper := .below (years 8) } 1).toNorm eightToTwelve.toNorm c :=
  ClassRule.not_collide_of_disjoint (a := step "tač. a podtač. 1" 3 { upper := .below (years 8) } 1) (b := eightToTwelve) (fun _ => rfl) (Band.halfOpen_disjoint _ _ _) c

end BihLaw.Findings.Bih3188
