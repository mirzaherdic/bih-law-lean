import BihLaw.Defeasible

/-!
# BIH-4383: the permanent allowance for a person who moved to the municipality less than six months ago, Tuzlanski kanton (rejected)

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ) čl. 22 st. 1: the right under three conditions;
  st. 2: 'Pravo na pomoć iz stava 1. ovog člana ostvaruje se kod nadležnog organa općine na čijem području lice i porodica imaju prebivalište.'
* Tuzlanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 6 st. 2: 'Pravo na pomoć iz stava 1.
  ovog člana ostvaruje se kod nadležnog organa općine/grada na čijem području lice i porodica imaju prebivalište odnosno boravište u posljednjih šest
  mjeseci, u skladu sa ovim zakonom.'

**The six months belong to the stay ('boravište'), not to the residence ('prebivalište').** The paragraph alone can be read both ways; its history decides.
The law of 2000 (Službene novine Tuzlanskog kantona 12/00) čl. 6 st. 2 ended 'imaju prebivalište, u skladu sa ovim Zakonom', as FZ does, with no length. The
amending law 5/02 then ordered, in full: 'iza riječi "prebivalište" upisati riječi "odnosno boravište u posljednjih 6 mjeseci."' The stay and its six
months came in as one group of words, a second place where the right is claimed; nothing was said of the residence, which had no length before. So the
amendment lets more persons claim and bars no resident. This is an inference from the amending law, not a clause. KZ čl. 6 st. 1 and 11 also give the right
under the conditions of FZ.

On the reading taken nothing collides in any situation (`not_genuine`); if the six months governed the residence too, the conflict would be that of BIH-2125
(`conflict_if_residence_too`).
-/

namespace BihLaw.Findings.Bih4383

open BihLaw

/-- A person, with the household, who claims the permanent allowance in a municipality of Tuzlanski kanton. -/
structure Applicant where
  /-- Residence ('prebivalište') in that municipality now. -/
  resident : Bool
  /-- Full months of that residence up to the claim. -/
  monthsResident : Nat
  /-- Full months of stay ('boravište') there up to the claim. -/
  monthsStay : Nat
  /-- The three conditions of FZ čl. 22 st. 1: unfit for or prevented from work, not enough income, no relative obliged and able to maintain the person. -/
  federalConditions : Bool
  /-- None of the bars of FZ čl. 7 (a listed conviction, the same right elsewhere, no citizenship of BiH). -/
  noFederalBar : Bool
  /-- A returnee from the canton to RS or Brčko (KZ čl. 6 st. 3). -/
  returnee : Bool

inductive Act where
  | exercise
  | goWithout
  deriving DecidableEq, Repr

/-- What the six months of KZ čl. 6 st. 2 measure. -/
inductive SixMonths where
  | stayOnly
  | residenceToo
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

/-- FZ čl. 22 (quoted above), on the reading of BIH-2125 (the canton cannot add a condition). Conditions: those of st. 1, residence in the municipality (st. 2),
no bar of čl. 7. -/
def allowance : Norm Applicant Act :=
  { source := federal "čl. 22"
    scope := fun s => s.resident = true ∧ s.federalConditions = true ∧ s.noFederalBar = true
    deontic := .permission fun _ a => a = .exercise }

/-- KZ čl. 6 st. 2 (quoted above). It governs every claim for aid in a municipality of the canton; st. 3 is its exception. Compliant: the right is exercised
there only by whoever has residence, or stay for six months, in that municipality. -/
def whereClaimed (r : SixMonths) : Norm Applicant Act :=
  { source := cantonal "čl. 6 st. 2"
    scope := fun _ => True
    exceptions := [{ source := cantonal "čl. 6 st. 3", holds := fun s => s.returnee = true }]
    deontic := .duty fun s a => a = .exercise → match r with
      | .stayOnly => s.resident = true ∨ 6 ≤ s.monthsStay
      | .residenceToo => (s.resident = true ∧ 6 ≤ s.monthsResident) ∨ 6 ≤ s.monthsStay }

/-- Nothing collides: whoever has the federal right has residence in the municipality, and for residence the canton asks for no length. -/
theorem not_genuine : ¬ GenuineConflict allowance (whereClaimed .stayOnly) :=
  fun ⟨_, ⟨ha, _, _, _, hn⟩, _⟩ => hn fun _ => Or.inl ha.1.1

/-- A person who moved from another canton to Tuzla two months ago and meets the federal conditions. -/
def witness : Applicant :=
  { resident := true, monthsResident := 2, monthsStay := 2, federalConditions := true, noFederalBar := true, returnee := false }

/-- Control, the reading not taken: if the six months governed the residence too, this person would have the federal right and be refused in Tuzla. -/
theorem conflict_if_residence_too : GenuineConflict allowance (whereClaimed .residenceToo) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨trivial, by
        intro e he
        simp only [whereClaimed, List.mem_cons, List.not_mem_nil, or_false] at he
        subst he
        simp [witness]⟩,
      .exercise, rfl, fun h => by
        rcases h rfl with h | h
        · exact absurd h.2 (by decide)
        · exact absurd h (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4383
