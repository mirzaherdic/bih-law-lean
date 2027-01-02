import BihLaw.Defeasible

/-!
# BIH-4216 (rejected): half of a juvenile's pay for work in the correctional home, spent on something other than the canteen

Formalized in MH-3679.

* **Law** (13/10, 61/13, 68/20) čl. 151 st. 1 tač. n: 'право да половином накнаде и награде слободно располаже, а остатак му се ставља на штедњу, с тим да му, изузетно, руководилац установе може одобрити коришћење цијеле накнаде'.
* **House rules** (31/12; read from the prison's site, paragraphs cited by position) čl. 62 st. 2: money brought, received on a visit or by money order, 'као и новац од награде и накнаде за рад депонује се на депозит малољетника'.
  Čl. 64 st. 2: 'Новац који се налази на личном депозиту малољетника може се користити за куповину у продавници – кантини, а по одобрењу руководиоца Установе и за друге сврхе (подмиривање потреба породице, …)'.
  Čl. 72 st. 3: 'Новцем оствареним од накнаде и награде за рад малољетник располаже у складу са Законом.' 'Закон' is this law (čl. 2).

**Why rejected.** Čl. 72 st. 3 is the house rules' own rule on disposing of pay, and it sends to the very rule of the law. Čl. 64 st. 2 is on all money of the deposit, so čl. 72 st. 3 is the narrower rule of the same act
(`pay_rule_settled`). The reference does not empty čl. 64 st. 2, which keeps the money brought, sent or given on a visit (`keeps_cases`). No words say 'osim', so this is an inference; `conflict_without_reference` is the
other reading.
-/

namespace BihLaw.Findings.Bih4216

/-- A juvenile wants to spend money from the deposit on something other than the canteen, such as the needs of the family, and the head has not approved it. -/
structure Spending where
  /-- the money is pay or a reward for work, not money brought, sent or given on a visit -/
  pay : Bool
  /-- within the half of the pay the law leaves to free disposal -/
  freeHalf : Bool

/-- Whether the money is spent so. -/
abbrev Spent := Bool

def lawSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article := "čl. 151 st. 1 tač. n" }

def rulesSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом"
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law (quoted above). Conditions: pay or a reward; within the free half. Allowed: spending it or not. -/
def freeDisposal : Norm Spending Spent :=
  { source := lawSource, scope := fun s => s.pay = true ∧ s.freeHalf = true, deontic := .permission fun _ _ => True }

/-- House rules čl. 64 st. 2 alone (quoted above): without approval, money of the deposit is not spent outside the canteen, whatever its origin. -/
def depositAlone : Norm Spending Spent :=
  { source := rulesSource "čl. 64 st. 2", scope := fun _ => True, deontic := .duty fun _ c => c = false }

/-- House rules čl. 64 st. 2 with čl. 72 st. 3: pay is disposed of 'у складу са Законом'. -/
def deposit : Norm Spending Spent :=
  { depositAlone with exceptions := [{ source := rulesSource "čl. 72 st. 3", holds := fun s => s.pay = true }] }

/-- House rules čl. 72 st. 3 as a norm: pay may be spent as the law lets it, so the free half without approval. -/
def payRule : Norm Spending Spent :=
  { source := rulesSource "čl. 72 st. 3", scope := fun s => s.pay = true
    deontic := .permission fun s c => c = true → s.freeHalf = true }

/-- The rejection: čl. 72 st. 3 takes pay out of čl. 64 st. 2, so nothing collides with the law. -/
theorem not_genuine : ¬ GenuineConflict freeDisposal deposit :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.Mem.head _) h.1.1.1.1

/-- The same by *lex specialis* within the house rules: the rule on pay prevails over the rule on all money of the deposit. -/
theorem pay_rule_settled : Settled payRule depositAlone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { pay := false, freeHalf := false }, trivial, Bool.noConfusion⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- Čl. 64 st. 2 keeps the money that is not pay. -/
theorem keeps_cases (s : Spending) (h : s.pay = false) : deposit.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he hp
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans hp)
  | tail _ h' => cases h'

/-- Control, the reading not taken: without the reference of čl. 72 st. 3 the two would be in genuine conflict. -/
theorem conflict_without_reference : GenuineConflict freeDisposal depositAlone :=
  ⟨{ pay := true, freeHalf := true }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, trivial, Bool.noConfusion⟩, unsettled_of_rank_ne (by decide) id id⟩

end BihLaw.Findings.Bih4216
