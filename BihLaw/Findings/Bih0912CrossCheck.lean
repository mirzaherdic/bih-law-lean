import BihLaw.Patterns.Numeric

/-!
# BIH-0912, cross-check (MH-1174)

Second formalization, written without reading `BihLaw.Findings.Bih0912` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1174 and the text in
`corpus/canton-hercegovacko-neretvanski/zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona/`.

**The text.** Čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:
Godine radnog iskustva | Radni dani; od 6 mjeseci do 3 godine | 18; od 3 do 5 godina | 20; od 5 do 7 godina | 22;
od 7 do 10 godina | 23; od 10 do 12 godina | 24; od 12 do 15 godina | 25; od 15 do 20 godina | 27; od 20 do 25 godina | 29;
preko 25 godina | 30". St. 1: "najmanje 18, a najviše 30 radnih dana …, ovisno od dužine radnog iskustva".
Čl. 1 and 2 st. 1: the law governs the officers employed in the police administration of the canton's Ministry.

**Reading.** 'od x do y' takes in both ends. The table itself supports it: its last row is 'preko 25 godina', so 25 years belong
to the row 'od 20 do 25' and 'do' is inclusive there; nothing in the table reads 'do' differently in the other rows. On the other
reading ('do' exclusive throughout) exactly 25 years would fall in no row.

**What was looked for and not found.** No paragraph of čl. 101 says which row takes a shared year. Čl. 97 applies the federal
Labour Act only 'ukoliko nije drugačije određeno ovim Zakonom', and the duration is set here; the Labour Act's rule of the most
favourable right chooses between a law, a collective agreement, a rulebook and a contract, not between two rows of one law.

**Unit.** Working experience is counted in full months; five years are 60.
-/

namespace BihLaw.Findings.Bih0912CrossCheck

open BihLaw BihLaw.Patterns

/-- A person whose annual leave is determined (čl. 101 st. 5). -/
structure Situation where
  /-- a police officer employed in the canton's police administration (čl. 2 st. 1 and 2) -/
  officer : Bool
  /-- 'radno iskustvo', in full months -/
  experience : Nat
  deriving DecidableEq, Repr

def src : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25"
    article := "čl. 101 st. 2" }

/-- A row 'od `lo` do `hi`' (in months), both ends included, with its working days of leave. -/
def row (lo hi leave : Nat) : ClassRule Situation .month .workingDay where
  source := src
  enacted := 20071122
  conditions s := s.officer = true
  measure s := ⟨s.experience⟩
  band := { lower := .atLeast ⟨lo⟩, upper := .atMost ⟨hi⟩ }
  outcome := workingDays leave

/-- 'od 3 do 5 godina | 20' -/
def from3to5 : Norm Situation (Qty .workingDay) := (row 36 60 20).toNorm

/-- 'od 5 do 7 godina | 22' -/
def from5to7 : Norm Situation (Qty .workingDay) := (row 60 84 22).toNorm

/-- Two consecutive rows with different leave conflict at the year they share. -/
theorem shared_year {lo mid hi d e : Nat} (h₁ : lo < mid) (h₂ : mid < hi) (hne : d ≠ e) :
    GenuineConflict (row lo mid d).toNorm (row mid hi e).toNorm := by
  refine genuine_of_one_act (s := ⟨true, mid⟩) (t₁ := ⟨true, lo⟩) (t₂ := ⟨true, hi⟩)
    (ClassRule.collide
      (ClassRule.applies_of rfl ⟨Nat.le_of_lt h₁, Nat.le_refl _⟩ (fun _ he => by cases he))
      (ClassRule.applies_of rfl ⟨Nat.le_refl _, Nat.le_of_lt h₂⟩ (fun _ he => by cases he))
      (Qty.ne_of_val_ne hne))
    rfl
    ⟨rfl, Nat.le_refl _, Nat.le_of_lt h₁⟩ (fun h => Nat.not_le_of_lt h₁ h.2.1)
    ⟨rfl, Nat.le_of_lt h₂, Nat.le_refl _⟩ (fun h => Nat.not_le_of_lt h₂ h.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An officer with exactly five years (60 months) of working experience is in the row 'od 3 do 5 godina', 20 working days, and in
the row 'od 5 do 7 godina', 22. The leave has one duration, so no decision under čl. 101 st. 5 follows both rows. Neither row is
narrower than the other and no clause orders them. -/
theorem conflict : GenuineConflict from3to5 from5to7 :=
  shared_year (by decide) (by decide) (by decide)

/-- The other shared years: 3, 7, 10, 12, 15 and 20. -/
theorem other_shared_years :
    GenuineConflict (row 6 36 18).toNorm (row 36 60 20).toNorm ∧
    GenuineConflict (row 60 84 22).toNorm (row 84 120 23).toNorm ∧
    GenuineConflict (row 84 120 23).toNorm (row 120 144 24).toNorm ∧
    GenuineConflict (row 120 144 24).toNorm (row 144 180 25).toNorm ∧
    GenuineConflict (row 144 180 25).toNorm (row 180 240 27).toNorm ∧
    GenuineConflict (row 180 240 27).toNorm (row 240 300 29).toNorm := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> exact shared_year (by decide) (by decide) (by decide)

end BihLaw.Findings.Bih0912CrossCheck
