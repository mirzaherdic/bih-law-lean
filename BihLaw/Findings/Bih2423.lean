import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2423: basic salary of a Bosansko-podrinjski police officer when the point is not 1: base x point x coefficient (decree čl. 7 st. 1, 6 st. 3) vs base x coefficient (police officials law čl. 98 st. 1)

Formalized in MH-1833.

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"):
* čl. 7 st. 1: the basic salary 'utvrđuje se množenjem osnovice za obračun plaće i boda za obračun plaće iz člana 6. ove Uredbe sa vrijednosti koeficijenta
  platnog razreda u koji je razvrstan čin policijskog službenika.'
* čl. 6 st. 3: 'Pored osnovice za obračun plaće koristi se i bod za obračun plaće koji se utvrđuje zakonom o izvršavanju budžeta za svaku budžetsku godinu …'
* čl. 7 st. 3: below 50 % of the average net salary in the Federation that percentage is paid instead.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; "ZPS"):
* čl. 98 st. 1: 'Osnovnu plaću policijskog službenika određuje osnovica iz člana 97. Stav (1) ovog Zakona pomnožena sa vrijednošću koeficijenta platnog
  razreda iz člana 97. stav (3) ovog Zakona.'
* čl. 97 st. 1: 'Obračun plaća za policijske službenike vrši se prema zajedničkoj osnovici plaća, koja je ista za sve policijske službenike i koju određuje
  Vlada Kantona.'

Zakon o izvršenju Budžeta … za 2026. godinu (13/25, 1/26), čl. 35: base 450 KM (st. 2); 'Za uposlenike čiji je koeficijent veći od 2,90 utvrđuje se bod … u iznosu
od 1.0.' (st. 3); 'Za uposlenike čiji je koeficijent od 2,60 do 2,90 utvrđuje se bod … u iznosu od 1.03.' (st. 4). Its last paragraph leaves the salaries of police
officers to the acts that regulate them; the decree is what brings the point to them.

**Is the point a part of the base?** No, on two grounds.
* The decree sets it 'pored osnovice', as a second figure with its own rule.
* The base of the ZPS is one 'za sve policijske službenike'. The points of 2026 differ by coefficient, and no single base gives both a policajac and a narednik
  what the decree gives them (`no_common_base`). A point equal for all could be read into the base; then nothing collides (`compatible_if_point_in_base`), but
  the decree does not limit itself to such a point.

**Does the budget law order the multiplication?** It would then be a later law of the same rank, with a clause of priority (čl. 82), and would take the case out of
ZPS čl. 98 (`not_genuine_if_budget_law_orders`). It is not read so: čl. 35 st. 2 sets the base for the employees of st. 1, those under the pay law for the
authorities, and the last paragraph sends the police to their own acts. This is a reading of the whole article: st. 3 and 4 say 'uposlenike' without more.

Modelling choices.
* Situation: one month's pay data of a full-time officer on a post of the own rank (so decree čl. 7 st. 5–6 do not apply), before the increase for years of service.
* Amounts are in 1/10 000 KM: base (KM) x point (hundredths) x coefficient (hundredths) is exact. Conduct: the amount fixed as basic salary.
* The base is the same figure in both: ZPS čl. 97 st. 1 lets the Government set it, and the Government's decree takes that of the budget law.
* `enacted` of the decree is the day it entered into force; dates do not decide across ranks.
-/

namespace BihLaw.Findings.Bih2423

open BihLaw

/-- One month's pay data of a full-time officer on a post of the own rank. -/
structure Month where
  /-- the latest published average net salary in the Federation, in KM -/
  average : Nat
  /-- 'osnovica', in KM -/
  base : Nat
  /-- 'bod za obračun plaće', in hundredths -/
  point : Nat
  /-- the coefficient of the rank, in hundredths (decree čl. 8) -/
  coefficient : Nat
  deriving Repr

/-- An amount in 1/10 000 KM. -/
abbrev Amount := Nat

/-- Decree čl. 7 st. 1: base times point times coefficient. -/
def withPoint (m : Month) : Amount := m.base * m.point * m.coefficient

/-- ZPS čl. 98 st. 1: base times coefficient. -/
def withoutPoint (m : Month) : Amount := m.base * 100 * m.coefficient

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article }

/-- Decree čl. 7 st. 3 (quoted above): the product is below 50 % of the average. -/
def floorPaid : Exception Month :=
  { source := decreeSource "čl. 7 st. 3", holds := fun m => withPoint m < 5000 * m.average }

/-- Decree čl. 7 st. 1 with čl. 6 st. 3 (quoted above).

Conditions: a police officer of the canton on a post of the own rank (the situation type); st. 3 as an exception. -/
def decree : Norm Month Amount :=
  { source := decreeSource "čl. 7 st. 1"
    enacted := 20220716
    scope := fun _ => True
    exceptions := [floorPaid]
    deontic := .duty fun m c => c = withPoint m }

/-- ZPS čl. 98 st. 1 with čl. 97 st. 1 (quoted above).

Conditions: a police officer of the canton (the situation type). The law has no floor. -/
def law : Norm Month Amount :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
                article := "čl. 98 st. 1" }
    enacted := 20191113
    scope := fun _ => True
    deontic := .duty fun m c => c = withoutPoint m }

/-- A policajac (2,70) in 2026: base 450 KM, point 1,03. The average of 1.700 KM is for illustration; half of it is far below the salary. -/
def witness : Month := { average := 1700, base := 450, point := 103, coefficient := 270 }

/-- The two collide whenever the point is not 1, the base and the coefficient are not zero and the decree's floor is not reached. -/
theorem collide_of_point (m : Month) (hp : m.point ≠ 100) (hb : 0 < m.base) (hk : 0 < m.coefficient) (hf : 5000 * m.average ≤ withPoint m) :
    Collide decree law m := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he hh
    have e' := List.mem_singleton.1 he
    subst e'
    exact Nat.not_lt.2 hf hh
  · intro c ⟨h₁, h₂⟩
    have e : m.base * m.point * m.coefficient = m.base * 100 * m.coefficient := Eq.trans (Eq.symm h₁) h₂
    exact hp (Nat.eq_of_mul_eq_mul_left hb (Nat.eq_of_mul_eq_mul_right hk e))

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A policajac in 2026: 1.251,45 KM by the decree, 1.215 KM by the law. One basic salary is fixed. The decree stands below the law, so no reconciling rule
decides. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of_point witness (by decide) (by decide) (by decide) (by decide), unsettled⟩

theorem amounts : withPoint witness = 12514500 ∧ withoutPoint witness = 12150000 := by decide

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decree witness :=
  (superior_beats_posterior (a := law) (b := decree) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial)
    (collide_of_point witness (by decide) (by decide) (by decide) (by decide)).1).2

/-- With the points of 2026 no common base `b` (in hundredths of a KM) gives both a policajac (2,70, point 1,03) and a narednik (3,10, point 1) the decree's
amounts: the point cannot be a part of a base that is 'ista za sve policijske službenike'. -/
theorem no_common_base (b : Nat) : ¬ (b * 270 = 450 * 103 * 270 ∧ b * 310 = 450 * 100 * 310) := by
  omega

/-- Control: with a point of 1 the two amounts are the same. -/
theorem no_collision_point_one (m : Month) (h : m.point = 100) : ¬ Collide decree law m := by
  intro ⟨_, _, hc⟩
  refine hc (withoutPoint m) ⟨?_, rfl⟩
  show m.base * 100 * m.coefficient = m.base * m.point * m.coefficient
  rw [h]

/-- The reading not taken: the law's 'osnovica' is the base with the point in it. -/
def lawPointInBase : Norm Month Amount :=
  { law with deontic := .duty fun m c => c = withPoint m }

theorem compatible_if_point_in_base (m : Month) : ¬ Collide decree lawPointInBase m :=
  fun ⟨_, _, hc⟩ => hc (withPoint m) ⟨rfl, rfl⟩

/-- The reading not taken: the budget law itself orders the multiplication for police officers and, as the later law with a clause of priority, takes the case out
of ZPS čl. 98. -/
def lawUnderBudgetLaw : Norm Month Amount :=
  { law with exceptions := [
      { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                    act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
                    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 35 st. 3–4, 82" }
        holds := fun _ => True }] }

theorem not_genuine_if_budget_law_orders : ¬ GenuineConflict decree lawUnderBudgetLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2423
