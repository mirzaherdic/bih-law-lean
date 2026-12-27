import BihLaw.Defeasible

/-!
# BIH-3291, second formalization (MH-2423)

Written from the claim and the articles, before the first module was opened.

Both laws, čl. 22 st. 4: successive fixed-term contracts with one employer 'na razdoblje dulje od tri godine bez prekida' are deemed a
contract for an indefinite term. Čl. 23 lists what is no interruption: a) to f) by their cause, and g) 'vremenskog razdoblja do 45 dana
između ugovora o radu s istim poslodavcem, osim ako kolektivnim ugovorom nije utvrđeno dulje vremensko razdoblje' (canton), 'do 60 dana'
(Federation). A longer gap without another cause of the list is an interruption (the reading 'do' needs to have any effect). A contract
that stays fixed-term ends 'istekom vremena na koje je zaključen' (čl. 94 tač. g of both).

**Čl. 1 of both laws** ('ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno') is read as reaching special laws and
treaties, not the other general labour law: the federal law writes 'propisom kantona' where it gives way to a canton (čl. 33, 40, 53,
63, 81) and orders the cantons to align their regulations with it (čl. 181); the cantonal law names the federal labour law where it
means it (čl. 160). It is an exception to both norms. If each law yielded to the other the conflict would stand
(`conflict_if_both_yield`).
-/

namespace BihLaw.Findings.Bih3291CrossCheck

/-- Two uninterrupted spans of fixed-term employment with one employer, and the gap between them, looked at when the last term expires. -/
structure Case where
  /-- Months of fixed-term employment without a gap before the gap. -/
  monthsBefore : Nat
  /-- Months of fixed-term employment without a gap after it. -/
  monthsAfter : Nat
  /-- Days between the contracts. -/
  gapDays : Nat
  /-- The gap arose from a cause of čl. 23 tač. a to f (leave, sickness, maternity, reinstatement, the employer's consent, …). -/
  otherCause : Bool
  /-- The gap a collective agreement tolerates; 0 if none does. -/
  agreedGap : Nat
  /-- The time of the last contract has expired. -/
  expired : Bool
  /-- A director, employed until the end of the mandate (čl. 27 st. 3); chapter XI does not apply (čl. 27 st. 4). -/
  director : Bool
  /-- Another law or a treaty regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool

/-- What becomes of the employment on the day the last term expires. -/
inductive Outcome where
  | ends
  | continuesIndefinitely
  deriving DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'. A special law or a treaty regulates
the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- Čl. 27 st. 3 and 4 of both laws. -/
def directorRule (src : Source) : Exception Case := { source := src, holds := fun s => s.director = true }

/-- Čl. 23: the gap is no interruption: another cause of the list, or at most `limit` days, or the longer period of a collective
agreement. -/
def NoInterruption (limit : Nat) (s : Case) : Prop :=
  s.otherCause = true ∨ s.gapDays ≤ limit ∨ s.gapDays ≤ s.agreedGap

/-- Čl. 22 st. 4: more than three years (36 months) of successive fixed-term contracts without interruption. The gap itself is not
counted; counting it would only lengthen the period. -/
def DeemedIndefinite (limit : Nat) (s : Case) : Prop :=
  36 < s.monthsBefore ∨ 36 < s.monthsAfter ∨ (NoInterruption limit s ∧ 36 < s.monthsBefore + s.monthsAfter)

/-- ŽZH čl. 94 tač. g with čl. 22 st. 4 and 23 tač. g. Conditions: the last contract is still a fixed-term one, by the canton's 45 days,
and its time has expired. Then the employment ends. -/
def cantonal : Norm Case Outcome :=
  { source := zzhSrc "čl. 23 tač. g"
    scope := fun s => s.expired = true ∧ ¬ DeemedIndefinite 45 s
    exceptions := [specialLaw (zzhSrc "čl. 1"), directorRule (zzhSrc "čl. 27 st. 3")]
    deontic := .duty fun _ c => c = .ends }

/-- FBiH čl. 22 st. 4 with čl. 23 tač. g. Conditions: the contracts are deemed one for an indefinite term, by the Federation's 60 days; the
time written in the last one has expired. Then the employment goes on. -/
def federal : Norm Case Outcome :=
  { source := fbihSrc "čl. 22 st. 4"
    scope := fun s => s.expired = true ∧ DeemedIndefinite 60 s
    exceptions := [specialLaw (fbihSrc "čl. 1"), directorRule (fbihSrc "čl. 27 st. 3")]
    deontic := .duty fun _ c => c = .continuesIndefinitely }

/-- 24 months, a gap of 50 days without a cause of the list, 18 months; no collective agreement on gaps. -/
def witness : Case :=
  { monthsBefore := 24, monthsAfter := 18, gapDays := 50, otherCause := false, agreedGap := 0, expired := true, director := false,
    specialLaw := false }

theorem collision : Collide cantonal federal witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩
  · simp [cantonal, DeemedIndefinite, NoInterruption, witness]
  · simp [cantonal, specialLaw, directorRule, witness]
  · simp [federal, DeemedIndefinite, NoInterruption, witness]
  · simp [federal, specialLaw, directorRule, witness]
  · intro c ⟨h₁, h₂⟩
    exact Outcome.noConfusion (Eq.trans (Eq.symm h₁) h₂)

/-- A saleswoman in Široki Brijeg works 24 months under fixed-term contracts, is out of work for 50 days, and works 18 more months for
the same employer. When the last term expires, the cantonal law ends the employment (50 days are an interruption, 18 months are under
three years); under the federal law she has worked 42 months without interruption and is employed for an indefinite term. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a gap outside 46 to 60 days makes both laws agree. -/
theorem no_collision_outside_gap (s : Case) (h : s.gapDays ≤ 45 ∨ 60 < s.gapDays) : ¬ Collide cantonal federal s := by
  intro ⟨ha, hb, _⟩
  have h₁ := ha.1.2
  have h₂ := hb.1.2
  apply h₁
  rcases h₂ with h₂ | h₂ | ⟨h₂, h₃⟩
  · exact Or.inl h₂
  · exact Or.inr (Or.inl h₂)
  · refine Or.inr (Or.inr ⟨?_, h₃⟩)
    rcases h₂ with h₂ | h₂ | h₂
    · exact Or.inl h₂
    · exact Or.inr (Or.inl (by omega))
    · exact Or.inr (Or.inr h₂)

/-- Control: if 'drugi zakon' in čl. 1 reached the other labour law in both laws, neither would be settled over the other. -/
theorem conflict_if_both_yield :
    GenuineConflict { cantonal with yields := fun _ => True } { federal with yields := fun _ => True } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

end BihLaw.Findings.Bih3291CrossCheck
