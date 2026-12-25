import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1824: cantonal laws of Hercegovačko-neretvanski kanton in force before publication: possible outside the rule (Ustav HNK čl. 32 st. 1) vs never (Ustav FBiH čl. V.7 st. 7)

Formalized in MH-1332.

* Ustav Hercegovačko-neretvanskog kantona, čl. 32 st. 1: 'Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali po
  pravilu ne prije nego što budu objavljeni u službenom glasniku Kantona.'
* Ustav Federacije Bosne i Hercegovine, čl. V.7 st. 7: 'Kantonalni zakoni stupaju na snagu kao što je u njima utvrđeno, ali ne prije
  nego što budu objavljeni.'

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette.

Modelling choices.
* Situation: a regulation of the canton, with the days (counted from any fixed day) on which it was adopted, first published in any way
  and published in the canton's gazette. Conduct: the day the regulation sets for its entry into force.
* **'Po pravilu'**: publication comes first as a rule, so not in every case. The text does not say which cases fall outside the rule: an open
  term (`outsideRule`). For those what is left of the sentence is 'stupaju na snagu kao što je u njima utvrđeno': the day the regulation
  sets. In the cases of the rule čl. 32 demands publication in the gazette, and then the two agree (`rule_compatible`).
* Čl. 32 speaks of all 'propisi', the federal rule of 'zakoni': the overlap is laws (`other_regulations_free`).
* The federal text does not name the gazette: any publication counts for it (`published`).
* Priority: two legal orders. Čl. 9 a) of the cantonal Constitution ('djeluje u skladu sa Ustavom Federacije i ovim Ustavom') and čl. V.4
  of the federal one ('Ustavi kantona moraju biti u skladu sa ovim ustavom') state the hierarchy; neither says that čl. 32 gives way, so
  no `yields`. The federal rule is the one to apply; the defect in čl. 32 stays.
-/

namespace BihLaw.Findings.Bih1824

inductive Kind where
  /-- 'zakon' -/
  | law
  /-- Any other 'propis' of the canton. -/
  | other
  deriving Repr, DecidableEq

/-- A regulation of the canton. -/
structure Regulation where
  kind : Kind
  /-- Day of adoption. -/
  adopted : Nat
  /-- Day of the first publication in any way. -/
  published : Nat
  /-- Day of publication in the canton's gazette. -/
  inGazette : Nat
  deriving Repr, DecidableEq

def cantonal : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article := "čl. 32 st. 1" }

def federal : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article := "čl. V.7 st. 7" }

/-- 'po pravilu' in čl. 32 st. 1. `Holds`: the case is one outside the rule. -/
def outsideRule : OpenTerm Regulation :=
  { term := "po pravilu"
    source := cantonal
    decidedBy := "the body that adopts the regulation (for a law, the Assembly of the canton), under constitutional review"
    why := "the text names no case in which a regulation may enter into force before publication" }

/-- Čl. 32 st. 1 (quoted above) outside the rule. Condition encoded: the case is one outside the rule ('po pravilu'). Allowed: the day the
regulation sets, published or not; only days from the adoption on are counted, so nothing here rests on retroactive effect. -/
def asItSets : Norm Regulation Nat :=
  { source := cantonal
    scope := fun r => outsideRule.Holds r
    deontic := .permission fun r day => r.adopted ≤ day }

/-- Čl. 32 st. 1 (quoted above) in the cases of the rule. Compliant: not before publication in the canton's gazette. -/
def gazetteFirst : Norm Regulation Nat :=
  { source := cantonal
    scope := fun r => ¬ outsideRule.Holds r
    deontic := .duty fun r day => r.inGazette ≤ day }

/-- Čl. V.7 st. 7 (quoted above). Condition encoded: a law of the canton. Compliant: not before publication. -/
def neverBefore : Norm Regulation Nat :=
  { source := federal
    scope := fun r => r.kind = .law
    deontic := .duty fun r day => r.published ≤ day }

/-- Witness: a law of the canton adopted on day 0 and published, in the gazette and nowhere earlier, on day 5. -/
def witness : Regulation := { kind := .law, adopted := 0, published := 5, inGazette := 5 }

/-- If the case is one outside the rule, čl. 32 lets the law set the day of its adoption (day 0) for its entry into force; čl. V.7 st. 7
forbids every day before day 5. -/
theorem conflict (h : Determined [outsideRule] witness) : GenuineConflict asItSets neverBefore :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), Norm.applies_of_no_exceptions rfl rfl,
    ⟨0, Nat.le_refl 0, by simp [witness]⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In the cases of the rule nothing collides: who waits for the gazette meets the federal rule too. -/
theorem rule_compatible (r : Regulation) (h : r.published ≤ r.inGazette) : ¬ Collide gazetteFirst neverBefore r :=
  fun hc => hc.2.2 r.inGazette ⟨Nat.le_refl _, h⟩

/-- Regulations other than laws are outside the federal rule. -/
theorem other_regulations_free (r : Regulation) (h : r.kind = .other) : ¬ Collide asItSets neverBefore r :=
  fun hc => Kind.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih1824
