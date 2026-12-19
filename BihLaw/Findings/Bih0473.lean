import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0473: a bank withdraws its enforcement motion for an exposure whose impairment it deducted earlier, while the exposure stays at credit-risk level 3: the write-off enters the tax base (FBiH Zakon o porezu na dobit čl. 22 st. 1) vs the bank shall not increase the base, the impairment meeting čl. 16 (Pravilnik o primjeni Zakona o porezu na dobit čl. 37 st. 2)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16 st. 1 and 2, čl. 18, 19 and 49, so čl. 22 and 60 are the 15/16 text and čl. 16 st. 1
the 15/20 text) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit (Službene novine
Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax
Administration's consolidation of 3 June 2026), adopted under čl. 60 st. 1 of the law. Formalized in MH-610. The twin
of BIH-0472 (rulebook čl. 39 st. 2 and law čl. 17, `BihLaw.Findings.Bih0472`).

Dates. No amending rulebook names čl. 37 (the instructions of 11/17 to 39/26 name čl. 1, 4, 12, 36, 38, 41, 42, 47, 55,
57, 61, 62, 89, 91–95, 99, 101–119 and 121; MH-567, MH-604), so čl. 37 is the 88/16 text, in force since the eighth day
after its publication in 2016 (čl. 126). Its 'uslove iz člana 16. Zakona' refers to the law's čl. 16 as it reads when
applied; since 15/20 that is the credit-risk-level wording below. The witness is in 2025, when both texts read so.

The texts, read whole.
* Law čl. 22 st. 1: 'Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno priznat
  rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu u
  stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu poreznog obveznika.' St. 2: written-off receivables that
  were not recognised and are later collected do not enter the base. No other paragraph and no exception.
* Law čl. 16 st. 1 (15/20): 'Finansijskim institucijama priznaju se rashodi po osnovu ispravki vrijednosti
  potraživanja bilansne aktive … koje su finansijske institucije izvršile u skladu sa računovodstvenim propisima, i
  rasporedile prema propisima nadzornih organa na nivo kreditnog rizika 3.' The ground of the deduction is the level
  of credit risk, not a lawsuit or an enforcement motion; st. 2: levels 1 and 2 are not recognised.
* Rulebook čl. 37 st. 2: 'Ukoliko financijske institucije povuku tužbu ili prijedlog za izvršenje ili prijavu u
  stečajnu ili likvidacijsku masu, a ispravke vrijednosti ili rezerviranja za gubitke po izvanbilansnim stavovima su
  smatrani porezno priznatim rashodom u prethodnom razdoblju, porezni obveznik neće uvećati poreznu osnovicu za te
  rashode ukoliko ti rashodi ispunjavaju uslove iz člana 16. Zakona. U suprotnom, ukoliko ti rashodi ne ispunjavaju
  uslove iz člana 16. Zakona uvećat će poreznu osnovicu.' Rulebook čl. 36 st. 1 restates law čl. 16 for institutions
  that need a supervisor's licence. St. 1 of čl. 37 repeats law čl. 22 st. 1 for a collected receivable.
* Law čl. 60 st. 1 (delegation): the rulebook prescribes 'utvrđivanje porezne osnovice, procedure utvrđivanja i naplate
  poreza, … i druga pitanja od značaja za primjenu ovog zakona'. It does not authorise exceptions to čl. 22.
* Zakon o Poreznoj upravi FBiH čl. 2 st. 1 (priority of that law's provisions on filing, assessment, collection and the
  other listed matters) has no provision on the tax base or on write-offs and does not decide the case (MH-604).

Readings the proof rests on.
* **'neće uvećati' is a duty (`Modality.duty`).** The rulebook's 'neće uvećati … U suprotnom … uvećat će' is the
  indicative the article uses for every one of its commands ('uvećava', 'ne ulazi', 'će uvećati' in čl. 37 st. 1, 3, 4);
  its two sentences fix the base in both cases, the second a duty beyond doubt, the first its mirror. Where the same
  rulebook means only to lift a duty it says so ('osim u slučaju', čl. 39 st. 2, BIH-0472). The tax base is fixed by
  law, not chosen by the taxpayer. So čl. 37 st. 2 forbids the increase: `duty_conflict`, as recorded. Read as a mere
  permission not to increase (`Modality.permission`), it still collides on the literal reading of the law
  (`conflict_on_permission`), as a permission against a duty.
* **The scope of law čl. 22 st. 1 (`Reading`).** Read as written (`Reading.literal`), every recognised write-off 'iz
  čl. 16. i 17.' enters the base when the creditor withdraws, whatever ground of čl. 16 remains. Read by its purpose
  (`Reading.groundLost`), čl. 22 st. 1 reverses only a deduction whose ground withdrawal removed; for čl. 16 that is
  never the case, since the ground is the risk level, and nothing collides (`no_collision_on_groundLost`). Against that
  reading: the law names čl. 16 write-offs and the withdrawal expressly in one sentence, so the purposive reading would
  leave the words 'povuče tužbu …' without effect for čl. 16. The module proves the conflict on `Reading.literal`.
* 'uslove iz člana 16. Zakona' are those of law čl. 16 st. 1 at the time of the withdrawal: an impairment made under the
  accounting rules and the exposure at level 3.
* Once the base is increased under čl. 22, no new deduction follows in the same period for the same impairment (it was
  booked and recognised in the earlier period; čl. 16 st. 1 recognises the expense booked through the income statement),
  so the outcomes differ by the amount.

Modelling choices.
* Situation: an impairment of a balance-sheet exposure (or a provision for an off-balance item) that was a recognised
  expense in an earlier period; whether the taxpayer is a financial institution; whether it withdraws the lawsuit,
  enforcement motion or claim in bankruptcy or liquidation; whether at the withdrawal the exposure still meets law
  čl. 16 st. 1. Conduct: whether the taxpayer increases its base by the amount.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0473

/-- How law čl. 22 st. 1 is read. -/
inductive Reading where
  /-- As written: every recognised write-off of čl. 16 and 17 enters the base on withdrawal. -/
  | literal
  /-- By its purpose: only where withdrawal removed the ground of the deduction. -/
  | groundLost
  deriving Repr, DecidableEq

/-- How 'neće uvećati' of rulebook čl. 37 st. 2 is read. -/
inductive Modality where
  /-- A command: the taxpayer shall not increase the base (the reading taken). -/
  | duty
  /-- A permission: the taxpayer need not increase the base. -/
  | permission
  deriving Repr, DecidableEq

/-- An impairment recognised in an earlier period, in the period of a withdrawal. -/
structure Withdrawal where
  /-- The taxpayer is a financial institution (law čl. 16 st. 1; rulebook čl. 36 st. 1, čl. 37). -/
  financialInstitution : Bool
  /-- The impairment or provision was a recognised expense in an earlier period (law čl. 22 st. 1; rulebook čl. 37 st. 2). -/
  deductedEarlier : Bool
  /-- The creditor withdraws its lawsuit, enforcement motion or claim in bankruptcy or liquidation. -/
  withdrawn : Bool
  /-- At the withdrawal the impairment still meets law čl. 16 st. 1 (accounting rules, credit-risk level 3). -/
  meetsArticle16 : Bool
  deriving Repr

/-- The taxpayer's tax balance for the period of the withdrawal. -/
structure Balance where
  /-- It increases the base by the amount of the impairment. -/
  increasesBase : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- On `Reading.groundLost`, an impairment of a financial institution that still meets čl. 16 stays out of
čl. 22 st. 1. -/
def groundRemains (r : Reading) : Exception Withdrawal :=
  { source := lawSrc "čl. 22 st. 1 (read by its purpose, with čl. 16 st. 1)",
    holds := fun s => r = .groundLost ∧ s.financialInstitution = true ∧ s.meetsArticle16 = true }

/-- Law čl. 22 st. 1: "Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno
priznat rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu u
stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu poreznog obveznika."

Conditions encoded: a write-off recognised earlier, and the creditor withdraws. Compliant: the base is increased.
Exception: on `Reading.groundLost`, a ground of čl. 16 that remains. -/
def entersBase (r : Reading) : Norm Withdrawal Balance :=
  { source := lawSrc "čl. 22 st. 1"
    scope := fun s => s.deductedEarlier = true ∧ s.withdrawn = true
    exceptions := [groundRemains r]
    deontic := .duty fun _ b => b.increasesBase = true }

/-- What 'neće uvećati' says, on each reading. -/
def notIncreasing : Modality → Deontic Withdrawal Balance
  | .duty => .duty fun _ b => b.increasesBase = false
  | .permission => .permission fun _ b => b.increasesBase = false

/-- Rulebook čl. 37 st. 2, first sentence: "Ukoliko financijske institucije povuku tužbu ili prijedlog za izvršenje
ili prijavu u stečajnu ili likvidacijsku masu, a ispravke vrijednosti ili rezerviranja za gubitke po izvanbilansnim
stavovima su smatrani porezno priznatim rashodom u prethodnom razdoblju, porezni obveznik neće uvećati poreznu osnovicu
za te rashode ukoliko ti rashodi ispunjavaju uslove iz člana 16. Zakona."

Conditions encoded: a financial institution withdraws, the impairment or provision was recognised earlier, and it
meets čl. 16. Content: the base is not increased (a duty on `Modality.duty`, the reading taken). -/
def shallNotIncrease (m : Modality) : Norm Withdrawal Balance :=
  { source := rulebookSrc "čl. 37 st. 2"
    scope := fun s => s.financialInstitution = true ∧ s.deductedEarlier = true ∧ s.withdrawn = true ∧
      s.meetsArticle16 = true
    deontic := notIncreasing m }

/-- Witness: a bank's impairment of a level-3 exposure, deducted earlier; the bank withdraws its enforcement motion
while the exposure stays at level 3. -/
def witness : Withdrawal :=
  { financialInstitution := true, deductedEarlier := true, withdrawn := true, meetsArticle16 := true }

theorem entersBase_applies_literal {s : Withdrawal} (h : (entersBase .literal).scope s) :
    (entersBase .literal).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [entersBase, List.mem_singleton] at he
  subst he
  intro ⟨hr, _⟩
  exact Reading.noConfusion hr

theorem shallNotIncrease_applies (m : Modality) : (shallNotIncrease m).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem collide : Collide (entersBase .literal) (shallNotIncrease .duty) witness :=
  ⟨entersBase_applies_literal ⟨rfl, rfl⟩, shallNotIncrease_applies .duty,
    fun b ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩

/-- The witness in words: a bank in Sarajevo lent 200.000 KM to a company; the exposure defaulted in 2023 and the bank
assigned it to credit-risk level 3 under the Banking Agency's decision and impaired it in full, a recognised expense in
its 2023 tax balance under law čl. 16 st. 1. It filed an enforcement motion in 2023. In April 2025, finding no assets
to enforce against, it withdraws the motion; the exposure stays at level 3 and impaired. Law čl. 22 st. 1: the creditor
withdrew its enforcement motion, so the 200.000 KM written off 'iz čl. 16.' enter the 2025 base. Rulebook čl. 37 st. 2:
the impairment still meets čl. 16, so the bank shall not increase its base. Increasing and not increasing cannot both be
done. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the
law). -/
theorem conflict : GenuineConflict (entersBase .literal) (shallNotIncrease .duty) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Modality.permission`, too, the rulebook allows what the literal law forbids. -/
theorem conflict_on_permission : GenuineConflict (entersBase .literal) (shallNotIncrease .permission) :=
  ⟨witness,
    ⟨entersBase_applies_literal ⟨rfl, rfl⟩, shallNotIncrease_applies .permission,
      ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.groundLost` nothing collides, on either reading of 'neće uvećati'. -/
theorem no_collision_on_groundLost (m : Modality) (s : Withdrawal) :
    ¬ Collide (entersBase .groundLost) (shallNotIncrease m) s := by
  intro ⟨⟨_, hall⟩, ⟨⟨hfi, _, _, h16⟩, _⟩, _⟩
  exact hall (groundRemains .groundLost) (List.mem_singleton.mpr rfl) ⟨rfl, hfi, h16⟩

/-- Control: where the impairment no longer meets čl. 16 (the exposure left level 3), the rulebook does not apply
(its second sentence then requires the increase, as the law does). -/
theorem no_collision_if_article16_lost (r : Reading) (m : Modality) (s : Withdrawal) (h : s.meetsArticle16 = false) :
    ¬ Collide (entersBase r) (shallNotIncrease m) s := by
  intro ⟨_, ⟨⟨_, _, _, h16⟩, _⟩, _⟩
  rw [h] at h16
  exact Bool.noConfusion h16

/-- Control: a taxpayer that is not a financial institution is outside čl. 37 (čl. 39 st. 2 is BIH-0472). -/
theorem no_collision_if_not_financial (r : Reading) (m : Modality) (s : Withdrawal)
    (h : s.financialInstitution = false) :
    ¬ Collide (entersBase r) (shallNotIncrease m) s := by
  intro ⟨_, ⟨⟨hfi, _⟩, _⟩, _⟩
  rw [h] at hfi
  exact Bool.noConfusion hfi

/-- Control: without a withdrawal neither applies. -/
theorem no_collision_without_withdrawal (r : Reading) (m : Modality) (s : Withdrawal) (h : s.withdrawn = false) :
    ¬ Collide (entersBase r) (shallNotIncrease m) s := by
  intro ⟨⟨⟨_, hw⟩, _⟩, _⟩
  rw [h] at hw
  exact Bool.noConfusion hw

end BihLaw.Findings.Bih0473
