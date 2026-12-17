import BihLaw.Defects

/-!
# BIH-0431: an appeal against "rješenje iz stava 8.", a paragraph that names no decision

Republika Srpska, Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22, 132/22,
67/26; amendments applied in `corpus/`, no official consolidated text), čl. 44 st. 6: "Osigurano lice ima pravo žalbe
na rješenje iz stava 8. ovog člana u roku od 15 dana od dana dostavljanja rješenja, o kojoj rješenjem odlučuje
direktor Fonda." 67/26 čl. 18 deleted st. 4 to 6 and renumbered st. 7 to 13 as 4 to 10 without changing the
references inside them. Before 67/26 st. 8 was the branch head's decision on a medical device and the reference
fitted; that paragraph is now st. 5. St. 8 is now the pay of the commission members ("Članovi Komisije iz st. 7. i
10. ovog člana koji su zaposleni u Fondu nemaju pravo na naknadu, a ukoliko nisu zaposleni u Fondu imaju pravo na
naknadu, koja ne može biti veća od 800 KM mjesečno."), and names no decision. Read as written, no decision is one
"iz stava 8.".

**The reading.** "rješenje iz stava N." is a decision paragraph N provides for, as the act uses the formula (before
67/26, st. 9 pointed so to the decision of st. 8; čl. 64 st. 6 to the decision of its st. 3). St. 8 provides for no
decision: it grants a right to pay with a ceiling and says nothing of who decides on it or how. Read as the drafters
meant ("iz stava 5."), st. 6 lives (`repaired_live`).
-/

namespace BihLaw.Findings.Bih0431

open BihLaw

/-- The paragraphs of čl. 44 (as renumbered by 67/26 čl. 18). -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8 | st9 | st10
  deriving DecidableEq

/-- The decisions (rješenja) the article speaks of. -/
inductive Decision where
  /-- the director's decision appointing the commission of expert medical consultants -/
  | appointment
  /-- the branch head's decision on a medical device -/
  | device
  /-- the director's decision on the appeal -/
  | onAppeal
  deriving DecidableEq

/-- Which decisions each paragraph of čl. 44 provides for, as it words them:
* st. 4: "utvrđivanje osnovanosti prijedloga vrši Komisija stručno-medicinskih konsultanata, koju rješenjem imenuje
  direktor Fonda" (the appointment);
* st. 5: "Na osnovu prijedloga Komisije iz stava 7. ovog člana rješenje donosi rukovodilac filijale." (the decision
  on the device);
* st. 6: "… o kojoj rješenjem odlučuje direktor Fonda." (the decision on the appeal);
* st. 7: "… te direktoru Fonda predlaže donošenje rješenje po žalbi." (the decision on the appeal);
* st. 1–3 (which devices; who provides and finances them), st. 8 (the members' pay), st. 9 (the rulebook) and st. 10
  (its publication) name no decision. -/
def Names : Paragraph → Decision → Prop
  | .st4, d => d = .appointment
  | .st5, d => d = .device
  | .st6, d => d = .onAppeal
  | .st7, d => d = .onAppeal
  | _, _ => False

/-- An appeal: the appellant, and the decision appealed against, identified by the paragraph of čl. 44 that
provides for it ("rješenje iz stava N."). Only decisions a paragraph provides for are situations of the act. -/
structure Situation where
  /-- "Osigurano lice" -/
  insured : Bool
  basis : Paragraph
  decision : Decision
  named : Names basis decision

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26",
    article }

/-- čl. 44 st. 6 (quoted above): a right of appeal.

Conditions encoded: the appellant is an insured person, and the decision appealed against is one st. 8 provides
for ("na rješenje iz stava 8. ovog člana"). The 15-day period and the director's competence are the rule's
consequences, not its conditions. No exception is written elsewhere. Conduct: whether the person appeals (a
permission). -/
def appeal : Norm Situation Bool :=
  { source := src "čl. 44 st. 6",
    enacted := 20220929,
    scope := fun s => s.insured = true ∧ s.basis = .st8,
    deontic := .permission fun _ _ => True }

/-- No decision is one st. 8 provides for, so the condition of st. 6 holds in no situation. -/
theorem defect : DeadRule appeal := by
  intro ⟨_, b, d, h⟩ ⟨_, hb⟩
  simp only at hb
  subst hb
  simp [Names] at h

/-- Control: read with "stava 5." (the paragraph the reference named as st. 8 before 67/26 renumbered it), the rule
is live: an insured person appealing against the branch head's decision on a medical device. -/
theorem repaired_live :
    ¬ DeadRule { appeal with scope := fun s => s.insured = true ∧ s.basis = .st5 } :=
  not_deadRule_of_scope (s := ⟨true, .st5, .device, rfl⟩) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0431
