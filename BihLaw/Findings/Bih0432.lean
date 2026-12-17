import BihLaw.Defects

/-!
# BIH-0432: an appeal against "rješenje iz stava 3.", a paragraph that names no decision

Republika Srpska, Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22, 132/22,
67/26; amendments applied in `corpus/`, no official consolidated text), čl. 64 st. 6: "Osigurano lice ima pravo žalbe
na rješenje iz stava 3. ovog člana u roku od 15 dana od dana dostavljanja rješenja, o kojoj odlučuje direktor
Fonda." 67/26 čl. 28 replaced st. 2, inserted st. 3 and 4 and renumbered st. 3 to 6 as 5 to 8 without changing the
references inside them. Before 67/26 st. 3 was the branch head's decision on treatment abroad and the reference
fitted; that paragraph is now st. 5. St. 3 is now the case where the commission finds the service available in a
contracted institution in the Republic and the insured person obtains care "na osnovu uputnice"; it names no
decision.

**The reading.** "rješenje iz stava N." is a decision paragraph N provides for, as the act uses the formula (čl. 44
st. 6 before 67/26 pointed so to the decision of its st. 8). St. 3 provides for none: the insured person obtains care
on a referral (uputnica), where st. 4, in the parallel case of an institution without a contract, says "na osnovu
rješenja Fonda". Read as the drafters meant ("iz stava 5."), st. 6 lives (`repaired_live`). On a looser reading,
"rješenje iz stava 3." as the decision taken in a case st. 3 describes (the branch head's decision of st. 5 on a
proposal the commission found could be met in the Republic), st. 6 lives too (`loose_live`); the finding rests on the
strict reading and says so.
-/

namespace BihLaw.Findings.Bih0432

open BihLaw

/-- The paragraphs of čl. 64 (as renumbered by 67/26 čl. 28). -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8
  deriving DecidableEq

/-- The decisions (rješenja) the article speaks of. -/
inductive Decision where
  /-- the director's decision appointing the commission of expert medical consultants -/
  | appointment
  /-- the Fund's decision giving access to care in an institution in the Republic without a contract -/
  | accessNonContracted
  /-- the branch head's decision on the proposal for treatment abroad -/
  | onProposal
  /-- the director's decision on the appeal -/
  | onAppeal
  deriving DecidableEq

/-- Which decisions each paragraph of čl. 64 provides for, as it words them:
* st. 1: "Prijedlog … razmatra Komisija stručno-medicinskih konsultanata, koju rješenjem imenuje direktor Fonda.";
* st. 4: "… osigurano lice ostvaruje pristup zdravstvenoj zaštiti u Republici na osnovu rješenja Fonda.";
* st. 5: "Na osnovu prijedloga Komisije iz stava 2. ovog člana, rješenje donosi rukovodilac filijale.";
* st. 6: "… o kojoj odlučuje direktor Fonda." and st. 7: "… predlaže donošenje rješenja po žalbi." (the decision on
  the appeal);
* st. 2 (the commission's assessment), st. 3 ("osigurano lice na osnovu uputnice ostvaruje pristup zdravstvenoj
  zaštiti u Republici") and st. 8 (the members' pay) name no decision. -/
def Names : Paragraph → Decision → Prop
  | .st1, d => d = .appointment
  | .st4, d => d = .accessNonContracted
  | .st5, d => d = .onProposal
  | .st6, d => d = .onAppeal
  | .st7, d => d = .onAppeal
  | _, _ => False

/-- An appeal: the appellant, and the decision appealed against, identified by the paragraph of čl. 64 that
provides for it ("rješenje iz stava N."); `st3Case` records whether the proposal was one st. 3 describes (the
commission found the service available in a contracted institution in the Republic), used only by the loose
reading. -/
structure Situation where
  /-- "Osigurano lice" -/
  insured : Bool
  basis : Paragraph
  decision : Decision
  named : Names basis decision
  st3Case : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26",
    article }

/-- čl. 64 st. 6 (quoted above): a right of appeal.

Conditions encoded: the appellant is an insured person, and the decision appealed against is one st. 3 provides
for ("na rješenje iz stava 3. ovog člana"). The 15-day period and the director's competence are consequences. No
exception is written elsewhere. Conduct: whether the person appeals (a permission). -/
def appeal : Norm Situation Bool :=
  { source := src "čl. 64 st. 6",
    enacted := 20220929,
    scope := fun s => s.insured = true ∧ s.basis = .st3,
    deontic := .permission fun _ _ => True }

/-- No decision is one st. 3 provides for, so the condition of st. 6 holds in no situation. -/
theorem defect : DeadRule appeal := by
  intro ⟨_, b, d, h, _⟩ ⟨_, hb⟩
  simp only at hb
  subst hb
  simp [Names] at h

/-- Control: read with "stava 5." (the paragraph the reference named as st. 3 before 67/26 renumbered it), the rule
is live: an insured person appealing against the branch head's decision on treatment abroad. -/
theorem repaired_live :
    ¬ DeadRule { appeal with scope := fun s => s.insured = true ∧ s.basis = .st5 } :=
  not_deadRule_of_scope (s := ⟨true, .st5, .onProposal, rfl, false⟩) ⟨rfl, rfl⟩

/-- Control: on the loose reading (the branch head's decision of st. 5 taken in a case st. 3 describes) the rule is
live as well. -/
theorem loose_live :
    ¬ DeadRule { appeal with
      scope := fun s => s.insured = true ∧ s.basis = .st5 ∧ s.st3Case = true } :=
  not_deadRule_of_scope (s := ⟨true, .st5, .onProposal, rfl, true⟩) ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0432
