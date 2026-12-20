import BihLaw.Defects

/-!
# BIH-0622: an appeal against the "rješenje iz stava 3." of čl. 67, against which st. 3 allows no appeal

`dead_rule`. Text: Zakon o šumama, Službene novine Federacije BiH 20/02, with 29/03 and 37/04 applied in
`corpus/fbih/zakon-o-sumama/` (no official consolidated text; čl. 67 is not changed by either amendment). The law
applied from 30. 5. 2002 until six months after judgment U-26/08 (36/09); čl. 67 is of the first text and its
paragraphs govern together for that whole window.

Čl. 67 (paragraphs as the register prints them, one per line):

* st. 1: "Ako šumarski inspektor prilikom vršenja inspekcijskog nadzora ustanovi da propis nije primijenjen ili da je
  nepravilno primijenjen donijet će rješenje kojim će naložiti otklanjanje utvrđenih nepravilnosti …" (the
  inspector's decision);
* st. 2: "Protiv rješenja federalnog šumarskog inspektora i federalnog graničnog šumarskog inspektora može se izjaviti
  žalba federalnom ministru u roku od osam dana od dana prijema rješenja.";
* st. 3: "Rješenje o žalbi iz stava 2. ovog člana je konačno i protiv njega nije dopuštena žalba, ali se može
  pokrenuti upravni spor kod Vrhovnog suda Federacije Bosne i Hercegovine.";
* st. 4: "Žalba na rješenje iz stava 3. ovog člana ne odlaže izvršenje rješenja.";
* st. 5: "Protiv rješenja kantonalnog šumarskog inspektora može se izjaviti žalba Federalnom ministarstvu u roku od
  osam dana od dana prijema rješenja.";
* st. 6: "Žalba na rješenje iz stava 5. ovog člana ne odlaže izvršenje rješenja.";
* st. 7: the inspector and the appeal body may stay execution on the appellant's showing of serious harm.

The only decision st. 3 speaks of is the federal minister's decision on the appeal of st. 2, and st. 3 allows no
appeal against it ("protiv njega nije dopuštena žalba"), only an administrative dispute (a lawsuit, not an appeal).
So no appeal is one "na rješenje iz stava 3.", and the rule of st. 4 that such an appeal does not stay execution has
no case.

**The reading.** "Žalba" in st. 4 is an appeal the law admits, as in st. 2, 5 and 6: an appeal st. 3 forbids is no
appeal of the act (it is rejected as inadmissible and the decision it attacks is final already, so whether it stays
execution never arises). "rješenje iz stava 3." is the decision st. 3 speaks of, the decision on the appeal; the
inspector's decision is the decision of st. 1, appealed under st. 2. Read as the drafters meant ("iz stava 2.", as
st. 6 points to the appeal of st. 5), st. 4 lives (`repaired_live`).
-/

namespace BihLaw.Findings.Bih0622

open BihLaw

/-- The decisions (rješenja) čl. 67 speaks of. -/
inductive Decision where
  /-- st. 1 with st. 2: the decision of a federal forestry inspector or federal border forestry inspector -/
  | federalInspector
  /-- st. 1 with st. 5: the decision of a cantonal forestry inspector -/
  | cantonalInspector
  /-- st. 3: the federal minister's decision on the appeal of st. 2 -/
  | onAppeal
  deriving DecidableEq

/-- The paragraph of čl. 67 a decision is "iz stava N." of: the paragraph that speaks of it as a decision of its own
(st. 2 and 5 give the appeal against the inspector's decision, st. 3 speaks of the decision on that appeal). -/
def Of : Decision → Nat
  | .federalInspector => 2
  | .cantonalInspector => 5
  | .onAppeal => 3

/-- Whether the law admits an appeal against the decision:
* st. 2: "Protiv rješenja federalnog šumarskog inspektora … može se izjaviti žalba federalnom ministru";
* st. 5: "Protiv rješenja kantonalnog šumarskog inspektora može se izjaviti žalba Federalnom ministarstvu";
* st. 3: "Rješenje o žalbi iz stava 2. ovog člana je konačno i protiv njega nije dopuštena žalba". -/
def AppealAdmitted : Decision → Prop
  | .federalInspector => True
  | .cantonalInspector => True
  | .onAppeal => False

/-- An appeal (žalba) against a decision of čl. 67. Only appeals the law admits are situations of the act. -/
structure Appeal where
  decision : Decision
  admitted : AppealAdmitted decision

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o šumama",
    gazette := "Službene novine Federacije BiH 20/02, 29/03, 37/04", article }

/-- čl. 67 st. 4 (quoted above): "Žalba na rješenje iz stava 3. ovog člana ne odlaže izvršenje rješenja."

The rule's condition: an appeal against the decision st. 3 speaks of ("na rješenje iz stava 3. ovog člana"). Its
consequence is that execution of the decision is not stayed by the appeal (conduct: whether execution is stayed
because of the appeal; the duty is not to stay it on that ground). St. 7's power to stay execution in serious cases is
an exception to the consequence, not a condition, and leaves the condition as it is. -/
def noStay : Norm Appeal Bool :=
  { source := src "čl. 67 st. 4",
    enacted := 20020530,
    scope := fun a => Of a.decision = 3,
    deontic := .duty fun _ stayed => stayed = false }

/-- No admitted appeal is one against the decision of st. 3: the only such decision is the decision on the appeal,
against which st. 3 allows no appeal. So the condition of st. 4 holds in no situation. -/
theorem defect : DeadRule noStay := by
  intro ⟨d, h⟩ hs
  cases d with
  | federalInspector => simp [noStay, Of] at hs
  | cantonalInspector => simp [noStay, Of] at hs
  | onAppeal => exact h

/-- Control: read with "iz stava 2." (the appeal against a federal inspector's decision, as st. 6 points to the
appeal of st. 5), the rule is live. -/
theorem repaired_live :
    ¬ DeadRule { noStay with scope := fun a => Of a.decision = 2 } :=
  not_deadRule_of_scope (s := ⟨.federalInspector, trivial⟩) rfl

end BihLaw.Findings.Bih0622
