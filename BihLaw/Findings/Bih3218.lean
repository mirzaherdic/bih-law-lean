import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3218: a producer's losses above the allowed norm: data on them belong to the 'neoporezive količine' (Pravilnik o primjeni Zakona o akcizama u BiH čl. 30 st. 1 tač. f), and excise is charged on them (čl. 24 st. 1 tač. b) — no conflict

Bosnia and Herzegovina: Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 50/09 with its
eight amending rulebooks, the last 85/22) and Zakon o akcizama u Bosni i Hercegovini (49/09, 49/14, 60/14, 91/17, 50/22).
Read in MH-2211; no amendment touched čl. 30 or čl. 24 st. 1 and 2.

The texts.
* Čl. 24 st. 1: 'Akciza se obračunava u skladu sa članom 22. stav (1) tačke e), f) i g) Zakona, u trenutku: … b)
  rashodovanja (kala, rastura, kvara i loma) iznad količine određene u stavu (2) ovog člana;'. Law čl. 22 st. 1 tač. f and
  čl. 15 st. 2 say the same.
* Čl. 30 (chapter VI, 'Porezne evidencije i porezna prijava'; title 'Evidencija o isporučenim, odnosno upotrijebljenim
  neoporezivim količinama') st. 1: 'U okviru podataka o prodatim ili na drugi način otuđenim, te iskorištenim količinama
  … obveznici akcize moraju obezbijediti podatke o isporučenim, odnosno upotrijebljenim neoporezivim količinama, kako
  slijedi: … e) manjak usljed više sile, f) skladišni i transportni kalo, rastur, kvar i lom kod proizvođača veći od
  normativa utvrđenog u članu 24. ovog Pravilnika.'

Why nothing collides. Čl. 30 is a duty to have data. The Board adopted it under law čl. 26 st. 2 (the manner of keeping
and the content of the records); what is taxed is settled in chapter V and in law čl. 15, 22 and 30, and tač. f itself
sends to čl. 24 for the norm. A producer who enters the excess loss among those data and charges the excise on it breaks
neither article (`both_met`), so no situation holds a clash of the two duties (`not_genuine`). 'Veći od' is a slip for
'do' (tač. e, the shortage from force majeure, is the untaxed counterpart of čl. 24 st. 1 tač. a, as a loss **within** the
norm is of tač. b); a wrong heading over a quantity is a drafting error, not a rule that it is untaxed.

The reading not taken (`untaxedIfClassified`): tač. f as a rule that the excess is not taxed. Then the rulebook would
contradict the law's čl. 22 st. 1 tač. f (`conflict_with_law_if_classified`). An article on records cannot be read as an
exemption the law does not give: exemptions are listed in law čl. 30, for which čl. 30 st. 1 tač. a has its own item.
-/

namespace BihLaw.Findings.Bih3218

/-- A loss of excise goods (kalo, rastur, kvar, lom), in hundredths of a per cent of the quantity. -/
structure Loss where
  /-- The loss arose at a producer ('kod proizvođača'). -/
  atProducer : Bool
  /-- The loss. -/
  loss : Nat
  /-- The norm of čl. 24 st. 2 for that product (50 = 0,50 %). -/
  allowed : Nat
  deriving Repr

/-- What the taxpayer does about the part above the norm. -/
structure Handling where
  /-- It is among the data on 'neoporezive količine' (čl. 30 st. 1). -/
  inUntaxedData : Bool
  /-- Excise is charged on it. -/
  exciseCharged : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- Čl. 30 st. 1 tač. f: "obveznici akcize moraju obezbijediti podatke o isporučenim, odnosno upotrijebljenim
neoporezivim količinama, kako slijedi: … skladišni i transportni kalo, rastur, kvar i lom kod proizvođača veći od
normativa utvrđenog u članu 24. ovog Pravilnika". Conditions: a loss at a producer above the norm. Compliant: the data
are there. -/
def dataOnExcess : Norm Loss Handling :=
  { source := rulebookSrc "čl. 30 st. 1 tač. f"
    scope := fun s => s.atProducer = true ∧ s.allowed < s.loss
    deontic := .duty fun _ c => c.inUntaxedData = true }

/-- Čl. 24 st. 1 tač. b: "Akciza se obračunava … u trenutku: … rashodovanja (kala, rastura, kvara i loma) iznad količine
određene u stavu (2) ovog člana". Conditions: a loss above the norm. Compliant: excise charged on the excess. -/
def exciseOnExcess : Norm Loss Handling :=
  { source := rulebookSrc "čl. 24 st. 1 tač. b"
    scope := fun s => s.allowed < s.loss
    deontic := .duty fun _ c => c.exciseCharged = true }

/-- Entering the excess among the data and charging excise on it meets both duties. -/
theorem both_met : ∃ c : Handling, c.inUntaxedData = true ∧ c.exciseCharged = true :=
  ⟨⟨true, true⟩, rfl, rfl⟩

/-- No genuine conflict: in every situation one conduct honours both duties. -/
theorem not_genuine : ¬ GenuineConflict dataOnExcess exciseOnExcess := by
  intro ⟨_, ⟨_, _, hclash⟩, _⟩
  exact hclash ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The two do meet in one situation, a brewery's loss of 2 % against 0,50 %: the result does not come from empty or
disjoint conditions. -/
theorem both_apply : dataOnExcess.applies ⟨true, 200, 50⟩ ∧ exciseOnExcess.applies ⟨true, 200, 50⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl (by decide : (50 : Nat) < 200)⟩

/-- The reading not taken: tač. f as a rule that the excess is free of excise. -/
def untaxedIfClassified : Norm Loss Handling :=
  { dataOnExcess with deontic := .permission fun _ c => c.exciseCharged = false }

/-- Law čl. 22 st. 1 tač. f: "rashodovanja (kalo, rastur, kvar i lom), iznad količine određene aktom Upravnog odbora". -/
def lawExciseOnExcess : Norm Loss Handling :=
  { exciseOnExcess with source := lawSrc "čl. 22 st. 1 tač. f" }

/-- Control: only on that reading is there a conflict, and it is with the law. -/
theorem conflict_with_law_if_classified : GenuineConflict untaxedIfClassified lawExciseOnExcess :=
  ⟨⟨true, 200, 50⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl (by decide : (50 : Nat) < 200),
      ⟨⟨true, false⟩, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3218
