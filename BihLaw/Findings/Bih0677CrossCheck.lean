import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0677, cross-check (MH-1108)

Second formalization, written without reading `BihLaw.Findings.Bih0677` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text of the Закон о здравственој заштити Тузланског
кантона (Službene novine Tuzlanskog kantona 12/25, 2/26) in `corpus/`.

**The texts**, čl. 140 (Одобрење специјализације), whole:

* st. 1: "Специјализација се може одобрити здравственом раднику и здравственом сараднику који имају издато одобрење
  за самосталан рад, те …" (who may be granted one);
* st. 2: "Одобрење за специјализацију, односно субспецијализацију даје надлежни орган на основу годишњег плана
  потребних специјализација и субспецијализација." (the grant);
* st. 3: "Одобрење из става (3) овог члана издаје се рјешењем против којег није допуштена жалба, већ се против тог
  рјешења може покренути управни спор." (form and remedy).

Outside it, čl. 146 st. 1 lets a person ask for a specialisation "на лични захтјев": an approval under that article,
not under a paragraph of "овог члана". 2/26 added only the reference to čl. 140 st. 2 in čl. 220 (which body is
"надлежни орган"); čl. 140 st. 3 is as 12/25 printed it.

**The reading.** An "одобрење из става (n) овог члана" is an approval which that paragraph provides for: one it says
is given or may be given. st. 1 and st. 2 do (`Osnov.predvidjaOdobrenje`); st. 1 is counted generously. st. 3 says of
an approval already identified by its reference in what form it is issued and what remedy lies against it; it says of
no approval that it is given, to whom, by whom or on what basis. So no approval is one "из става (3)".

**Reading not taken** (`mention_reading_live`): "из става (3)" as "mentioned in paragraph 3". On it st. 3 speaks of
the approval st. 3 speaks of, which selects nothing: every approval would fit. Where the act
refers to a paragraph it means what the paragraph itself lays down (čl. 106 st. 2 "дјелатности из става (1)").
-/

namespace BihLaw.Findings.Bih0677CrossCheck

open BihLaw

/-- The provision an approval is given under. -/
inductive Osnov where
  | st1
  | st2
  | st3
  /-- a provision outside čl. 140 (čl. 146, another act) -/
  | izvanClana
  deriving DecidableEq, Repr

/-- The provision says that an approval is given or may be given. Only čl. 140 st. 3 is `false`. -/
def Osnov.predvidjaOdobrenje : Osnov → Bool
  | .st3 => false
  | _ => true

/-- An approval of a specialisation or subspecialisation. -/
structure Odobrenje where
  osnov : Osnov
  /-- an approval is given only under a provision that provides for one -/
  predvidjeno : osnov.predvidjaOdobrenje = true

/-- How the approval is issued and what may be done against it. -/
structure Postupanje where
  rjesenje : Bool
  zalbaDopustena : Bool
  upravniSporDopusten : Bool

/-- čl. 140 st. 3, for the approvals `koja` selects. Consequence: issued by a rješenje, no appeal, an administrative
dispute open. -/
def pravilo (koja : Odobrenje → Prop) : Norm Odobrenje Postupanje :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Закон о здравственој заштити Тузланског кантона"
        gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26"
        article := "čl. 140 st. 3" }
    enacted := 20250821
    scope := koja
    deontic := .duty fun _ c => c.rjesenje = true ∧ c.zalbaDopustena = false ∧ c.upravniSporDopusten = true }

/-- The rule as printed: approvals "из става (3) овог члана". -/
def rule : Norm Odobrenje Postupanje := pravilo fun o => o.osnov = .st3

/-- st. 3 provides for no approval, so no approval is one from st. 3: the rule on form and remedy applies to
nothing. -/
theorem defect : DeadRule rule := by
  intro o h
  have hp := o.predvidjeno
  rw [show o.osnov = .st3 from h] at hp
  cases hp

/-- Control: referring to st. 2, the rule is live. -/
theorem repaired_live : ¬ DeadRule (pravilo fun o => o.osnov = .st2) :=
  not_deadRule_of_scope (s := (⟨.st2, rfl⟩ : Odobrenje)) rfl

/-- The reading not taken (the approval st. 3 merely mentions, that is any approval of čl. 140) is live. -/
theorem mention_reading_live : ¬ DeadRule (pravilo fun o => o.osnov ≠ .izvanClana) :=
  not_deadRule_of_scope (s := (⟨.st2, rfl⟩ : Odobrenje)) (fun h => by cases h)

end BihLaw.Findings.Bih0677CrossCheck
