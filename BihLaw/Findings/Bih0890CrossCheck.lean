import BihLaw.Patterns.Numeric

/-!
# BIH-0890, blind cross-check (MH-1163)

Annual leave of a police officer of Kanton 10 with exactly four years of service: two rows of the table in čl. 101
st. 2 of the Zakon o policijskim službenicima fix 22 and 24 working days. Written from the claim and the articles in
`corpus/` before the first formalization was opened.

The result rests on reading 'do' in the table as including its figure (`conflict`); if 'do' excluded it, the same
two rows would never meet (`no_conflict_if_do_excludes`). The table itself points to the first reading: its last row
is 'preko 25 godina', so an officer with exactly 25 years has a row only if 'od 23 do 25 godina' includes 25.
-/

namespace BihLaw.Findings.Bih0890CrossCheck

open BihLaw BihLaw.Patterns

/-- An officer whose leave for a year is set. Service is counted in full months and the days beyond the last full
month, because the table's first row starts at six months. -/
structure Officer where
  /-- čl. 2 st. 1, 2: a police officer employed in the Uprava policije of the canton's Ministry of the Interior -/
  policeOfficer : Bool
  /-- 'Godine radnog staža', the full months -/
  months : Nat
  /-- the days beyond the last full month -/
  days : Nat

/-- 'od lo do hi': `lo` included, and `hi` included (exactly `hi` months, not a day more). -/
def InRow (lo hi : Nat) (o : Officer) : Prop :=
  lo ≤ o.months ∧ (o.months < hi ∨ (o.months = hi ∧ o.days = 0))

/-- The other reading of 'do': the row ends before `hi`. -/
def InRowBefore (lo hi : Nat) (o : Officer) : Prop := lo ≤ o.months ∧ o.months < hi

def source (row : String) : Source where
  jurisdiction := .canton "10"
  rank := .law
  act := "Zakon o policijskim službenicima Kantona 10"
  gazette := "Narodne novine Hercegbosanske županije 11/23"
  article := "čl. 101 st. 2, " ++ row

/-- A row of the table. Čl. 101 st. 2: 'Godišnji odmor na koji policijski službenici imaju pravo određen je kako
slijedi u tabeli: Godine radnog staža | Radni dani …'. The table sets ('određen je') the number of working days, so
a row leaves one lawful number. The only conditions are being a police officer (čl. 2) and the length of service.

Read for a way out, and none found: st. 1 gives the frame ('najmanje 20, a najviše 36 dana … ovisno od dužine radnog
staža'), and 22 and 24 are both inside it; st. 3 says which days count; st. 5 has the length set before the end of
the current year, without a rule for a shared year. Čl. 97 applies the labour laws only 'ukoliko nije drukčije
određeno ovim Zakonom', and their most-favourable-right rule (Zakon o radu HBŽ čl. 19 st. 3, FBiH čl. 19 st. 3)
compares 'ovaj zakon', a collective agreement, a work rulebook and a contract, not two rows of another law.

`within` is the reading of 'od … do …'. -/
def row (within : Nat → Nat → Officer → Prop) (name : String) (lo hi leave : Nat) :
    Norm Officer (Qty .workingDay) where
  source := source name
  enacted := 20231230
  scope := fun o => o.policeOfficer = true ∧ within lo hi o
  deontic := exactly fun _ => workingDays leave

/-- 'od 2 do 4 godine | 22' -/
def row2to4 : Norm Officer (Qty .workingDay) := row InRow "od 2 do 4 godine" 24 48 22

/-- 'od 4 do 6 godina | 24' -/
def row4to6 : Norm Officer (Qty .workingDay) := row InRow "od 4 do 6 godina" 48 72 24

/-- Two successive rows that fix different numbers conflict at the length of service `x` they share. -/
theorem shared_end (n m : String) (lo x hi d e : Nat) (h₁ : lo < x) (h₂ : x < hi) (hne : d ≠ e) :
    GenuineConflict (row InRow n lo x d) (row InRow m x hi e) := by
  refine genuine_of_one_act (s := ⟨true, x, 0⟩) (t₁ := ⟨true, lo, 0⟩) (t₂ := ⟨true, x, 1⟩)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_lt h₁, Or.inr ⟨rfl, rfl⟩⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _, Or.inl h₂⟩,
      clash_exactly (ne_of_val hne)⟩
    rfl ⟨rfl, Nat.le_refl _, Or.inl h₁⟩ ?_ ⟨rfl, Nat.le_refl _, Or.inl h₂⟩ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    exact Nat.not_le_of_lt h₁ h.2.1
  · intro h
    rcases h.2.2 with h | h
    · exact Nat.lt_irrefl _ h
    · exact Nat.one_ne_zero h.2
where
  ne_of_val {d e : Nat} (h : d ≠ e) : workingDays d ≠ workingDays e :=
    fun he => h (congrArg Qty.val he)

/-- **BIH-0890.** Witness: a police officer with exactly four years of service (48 months, no day more). 'od 2 do 4
godine' gives 22 working days and 'od 4 do 6 godina' 24; no number is both. The rows stand in one act and neither is
narrower: two years fall only under the first, four years and a day only under the second. -/
theorem conflict : GenuineConflict row2to4 row4to6 :=
  shared_end _ _ 24 48 72 22 24 (by decide) (by decide) (by decide)

/-- The same at 2, 6, 8, 10, 12, 15, 18, 20 and 23 years. -/
theorem other_shared_years :
    GenuineConflict (row InRow "od 6 mjeseci do 2 godine" 6 24 20) row2to4 ∧
    GenuineConflict row4to6 (row InRow "od 6 do 8 godina" 72 96 25) ∧
    GenuineConflict (row InRow "od 6 do 8 godina" 72 96 25) (row InRow "od 8 do 10 godina" 96 120 26) ∧
    GenuineConflict (row InRow "od 8 do 10 godina" 96 120 26) (row InRow "od 10 do 12 godina" 120 144 27) ∧
    GenuineConflict (row InRow "od 10 do 12 godina" 120 144 27) (row InRow "od 12 do 15 godina" 144 180 28) ∧
    GenuineConflict (row InRow "od 12 do 15 godina" 144 180 28) (row InRow "od 15 do 18 godina" 180 216 29) ∧
    GenuineConflict (row InRow "od 15 do 18 godina" 180 216 29) (row InRow "od 18 do 20 godina" 216 240 30) ∧
    GenuineConflict (row InRow "od 18 do 20 godina" 216 240 30) (row InRow "od 20 do 23 godina" 240 276 32) ∧
    GenuineConflict (row InRow "od 20 do 23 godina" 240 276 32) (row InRow "od 23 do 25 godina" 276 300 34) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact shared_end _ _ _ _ _ _ _ (by decide) (by decide) (by decide)

/-- If 'do' excluded its figure, the two rows would never govern one officer. -/
theorem no_conflict_if_do_excludes :
    ¬ GenuineConflict (row InRowBefore "od 2 do 4 godine" 24 48 22) (row InRowBefore "od 4 do 6 godina" 48 72 24) :=
  not_genuine_of_no_collide fun _ h => Nat.not_lt_of_le h.2.1.1.2.1 h.1.1.2.2

/-- But then exactly 25 years would fall in no row: not in 'od 23 do 25 godina', nor in 'preko 25 godina', which is
more than 300 months. The table would leave that officer without a number, though st. 1 gives every officer leave. -/
theorem exactly_25_without_row_if_do_excludes :
    ¬ InRowBefore 276 300 ⟨true, 300, 0⟩ ∧ InRow 276 300 ⟨true, 300, 0⟩ :=
  ⟨fun h => Nat.lt_irrefl _ h.2, by decide, Or.inr ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih0890CrossCheck
