import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2430: annual leave of a Posavski police officer with exactly five years of work experience: raised by 2 working days ('od 3 do 5 godina') vs by 4 ('od 5 do 10 godina') (KU čl. 23 st. 1)

Formalized in MH-1834, on the readings of BIH-0853 (Kanton Sarajevo).

Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske (Narodne novine Županije Posavske 7/25; "KU"):
* čl. 23 st. 1: 'Polazni temelj godišnjeg odmora iz članka 19. ovog Ugovora uposleniku se uvećava, ovisno od dužine radnog iskustva, i to: − od 3 do 5
  godina = 2 radna dana − od 5 do 10 godina = 4 radna dana − od 10 do 15 godina = 5 radnih dana − od 15 do 20 godina = 6 radnih dana − od 20 do 25 godina = 8
  radnih dana − više od 25 godina = 10 radnih dana', then three grounds that do not depend on experience.
* čl. 19 st. 1: at least 20 working days; čl. 23 st. 2: at most 36, which 20 + 4 does not reach.

Readings.
* 'Od x do y' includes both ends. The list supports it for 'do': its last row is 'više od 25', so an officer with exactly 25 years has a row only if 'od 20 do
  25' includes 25. Read as below five years, the rows never meet (`apart_if_exclusive`): the finding's first doubt.
* The rows are alternatives: each says by how much the leave is raised for that experience. They are not added up.
* KU čl. 2 st. 2 applies the most favourable right where one is regulated differently by the 'Zakonom o radu ili drugim propisima …, ugovorom ili drugim
  pojedinačnim aktima'. It names other acts and not 'ovim Ugovorom'; 'ugovor' beside 'drugi pojedinačni akti' is the employment contract, while KU calls
  itself 'Ugovor'. The clause that settled BIH-0392 names its own act ('ovim Zakonom'). If the clause reached two rows of KU, four days would prevail
  (`settled_if_clause_reaches`): the second doubt.
* The law (17/25) čl. 108 st. 2 has the same rows by 'staž osiguranja sa efektivnim trajanjem' and the same shared ends (BIH-0601), so it does not cure the list.

Modelling choices: experience in whole months; the conduct is the increase for experience, in working days.
-/

namespace BihLaw.Findings.Bih2430

open BihLaw BihLaw.Patterns

/-- A police officer whose annual leave is being fixed. -/
structure Officer where
  /-- 'dužina radnog iskustva' -/
  experience : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

/-- A row 'od … do …' of čl. 23 st. 1, both ends included, and its increase. `article` names the row: the provision numbers none. -/
def row (name : String) (lo hi : Nat) (increase : Nat) : ClassRule Officer .month .workingDay :=
  { source := { jurisdiction := .canton "Posavski", rank := .bylaw,
                act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske",
                gazette := "Narodne novine Županije Posavske 7/25", article := "čl. 23 st. 1, " ++ name }
    measure := Officer.experience
    band := { lower := .atLeast (years lo), upper := .atMost (years hi) }
    outcome := workingDays increase }

/-- 'od 3 do 5 godina = 2 radna dana' -/
def threeToFive : ClassRule Officer .month .workingDay := row "od 3 do 5 godina" 3 5 2

/-- 'od 5 do 10 godina = 4 radna dana' -/
def fiveToTen : ClassRule Officer .month .workingDay := row "od 5 do 10 godina" 5 10 4

/-- Exactly five years of work experience. -/
def witness : Officer := { experience := years 5 }

/-- Two rows that share an end and give different increases collide there. -/
theorem collide_at_shared_end (p₁ p₂ : String) {x y z m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z) (hne : m ≠ n) :
    Collide (row p₁ x y m).toNorm (row p₂ y z n).toNorm { experience := years y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨Nat.mul_le_mul_left 12 hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, Nat.mul_le_mul_left 12 hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

/-- An officer has exactly five years of experience when the leave is fixed. Five years are 'od 3 do 5', two days, and 'od 5 do 10', four. One increase is
given for experience. One paragraph, neither row narrower than the other (four years are in the first only, six in the second only), no clause between them. -/
theorem conflict : GenuineConflict threeToFive.toNorm fiveToTen.toNorm :=
  genuine_of_one_act (s := witness) (collide_at_shared_end _ _ (by decide) (by decide) (by decide)) rfl
    (t₁ := { experience := years 4 }) (t₂ := { experience := years 6 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two rows meet at five years only. -/
theorem overlap_only_at_five (s : Officer) (ha : threeToFive.toNorm.scope s) (hb : fiveToTen.toNorm.scope s) : s.experience = years 5 := by
  have h₁ : s.experience.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ s.experience.val := hb.2.1
  rw [Qty.ext_iff']
  show s.experience.val = 12 * 5
  omega

/-- The same at 10, 15 and 20 years. -/
theorem other_shared_ends :
    Collide (row "od 5 do 10 godina" 5 10 4).toNorm (row "od 10 do 15 godina" 10 15 5).toNorm ⟨years 10⟩ ∧
    Collide (row "od 10 do 15 godina" 10 15 5).toNorm (row "od 15 do 20 godina" 15 20 6).toNorm ⟨years 15⟩ ∧
    Collide (row "od 15 do 20 godina" 15 20 6).toNorm (row "od 20 do 25 godina" 20 25 8).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_⟩ <;> exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the first doubt: with 'do 5 godina' read as below five years the rows never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month) ⟨.atLeast (years 5), .atMost (years 10)⟩ :=
  Band.halfOpen_disjoint _ _ _

/-- The first row as it would read if KU čl. 2 st. 2 reached two rows of KU: it gives way to the more favourable one. -/
def threeToFiveYielding : Norm Officer (Qty .workingDay) :=
  { threeToFive.toNorm with yields := fun src => src = fiveToTen.toNorm.source }

/-- Control, the second doubt: on that reading the four days prevail and the pair is settled. -/
theorem settled_if_clause_reaches : Settled fiveToTen.toNorm threeToFiveYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := threeToFiveYielding) (b := fiveToTen.toNorm) (t := { experience := years 4 })
      ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide)) hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, hc, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases hc
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih2430
