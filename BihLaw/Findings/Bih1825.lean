import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1825: municipal regulations in Hercegovačko-neretvanski kanton in force before publication: possible outside the rule (Ustav HNK čl. 73) vs never (Ustav FBiH čl. VI.5 st. 3)

Formalized in MH-1332.

* Ustav Hercegovačko-neretvanskog kantona, čl. 73: 'Općinski propisi stupaju na snagu kao što je u njima propisano, ali u pravilu ne
  prije nego što budu objavljeni u službenom glasilu općine.'
* Ustav Federacije Bosne i Hercegovine, čl. VI.5 st. 3: 'Općinski propisi stupaju na snagu kao što je u njima propisano ali ne prije nego
  što budu objavljeni.'

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette.

Modelling choices.
* Situation: a regulation of a municipality of the canton, with the days on which it was adopted, first published in any way and published in
  the municipality's gazette. Conduct: the day the regulation sets for its entry into force. Both provisions cover every municipal
  regulation.
* **'U pravilu'**: publication comes first as a rule, so not in every case. The text does not say which cases fall outside the rule: an open
  term (`outsideRule`). For those what is left is 'stupaju na snagu kao što je u njima propisano'. In the cases of the rule the two agree
  (`rule_compatible`).
* The federal text does not name the gazette: any publication counts for it (`published`).
* Priority: two legal orders. Čl. 66 st. 2 of the cantonal Constitution ('Statut općine i drugi propisi moraju biti u skladu sa Ustavom
  Federacije, ovim Ustavom i kantonalnim zakonodavstvom') binds the municipality to both constitutions at once; it states the hierarchy and
  does not say that čl. 73 gives way, so no `yields`. The federal rule is the one to apply; the defect in čl. 73 stays.
-/

namespace BihLaw.Findings.Bih1825

/-- A regulation of a municipality of the canton. -/
structure Regulation where
  /-- Day of adoption. -/
  adopted : Nat
  /-- Day of the first publication in any way. -/
  published : Nat
  /-- Day of publication in the municipality's gazette. -/
  inGazette : Nat
  deriving Repr, DecidableEq

def cantonal : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article := "čl. 73" }

def federal : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article := "čl. VI.5 st. 3" }

/-- 'u pravilu' in čl. 73. `Holds`: the case is one outside the rule. -/
def outsideRule : OpenTerm Regulation :=
  { term := "u pravilu"
    source := cantonal
    decidedBy := "the municipal council that adopts the regulation, under constitutional review"
    why := "the text names no case in which a regulation may enter into force before publication" }

/-- Čl. 73 (quoted above) outside the rule. Condition encoded: the case is one outside the rule ('u pravilu'). Allowed: the day the
regulation sets, published or not; only days from the adoption on are counted, so nothing here rests on retroactive effect. -/
def asItSets : Norm Regulation Nat :=
  { source := cantonal
    scope := fun r => outsideRule.Holds r
    deontic := .permission fun r day => r.adopted ≤ day }

/-- Čl. 73 (quoted above) in the cases of the rule. Compliant: not before publication in the municipality's gazette. -/
def gazetteFirst : Norm Regulation Nat :=
  { source := cantonal
    scope := fun r => ¬ outsideRule.Holds r
    deontic := .duty fun r day => r.inGazette ≤ day }

/-- Čl. VI.5 st. 3 (quoted above). No condition beyond being a municipal regulation. Compliant: not before publication. -/
def neverBefore : Norm Regulation Nat :=
  { source := federal
    scope := fun _ => True
    deontic := .duty fun r day => r.published ≤ day }

/-- Witness: a municipal council's decision on a local tax, adopted on day 0 and published, in the gazette and nowhere earlier, on day 7. -/
def witness : Regulation := { adopted := 0, published := 7, inGazette := 7 }

/-- If the case is one outside the rule, čl. 73 lets the decision set the day of its adoption (day 0) for its entry into force; čl. VI.5
st. 3 forbids every day before day 7. -/
theorem conflict (h : Determined [outsideRule] witness) : GenuineConflict asItSets neverBefore :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)), Norm.applies_of_no_exceptions rfl trivial,
    ⟨0, Nat.le_refl 0, by simp [witness]⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In the cases of the rule nothing collides: who waits for the gazette meets the federal rule too. -/
theorem rule_compatible (r : Regulation) (h : r.published ≤ r.inGazette) : ¬ Collide gazetteFirst neverBefore r :=
  fun hc => hc.2.2 r.inGazette ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih1825
