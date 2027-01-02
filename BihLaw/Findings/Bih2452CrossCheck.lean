import BihLaw.Defeasible

/-!
# BIH-2452, cross-check (MH-2274)

Second formalization, written without reading `BihLaw.Findings.Bih2452` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2274 and the texts in `corpus/`.

**The texts.** Agreement čl. 22 st. 1: the basis of the annual leave of a police officer (at least 20 working days, čl. 16) "uvećava se
prema sljedećim osnovama i mjerilima: … e) radni staž od 3 do 5 godina - dva radna dana f) radni staž od 5 do 7 godina - četiri radna dana
… k) radni staž od 20 do 25 godina - jedanaest radnih dana l) radni staž preko 25 godina - dvanaest radnih dana". St. 2: the basis is
raised "za zbir svih dodatnih dana utvrđenih u tačkama od a) do o) stava (1)", to at most 36 working days.

**Reading.**
* 'Do' includes its end. Item l) begins 'preko 25 godina': if 'od 20 do 25' stopped short of 25, an officer with exactly 25 years would
  have no band. 'Od' includes its beginning in the same way. The reading without the end is the control `no_conflict_if_end_excluded`.
* The bands e) to l) are steps of one ground, the length of service, so one band is the officer's. The sum of st. 2 joins the different
  grounds (education, service, disability, children). If the two bands were added, six days would be due at exactly five years and only
  four a day later; that reading is the control `no_conflict_if_added`.
* The maximum of 36 days does not matter here: with secondary education the officer has 20 + 2 + 2 or 20 + 2 + 4 days.
* Čl. 3 st. 2 (the most favourable right) speaks of a right regulated differently by 'drugim propisima i drugim aktima', not within the
  agreement; and the police law čl. 112 st. 2 tač. e, f has the same two bands.

**Conduct.** The working days added for the length of service.

-/

namespace BihLaw.Findings.Bih2452CrossCheck

open BihLaw

/-- The collective agreement of the ministry and the police of Bosansko-podrinjski kanton Goražde. It is to be 'u skladu sa zakonom i
drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so it stands below a law: rank `bylaw`, the lowest the schema has. In force from
4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days longer (čl. 71, 73). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

structure Situation where
  /-- a police officer of the canton entitled to a whole annual leave (čl. 16, 18, 22) -/
  officer : Bool
  /-- the leave is for a time in which the agreement is applied (čl. 71, 73) -/
  agreementApplied : Bool
  /-- length of service: whole years … -/
  years : Nat
  /-- … and the days beyond them -/
  days : Nat
  deriving DecidableEq, Repr

/-- At least `n` years of service. -/
def atLeast (s : Situation) (n : Nat) : Prop := n ≤ s.years

/-- At most `n` years of service, the end included. -/
def atMost (s : Situation) (n : Nat) : Prop := s.years < n ∨ (s.years = n ∧ s.days = 0)

/-- Less than `n` years. -/
def below (s : Situation) (n : Nat) : Prop := s.years < n

def covered (s : Situation) : Prop := s.officer = true ∧ s.agreementApplied = true

/-- Tač. e: from 3 to 5 years, two days. -/
def bandE : Norm Situation Nat where
  source := kuSource "čl. 22 st. 1 tač. e"
  scope s := covered s ∧ atLeast s 3 ∧ atMost s 5
  deontic := .duty fun _ c => c = 2

/-- Tač. f: from 5 to 7 years, four days. -/
def bandF : Norm Situation Nat where
  source := kuSource "čl. 22 st. 1 tač. f"
  scope s := covered s ∧ atLeast s 5 ∧ atMost s 7
  deontic := .duty fun _ c => c = 4

/-- An officer with exactly five years of service: two days by tač. e, four by tač. f. The bands cross (four years fall under e only, six
under f only), and both stand in one act. -/
theorem conflict : GenuineConflict bandE bandF := by
  refine ⟨⟨true, true, 5, 0⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by simp [atLeast], Or.inr ⟨rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by simp [atLeast], Or.inl (by decide)⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, 4, 0⟩) ⟨⟨rfl, rfl⟩, by simp [atLeast], Or.inl (by decide)⟩
        (fun h => absurd h.2.1 (by simp [atLeast])))
      (not_moreSpecific_of (t := ⟨true, true, 6, 0⟩) ⟨⟨rfl, rfl⟩, by simp [atLeast], Or.inl (by decide)⟩
        (fun h => absurd h.2.2 (by simp [atMost])))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro c h
  have h₁ : c = 2 := h.1
  have h₂ : c = 4 := h.2
  omega

/-- Control: 'do 5' without the end. -/
def bandEOpen : Norm Situation Nat := { bandE with scope := fun s => covered s ∧ atLeast s 3 ∧ below s 5 }

theorem no_conflict_if_end_excluded : ¬ GenuineConflict bandEOpen bandF := by
  intro ⟨s, ⟨⟨ha, _⟩, ⟨hb, _⟩, _⟩, _⟩
  have h₁ : s.years < 5 := ha.2.2
  have h₂ : 5 ≤ s.years := hb.2.1
  omega

/-- Why the end is included: with 'do 25' read without it, exactly 25 years are in neither tač. k nor tač. l. -/
theorem gap_if_end_excluded (s : Situation) (hy : s.years = 25) (hd : s.days = 0) :
    ¬ (atLeast s 20 ∧ below s 25) ∧ ¬ (¬ atMost s 25) :=
  ⟨fun h => by have := h.2; unfold below at this; omega, fun h => h (Or.inr ⟨hy, hd⟩)⟩

/-- Control: both bands read as shares of the sum of st. 2, each asking only that its days be among those added. -/
def asShare (n : Norm Situation Nat) (d : Nat) : Norm Situation Nat := { n with deontic := .duty fun _ c => d ≤ c }

theorem no_conflict_if_added : ¬ GenuineConflict (asShare bandE 2) (asShare bandF 4) := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h 6 ⟨show 2 ≤ 6 by decide, show 4 ≤ 6 by decide⟩

end BihLaw.Findings.Bih2452CrossCheck
