import BihLaw.Defects

/-!
# BIH-0442: a duty of the "Организација, предузеће и установа из става 3.", a paragraph that names no organisation

Republika Srpska, Закон о пољопривредном земљишту (Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12,
58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22; amendments applied in `corpus/`, no official consolidated
text), čl. 20 st. 5: "Организација, предузеће и установа из става 3. овог члана дужна је да уз извјештај о
резултатима испитивања даје и препоруку за употребу појединих врста минералних и органских ђубрива, као и мјере за
побољшање хемијских и биолошких својстава земљишта." 58/19 čl. 10 replaced st. 1, deleted st. 2 and renumbered
("Досадашњи ст. 3, 4, 5. и 6. постају ст. 2, 3, 4. и 5.") without changing the reference in the former st. 6.
Before 58/19 st. 3 was the paragraph on the organisation, enterprise or institution the Ministry authorises to carry
out the fertility control, and the reference fitted; that paragraph is now st. 2. St. 3 is now the rule that the
control is carried out under the conditions, in the manner and by the methods of a special regulation of the
Ministry; it names no organisation, enterprise or institution.

**The reading.** "Организација, предузеће и установа из става N." is an organisation, enterprise or institution
paragraph N names, as st. 2 names one ("може да врши организација, предузеће и установа која има одговарајућу
опрему и стручне кадрове и коју овласти Министарство"). St. 3 names none (`defect`). Read as the drafters meant
("става 2."), st. 5 lives (`repaired_live`). On a looser reading, the bodies that carry out the control st. 3 speaks
of (the authorised organisation of st. 2, performing it by the Ministry's methods), st. 5 lives too (`loose_live`);
the finding rests on the strict reading and says so, as BIH-0432 does.
-/

namespace BihLaw.Findings.Bih0442

open BihLaw

/-- The paragraphs of čl. 20 (as renumbered by 58/19 čl. 10). -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5
  deriving DecidableEq

/-- The addressees the article names. -/
inductive Addressee where
  /-- "власник, односно корисник минимално једног хектара обрадивог пољопривредног земљишта, који је уписан у
  Регистар пољопривредних газдинстава" -/
  | holder
  /-- "организација, предузеће и установа која има одговарајућу опрему и стручне кадрове и коју овласти
  Министарство" -/
  | authorisedOrganisation
  /-- "Министарство" -/
  | ministry
  deriving DecidableEq

/-- Which addressees each paragraph of čl. 20 names, as it words them:
* st. 1: the owner or user of at least one hectare of arable land entered in the register of farms ("обавезан је да
  врши контролу плодности");
* st. 2: the authorised organisation, enterprise or institution ("може да врши организација, предузеће и установа
  …");
* st. 3: "Контрола плодности … врши се под условима, на начин и према методама утврђеним посебним прописом који
  доноси Министарство." (the Ministry, as maker of the regulation; no organisation, enterprise or institution);
* st. 4: "Министарство прописује ближе услове у погледу опреме и стручних кадрова …";
* st. 5: refers back ("из става 3."), naming no one of its own. -/
def Names : Paragraph → Addressee → Prop
  | .st1, a => a = .holder
  | .st2, a => a = .authorisedOrganisation
  | .st3, a => a = .ministry
  | .st4, a => a = .ministry
  | .st5, _ => False

/-- A test of fertility and the body that reports on it, identified by the paragraph of čl. 20 that names it;
`performsControl` records whether the body carries out the control (used only by the loose reading). -/
structure Situation where
  /-- the body is an organisation, enterprise or institution ("Организација, предузеће и установа") -/
  organisation : Bool
  basis : Paragraph
  addressee : Addressee
  named : Names basis addressee
  performsControl : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- čl. 20 st. 5 (quoted above).

Conditions encoded: the addressee is an organisation, enterprise or institution (`organisation`; of the addressees
the article names only the one of st. 2 is such a body: the holder of st. 1 is addressed as owner or user of land,
the Ministry as the maker of regulations), and it is one st. 3 names ("из става 3. овог члана"). The article has no
exception elsewhere in the act. Conduct: whether it gives the
recommendation and the measures with the report. -/
def recommend : Norm Situation Bool :=
  { source := src "čl. 20 st. 5",
    enacted := 20061004,
    scope := fun s => s.organisation = true ∧ s.basis = .st3 ∧ s.addressee = .authorisedOrganisation,
    deontic := .duty fun _ gives => gives = true }

/-- St. 3 names no organisation, enterprise or institution, so the condition of st. 5 holds in no situation. -/
theorem defect : DeadRule recommend := by
  intro ⟨_, b, a, h, _⟩ ⟨_, hb, ha⟩
  simp only at hb ha
  subst hb
  subst ha
  simp [Names] at h

/-- Control: read with "става 2." (the paragraph the reference named as st. 3 before 58/19 renumbered it), the rule
is live: an authorised organisation reporting on a test. -/
theorem repaired_live :
    ¬ DeadRule { recommend with
      scope := fun s => s.organisation = true ∧ s.basis = .st2 ∧ s.addressee = .authorisedOrganisation } :=
  not_deadRule_of_scope (s := ⟨true, .st2, .authorisedOrganisation, rfl, true⟩) ⟨rfl, rfl, rfl⟩

/-- Control: on the loose reading (an organisation, enterprise or institution that carries out the control st. 3
speaks of) the rule is live as well. -/
theorem loose_live :
    ¬ DeadRule { recommend with
      scope := fun s => s.organisation = true ∧ s.performsControl = true } :=
  not_deadRule_of_scope (s := ⟨true, .st2, .authorisedOrganisation, rfl, true⟩) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0442
