import BihLaw.Defects

/-!
# BIH-0677: the rješenje and the remedy for the "Одобрење из става (3) овог члана", written in st. 3 itself

Tuzlanski kanton, Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26; 2/26
applied in `corpus/`, no official consolidated text), čl. 140 (Одобрење специјализације). Formalized in MH-738.

* St. 1: "Специјализација се може одобрити здравственом раднику и здравственом сараднику који имају …" (who may get it).
* St. 2: "Одобрење за специјализацију, односно субспецијализацију даје надлежни орган на основу годишњег плана потребних
  специјализација и субспецијализација."
* St. 3: "Одобрење из става (3) овог члана издаје се рјешењем против којег није допуштена жалба, већ се против тог рјешења
  може покренути управни спор."

**The reading.** 'из става (3)' is read as written, as 'iz stava (3)' in BIH-0145: an approval another provision, numbered
(3), provides for. St. 3 only fixes the form of, and the remedy against, an approval it takes as given; it says of no one
that he gives an approval. Reading the self-reference as 'any approval issued as st. 3 says' would be circular: whether an
approval is under the rule would depend on the rule already applying to it. The intended paragraph is st. 2 (the federal
čl. 154 st. 6, copied here, cites its st. 3 and 4, which provide for the approvals); with it the rule has cases
(`repaired_live`).

Modelling choices.
* A situation is an approval of a specialisation or subspecialisation given under čl. 140, with the paragraph that provides for
  it. St. 1 is admitted as such a paragraph too ("може одобрити"), which favours the rule.
* Conduct: the form of the approval and whether an appeal is admitted.
-/

namespace BihLaw.Findings.Bih0677

open BihLaw

/-- The paragraphs of čl. 140. -/
inductive Paragraph where
  | st1 | st2 | st3
  deriving DecidableEq

/-- Whether the paragraph provides for the giving of an approval: st. 1 'може одобрити', st. 2 'одобрење … даје надлежни
орган'; st. 3 gives none. -/
def Paragraph.providesApproval : Paragraph → Prop
  | .st1 => True
  | .st2 => True
  | .st3 => False

/-- An approval of a specialisation or subspecialisation, with the paragraph it is given under. -/
structure Approval where
  basis : Paragraph
  provided : basis.providesApproval

/-- How the approval is issued. -/
structure Issue where
  byRjesenje : Bool
  appealAdmitted : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- čl. 140 st. 3 (quoted above), with the paragraph it cites as a parameter: `form .st3` is the rule as written.

Condition encoded: the approval is one from the cited paragraph ("Одобрење из става (3) овог члана"). Compliant: it is
issued by a rješenje against which no appeal is admitted. -/
def form (ref : Paragraph) : Norm Approval Issue :=
  { source := src "čl. 140 st. 3",
    enacted := 20250821,
    scope := fun a => a.basis = ref,
    deontic := .duty fun _ i => i.byRjesenje = true ∧ i.appealAdmitted = false }

/-- St. 3 provides for no approval, so no approval is 'из става (3)' and the rule has no case. -/
theorem defect : DeadRule (form .st3) := by
  intro ⟨b, h⟩ hb
  have hb' : b = .st3 := hb
  subst hb'
  exact h

/-- Control: read with 'из става (2)', the rule governs every approval the competent body gives under the annual plan. -/
theorem repaired_live : ¬ DeadRule (form .st2) :=
  not_deadRule_of_scope (s := ⟨.st2, trivial⟩) rfl

end BihLaw.Findings.Bih0677
