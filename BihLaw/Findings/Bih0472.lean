import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0472: a taxpayer withdraws its lawsuit for a receivable whose write-off it deducted earlier, while the receivable, in revenue in a prior period, is unpaid more than twelve months after maturity: the write-off enters the tax base (FBiH Zakon o porezu na dobit čl. 22 st. 1) vs the taxpayer need not increase the base, the write-off meeting čl. 17 (Pravilnik o primjeni Zakona o porezu na dobit čl. 39 st. 2)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 17 and 22 are the 15/16 text) and the Federal Minister
of Finance's Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19,
87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's consolidation of 3 June 2026), adopted
under čl. 60 st. 1 of the law. Formalized in MH-604.

Dates. No amending rulebook names čl. 39 (the instructions of 96/17 to 39/26 name čl. 1, 4, 12, 36, 41, 42, 47, 55,
57, 61, 62, 91, 93–95, 99, 101–119 and 121, MH-567; 11/17 writes čl. 1 st. 2, 38, 89, 92, 107, 110 and 118, `meta.json`),
so čl. 39 is the 88/16 text, in force since the eighth day after its publication in 2016 (čl. 126). The witness is in
2025.

The texts, read whole.
* Law čl. 22 st. 1: 'Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno priznat
  rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu u
  stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu poreznog obveznika.' St. 2: written-off receivables that
  were not recognised and are later collected do not enter the base. Čl. 22 has no other paragraph and no exception.
* Law čl. 17 st. 1 (the conditions čl. 22 refers to): recognition 'pod uvjetima: a) da su potraživanja u prethodnom
  poreznom periodu bila uključena u prihode obveznika i da nisu naplaćena u roku 12 mjeseci od datuma dospijeća naplate
  ili b) da su potraživanja utužena ili da je pokrenut izvršni postupak ili da su potraživanja prijavljena u
  likvidacijskom ili stečajnom postupku nad dužnikom.' St. 2: the same conditions for receivables not shown as revenue;
  st. 3: not for financial institutions' reserves.
* Rulebook čl. 39 st. 2: 'Ukoliko porezni obveznik povuče tužbu ili prijedlog za izvršenje ili prijavu u stečajnu ili
  likvidacijsku masu, a rashodi na ime ispravke potraživanja ili otpisa potraživanja su smatrani porezno priznatim
  rashodom u prethodnom razdoblju, porezni obveznik će uvećati poreznu osnovicu za te rashode, osim u slučaju da ti
  rashodi ispunjavaju uslove iz člana 17. Zakona.' (Čl. 37 st. 2 says the same for financial institutions and law
  čl. 16, in the words 'neće uvećati poreznu osnovicu … ukoliko ti rashodi ispunjavaju uslove iz člana 16. Zakona'.)
* Law čl. 60 st. 1 (delegation): the rulebook prescribes how the base is determined and 'druga pitanja od značaja za
  primjenu ovog zakona'. Zakon o Poreznoj upravi FBiH čl. 2 st. 1 has no provision on the base or on write-offs and does
  not decide the case.

Readings the proof rests on.
* **The scope of law čl. 22 st. 1 (`Reading`).** Read as written ('Sva otpisana potraživanja …', `Reading.literal`), every
  recognised write-off enters the base when the creditor withdraws, whatever other ground of čl. 17 still holds. Read
  by its purpose (`Reading.groundLost`), čl. 22 st. 1 reverses only a deduction whose ground withdrawal removed, which is
  what rulebook čl. 39 st. 2 says, and nothing collides (`no_collision_on_groundLost`). The law names no exception and
  makes čl. 22 subject to nothing; the module proves the conflict on `Reading.literal`.
* Rulebook čl. 39 st. 2's 'osim u slučaju' lifts the duty to increase the base where the write-off meets čl. 17: there
  the taxpayer may leave the base as it is (a permission; čl. 37 st. 2's 'neće uvećati' for the parallel case).
  'uslove iz člana 17. Zakona' are the law's conditions, tač. a or tač. b, at the time of the withdrawal.
* Once the base is increased under čl. 22, no new deduction follows in the same period: čl. 17 recognises the
  impairment or write-off as an expense booked under the accounting rules, and the write-off was booked in the earlier
  period. So the two outcomes differ by the amount written off.

Modelling choices.
* Situation: a receivable whose impairment or write-off was a recognised expense in an earlier period; whether the
  creditor withdraws the lawsuit, the enforcement motion or the claim in bankruptcy or liquidation; whether the
  receivable is collected; at the withdrawal, whether tač. a holds (in revenue in a prior period, unpaid twelve months
  after maturity) and whether tač. b still holds through another pending procedure; whether the taxpayer is a financial
  institution (rulebook čl. 37, not čl. 39). Conduct: whether the taxpayer increases its base by the amount.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0472

/-- How law čl. 22 st. 1 is read. -/
inductive Reading where
  /-- As written: every recognised write-off enters the base on withdrawal. -/
  | literal
  /-- By its purpose: only where withdrawal removed every ground of čl. 17. -/
  | groundLost
  deriving Repr, DecidableEq

/-- A receivable written off with a recognised expense in an earlier period, in the period of a withdrawal. -/
structure Withdrawal where
  /-- The impairment or write-off was a recognised expense in an earlier period (law čl. 22 st. 1; čl. 16, 17). -/
  deductedEarlier : Bool
  /-- The creditor withdraws its lawsuit, enforcement motion or claim in bankruptcy or liquidation. -/
  withdrawn : Bool
  /-- At the withdrawal: included in revenue in a prior period and unpaid twelve months after maturity (čl. 17 st. 1 tač. a). -/
  tacA : Bool
  /-- At the withdrawal: still sued, enforced or claimed through another pending procedure (tač. b). -/
  tacBStill : Bool
  /-- The taxpayer is a financial institution (rulebook čl. 37 instead of čl. 39). -/
  financialInstitution : Bool
  deriving Repr

/-- The taxpayer's tax balance for the period of the withdrawal. -/
structure Balance where
  /-- It increases the base by the amount written off. -/
  increasesBase : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- On `Reading.groundLost`, a write-off that still meets čl. 17 stays out of čl. 22 st. 1. -/
def groundRemains (r : Reading) : Exception Withdrawal :=
  { source := lawSrc "čl. 22 st. 1 (read by its purpose, with čl. 17 st. 1)",
    holds := fun s => r = .groundLost ∧ (s.tacA = true ∨ s.tacBStill = true) }

/-- Law čl. 22 st. 1: "Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno
priznat rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu u
stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu poreznog obveznika."

Conditions encoded: a write-off recognised earlier, and the creditor withdraws. Compliant: the base is increased.
Exception: on `Reading.groundLost`, a ground of čl. 17 that remains. -/
def entersBase (r : Reading) : Norm Withdrawal Balance :=
  { source := lawSrc "čl. 22 st. 1"
    scope := fun s => s.deductedEarlier = true ∧ s.withdrawn = true
    exceptions := [groundRemains r]
    deontic := .duty fun _ b => b.increasesBase = true }

/-- Rulebook čl. 39 st. 2: "Ukoliko porezni obveznik povuče tužbu ili prijedlog za izvršenje ili prijavu u stečajnu
ili likvidacijsku masu, a rashodi na ime ispravke potraživanja ili otpisa potraživanja su smatrani porezno priznatim
rashodom u prethodnom razdoblju, porezni obveznik će uvećati poreznu osnovicu za te rashode, osim u slučaju da ti
rashodi ispunjavaju uslove iz člana 17. Zakona."

Conditions encoded: a taxpayer other than a financial institution withdraws, the write-off was recognised earlier, and
it meets čl. 17 (tač. a or tač. b). Allowed: the base is not increased. -/
def exceptIfArticle17 : Norm Withdrawal Balance :=
  { source := rulebookSrc "čl. 39 st. 2"
    scope := fun s => s.financialInstitution = false ∧ s.deductedEarlier = true ∧ s.withdrawn = true ∧
      (s.tacA = true ∨ s.tacBStill = true)
    deontic := .permission fun _ b => b.increasesBase = false }

/-- Witness: a write-off deducted earlier because the receivable was sued; the lawsuit is withdrawn when the
receivable, in revenue in a prior period, is long overdue; no other procedure pends; not a financial institution. -/
def witness : Withdrawal :=
  { deductedEarlier := true, withdrawn := true, tacA := true, tacBStill := false, financialInstitution := false }

theorem entersBase_applies_literal {s : Withdrawal} (h : (entersBase .literal).scope s) :
    (entersBase .literal).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [entersBase, List.mem_singleton] at he
  subst he
  intro ⟨hr, _⟩
  exact Reading.noConfusion hr

theorem collide : Collide (entersBase .literal) exceptIfArticle17 witness :=
  ⟨entersBase_applies_literal ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, .inl rfl⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a company in Bihać invoiced 20.000 KM in 2023 and took the receivable into its 2023 revenue;
it fell due on 1 June 2023. The company sued in October 2023 and impaired the receivable, a recognised expense in its
2023 tax balance under law čl. 17 st. 1 tač. b. In March 2025, the debtor having no assets, it withdraws the lawsuit to
save costs; the receivable is still unpaid, so tač. a holds (in revenue in a prior period, unpaid for more than twelve
months after maturity), and no other procedure pends. Law čl. 22 st. 1: the creditor withdrew, so the 20.000 KM enter
the 2025 base. Rulebook čl. 39 st. 2: the write-off meets čl. 17 (tač. a), so the company need not increase its base.
The rulebook allows what the law forbids. It is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict (entersBase .literal) exceptIfArticle17 :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.groundLost` nothing collides: the law, too, leaves a write-off that still meets čl. 17 out of the base. -/
theorem no_collision_on_groundLost (s : Withdrawal) :
    ¬ Collide (entersBase .groundLost) exceptIfArticle17 s := by
  intro ⟨⟨_, hall⟩, ⟨⟨_, _, _, h17⟩, _⟩, _⟩
  exact hall (groundRemains .groundLost) (List.mem_singleton.mpr rfl) ⟨rfl, h17⟩

/-- Control: where withdrawal leaves no ground of čl. 17, both increase the base. -/
theorem no_collision_if_no_ground (r : Reading) (s : Withdrawal) (ha : s.tacA = false) (hb : s.tacBStill = false) :
    ¬ Collide (entersBase r) exceptIfArticle17 s := by
  intro ⟨_, ⟨⟨_, _, _, h17⟩, _⟩, _⟩
  rw [ha, hb] at h17
  rcases h17 with h | h <;> exact Bool.noConfusion h

/-- Control: without a withdrawal neither applies. -/
theorem no_collision_without_withdrawal (r : Reading) (s : Withdrawal) (h : s.withdrawn = false) :
    ¬ Collide (entersBase r) exceptIfArticle17 s := by
  intro ⟨⟨⟨_, hw⟩, _⟩, _⟩
  rw [h] at hw
  exact Bool.noConfusion hw

end BihLaw.Findings.Bih0472
