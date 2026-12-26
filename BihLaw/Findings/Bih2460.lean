import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2460: the measure for a light breach of a head of a basic organisational unit of the Indirect Taxation Authority: imposed by the disciplinary commission (rulebook čl. 37 st. 4, čl. 42 st. 1) vs by the competent head (Zakon o Upravi za indirektno oporezivanje čl. 61 st. 1)

Formalized in MH-1851. P = the rulebook (Službeni glasnik BiH 6/20), ZU = the law on the Authority (89/05).

* ZU čl. 61 st. 1: 'Disciplinske mjere za lakše povrede službene dužnosti izriče nadležni rukovodilac.' St. 2: 'Disciplinske mjere za teže
  povrede službene dužnosti izriče prvostepena disciplinska komisija.'
* P čl. 37 st. 3: 'Disciplinski postupak za lakšu povredu službene dužnosti protiv rukovodioca osnovne organizacione jedinice, rješenjem
  pokreće direktor …'. St. 4: 'Disciplinski postupak iz stava (3) ovog člana provodi prvostepena disciplinska komisija.' Čl. 42 st. 1 repeats it.
* P čl. 38 st. 2: 'lice nadležno za provođenje postupka donosi odluku o disciplinskoj odgovornosti zaposlenog'; čl. 40: the decision
  contains 'disciplinsku mjeru koja se izriče'.

Readings.
* **Conducting and imposing.** P says 'provodi', ZU 'izriče'. By P čl. 38 st. 2 and čl. 40 whoever conducts the procedure for a light breach
  also decides and imposes the measure, so in P the commission imposes it.
* **Delegation.** ZU čl. 57 st. 4 leaves to the rulebook 'organi za vođenje postupka'. ZU čl. 61 itself says who imposes the measure, by class of
  breach and without 'ako Pravilnikom nije drugačije određeno'; the delegation is no `yields` clause for that.
* **The director's own power.** P čl. 37 st. 2 lets the director conduct the procedure for a light breach 'protiv svakog zaposlenog'. St. 3 and 4 are
  the special rule for heads of basic units. The scope below needs a procedure the director opened under st. 3.
-/

namespace BihLaw.Findings.Bih2460

open BihLaw

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

def authorityLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- A disciplinary case against a member of staff, at the point where a measure is imposed at first instance. -/
structure Case where
  /-- 'lakša povreda službene dužnosti' (otherwise a serious one) -/
  light : Bool
  /-- the employee is a 'rukovodilac osnovne organizacione jedinice' -/
  headOfBasicUnit : Bool
  /-- the director opened the procedure by a decision under P čl. 37 st. 3 -/
  openedByDirector : Bool

/-- Who imposes the measure. -/
inductive Body where
  /-- 'nadležni rukovodilac': for the head of a sector the director, to whom they answer (ZU čl. 24, čl. 26 st. 2) -/
  | competentHead
  /-- 'prvostepena disciplinska komisija' -/
  | commission
  deriving DecidableEq

/-- P čl. 37 st. 4 and čl. 42 st. 1, with čl. 38 st. 2 and čl. 40 (quoted above). Conditions: a light breach; of the head of a basic
organisational unit; the procedure opened under st. 3. -/
def commissionImposes : Norm Case Body :=
  { source := rulebook "čl. 37 st. 4, čl. 42 st. 1"
    enacted := 20200205
    scope := fun c => c.light = true ∧ c.headOfBasicUnit = true ∧ c.openedByDirector = true
    deontic := .duty fun _ b => b = .commission }

/-- ZU čl. 61 st. 1 (quoted above). Condition: a light breach, whoever committed it. -/
def headImposes : Norm Case Body :=
  { source := authorityLaw "čl. 61 st. 1"
    enacted := 20051224
    scope := fun c => c.light = true
    deontic := .duty fun _ b => b = .competentHead }

def witness : Case := ⟨true, true, true⟩

/-- Witness: the director opens a procedure for a light breach against the head of a sector, and a measure is imposed. By the rulebook the
commission imposes it, by the law the competent head. A bylaw against its law: *lex superior* names the norm to apply but does not cure the
bylaw. -/
theorem conflict : GenuineConflict commissionImposes headImposes :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a serious breach the two acts do not collide (ZU čl. 61 st. 2 names the commission too). -/
theorem no_collision_serious (c : Case) (h : c.light = false) : ¬ Collide commissionImposes headImposes c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih2460
