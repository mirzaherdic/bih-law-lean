import BihLaw.Findings.Bih3591

/-!
# BIH-3596 (rejected): pension contribution where the insurance period counts with increased duration: 18,5% (RS Zakon o doprinosima čl. 22 st. 1 tač. 1) vs an increased rate (Zakon o penzijskom i invalidskom osiguranju čl. 155)

Decided in MH-2441. Source of the first law: `BihLaw/Findings/Bih3591.lean`.

Zakon o penzijskom i invalidskom osiguranju ("ZPIO"):
* čl. 154: 'Doprinosi, obveznici doprinosa, uplatioci doprinosa, osnovice i stope doprinosa, … uređuju se posebnim zakonom.'
* čl. 155: 'Stopa doprinosa za osiguranika kome se staž osiguranja računa sa uvećanim trajanjem uvećava se srazmjerno stepenu uvećanja staža.'
* čl. 30 st. 1: increased duration counts for work 'za koje je, **pored doprinosa za staž osiguranja sa efektivnim trajanjem, plaćen doprinos srazmjerno stepenu uvećanja staža**'; čl. 32
  st. 2 the same: 'plaćen **i** doprinos srazmjerno stepenu uvećanja staža'. Čl. 30 st. 2: the degree is at most 50%.
Zakon o doprinosima čl. 22 st. 1 tač. 1: the rate 'za penzijsko i invalidsko osiguranje iznosi 18,5%'.

**Two contributions.** ZPIO čl. 30 and 32 speak of one for the time worked and, beside it, one in proportion to the increase. Čl. 22 gives the rate of the first, and says nothing of increased duration
anywhere. Čl. 155 names no rate; it takes the one the special law of čl. 154 lays down and says how much is added to it. So it builds on čl. 22 and does not replace it: an employer who pays 18,5% and
beside it 18,5% times the degree meets both. The increased rate of čl. 155 is their sum (`sum_is_increased_rate`; for twelve months counted as fifteen, 23,125%).
An inference from čl. 30 and 32: `conflict_if_single_rate` is the reading not taken, one rate that cannot be both, where the special rule is the earlier one.
-/

namespace BihLaw.Findings.Bih3596

open BihLaw BihLaw.Findings.Bih3591

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article := article }

/-- An employee whose pension contribution has the rate of čl. 22 st. 1; the persons of st. 2 (čl. 7, farmers) are left out for both norms alike. `degree`: how much the insurance period is
increased, in percent; 0 for a period that counts as it is. -/
structure Insured where
  degree : Nat
  deriving Repr

/-- What the employer pays for pension insurance. Rates in thousandths of a percentage point (18,5% = 18500). -/
structure Paid where
  /-- 'doprinos za staž osiguranja sa efektivnim trajanjem' -/
  effective : Nat
  /-- 'doprinos srazmjerno stepenu uvećanja staža' -/
  additional : Nat

/-- Čl. 22 st. 1 tač. 1 (in force 1. 1. 2018, čl. 33). -/
def cl22 : Norm Insured Paid :=
  { source := zd "čl. 22 st. 1 tač. 1", enacted := 20180101, scope := fun _ => True, deontic := .duty fun _ p => p.effective = 18500 }

/-- ZPIO čl. 155 with čl. 30 st. 1, 32 st. 2 (134/11, in force 1. 1. 2012). Conditions: the period counts with increased duration. The addition is to the ordinary rate as the degree to 100. -/
def cl155 : Norm Insured Paid :=
  { source := zpio "čl. 155", enacted := 20120101, scope := fun i => 0 < i.degree
    deontic := .duty fun i p => 100 * p.additional = p.effective * i.degree }

/-- Both can always be paid: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict cl22 cl155 := by
  rintro ⟨i, hc, _⟩
  refine hc.2.2 ⟨18500, 185 * i.degree⟩ ⟨rfl, ?_⟩
  show 100 * (185 * i.degree) = 18500 * i.degree
  omega

/-- Paying both is paying the increased rate. -/
theorem sum_is_increased_rate (i : Insured) (p : Paid) (h : p.effective = 18500) (h' : 100 * p.additional = p.effective * i.degree) :
    100 * (p.effective + p.additional) = 18500 * (100 + i.degree) := by
  rw [h] at h' ⊢
  omega

/-- The two articles read as fixing one rate. -/
def cl22Single : Norm Insured Nat := { source := cl22.source, enacted := cl22.enacted, scope := cl22.scope, deontic := .duty fun _ r => r = 18500 }
def cl155Single : Norm Insured Nat :=
  { source := cl155.source, enacted := cl155.enacted, scope := cl155.scope, deontic := .duty fun i r => 100 * r = 18500 * (100 + i.degree) }

/-- Control, the reading not taken: one rate cannot be both, and the special rule is the earlier one. -/
theorem conflict_if_single_rate : GenuineConflict cl155Single cl22Single := by
  refine ⟨⟨25⟩, ⟨Norm.applies_of_no_exceptions rfl (by decide : 0 < 25), Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun _ _ => trivial, ⟨0⟩, trivial, (by decide : ¬ 0 < 0)⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  intro r ⟨h, h'⟩
  have h1 : 100 * r = 18500 * (100 + 25) := h
  have h2 : r = 18500 := h'
  omega

end BihLaw.Findings.Bih3596
