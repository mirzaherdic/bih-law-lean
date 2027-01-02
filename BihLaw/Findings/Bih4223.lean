import BihLaw.Patterns.Numeric

/-!
# BIH-4223 (rejected): monthly pay of a prisoner graded excellent or very good: PRO in the formula is the increase of čl. 49 (RS house rules for prison sentences 58/20 čl. 49, 51)

Decided in MH-3680. Text: the house rules as the prison in Banja Luka reprints them; the gazette page was not read, so a slip of the reprint in the formula cannot be excluded.

* Čl. 49: 'накнада затвореницима утврђује се процентом увећања основице за обрачун према оцјени рада …: 1) … одличан (5) 10%, 2) … врлодобар (4) 5%.'
* Čl. 51: 'МН = О/ФС • ЕР • К • ПРО … ПРО – проценат по основу радне оцјене према члану 49. овог правилника.'

Why nothing collides. The formula does not define PRO itself: it takes it 'према члану 49', and čl. 49 gives no bare percentage but a 'проценат увећања основице'. Applied as čl. 49 says, the factor is 110% or 105%, and 100% for a grade without an increase. The
literal product gives a result the act excludes elsewhere: a prisoner graded good would get nothing (`literal_formula_pays_nothing`), though čl. 44 st. 1 gives every prisoner who works in the economic unit a right to pay. An inference from the reference and
these articles: the formula should say so, and that is a matter of drafting.

The literal product is the control. If it is the rule for every grade, čl. 49 is strictly narrower and prevails (`settled_if_literal_for_all`): the increase is applied again. Only if the formula speaks of the grades of čl. 49 alone would the conflict be
genuine (`conflict_if_literal_for_graded`).
-/

namespace BihLaw.Findings.Bih4223

open BihLaw BihLaw.Patterns

/-- A prisoner's month of work. -/
structure Month where
  /-- the base (čl. 45), in fening -/
  base : Nat
  /-- hours of effective work (čl. 50) -/
  hours : Nat
  /-- the coefficient of čl. 48, in hundredths -/
  coefficient : Nat
  /-- the grade for work, 1 to 5 -/
  grade : Nat
  deriving Repr

/-- The pay, multiplied by the month's hours (FS) and by 10 000, so that nothing is divided. -/
abbrev Pay := Nat

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

/-- The increase of čl. 49 in percent; no increase for other grades. -/
def increase (grade : Nat) : Nat := if grade = 5 then 10 else if grade = 4 then 5 else 0

def product (m : Month) (percent : Nat) : Pay := m.base * m.hours * m.coefficient * percent

/-- Čl. 49: for the grades excellent and very good the base is increased. -/
def increased : Norm Month Pay :=
  { source := src "čl. 49"
    scope := fun m => m.grade = 5 ∨ m.grade = 4
    deontic := .duty fun m c => c = product m (100 + increase m.grade) }

/-- Čl. 51 with PRO 'према члану 49': the percentage after the increase. Every prisoner who is paid. -/
def formula : Norm Month Pay :=
  { source := src "čl. 51"
    scope := fun _ => True
    deontic := .duty fun m c => c = product m (100 + increase m.grade) }

/-- The finding fails: the two articles give the same pay. -/
theorem not_genuine : ¬ GenuineConflict increased formula :=
  not_genuine_of_no_clash fun _ h => h _ ⟨rfl, rfl⟩

/-! ## Controls: the literal product -/

/-- Čl. 51 with PRO as the bare number of čl. 49. -/
def literal : Norm Month Pay :=
  { formula with deontic := .duty fun m c => c = product m (increase m.grade) }

/-- The literal product pays nothing for a grade below very good. -/
theorem literal_formula_pays_nothing (m : Month) (h₅ : m.grade ≠ 5) (h₄ : m.grade ≠ 4) : product m (increase m.grade) = 0 := by
  simp [product, increase, h₅, h₄]

/-- As a rule for every grade it gives way to čl. 49, the narrower article of the same act. -/
theorem settled_if_literal_for_all : Settled increased literal :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { base := 20000, hours := 160, coefficient := 100, grade := 3 }, trivial, (by decide : ¬ (3 = 5 ∨ 3 = 4))⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The literal product for the grades of čl. 49 only. -/
def literalGraded : Norm Month Pay := { literal with scope := increased.scope }

/-- Then the two would collide: base 200 KM, full hours, coefficient 1, excellent: 220 KM against 20 KM. -/
theorem conflict_if_literal_for_graded : GenuineConflict increased literalGraded :=
  genuine_of_one_act_same_scope (s := { base := 20000, hours := 160, coefficient := 100, grade := 5 })
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩ rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4223
