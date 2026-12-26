import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2444: basic salary of a Bosansko-podrinjski police officer when the point is not 1: base x point x coefficient (KU čl. 32 st. 1, 31 st. 2) vs base x coefficient (ZPS čl. 98 st. 1)

Formalized in MH-1838. The canton's decree has the same rule (BIH-2423).

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"):
* čl. 32 st. 1: 'Osnovna plaća utvrđuje se množenjem osnovice za plaću iz člana 31. ovog Kolektivnog ugovora i boda za obračun plaće sa utvrđenim koeficijentom
  platnog razreda.'
* čl. 31 st. 2: 'Pored osnovice za obračun plaće koristit će se i bod za obračun plaće koji se utvrđuje Zakonom o izvršavanju budžeta za svaku budžetsku godinu …'
* čl. 32 st. 3: 'U slučaju da množenjem utvrđene osnovice za obračun plaće i pripadajućeg koeficijenta platnog razreda osnovna plaća iznosi manje od 50% prosječne
  plaće iz stava (2) ovog člana, uposleniku se isplaćuje plaća u skladu sa osnovnom plaćom utvrđenom u navedenom postotku.'
* čl. 3 st. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu radno-pravne odnose za uposlenike se
  primjenjuje najpovoljnije pravo.'
* čl. 71 st. 1 and 3, 73: applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; "ZPS"):
* čl. 98 st. 1: 'Osnovnu plaću policijskog službenika određuje osnovica iz člana 97. Stav (1) ovog Zakona pomnožena sa vrijednošću koeficijenta platnog razreda iz
  člana 97. stav (3) ovog Zakona.'
* čl. 97 st. 1: 'Obračun plaća za policijske službenike vrši se prema zajedničkoj osnovici plaća, koja je ista za sve policijske službenike i koju određuje Vlada Kantona.'
* čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori kojima se uređuju prava i obaveze iz radnih odnosa primjenjuju se na
  policijskog službenika ukoliko nije drugačije određeno ovim Zakonom.'

Zakon o izvršenju Budžeta … za 2026. godinu (13/25, 1/26), čl. 35: base 450 KM (st. 2); a point of 1.0 for coefficients above 2,90 (st. 3) and 1.03 from 2,60 to 2,90 (st. 4),
from 1. 1. to 31. 12. 2026 (st. 5). Its last paragraph leaves the salaries of police officers to the acts that regulate them.

**The two clauses**, decided as in MH-1070 (`docs/method/conflicts.md`, "A collective agreement against a law").
* KU čl. 3 st. 2 stands in the lower act (FBiH Zakon o radu čl. 141 st. 1: 'u skladu sa zakonom i drugim propisima'), so it cannot put the agreement before a law
  that gives less: encoded as `overrides`, without effect across ranks. Where the law gives more, the agreement itself gives way: encoded as an exception.
* ZPS čl. 108 names the law as the norm to apply, as the hierarchy does (`law_prevails`), and does not cure the lower rule. Read instead as an exception that takes
  such cases out of the agreement, nothing collides (`not_genuine_if_excluded`).

**Is the point a part of the base?** No, as decided in BIH-2423: the agreement sets it 'pored osnovice', and the points of 2026 differ by coefficient, while the law's base is
'ista za sve policijske službenike' (`no_common_base`). A point equal for all could be read into the base; then nothing collides (`compatible_if_point_in_base`).

**Does the budget law order the multiplication for police officers?** It is read as not doing so, for the reasons in BIH-2423. If it did, it would be the later law with a
clause of priority (čl. 82), and nothing would remain (`not_genuine_if_budget_law_orders`).

Modelling choices: as in BIH-2423. Amounts in 1/10 000 KM. The base is one figure for both: the law lets the Government set it, the agreement takes that of the budget law.
-/

namespace BihLaw.Findings.Bih2444

open BihLaw

/-- One month's pay data of a full-time officer on a post of the own rank, for a month in which the agreement applies. -/
structure Month where
  /-- the latest published average net salary in the Federation, in KM -/
  average : Nat
  /-- 'osnovica', in KM -/
  base : Nat
  /-- 'bod za obračun plaće', in hundredths -/
  point : Nat
  /-- the coefficient of the rank, in hundredths (KU čl. 34) -/
  coefficient : Nat
  deriving Repr

/-- KU čl. 32 st. 1: base times point times coefficient. -/
def withPoint (m : Month) : Nat := m.base * m.point * m.coefficient

/-- ZPS čl. 98 st. 1: base times coefficient. -/
def withoutPoint (m : Month) : Nat := m.base * 100 * m.coefficient

def agreementAct : String := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := agreementAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def lawAct : String := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := lawAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 32 st. 3 (quoted above): the product is below 50 % of the average. -/
def floorPaid : Exception Month :=
  { source := agreementSource "čl. 32 st. 3", holds := fun m => withPoint m < 5000 * m.average }

/-- KU čl. 3 st. 2 (quoted above): the law gives more (a point below 1). -/
def betterRight : Exception Month :=
  { source := agreementSource "čl. 3 st. 2", holds := fun m => withPoint m < withoutPoint m }

/-- KU čl. 32 st. 1 with čl. 31 st. 2 (quoted above).

Conditions: a police officer on a post of the own rank while the agreement applies (the situation type); čl. 32 st. 3 and čl. 3 st. 2 as exceptions. -/
def agreement : Norm Month Nat :=
  { source := agreementSource "čl. 32 st. 1"
    enacted := 20260204
    scope := fun _ => True
    exceptions := [floorPaid, betterRight]
    overrides := fun src => src.act = lawAct
    deontic := .duty fun m c => c = withPoint m }

/-- ZPS čl. 98 st. 1 with čl. 97 st. 1 (quoted above).

Conditions: a police officer of the canton (the situation type). The law has no floor. -/
def law : Norm Month Nat :=
  { source := lawSource "čl. 98 st. 1"
    enacted := 20191113
    scope := fun _ => True
    deontic := .duty fun m c => c = withoutPoint m }

/-- A policajac (2,70) in 2026: base 450 KM, point 1,03. The average of 1.700 KM matters for the floor only. -/
def witness : Month := { average := 1700, base := 450, point := 103, coefficient := 270 }

/-- The two collide whenever the point is above 1, base and coefficient are not zero and the agreement's floor is not reached. -/
theorem collide_of_point (m : Month) (hp : 100 < m.point) (hb : 0 < m.base) (hk : 0 < m.coefficient) (hf : 5000 * m.average ≤ withPoint m) :
    Collide agreement law m := by
  have hlt : withoutPoint m < withPoint m :=
    Nat.mul_lt_mul_of_pos_right (Nat.mul_lt_mul_of_pos_left hp hb) hk
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he hh
    rcases List.mem_cons.1 he with e' | he
    · subst e'
      exact Nat.not_lt.2 hf hh
    · have e' := List.mem_singleton.1 he
      subst e'
      exact Nat.lt_asymm hlt hh
  · intro c ⟨h₁, h₂⟩
    have e₁ : c = withPoint m := h₁
    have e₂ : c = withoutPoint m := h₂
    omega

theorem conflict_at_witness : Collide agreement law witness := collide_of_point witness (by decide) (by decide) (by decide) (by decide)

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A policajac in 2026: 1.251,45 KM by the agreement, 1.215 KM by the law. One basic salary is fixed. The agreement stands below the law, so no reconciling rule
decides. -/
theorem conflict : GenuineConflict agreement law := ⟨witness, conflict_at_witness, unsettled⟩

theorem amounts : withPoint witness = 12514500 ∧ withoutPoint witness = 12150000 := by decide

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    conflict_at_witness.2.1 conflict_at_witness.1).2

/-- Control, the other reading of ZPS čl. 108: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Month Nat :=
  { agreement with exceptions := [{ source := lawSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- With the points of 2026 no common base `b` (in hundredths of a KM) gives both a policajac (2,70, point 1,03) and a narednik (3,10, point 1) the agreement's
amounts: the point cannot be a part of a base that is 'ista za sve policijske službenike'. -/
theorem no_common_base (b : Nat) : ¬ (b * 270 = 450 * 103 * 270 ∧ b * 310 = 450 * 100 * 310) := by
  omega

/-- Control: with a point of 1 the two amounts are the same. -/
theorem no_collision_point_one (m : Month) (h : m.point = 100) : ¬ Collide agreement law m := by
  intro ⟨_, _, hc⟩
  refine hc (withoutPoint m) ⟨?_, rfl⟩
  show m.base * 100 * m.coefficient = m.base * m.point * m.coefficient
  rw [h]

/-- The reading not taken: the law's 'osnovica' is the base with the point in it. -/
def lawPointInBase : Norm Month Nat :=
  { law with deontic := .duty fun m c => c = withPoint m }

theorem compatible_if_point_in_base (m : Month) : ¬ Collide agreement lawPointInBase m :=
  fun ⟨_, _, hc⟩ => hc (withPoint m) ⟨rfl, rfl⟩

/-- The reading not taken: the law gives only the least the officer gets. -/
def lawMinimum : Norm Month Nat :=
  { law with deontic := .duty fun m c => withoutPoint m ≤ c }

theorem compatible_if_minimum (m : Month) : ¬ Collide agreement lawMinimum m := by
  intro ⟨ha, _, hc⟩
  exact hc (withPoint m) ⟨rfl, Nat.not_lt.1 (ha.2 betterRight (by simp [agreement]))⟩

/-- The reading not taken: the budget law itself orders the multiplication for police officers and takes the case out of ZPS čl. 98. -/
def lawUnderBudgetLaw : Norm Month Nat :=
  { law with exceptions := [
      { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                    act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
                    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 35 st. 3–4, 82" }
        holds := fun _ => True }] }

theorem not_genuine_if_budget_law_orders : ¬ GenuineConflict agreement lawUnderBudgetLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2444
