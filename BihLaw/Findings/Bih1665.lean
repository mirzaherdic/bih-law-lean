import BihLaw.Definitions

/-!
# BIH-1665 (rejected): 'osnovna plaća' in the FBiH Zakon o plaćama i naknadama u organima vlasti (čl. 6 st. 1 against čl. 22 st. 2)

`definition_defect`, failure `unsatisfiable` as recorded (MH-941), rejected in MH-1238. Zakon o plaćama i naknadama u organima
vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12, 20/17).

* Čl. 6 st. 1: 'Osnovna plaća utvrđuje se množenjem osnovice za plaću iz člana 5. ovog zakona i boda za obračun plaće sa
  utvrđenim koeficijentom platnog razreda i tako utvrđeni iznos uvećava se za 0,5% za svaku započetu godinu penzijskog staža …'
* Čl. 22 st. 2: 'Dodaci na plaću iz stava 1. ovog člana čine sastavni dio osnovne plaće.'

**The candidate's reading** (`Reading22.closed`): čl. 6 gives the whole of the basic pay and čl. 22 st. 2 puts the supplement
inside that same amount. Then an inspector with a supplement has no basic pay (`closed_unsatisfiable`).

**Why rejected**: the act does not read the two so. It takes the basic pay as an amount without the supplement:
* čl. 23 st. 1 measures the supplements as a percentage 'od osnovne plaće', and st. 2 calculates the supplement 'na osnovnu plaću
  bez dijela plaće po osnovu radnog staža' and says it 'čini sastavni dio plaće': the same supplement, part of the *pay*;
* čl. 24 st. 3 says of the overtime pay too that it 'čini sastavni dio plaće';
* čl. 49 st. 3 and 50 st. 1 measure the supplements of the court police 'od osnovne plaće';
* chapter III has separate headings for 'Osnovna plaća' and 'Dodaci na plaću'.
So 'osnovne plaće' in čl. 22 st. 2 stands for 'plaće' (`partOfPay`): it says nothing of the basic pay, and čl. 6 alone fixes it.

The other way out leads to a meaning too: if čl. 22 st. 2 is taken at its word as a special addition for civil servants and
employees (`addition`), their basic pay is the product of čl. 6 with the supplement, which is calculated on the amount before
it is added. The two readings give different amounts, so čl. 22 st. 2 is badly worded; but on each the term has one meaning
(`satisfiable`, `determined`). Only a reading that takes čl. 6 as exclusive *and* čl. 22 as contained in it fails, and nothing in
the act asks for that one.
-/

namespace BihLaw.Findings.Bih1665

open BihLaw BihLaw.Definitions

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- The one term defined. -/
inductive Term where
  | osnovnaPlaca
  deriving DecidableEq, Repr

/-- An amount, asked of one civil servant or employee: is it that person's basic pay? In fening. -/
structure Amount where
  /-- Base × point × coefficient, raised for seniority (čl. 6 st. 1). -/
  product : Nat
  /-- The supplements of čl. 23 the person is entitled to (čl. 22 st. 1), calculated as čl. 23 st. 2 says. -/
  supplement : Nat
  /-- The amount asked about. -/
  amount : Nat
  deriving DecidableEq, Repr

/-- How čl. 22 st. 2 is read beside čl. 6 st. 1. -/
inductive Reading22 where
  /-- Čl. 6 is exclusive and the supplement is contained in the same amount (the candidate's reading). -/
  | closed
  /-- Čl. 22 adds a component to the product of čl. 6 for civil servants and employees. -/
  | addition
  /-- 'osnovne plaće' stands for 'plaće', as čl. 23 st. 2 says of the same supplement. -/
  | partOfPay
  deriving DecidableEq, Repr

/-- Čl. 6 st. 1. It holds for the whole act ('Utvrđivanje osnovne plaće'). -/
def def6 (r : Reading22) : Definition Term Amount :=
  { term := .osnovnaPlaca, source := src "čl. 6 st. 1", scope := "",
    quote := "Osnovna plaća utvrđuje se množenjem osnovice za plaću iz člana 5. ovog zakona i boda za obračun plaće sa utvrđenim koeficijentom platnog razreda i tako utvrđeni iznos uvećava se za 0,5% za svaku započetu godinu penzijskog staža",
    meaning := fun _ x => match r with
      | .addition => x.amount == x.product + x.supplement
      | _ => x.amount == x.product }

/-- Čl. 22 st. 2. On the reading `partOfPay` it leaves the term as it is. -/
def def22 (r : Reading22) : Definition Term Amount :=
  { term := .osnovnaPlaca, source := src "čl. 22 st. 2", scope := "",
    quote := "Dodaci na plaću iz stava 1. ovog člana čine sastavni dio osnovne plaće.",
    meaning := fun m x => match r with
      | .partOfPay => m .osnovnaPlaca x
      | _ => x.amount == x.product + x.supplement }

def basicPay (r : Reading22) : DefinitionSet Term Amount :=
  { defs := [def6 r, def22 r],
    defined := by intro t; cases t; exact ⟨def6 r, by simp, rfl⟩,
    readings := [
      { words := "čine sastavni dio osnovne plaće", source := src "čl. 22 st. 2",
        taken := match r with
          | .closed => "the supplement is inside the amount čl. 6 st. 1 fixes exclusively (the candidate's reading, MH-941)"
          | .addition => "a component added to the product of čl. 6 st. 1 for civil servants and employees"
          | .partOfPay => "'osnovne plaće' stands for 'plaće'; the provision says nothing of the basic pay"
        why := "čl. 23 st. 2 says of the same supplement that it is calculated on the basic pay and 'čini sastavni dio plaće'; čl. 23 st. 1, 49 st. 3 and 50 st. 1 measure supplements 'od osnovne plaće'; čl. 24 st. 3 also speaks of the 'sastavni dio plaće'" }] }

/-- An inspector: product 1.000,00 KM, supplement 200,00 KM; is 1.000,00 KM the basic pay? -/
def inspector : Amount := { product := 100000, supplement := 20000, amount := 100000 }

/-- On the candidate's reading no meaning satisfies both provisions: 1.000 KM is the inspector's basic pay by čl. 6 and is not
by čl. 22 st. 2. -/
theorem closed_unsatisfiable : DefinitionUnsatisfiable (basicPay .closed) := by
  apply unsatisfiable_of
  intro m hm
  have h₆ := congrFun (hm (def6 .closed) (by simp [basicPay])) inspector
  have h₂₂ := congrFun (hm (def22 .closed) (by simp [basicPay])) inspector
  exact Bool.noConfusion (show true = false from h₆.symm.trans h₂₂)

/-- The meaning each of the other readings gives. -/
def meaning (r : Reading22) : Term → Amount → Bool := fun _ => (def6 r).meaning (fun _ _ => false)

/-- **The rejection.** On either other reading, the one the act itself suggests (`partOfPay`) included, the term has a
meaning. -/
theorem satisfiable (r : Reading22) (h : r ≠ .closed) : ¬ DefinitionUnsatisfiable (basicPay r) :=
  not_unsatisfiable_of_satisfied (m := meaning r) (by
    intro d hd
    simp only [basicPay, List.mem_cons, List.not_mem_nil, or_false] at hd
    cases r with
    | closed => exact absurd rfl h
    | addition => rcases hd with rfl | rfl <;> rfl
    | partOfPay => rcases hd with rfl | rfl <;> rfl)

/-- … and only one. -/
theorem determined (r : Reading22) : (basicPay r).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  have a₁ := h₁ (def6 r) (by simp [basicPay])
  have a₂ := h₂ (def6 r) (by simp [basicPay])
  exact a₁.trans a₂.symm

end BihLaw.Findings.Bih1665
