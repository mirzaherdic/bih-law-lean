import BihLaw.Defeasible

/-!
# BIH-3840: a bank collects a written-off receivable whose write-off was not recognised as a tax expense: the sum enters taxed revenue (RS Zakon o porezu na dobit čl. 22 st. 4) and is not included in the base (čl. 7 st. 1 t. 6)

Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25. Formalized in MH-2583.

* čl. 7 st. 1: "Sljedeći prihodi se ne uključuju u obračun poreske osnovice: … 6) prihodi od naplaćenih otpisanih potraživanja, koji su u prethodnim poreskim
  periodima bili uključeni u poresku osnovicu, a nisu bili priznati kao rashod u poreskom bilansu i"
* čl. 22 st. 4: "Sva otpisana, ispravljena i druga potraživanja za koja je izvršeno rezervisanje, a koja se kasnije naplate, u momentu naplate ulaze u prihode koji
  se oporezuju u skladu sa ovim zakonom."
* čl. 22 st. 1: financial institutions other than insurers are allowed the expense of indirect write-offs "najviše do iznosa koje propisuje Agencija za bankarstvo
  Republike Srpske osim za plasmane koji u skladu s tim propisom imaju najkvalitetnije karakteristike". What is written off beyond that is not recognised.
* čl. 21 st. 4, the parallel rule for all other taxpayers: "Potraživanja iz st. 1. do 3. ovog člana koja su priznata kao rashod, a kasnije se naplate, uključuju
  se u poresku osnovicu …". It names only receivables "priznata kao rashod"; čl. 22 st. 4 says "Sva".
* čl. 6: taxable revenue is all revenue of the income statement "osim prihoda koji u skladu sa ovim zakonom imaju drugačiji tretman". It makes room for čl. 7 and
  for čl. 22 alike and does not say which of the two goes first.

**Is one the special rule?** Not as written: čl. 7 t. 6 is for every taxpayer but only for write-offs that were not recognised; čl. 22 st. 4 is for financial
institutions (čl. 22 st. 1 to 3) but for every write-off. The conditions cross, and each rule keeps cases of its own if the other prevails.

**The reading taken** (`conflict`): "ulaze u prihode koji se oporezuju u skladu sa ovim zakonom" says that the sum is taxed revenue; the last words name the law under
which such revenue is taxed.

**The readings not taken**, which the words leave open:
* the last words bring in all of the law, čl. 7 with it: `apart_if_subject`. Then st. 4 mainly says when the sum is revenue ("u momentu naplate").
* "Sva" is limited to what was recognised, as in čl. 21 st. 4: `apart_if_recognised`.
* only banks are compared, so that čl. 7 t. 6 is the narrower rule: `settled_if_banks_alone`. The words of čl. 7 have no such limit.
-/

namespace BihLaw.Findings.Bih3840

open BihLaw

/-- "otpisana, ispravljena i druga potraživanja" -/
inductive Kind where
  | writtenOff
  | corrected
  | other
  deriving DecidableEq

/-- A part of a receivable, all of it treated alike in the tax balance. -/
structure Part where
  /-- the taxpayer is a financial institution (čl. 2 t. 8) -/
  financial : Bool
  kind : Kind
  /-- "za koja je izvršeno rezervisanje" -/
  provisioned : Bool
  /-- "a koja se kasnije naplate" -/
  collected : Bool
  /-- "u prethodnim poreskim periodima bili uključeni u poresku osnovicu" -/
  onceInBase : Bool
  /-- the write-off was recognised as an expense in the tax balance -/
  recognised : Bool
  /-- in fening -/
  amount : Nat

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

/-- What "za koja je izvršeno rezervisanje" qualifies: only "druga potraživanja", or all three kinds. The conflict does not depend on it. -/
inductive Qualifies where
  | onlyOther
  | all

def Provision (q : Qualifies) (p : Part) : Prop :=
  match q with
  | .onlyOther => p.kind = .other → p.provisioned = true
  | .all => p.provisioned = true

/-- Čl. 22 st. 4 (quoted above). Conditions: a financial institution; a written-off, corrected or other receivable with the provision; collected later. Compliant (conduct:
the sum taken into the base): the whole sum. -/
def taxedRevenue (q : Qualifies) : Norm Part Nat :=
  { source := src "čl. 22 st. 4"
    scope := fun p => p.financial = true ∧ Provision q p ∧ p.collected = true
    deontic := .duty fun p c => c = p.amount }

/-- The conditions of čl. 7 st. 1 t. 6: a written-off receivable, collected, once in the base, its write-off not recognised. -/
def Unrecognised (p : Part) : Prop :=
  p.kind = .writtenOff ∧ p.collected = true ∧ p.onceInBase = true ∧ p.recognised = false

/-- Čl. 7 st. 1 t. 6 (quoted above). Compliant: nothing of it is taken into the base. -/
def leftOut : Norm Part Nat :=
  { source := src "čl. 7 st. 1 t. 6"
    scope := Unrecognised
    deontic := .duty fun _ c => c = 0 }

/-- 4.000 KM of interest, taxed when it accrued, written off with a provision above the Agency's amount, and collected. -/
def interest : Part :=
  { financial := true, kind := .writtenOff, provisioned := true, collected := true, onceInBase := true, recognised := false, amount := 400000 }

/-- A part of a bank's loan whose write-off was recognised. -/
def recognisedPart : Part := { interest with recognised := true }

/-- The same claim of a trading company. -/
def trader : Part := { interest with financial := false }

theorem provision_interest (q : Qualifies) (r f : Bool) : Provision q { interest with recognised := r, financial := f } := by
  cases q
  · intro h; exact Kind.noConfusion h
  · rfl

theorem collide (q : Qualifies) : Collide (taxedRevenue q) leftOut interest := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, provision_interest q false true, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  simp only [interest] at h1
  omega

/-- The witness in words: a bank took 10.000 KM of accrued interest into its base, then wrote it off with a provision; 6.000 KM were recognised, 4.000 KM lay above
the Agency's amount. The debtor pays it all. For the 4.000 KM čl. 22 st. 4 has the bank take them into taxed revenue, čl. 7 st. 1 t. 6 has it leave them out. -/
theorem conflict (q : Qualifies) : GenuineConflict (taxedRevenue q) leftOut :=
  ⟨interest, collide q, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := recognisedPart) ⟨rfl, provision_interest q true true, rfl⟩ (fun h => Bool.noConfusion h.2.2.2))
    (not_moreSpecific_of (t := trader) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- "u skladu sa ovim zakonom" brings in čl. 7. -/
def subjectToArt7 (q : Qualifies) : Norm Part Nat :=
  { taxedRevenue q with exceptions := [{ source := src "čl. 7 st. 1 t. 6", holds := Unrecognised }] }

theorem apart_if_subject (q : Qualifies) : ¬ GenuineConflict (subjectToArt7 q) leftOut :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

/-- "Sva" limited to what was recognised as an expense, as in čl. 21 st. 4. -/
def onlyRecognised (q : Qualifies) : Norm Part Nat :=
  { taxedRevenue q with scope := fun p => (taxedRevenue q).scope p ∧ p.recognised = true }

theorem apart_if_recognised (q : Qualifies) : ¬ GenuineConflict (onlyRecognised q) leftOut :=
  fun ⟨_, hc, _⟩ => Bool.noConfusion (hc.1.1.2.symm.trans hc.2.1.1.2.2.2)

/-- Čl. 7 st. 1 t. 6 with its other taxpayers left out of the comparison. -/
def leftOutBanks : Norm Part Nat :=
  { leftOut with scope := fun p => p.financial = true ∧ Unrecognised p }

theorem settled_if_banks_alone : Settled leftOutBanks (taxedRevenue .onlyOther) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, fun k => Kind.noConfusion (h.2.1.symm.trans k), h.2.2.1⟩,
      recognisedPart, ⟨rfl, provision_interest .onlyOther true true, rfl⟩, fun h => Bool.noConfusion h.2.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3840
