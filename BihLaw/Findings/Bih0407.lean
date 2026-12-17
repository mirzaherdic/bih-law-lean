import BihLaw.Defects

/-!
# BIH-0407: a project coordinator appointed by "правно лице из члана 110. став 7.", a paragraph that names no legal person

Republika Srpska, Закон о уређењу простора и грађењу (Službeni glasnik Republike Srpske 40/13, 2/15, 106/15,
3/16, 104/18, 84/19; amendments applied in `corpus/`, no official consolidated text), čl. 111 st. 5: where several
legal persons take part in making the technical documentation, "правно лице из члана 110. став 7." must appoint a
project coordinator. 84/19 čl. 15 inserted a new st. 5 into čl. 110 ("Досадашњи ст. 5, 6. и 7. постају ст. 6, 7.
и 8.") and left čl. 111 st. 5 as it was. Since then čl. 110 st. 7 gives a natural person (higher education, work
experience, the professional examination) the status of associate designer; the legal person that engages other
licensed legal persons by contract is in st. 8. Read as written, no legal person is one "из члана 110. став 7.".
-/

namespace BihLaw.Findings.Bih0407

open BihLaw

/-- The paragraphs of čl. 110 (as renumbered by 84/19 čl. 15). -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8 | st9
  deriving DecidableEq

/-- Natural or legal person. -/
inductive Kind where
  | natural
  | legal
  deriving DecidableEq

/-- Which kind of person each paragraph of čl. 110 names, as it words it:
* st. 1: "може вршити правно лице које има одговарајућу лиценцу";
* st. 2: "министар издаје правном лицу које: …";
* st. 3: "може вршити и правно лице које: …";
* st. 4: "Лиценца … издаје се физичким лицима која имају: …";
* st. 5: "може вршити и правно лице са лиценцом …";
* st. 6: "правно лице, односно физичка лица запослена у том правном лицу" (both);
* st. 7: "Лице које има одговарајућу стручну спрему са високим образовањем, … са најмање једном годином радног
  искуства на пословима израде техничке документације и положеним стручним испитом, стиче својство пројектанта
  сарадника.": education, work experience and a passed professional examination are qualities of a natural
  person only (st. 4 licenses natural persons, "физичким лицима", on the same qualifications);
* st. 8: "Уколико правно лице које врши израду техничке документације … може … ангажовати друга правна лица";
* st. 9: "врше лица која имају лиценцу, односно овлашћење" (either kind, left open). -/
def Names : Paragraph → Kind → Prop
  | .st1, k => k = .legal
  | .st2, k => k = .legal
  | .st3, k => k = .legal
  | .st4, k => k = .natural
  | .st5, k => k = .legal
  | .st6, _ => True
  | .st7, k => k = .natural
  | .st8, k => k = .legal
  | .st9, _ => True

/-- One making of technical documentation and one person taking part in it, identified by the paragraph of
čl. 110 that names it ("лице из члана 110. став N."). Only persons of the kind the paragraph names are situations
of the act. -/
structure Situation where
  /-- "Ако у изради техничке документације учествује више правних лица" -/
  severalLegalPersons : Bool
  basis : Paragraph
  kind : Kind
  named : Names basis kind

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- čl. 111 st. 5: "Ако у изради техничке документације учествује више правних лица, правно лице из члана 110.
став 7. овог закона је дужно да именује координатора пројекта."

Conditions encoded, all binding the same addressee: several legal persons take part in making the technical
documentation; the addressee is a legal person ("правно лице"); and it is the person of čl. 110 st. 7 ("из члана
110. став 7."). The article has no exception elsewhere in the act. Conduct: whether the addressee appoints a
project coordinator. -/
def coordinator : Norm Situation Bool :=
  { source := src "čl. 111 st. 5",
    enacted := 20130524,
    scope := fun s => s.severalLegalPersons = true ∧ s.kind = .legal ∧ s.basis = .st7,
    deontic := .duty fun _ appoints => appoints = true }

/-- No legal person is a person of čl. 110 st. 7: that paragraph names only a natural person. So the condition
of čl. 111 st. 5 holds in no situation. -/
theorem defect : DeadRule coordinator := by
  intro ⟨_, b, k, h⟩ ⟨_, hk, hb⟩
  simp only at hk hb
  subst hk
  subst hb
  simp [Names] at h

/-- Control: read with "став 8." (the paragraph the reference named as st. 7 before 84/19 renumbered it), the
rule is live: a legal person that engages other licensed legal persons by contract. -/
theorem repaired_live :
    ¬ DeadRule { coordinator with
      scope := fun s => s.severalLegalPersons = true ∧ s.kind = .legal ∧ s.basis = .st8 } :=
  not_deadRule_of_scope (s := ⟨true, .st8, .legal, rfl⟩) ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0407
