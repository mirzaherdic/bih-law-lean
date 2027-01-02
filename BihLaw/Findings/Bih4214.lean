import BihLaw.Defeasible

/-!
# BIH-4214 (rejected): a parcel sent to a juvenile in the correctional home by a friend, or one more than usual

Formalized in MH-3679.

* **Law** (13/10, 61/13, 68/20) čl. 151 st. 1 tač. ž: 'неограничен пријем пакета чија се тежина и допуштена садржина одређују актом о кућном реду'.
* **House rules** (31/12; read from the prison's site, paragraphs cited by position) čl. 58 st. 1: 'Малољетници имају право на пријем пакетних пошиљки од чланова уже породице путем поште, као и приликом посјете.'
  Čl. 103 st. 1 tač. d, among the benefits the head may grant (čl. 102 st. 1): 'чешће примање посјета и пакета'. Čl. 48 st. 1: 'Малољетници могу примати посјете и пошиљке.'
  Čl. 59 st. 3: 'Пошиљке се уз потпис пријема уручују истог дана када стигну у Установу.'

**Why rejected.** No provision of the house rules has a parcel sent back. Čl. 58 st. 1 gives a right for the family's parcels and is silent on others, which čl. 48 and 59 cover without naming a sender. 'Češće' needs an ordinary number to
go beyond; the house rules set none for parcels (`ordinaryNumber`), while for visits they do (one a week, čl. 51 st. 1), and there the benefit keeps its effect. Both steps are inferences; the other readings are the controls
`conflict_if_family_only` and `conflict_if_ordinary_number`.
-/

namespace BihLaw.Findings.Bih4214

/-- A parcel for a juvenile in the home, of a weight and with contents the house rules allow (čl. 58 st. 2); both the law and the house rules leave the others out. -/
structure Parcel where
  fromCloseFamily : Bool
  /-- parcels the juvenile has received before it in the same period -/
  earlier : Nat

/-- Whether the home hands the parcel over. -/
abbrev HandedOver := Bool

def lawSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article := "čl. 151 st. 1 tač. ž" }

def rulesSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом"
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law (quoted above): every parcel of allowed weight and contents, whoever sends it and however many came before. -/
def unlimited : Norm Parcel HandedOver :=
  { source := lawSource, scope := fun _ => True, deontic := .duty fun _ c => c = true }

/-- House rules čl. 58 st. 1: the right to the family's parcels. Condition: the sender is of the close family. -/
def familyRight : Norm Parcel HandedOver :=
  { source := rulesSource "čl. 58 st. 1", scope := fun s => s.fromCloseFamily = true, deontic := .duty fun _ c => c = true }

/-- House rules čl. 59 st. 3: shipments are handed over on the day they arrive. No condition on the sender. -/
def handOver : Norm Parcel HandedOver :=
  { source := rulesSource "čl. 59 st. 3", scope := fun _ => True, deontic := .duty fun _ c => c = true }

/-- House rules čl. 103 st. 1 tač. d with čl. 102 st. 1: a parcel 'more often' than the ordinary number is a benefit, which the head may leave ungranted. Condition: the ordinary number has been used up. -/
def benefit (ordinary : Option Nat) : Norm Parcel HandedOver :=
  { source := rulesSource "čl. 102 st. 1, čl. 103 st. 1"
    scope := fun s => ∃ n, ordinary = some n ∧ n ≤ s.earlier
    deontic := .permission fun _ c => c = false }

/-- The ordinary number of parcels in the house rules: none is set. -/
def ordinaryNumber : Option Nat := none

/-- The right to the family's parcels meets the law: handing the parcel over honours both. -/
theorem not_genuine_right : ¬ GenuineConflict unlimited familyRight :=
  fun ⟨_, h⟩ => h.1.2.2 true ⟨rfl, rfl⟩

/-- So does the duty to hand shipments over, a friend's parcel included. -/
theorem not_genuine_hand_over : ¬ GenuineConflict unlimited handOver :=
  fun ⟨_, h⟩ => h.1.2.2 true ⟨rfl, rfl⟩

/-- Without an ordinary number no parcel is 'more often', so the head has nothing to refuse. -/
theorem not_genuine_benefit : ¬ GenuineConflict (benefit ordinaryNumber) unlimited :=
  fun ⟨_, h⟩ => let ⟨_, hn, _⟩ := h.1.1.1; nomatch hn

/-- The rejection: none of the three provisions is in genuine conflict with the law. -/
theorem not_genuine : ¬ GenuineConflict unlimited familyRight ∧ ¬ GenuineConflict unlimited handOver ∧
    ¬ GenuineConflict (benefit ordinaryNumber) unlimited :=
  ⟨not_genuine_right, not_genuine_hand_over, not_genuine_benefit⟩

/-- Čl. 58 st. 1 read a contrario: parcels of others are not handed over. -/
def familyOnly : Norm Parcel HandedOver :=
  { source := rulesSource "čl. 58 st. 1", scope := fun s => s.fromCloseFamily = false, deontic := .duty fun _ c => c = false }

/-- Control, the reading not taken: if čl. 58 st. 1 shut out other senders, a friend's parcel would be a genuine conflict. -/
theorem conflict_if_family_only : GenuineConflict unlimited familyOnly :=
  ⟨{ fromCloseFamily := false, earlier := 0 },
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- Control: if the house rules set an ordinary number, whatever it is, the next parcel would be a genuine conflict. -/
theorem conflict_if_ordinary_number (n : Nat) : GenuineConflict (benefit (some n)) unlimited :=
  ⟨{ fromCloseFamily := true, earlier := n },
    ⟨Norm.applies_of_no_exceptions rfl ⟨n, rfl, Nat.le_refl n⟩, Norm.applies_of_no_exceptions rfl trivial,
      false, rfl, Bool.noConfusion⟩, unsettled_of_rank_ne (show Rank.bylaw ≠ Rank.law by decide) id id⟩

end BihLaw.Findings.Bih4214
