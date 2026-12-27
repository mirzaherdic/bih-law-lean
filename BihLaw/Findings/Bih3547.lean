import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3547: a judge of the Constitutional Court of BiH who turned 70 before a successor is elected (Pravila čl. 99a st. 1 vs Ustav BiH čl. VI st. 1 tač. c)

Formalized in MH-2437.

* Pravila čl. 99a st. 1: 'Izuzetno, ukoliko nadležni organ ne izabere sudiju do dana prestanka mandata sudije zbog starosne dobi, taj sudija će nastaviti
  vršiti sudijsku dužnost sve dok nadležni organ ne izabere novog sudiju u smislu člana 99. ovih pravila i dok novoizabrani sudija ne preuzme dužnost u
  skladu sa članom 82. ovih pravila.'
* Ustav BiH čl. VI st. 1 tač. c: 'Sudije koje će biti imenovani nakon prvog saziva služiće do navršenih 70 godina života, izuzev ako podnesu ostavku ili
  budu s razlogom razriješeni na osnovu konsenzusa ostalih sudija.'

Text: the Rules from the consolidated text 94/14 with 47/23 and 41/24 applied by the project; the Constitution from the Constitutional Court's Bosnian
text, a translation (the English original is not in the corpus).

**Two readings of tač. c** (`Reading`).
* `term`, taken: the judge serves until 70 and no longer. The sentence says how long a judge is one, and its only exceptions end the office earlier. Before it
  the same tač. fixes the term of the first judges at five years, and tač. d speaks of the appointments after that period. The Rules read it so too: čl. 99
  st. 4 speaks of the judge 'kojem dužnost prestaje zbog godina starosti', čl. 99a st. 2 of a term that is 'produžen'.
* `guarantee`: it only protects the judge until 70 and leaves open what follows. Nothing then collides (`no_collision_if_guarantee`).
-/

namespace BihLaw.Findings.Bih3547

/-- A provision of the Rules. Čl. VI st. 2 tač. b of the Constitution is their authority. -/
def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravila Ustavnog suda Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    article }

/-- A provision of the Constitution of BiH. -/
def constitution (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution,
    act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
    article }

/-- A judge on a given day. Suspension (Pravila čl. 97 st. 4) is left out of the situations: it does not end the office and neither text here speaks of it. -/
structure Judge where
  firstComposition : Bool
  turned70 : Bool
  /-- By the day the term ended because of age the competent body had elected a successor. -/
  electedInTime : Bool
  successorElected : Bool
  successorTookOver : Bool
  resigned : Bool
  dismissed : Bool
  deriving Repr, DecidableEq

inductive Office where
  | serves
  | doesNotServe
  deriving Repr, DecidableEq

/-- Pravila čl. 99a st. 1 (quoted above). Conditions encoded: the term ended because of age ('zbog starosne dobi', 70 for a judge appointed after the
first composition, so the first composition with its five years is left out); no successor elected by that day; not yet both elected and in office; the judge
has neither resigned nor been dismissed (čl. 98, 99 st. 2, which end the office on their own). Compliant: the judge goes on. -/
def goesOn : Norm Judge Office :=
  { source := rules "čl. 99a st. 1"
    scope := fun j => j.firstComposition = false ∧ j.turned70 = true ∧ j.electedInTime = false ∧
      ¬ (j.successorElected = true ∧ j.successorTookOver = true) ∧ j.resigned = false ∧ j.dismissed = false
    deontic := .duty fun _ c => c = .serves }

inductive Reading where
  | term
  | guarantee
  deriving Repr, DecidableEq

/-- The office the Constitution gives still runs. -/
def Judge.withinTerm (j : Judge) : Prop := j.turned70 = false ∧ j.resigned = false ∧ j.dismissed = false

/-- Ustav BiH čl. VI st. 1 tač. c, third sentence (quoted above). Condition encoded: appointed after the first composition. The two exceptions
('izuzev ako') end the term earlier and are part of `withinTerm`. -/
def untilSeventy (r : Reading) : Norm Judge Office :=
  { source := constitution "čl. VI st. 1 tač. c"
    scope := fun j => j.firstComposition = false
    deontic := .duty fun j c => match r with
      | .term => c = .serves ↔ j.withinTerm
      | .guarantee => j.withinTerm → c = .serves }

/-- A judge appointed later turned 70 yesterday; the parliament has elected nobody. -/
def noSuccessor : Judge :=
  { firstComposition := false, turned70 := true, electedInTime := false, successorElected := false, successorTookOver := false,
    resigned := false, dismissed := false }

/-- The judge of `noSuccessor` has to go on under čl. 99a and is no longer a judge under čl. VI st. 1 tač. c. -/
theorem conflict : GenuineConflict goesOn (untilSeventy .term) := by
  refine ⟨noSuccessor, ⟨Norm.applies_of_no_exceptions rfl (by simp [goesOn, noSuccessor]), Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact absurd (h2.1 h1).1 (by decide)

/-- The Constitution is the norm to apply; that names the winner and does not cure the Rules. -/
theorem constitution_superior (r : Reading) : PrevailsBy .superior (untilSeventy r) goesOn :=
  ⟨.inl ⟨rfl, by cases r <;> decide⟩, fun h => h⟩

/-- Control: if the sentence only guaranteed the office until 70, going on would meet both texts. -/
theorem no_collision_if_guarantee (j : Judge) : ¬ Collide goesOn (untilSeventy .guarantee) j :=
  fun h => h.2.2 .serves ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3547
