import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1579 (rejected): the pay coefficients of the federal attorney and the deputies: set by a decision of the Government (Zakon o Federalnom pravobranilaštvu čl. 41 st. 2) vs set by the pay law itself, 7,60 and 7,00 (Zakon o plaćama i naknadama u organima vlasti Federacije BiH čl. 9 st. 1)

Rejected in MH-1086; decided as BIH-1550. Acts: Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu (Službene novine
Federacije BiH 2/95, 12/98, 18/00, 61/06; "ZFP"); Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10, 111/12,
20/17; "pay law", in force 30. 7. 2010).

* ZFP čl. 41 st. 2, added by 61/06 (in force 17. 10. 2006): 'Vlada Federacije odlukom utvrđuje koeficijente za plaće federalnog
  pravobranioca i njegovih zamjenika'.
* Pay law čl. 9 st. 1: 'IX | Federalni pravobranilac | 7,60', 'X | Zamjenici federalnog pravobranioca | 7,00'. čl. 1: 'Ovim zakonom uređuju se
  plaće i naknade … pravobranioca'.

**The collision.** If the Government decides on 8,00 for the federal attorney, the first law has 8,00 applied and the second 7,60 (`collide`).
A decision that repeats the table's figures follows both (`no_collision_if_same`).

**Why it is no defect.** Both are laws of the Federation, and the pay law is the later act. An earlier special law survives a later one only
where the later is general. The pay law deals with this very case: it names the attorney in its subject (čl. 1) and gives the federal attorney
and the deputies rows of their own (čl. 9). So *lex posterior* decides (`settled`), and no later act has written čl. 41 anew. The pay law's list
of provisions that cease to apply (čl. 69) does not name the ZFP; *lex posterior* needs no express repeal, and the list does not say that it is
complete or that other laws' pay provisions stay.

**What the result rests on.** The table is read as a rule for each post it names (`payLaw`). Read as one general rule on all twelve grades
(`payLawWholeTable`), the ZFP would be the strictly narrower rule, specialis and posterior would point opposite ways, and nothing would settle
the pair (`unsettled_if_one_general_rule`). That reading is not adopted: a rule that names the federal attorney is not general towards them.

Coefficients are counted in hundredths.
-/

namespace BihLaw.Findings.Bih1579

/-- Whose coefficient is asked for. -/
inductive Post where
  | federalAttorney
  | deputy
  /-- Another post of the table (grades I to VIII, XI, XII). -/
  | other
  deriving Repr, DecidableEq

structure Case where
  post : Post
  /-- What the Government's decision, or for another post the table, says, in hundredths. -/
  decided : Nat
  deriving Repr

/-- The coefficient by which the pay is worked out, in hundredths. -/
abbrev Coefficient := Nat

/-- ZFP čl. 41 st. 2 (quoted above). Conditions encoded: the federal attorney or a deputy. Compliant: the coefficient the Government decided. -/
def attorneyLaw : Norm Case Coefficient :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu",
        gazette := "Službene novine Federacije BiH 2/95, 12/98, 18/00, 61/06", article := "čl. 41 st. 2" }
    enacted := 20061017
    scope := fun s => s.post = .federalAttorney ∨ s.post = .deputy
    deontic := .duty fun s c => c = s.decided }

/-- The table's figure. The other grades are not written out: no theorem uses them. -/
def tableFigure (s : Case) : Nat :=
  match s.post with
  | .federalAttorney => 760
  | .deputy => 700
  | .other => s.decided

/-- Pay law čl. 9 st. 1, grades IX and X (quoted above). Conditions encoded: the federal attorney or a deputy, both named. -/
def payLaw : Norm Case Coefficient :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 9 st. 1" }
    enacted := 20100730
    scope := fun s => s.post = .federalAttorney ∨ s.post = .deputy
    deontic := .duty fun s c => c = tableFigure s }

/-- The Government has decided on 8,00 for the federal attorney. -/
def witness : Case := { post := .federalAttorney, decided := 800 }

/-- The raw collision: 8,00 against 7,60. -/
theorem collide : Collide attorneyLaw payLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c = 800 := h₁
  have h₂ : c = 760 := h₂
  exact absurd (h₁.symm.trans h₂) (by decide)

/-- A decision that repeats the table follows both. -/
theorem no_collision_if_same (s : Case) (h : s.decided = tableFigure s) : ¬ Collide attorneyLaw payLaw s :=
  fun ⟨_, _, hc⟩ => hc s.decided ⟨rfl, h⟩

theorem acts_ne : payLaw.source.act ≠ attorneyLaw.source.act := by
  show "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine" ≠
    "Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu"
  decide

/-- The later pay law settles the pair: it names the federal attorney and the deputies, so the ZFP is not the special rule against it. -/
theorem settled : Settled payLaw attorneyLaw := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_ne, (by decide : 0 < 20061017), (by decide : 20061017 < 20100730)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20100730 < 20061017)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

/-- The rejection of BIH-1579. -/
theorem not_genuine : ¬ GenuineConflict attorneyLaw payLaw :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr settled) hg

/-- Čl. 9 st. 1 on the reading **not** taken: one general rule on every post of the table. -/
def payLawWholeTable : Norm Case Coefficient :=
  { payLaw with scope := fun _ => True }

/-- On that reading the earlier special law and the later general one leave the pair open. -/
theorem unsettled_if_one_general_rule :
    ¬ Settled attorneyLaw payLawWholeTable ∧ ¬ Settled payLawWholeTable attorneyLaw := by
  refine unsettled_specialis_posterior ⟨rfl, rfl, fun _ _ => trivial, ⟨{ post := .other, decided := 0 }, trivial, ?_⟩⟩
    ⟨rfl, rfl, acts_ne, (by decide : 0 < 20061017), (by decide : 20061017 < 20100730)⟩
  intro h
  rcases h with h | h <;> cases h

end BihLaw.Findings.Bih1579
