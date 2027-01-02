import BihLaw.Patterns.Numeric

/-!
# BIH-2430, second formalization (MH-2271)

Written from the claim and the article alone. Čl. 23 st. 1 of the collective agreement increases a police officer's annual
leave by the length of work experience: "od 3 do 5 godina = 2 radna dana", "od 5 do 10 godina = 4 radna dana", and so on. The
classes share their end years. An officer with exactly five years is in both.

Reading: 'do 5 godina' includes five years. The article has no 'manje od' or 'navršenih', and it writes 'više od 25 godina'
where it means to leave the end year out, so 25 years fall only in 'od 20 do 25': there 'do' must include the end.
-/

namespace BihLaw.Findings.Bih2430CrossCheck

open BihLaw.Patterns

/-- The leave of one person for one calendar year. -/
structure Situation where
  /-- An officer of the Uprava policije with police powers (agreement čl. 1, 6 tač. b). -/
  policeOfficer : Bool
  /-- Entitled to the full leave of čl. 19 st. 1, which čl. 23 increases (not the two days a month of čl. 19 st. 6). -/
  fullLeave : Bool
  /-- "dužina radnog iskustva", in months. -/
  experience : Qty .month
  deriving DecidableEq, Repr

def source : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske"
    gazette := "Narodne novine Županije Posavske 7/25"
    article := "čl. 23 st. 1" }

def years (n : Nat) : Qty .month := ⟨12 * n⟩

/-- "Polazni temelj godišnjeg odmora iz članka 19. ovog Ugovora uposleniku se uvećava, ovisno od dužine radnog iskustva, i to: −
od `lo` do `hi` godina = `d` radna dana". The outcome is the increase for experience alone; those for disability, health and
children stand beside it. In force on signing, 30. 5. 2025 (čl. 78). -/
def band (lo hi d : Nat) : ClassRule Situation .month .workingDay :=
  { source := source
    enacted := 20250530
    conditions := fun s => s.policeOfficer = true ∧ s.fullLeave = true
    measure := Situation.experience
    band := { lower := .atLeast (years lo), upper := .atMost (years hi) }
    outcome := workingDays d }

/-- "od 3 do 5 godina = 2 radna dana" -/
def from3to5 := band 3 5 2

/-- "od 5 do 10 godina = 4 radna dana" -/
def from5to10 := band 5 10 4

def withYears (n : Nat) : Situation := { policeOfficer := true, fullLeave := true, experience := years n }

/-- Two neighbouring classes that share the end year `m` and give different increases are in genuine conflict there. -/
theorem shared_end (lo m hi d e : Nat) (h₁ : lo < m) (h₂ : m < hi) (hde : d ≠ e) :
    GenuineConflict (band lo m d).toNorm (band m hi e).toNorm := by
  refine genuine_of_one_act (s := withYears m) (t₁ := withYears lo) (t₂ := withYears hi)
    (ClassRule.collide
      (ClassRule.applies_of ⟨rfl, rfl⟩ ⟨?_, ?_⟩ (fun e he => by cases he))
      (ClassRule.applies_of ⟨rfl, rfl⟩ ⟨?_, ?_⟩ (fun e he => by cases he))
      (Qty.ne_of_val_ne hde))
    rfl ⟨⟨rfl, rfl⟩, ?_, ?_⟩ ?_ ⟨⟨rfl, rfl⟩, ?_, ?_⟩ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · show 12 * lo ≤ 12 * m; omega
  · show 12 * m ≤ 12 * m; omega
  · show 12 * m ≤ 12 * m; omega
  · show 12 * m ≤ 12 * hi; omega
  · show 12 * lo ≤ 12 * lo; omega
  · show 12 * lo ≤ 12 * m; omega
  · intro h
    have : 12 * m ≤ 12 * lo := h.2.1
    omega
  · show 12 * m ≤ 12 * hi; omega
  · show 12 * hi ≤ 12 * hi; omega
  · intro h
    have : 12 * hi ≤ 12 * m := h.2.2
    omega

/-- **BIH-2430.** An officer with exactly five years of work experience gets two working days more under the first line and four
under the second. Both lines stand in one paragraph, their conditions cross, and čl. 2 st. 2 (the most favourable right)
compares the agreement with laws, other rules and individual acts, not two lines of the agreement. -/
theorem conflict : GenuineConflict from3to5.toNorm from5to10.toNorm :=
  shared_end 3 5 10 2 4 (by decide) (by decide) (by decide)

/-- The same at 10, 15 and 20 years. -/
theorem conflict_at_10_15_20 :
    GenuineConflict (band 5 10 4).toNorm (band 10 15 5).toNorm ∧
    GenuineConflict (band 10 15 5).toNorm (band 15 20 6).toNorm ∧
    GenuineConflict (band 15 20 6).toNorm (band 20 25 8).toNorm :=
  ⟨shared_end 5 10 15 4 5 (by decide) (by decide) (by decide),
   shared_end 10 15 20 5 6 (by decide) (by decide) (by decide),
   shared_end 15 20 25 6 8 (by decide) (by decide) (by decide)⟩

/-- "od 3 do 5 godina" read as less than five. -/
def from3below5 : ClassRule Situation .month .workingDay :=
  { from3to5 with band := { lower := .atLeast (years 3), upper := .below (years 5) } }

/-- Control: if 'do 5 godina' left five years out, no length of experience would be in both classes. -/
theorem no_conflict_if_end_excluded : ¬ GenuineConflict from3below5.toNorm from5to10.toNorm :=
  not_genuine_of_no_collide fun s =>
    ClassRule.not_collide_of_disjoint (a := from3below5) (b := from5to10) (fun _ => rfl)
      (Band.halfOpen_disjoint _ _ _) s

end BihLaw.Findings.Bih2430CrossCheck
