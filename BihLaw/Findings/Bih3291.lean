import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3291: a gap of 46 to 60 days between fixed-term contracts: an interruption (ŽZH čl. 23 g) vs none (FBiH čl. 23 g)

Formalized in MH-2301. Acts: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"). Both are the corpus's consolidations, not official ones.

* Čl. 22 st. 4 of both: consecutive fixed-term contracts with one employer 'na razdoblje dulje od tri godine bez prekida' are deemed a
  contract for an indefinite term ('takav ugovor smatrat će se ugovorom o radu na neodređeno vrijeme').
* ŽZH čl. 23 g: no interruption is 'vremenskog razdoblja do 45 dana između ugovora o radu s istim poslodavcem, osim ako kolektivnim
  ugovorom nije utvrđeno dulje vremensko razdoblje'. FBiH čl. 23 g: the same with 'do 60 dana'.
* ŽZH čl. 94 g: the contract ends 'istekom vremena na koje je zaključen ugovor o radu na određeno vrijeme'.

**What collides.** When the last contract expires, the employment has either ended (ŽZH čl. 94 g, from which only čl. 22 st. 4 takes a contract
out) or goes on for an indefinite term (FBiH čl. 22 st. 4). The employer, and the court after it, must treat it as one or the other.

**Reading.** A gap above the number of item g, and covered by no other item, is an interruption. This is a contrario, but without it the number
and the words on a longer period in a collective agreement would have no effect. On the other reading (the cantonal law leaves longer gaps
open) the cantonal čl. 22 st. 4 may reach the case too, and nothing collides (`no_collision_if_gap_left_open`).

**Priority (čl. 1 of both laws).** Each law applies 'ako drugim zakonom ili međunarodnim ugovorom' does not provide otherwise. As decided in
MH-1001 (`BihLaw/Findings/Bih1320.lean`), the clause covers special laws (an exception to both norms here); neither general labour law is a
'drugi zakon' for the other, so neither norm `yields`. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices: two contracts, each within the three years of čl. 22 st. 3; the total in months of contract. Items a to f of čl. 23, alike in
both laws, are one field. A director's fixed term follows čl. 27 st. 3 of both laws and is an exception to both norms.
-/

namespace BihLaw.Findings.Bih3291

/-- Two consecutive fixed-term contracts with one employer, the second of which has expired. -/
structure Case where
  /-- Months of contract, both together. -/
  totalMonths : Nat
  /-- Days between the two contracts. -/
  gapDays : Nat
  /-- The gap is one of items a to f of čl. 23 (leave, sickness, the employer's consent …). -/
  otherGround : Bool
  /-- The period set by a collective agreement, in days (0: none). -/
  agreedDays : Nat
  /-- A director (čl. 27 st. 3 of both). -/
  director : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- How the employment is treated after the last contract expired. -/
inductive Status where
  | ended
  | indefinite
  deriving Repr, DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- Čl. 27 st. 3 of both: a director's fixed-term employment lasts for the term of election or until dismissal. -/
def directorTerm (src : Source) : Exception Case := { source := src, holds := fun s => s.director = true }

/-- Čl. 22 st. 4 with čl. 23, `limit` being the number of item g: over three years of consecutive contracts without an interruption. A gap is
none when items a to f cover it, or when it is within the limit or a longer agreed period. -/
def Uninterrupted (limit : Nat) (s : Case) : Prop :=
  36 < s.totalMonths ∧ (s.otherGround = true ∨ s.gapDays ≤ limit ∨ s.gapDays ≤ s.agreedDays)

/-- ŽZH čl. 94 g (quoted above).

Conditions encoded: a fixed-term contract that expired (the situation type). Exceptions: čl. 22 st. 4 with čl. 23 (45 days), čl. 27 st. 3 and
čl. 1. Compliant: the employment is treated as ended. -/
def cantonalExpiry : Norm Case Status :=
  { source := zzhSrc "čl. 94 tač. g"
    enacted := 20170811
    scope := fun _ => True
    exceptions := [{ source := zzhSrc "čl. 22 st. 4, čl. 23 tač. g", holds := Uninterrupted 45 },
      directorTerm (zzhSrc "čl. 27 st. 3"), specialLaw (zzhSrc "čl. 1")]
    deontic := .duty fun _ c => c = .ended }

/-- FBiH čl. 22 st. 4 with čl. 23 g (quoted above).

Conditions encoded: more than three years, no interruption (60 days). Exceptions: čl. 27 st. 3 and čl. 1. Compliant: the employment is treated
as one for an indefinite term. -/
def federalIndefinite : Norm Case Status :=
  { source := fbihSrc "čl. 22 st. 4"
    scope := Uninterrupted 60
    exceptions := [directorTerm (fbihSrc "čl. 27 st. 3"), specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun _ c => c = .indefinite }

/-- Two contracts of 20 months, 50 days apart; nothing else covers the gap and no collective agreement sets a period. -/
def witness : Case :=
  { totalMonths := 40, gapDays := 50, otherGround := false, agreedDays := 0, director := false, specialLaw := false }

theorem collision : Collide cantonalExpiry federalIndefinite witness := by
  refine ⟨⟨trivial, ?_⟩, ⟨?_, ?_⟩, ?_⟩
  · simp [cantonalExpiry, Uninterrupted, directorTerm, specialLaw, witness]
  · simp [federalIndefinite, Uninterrupted, witness]
  · simp [federalIndefinite, directorTerm, specialLaw, witness]
  · intro c ⟨h₁, h₂⟩
    exact Status.noConfusion (Eq.trans (Eq.symm h₁) h₂)

/-- A worker in Široki Brijeg had two contracts of 20 months with one employer, 50 days apart. Under the cantonal law the gap interrupted them
and the employment ended when the second expired; under the federal law it did not, and the worker is employed for an indefinite term. -/
theorem conflict : GenuineConflict cantonalExpiry federalIndefinite :=
  ⟨witness, collision, unsettled_of_order_ne (by simp [cantonalExpiry, federalIndefinite, zzhSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

/-- Control: a gap of at most 45 days, or one of more than 60 that nothing else covers, is treated alike by both laws. -/
theorem no_collision_outside (s : Case) (h : s.gapDays ≤ 45 ∨ (60 < s.gapDays ∧ s.otherGround = false ∧ s.agreedDays = 0)) :
    ¬ Collide cantonalExpiry federalIndefinite s := by
  intro ⟨⟨_, ha⟩, ⟨⟨hm, hb⟩, _⟩, _⟩
  refine ha _ (List.Mem.head _) ⟨hm, ?_⟩
  rcases h with h | ⟨h₁, h₂, h₃⟩
  · exact Or.inr (Or.inl h)
  · rcases hb with hb | hb | hb
    · rw [h₂] at hb; exact Bool.noConfusion hb
    · exact absurd hb (by omega)
    · exact absurd hb (by omega)

/-- Control: a collective agreement with a period of at least the length of the gap removes the collision. -/
theorem no_collision_if_agreed (s : Case) (h : s.gapDays ≤ s.agreedDays) : ¬ Collide cantonalExpiry federalIndefinite s :=
  fun ⟨⟨_, ha⟩, ⟨⟨hm, _⟩, _⟩, _⟩ => ha _ (List.Mem.head _) ⟨hm, Or.inr (Or.inr h)⟩

/-- The reading not taken: item g does not say what a gap above 45 days is, so the cantonal čl. 22 st. 4 may still take the case out of
čl. 94 g (`open_` : it does whenever the federal one does). Then nothing collides. -/
theorem no_collision_if_gap_left_open (e : Exception Case) (open_ : ∀ s, Uninterrupted 60 s → e.holds s) (s : Case) :
    ¬ Collide { cantonalExpiry with exceptions := e :: cantonalExpiry.exceptions } federalIndefinite s :=
  fun ⟨⟨_, ha⟩, ⟨hb, _⟩, _⟩ => ha e (List.Mem.head _) (open_ s hb)

end BihLaw.Findings.Bih3291
