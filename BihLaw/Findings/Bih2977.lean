import BihLaw.Patterns.Numeric

/-!
# BIH-2977 (rejected): first day of the pension of a holder of a war honour: the month after the claim (FBiH honours law čl. 16) vs the day after the insurance ended (FBiH pension law čl. 106 st. 1)

Decided in MH-3083. Both laws are consolidated by the project; the honours law's paragraphs are cited by position.

* Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja … čl. 16: 'Prava prema ovom Zakonu pripadaju od prvog dana narednog mjeseca po podnošenju zahtjeva …' (70/05, in force 23. 12. 2005, never amended).
* The same law, čl. 13 st. 1 (29/22, 6/26): the holder 'stiče pravo na starosnu penziju … pod uslovima i na način propisan Zakonom o penzijskom i invalidskom osiguranju'.
* Zakon o penzijskom i invalidskom osiguranju čl. 106 st. 1 (13/18, in force 1. 3. 2018): 'Pravo na starosnu penziju osiguranik stiče od prvog narednog dana nakon prestanka osiguranja, pod uslovom da je zahtjev … podnesen u roku od
  tri mjeseca od dana prestanka osiguranja.'

**The honours law itself sends the gaining of this pension to the pension law** (`not_genuine`). Čl. 13 says that the right is gained under the conditions and in the manner of that law; čl. 106, 'Momenat ostvarivanja prava na starosnu
penziju', says from when it is gained, and under which condition. So čl. 13 is an exception of čl. 16, which keeps the supplement of čl. 5 and 6 (`supplement_keeps_rule`). This is an inference: čl. 13 has no words such as 'izuzetno od člana 16'.

**Controls, the readings not taken.**
* Without the reference, and with čl. 16 compared for this pension only, it is special and earlier and the conflict is genuine (`genuine_without_reference`).
* Without the reference, but with čl. 16 compared as written (every right of the law), the conditions cross and the pension law of 2018 prevails (`settled_compared_whole`).

Days are numbered within one year.
-/

namespace BihLaw.Findings.Bih2977

open BihLaw BihLaw.Patterns

inductive Benefit where
  /-- old-age pension of a holder of a war honour (honours law čl. 3 st. 1 item 15, čl. 13) -/
  | honourPension
  /-- old-age pension of any other insured person -/
  | otherPension
  /-- the monthly supplement (honours law čl. 5, 6) -/
  | supplement
  deriving DecidableEq, Repr

/-- A claim for a benefit whose own conditions are met. -/
structure Claim where
  benefit : Benefit
  /-- the day the insurance ended (pensions) -/
  insuranceEnd : Nat
  /-- the day of the claim -/
  claimed : Nat
  /-- the last day of the three months after the insurance ended -/
  threeMonths : Nat
  /-- the first day of the month after the claim -/
  nextMonth : Nat
  deriving Repr

def honoursSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article }

def pensionSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju"
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article := "čl. 106 st. 1" }

/-- Honours law čl. 13 st. 1: this pension is gained 'pod uslovima i na način propisan Zakonom o penzijskom i invalidskom osiguranju'. -/
def reference : Exception Claim :=
  { source := honoursSrc "čl. 13 st. 1", holds := fun s => s.benefit = .honourPension }

/-- Honours law čl. 16, without the reference. Condition encoded: a right under this law ('Prava prema ovom Zakonu'). Compliant: the right runs from the first day of the month after the claim. -/
def honours16Alone : Norm Claim Nat :=
  { source := honoursSrc "čl. 16", enacted := 20051223
    scope := fun s => s.benefit = .honourPension ∨ s.benefit = .supplement
    deontic := .duty fun s c => c = s.nextMonth }

/-- Honours law čl. 16 with the exception of čl. 13 st. 1. -/
def honours16 : Norm Claim Nat := { honours16Alone with exceptions := [reference] }

/-- Pension law čl. 106 st. 1. Conditions encoded: an old-age pension; the claim made within three months of the end of the insurance. Compliant: the right runs from the day after the insurance ended. -/
def pension106 : Norm Claim Nat :=
  { source := pensionSrc, enacted := 20180301
    scope := fun s => (s.benefit = .honourPension ∨ s.benefit = .otherPension) ∧ s.claimed ≤ s.threeMonths
    deontic := .duty fun s c => c = s.insuranceEnd + 1 }

/-- **BIH-2977 is no genuine conflict**: the only benefit both articles reach is the pension that čl. 13 st. 1 sends to the pension law. -/
theorem not_genuine : ¬ GenuineConflict honours16 pension106 := by
  intro ⟨s, h⟩
  have hp : s.benefit = .honourPension := by
    rcases h.1.1.1 with h1 | h1
    · exact h1
    · rcases h.1.2.1.1.1 with h2 | h2
      · exact h2
      · exact Benefit.noConfusion (h1.symm.trans h2)
  exact not_genuine_of_defeated (Or.inl ⟨reference, List.mem_singleton.2 rfl, hp⟩) h

/-- Control: the exception does not empty čl. 16, which still governs the supplement. -/
theorem supplement_keeps_rule (s : Claim) (h : s.benefit = .supplement) : honours16.applies s := by
  refine ⟨Or.inr h, fun e he hs => ?_⟩
  rw [List.mem_singleton.1 he] at hs
  exact Benefit.noConfusion (h.symm.trans hs)

/-- Insurance ended on 10 March (day 69), claim on 1 April (91), three months until 10 June (161); the next month begins on 1 May (121). -/
def witness : Claim := { benefit := .honourPension, insuranceEnd := 69, claimed := 91, threeMonths := 161, nextMonth := 121 }

/-- Another person's pension, claimed in time. -/
def ordinary : Claim := { witness with benefit := .otherPension }

/-- A claim for the supplement. -/
def supplementClaim : Claim := { witness with benefit := .supplement }

theorem posterior : PrevailsBy .posterior pension106 honours16Alone := ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem collide_without_reference : Collide honours16Alone pension106 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, ?_⟩
  intro c ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

/-- Čl. 16 for the pension only. The time of the claim is put in both norms alike: čl. 106 st. 2 has its own rule for later claims. -/
def honours16Pension : Norm Claim Nat :=
  { honours16Alone with scope := fun s => s.benefit = .honourPension ∧ s.claimed ≤ s.threeMonths }

/-- Control, the reading not taken: no reference, and čl. 16 compared for this pension only. The earlier rule is special, the later one general. -/
theorem genuine_without_reference : GenuineConflict honours16Pension pension106 := by
  have hs : PrevailsBy .specialis honours16Pension pension106 :=
    ⟨rfl, rfl, fun _ h => ⟨Or.inl h.1, h.2⟩, ordinary, ⟨Or.inr rfl, by decide⟩, fun h => Benefit.noConfusion h.1⟩
  have hu := unsettled_specialis_posterior hs (show PrevailsBy .posterior pension106 honours16Pension from posterior)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, collide_without_reference.2.1, collide_without_reference.2.2⟩, hu.1, hu.2⟩

/-- Control: no reference, but čl. 16 compared as written. The conditions cross and the later pension law prevails. -/
theorem settled_compared_whole : Settled pension106 honours16Alone := by
  refine ⟨⟨.posterior, rfl, posterior⟩, fun β h => ?_⟩
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := honours16Alone) (b := pension106) (t := supplementClaim) (Or.inr rfl)
      (fun h => h.1.elim (fun h => Benefit.noConfusion h) (fun h => Benefit.noConfusion h)) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

end BihLaw.Findings.Bih2977
