import BihLaw.Defects

/-!
# BIH-0145: an appeal against a "rješenje iz stava (3)" of čl. 100, which issues only a zaključak

State, Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24, amendments applied in
`corpus/`), čl. 100 st. 5 governs the appeal to the URŽ against the contracting authority's "rješenje …
iz stava (3) ovog člana" and the authority's duty to forward it within five days. Paragraph 3 (inserted by
50/24, which left the reference in st. 5 unchanged) issues no rješenje: it rejects an irregular appeal by a
zaključak against which there is no appeal to the URŽ. The decision st. 5 names cannot exist.
-/

namespace BihLaw.Findings.Bih0145

open BihLaw

/-- The paragraphs of čl. 100 under which the contracting authority decides on an appeal itself (st. 6:
"neće donositi odluku o tome", it only forwards the appeal). -/
inductive Paragraph where
  | st2
  | st3
  | st4
  deriving DecidableEq

/-- The form of the authority's decision. -/
inductive Form where
  | zakljucak
  | rjesenje
  | odluka
  deriving DecidableEq

/-- What form each paragraph's decision takes, as čl. 100 writes it:
* st. 2: "… odbacit će je zaključkom. Protiv ovog zaključka …";
* st. 3: "… ugovorni organ odbacit će žalbu kao neurednu bez pozivanja žalioca na dopunu ili ispravak. Na
  ovaj zaključak ugovornog organa žalilac nema pravo žalbe URŽ-u i on je konačan.";
* st. 4: "… svojim rješenjem ispraviti radnju … ili može postojeću odluku ili rješenje staviti van snage i
  zamijeniti je drugom odlukom ili rješenjem, ili poništiti postupak …": any form is admitted here. -/
def FormAllowed : Paragraph → Form → Prop
  | .st2, f => f = .zakljucak
  | .st3, f => f = .zakljucak
  | .st4, _ => True

/-- A decision of the contracting authority on an appeal under čl. 100, and the appeal against it. Only
decisions in a form the paragraph admits are situations of the act. -/
structure Decision where
  basis : Paragraph
  form : Form
  allowed : FormAllowed basis form

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- čl. 100 st. 5: "Protiv rješenja ugovornog organa iz stava (3) ovog člana može se izjaviti žalba URŽ-u,
putem ugovornog organa, u roku od deset dana od dana prijema rješenja. Ugovorni organ prosljeđuje žalbu
URŽ-u sa svojim izjašnjenjem i dokumentacijom u roku od pet dana od datuma zaprimanja."

The rule's condition: an appeal against a decision of the contracting authority that is a rješenje
('rješenja') and is issued under st. 3 ('iz stava (3) ovog člana'); both bind the same decision. The duty
encoded is the forwarding duty of the second sentence (conduct: days from receipt to forwarding); the
permission of the first sentence has the same condition. -/
def forward : Norm Decision Nat :=
  { source := src "čl. 100 st. 5",
    enacted := 20140513,
    scope := fun d => d.basis = .st3 ∧ d.form = .rjesenje,
    deontic := .duty fun _ days => days ≤ 5 }

/-- No decision under st. 3 is a rješenje: st. 3 rejects by a zaključak. So the condition of st. 5 holds
in no situation. -/
theorem defect : DeadRule forward := by
  intro ⟨b, f, h⟩ ⟨hb, hf⟩
  simp only at hb hf
  subst hb
  subst hf
  simp [FormAllowed] at h

/-- Control: read with "iz stava (4)", the paragraph whose decisions are rješenja (the reference st. 5
held before 50/24 inserted the present st. 3), the rule is live. -/
theorem repaired_live :
    ¬ DeadRule { forward with scope := fun d => d.basis = .st4 ∧ d.form = .rjesenje } :=
  not_deadRule_of_scope (s := ⟨.st4, .rjesenje, trivial⟩) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0145
