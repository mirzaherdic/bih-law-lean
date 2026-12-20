import BihLaw.Defects

/-!
# BIH-0624: an appeal against "rješenja iz stava 4.", a paragraph that names no decision

Federacija BiH, Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; 83/09 with 26/10,
38/10 and 60/11 applied in `corpus/`, no official consolidated text; 33/10 not found and not applied), čl. 6 st. 7:
"Protiv rješenja iz stava 4. ovog člana može se izjaviti žalba Federalnom ministarstvu u roku od osam dana od dana
prijema istog." Formalized in MH-713.

26/10 čl. 2 inserted a new st. 3 in čl. 6 (marking by a forestry technician) and renumbered the paragraphs ("Dosadašnji
st. 3., 4., 5., 6. i 7. postaju st. 4., 5., 6., 7. i 8.") without changing the reference inside the appeal paragraph
(st. 6 before, st. 7 now). In 83/09 the reference named the cantonal administration's decision on marking; that
paragraph is now st. 5: "Doznaka stabala za sječu i obim šumsko-uzgojnih radova u privatnim šumama vrši se na osnovu
rješenja kantonalne uprave." St. 4 is now a ban: "Doznaka i sječa stabala ne može se vršiti u šumama za koje
imovinsko-pravni odnosi nisu riješeni, granice utvrđene i na terenu vidno i na propisani način obilježene." It names no
decision.

**The reading.** "rješenje iz stava N." is a decision paragraph N provides for, as the Uredba uses the formula "… iz
stava N. ovog člana" for what that paragraph itself names ("Naknada iz stava 2. ovog člana", čl. 30 st. 4 and 47
st. 2, for the charge st. 2 imposes; "stručnim poslovima iz stava 2.", čl. 30 st. 3; "objekte iz stava 2.", čl. 39
st. 4); the appeal of 83/09 pointed so to the decision of its st. 4. St. 4
provides for no decision: it forbids marking and felling in some forests, addressed to whoever marks or fells, and holds
in state forests too, where the user's own engineer marks (st. 2) and no decision is issued. A decision of the cantonal
administration that refuses marking because the property relations are unresolved is the decision of st. 5 (with
st. 6), applying st. 4; on the reading that such a refusal is a decision "iz stava 4.", st. 7 lives for refusals, and
the finding does not hold. Read as the drafters meant ("iz stava 5."), st. 7 lives (`repaired_live`).

The Uredba applied from 31. 12. 2009 (čl. 62) until six months after the publication of the Constitutional Court's
judgment U-28/10 (34/11 of 6. 6. 2011); st. 7 has had this wording since 26/10. A dead rule holds on every day of that
window alike, so the norm is not dated.
-/

namespace BihLaw.Findings.Bih0624

open BihLaw

/-- The paragraphs of čl. 6 (as renumbered by 26/10 čl. 2). -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8
  deriving DecidableEq

/-- The decisions the article speaks of, generously: every act of a body any paragraph names. -/
inductive Decision where
  /-- the cantonal administration's designation of who marks trees in private forests (st. 2) -/
  | designation
  /-- the cantonal administration's decision on marking and silvicultural works in private forests (st. 5) -/
  | marking
  /-- the approval of marking and felling, given only to an owner who proves ownership (st. 6) -/
  | approval
  /-- the Federal Ministry's decision on the appeal (st. 7) -/
  | onAppeal
  deriving DecidableEq

/-- Which decisions each paragraph of čl. 6 provides for, as it words them:
* st. 2: "… koga odredi korisnik šuma za državne šume, a za privatne šume kantonalna uprava …" (the designation);
* st. 5: "… vrši se na osnovu rješenja kantonalne uprave." (the decision on marking);
* st. 6: "Doznaka i sječa stabala, odnosno površina za sječu, može se odobriti samo vlasniku …" (the approval);
* st. 7: "… može se izjaviti žalba Federalnom ministarstvu …" (the decision on the appeal);
* st. 1 (how trees are marked), st. 3 (marking by a technician), st. 4 (the ban where ownership or boundaries are
  not settled) and st. 8 (felling only after marking, project and notice) name no decision. -/
def Names : Paragraph → Decision → Prop
  | .st2, d => d = .designation
  | .st5, d => d = .marking
  | .st6, d => d = .approval
  | .st7, d => d = .onAppeal
  | _, _ => False

/-- An appeal: the decision appealed against, identified by the paragraph of čl. 6 that provides for it ("rješenje
iz stava N."). Only decisions a paragraph provides for are situations of the act. -/
structure Situation where
  basis : Paragraph
  decision : Decision
  named : Names basis decision

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama",
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11",
    article }

/-- čl. 6 st. 7 (quoted above): a right of appeal.

Conditions encoded: the decision appealed against is one st. 4 provides for ("Protiv rješenja iz stava 4. ovog
člana"). The appellate body, the eight days and their start are the rule's consequences, not its conditions; st. 7
names no appellant. No exception is written elsewhere. Conduct: whether an appeal is lodged (a permission). -/
def appeal : Norm Situation Bool :=
  { source := src "čl. 6 st. 7",
    enacted := 20091231,
    scope := fun s => s.basis = .st4,
    deontic := .permission fun _ _ => True }

/-- No decision is one st. 4 provides for, so the condition of st. 7 holds in no situation. -/
theorem defect : DeadRule appeal := by
  intro ⟨b, d, h⟩ hb
  simp only [appeal] at hb
  subst hb
  simp [Names] at h

/-- Control: read with "stava 5." (the paragraph the reference named as st. 4 before 26/10 renumbered it), the rule
is live: an appeal against the cantonal administration's decision on marking in a private forest. -/
theorem repaired_live : ¬ DeadRule { appeal with scope := fun s => s.basis = .st5 } :=
  not_deadRule_of_scope (s := ⟨.st5, .marking, rfl⟩) rfl

end BihLaw.Findings.Bih0624
