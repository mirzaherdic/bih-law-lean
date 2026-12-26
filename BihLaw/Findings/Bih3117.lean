import BihLaw.Defeasible

/-!
# BIH-3117: Expulsion ever imposed on the applicant: naturalisation excluded (Zakon o državljanstvu RS čl. 11 st. 1 tač. g) vs only while the decision is in force (Zakon o državljanstvu BiH čl. 9 st. 1 tač. d)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* RL čl. 11 st. 1 tač. g: 'da mu nije izrečena mjera bezbjednosti protjerivanje stranca ili zaštitna mjera udaljavanje iz zemlje od strane nadležnog organa
  ustanovljenog Ustavom Bosne i Hercegovine ili Ustavom Republike Srpske'.
* SL čl. 9 st. 1 tač. d: 'da mu nije izrečena mjera sigurnosti protjerivanja stranaca iz zemlje ili zaštitna mjera udaljivanja stranaca sa teritorije Bosne i
  Hercegovine od strane organa čiji je legalitet uspostavljen Ustavom i da je ova odluka još uvijek na snazi'.

**The result rests on a reading of SL tač. d.** Three are possible:

1. *As meant* (`asMeant`, taken here): no such decision that is still in force. It gives 'i da je ova odluka još uvijek na snazi' a purpose. `conflict`.
2. *As printed* (`asPrinted`): no measure was imposed, and the decision imposing it is still in force. Both cannot be true (BIH-2321), nobody meets tač. d, SL allows no
   grant and nothing collides: `no_collision_as_printed`.
3. *First clause only* (`firstClauseOnly`): the last words are passed over. The evidence rulebook 7/14 čl. 2 asks only for proof 'da strancu nije izrečena
   mjera'. Then SL agrees with RL: `no_collision_if_first_clause_only`.

The second empties the whole of čl. 9, the third strikes words of a law; so the first is taken. RL could in turn be read with 'still in force' added
(`no_collision_if_rs_means_in_force`), but it leaves out what SL has.

**Grounds without the condition.** Spouses (RL čl. 12, SL čl. 10) do not have it. For refugees and stateless persons the RS rulebook 86/14 čl. 7 st. 2 disregards
measures imposed before they were recognised. The situation type leaves both groups out.

**'Može steći'** gives no right. SL opens a possibility that RL closes for good for everyone on whom a measure was ever imposed. A refusal breaks neither
law (`refusal_honours_both`).

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3117

/-- A foreigner who applies in Republika Srpska for ordinary naturalisation, with three years of permanent residence there. Neither the spouse of a citizen, nor stateless, nor a
refugee, nor of special benefit. -/
structure Applicant where
  /-- A court or authority set up under the Constitution once imposed on the applicant the security measure of expulsion of a foreigner or the protective measure of
  removal from the territory of BiH. -/
  measureImposed : Bool
  /-- A decision that imposed such a measure is still in force. Of use only where one was imposed. -/
  decisionInForce : Bool
  /-- The competent authority has found every other condition of RL čl. 11 st. 1 and SL čl. 9 st. 1 met, and no ground of RL čl. 11 st. 2 or SL čl. 9 st. 2 against the
  applicant. A finding made in the case, not a reading of those terms. -/
  sharedConditionsFound : Bool
  deriving Repr

/-- The answer to the application. -/
inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Reading 1: no measure whose decision is still in force. -/
def asMeant (s : Applicant) : Prop := ¬ (s.measureImposed = true ∧ s.decisionInForce = true)

/-- Reading 2: no measure was imposed, and the decision that imposed it is in force. -/
def asPrinted (s : Applicant) : Prop := s.measureImposed = false ∧ (s.measureImposed = true ∧ s.decisionInForce = true)

/-- Reading 3: no measure was ever imposed. -/
def firstClauseOnly (s : Applicant) : Prop := s.measureImposed = false

/-- SL čl. 9 st. 1, `tacD` being the reading of tač. d. Allowed: the citizenship is granted. -/
def stateRule (tacD : Applicant → Prop) : Norm Applicant Outcome :=
  { source := stateSource "čl. 9 st. 1 tač. d"
    scope := fun s => tacD s ∧ s.sharedConditionsFound = true
    deontic := .permission fun _ c => c = .granted }

def stateNorm : Norm Applicant Outcome := stateRule asMeant

/-- RL čl. 11 st. 1, `tacG` being the reading of tač. g. It governs every such application. Compliant: granted only if tač. g and the other conditions are met. -/
def rsRule (tacG : Applicant → Prop) : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. g"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → s.sharedConditionsFound = true ∧ tacG s }

/-- As written: 'da mu nije izrečena'. -/
def rsNorm : Norm Applicant Outcome := rsRule fun s => s.measureImposed = false

def witness : Applicant := { measureImposed := true, decisionInForce := false, sharedConditionsFound := true }

theorem unsettled : ¬ Settled stateNorm rsNorm ∧ ¬ Settled rsNorm stateNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every applicant whose measure has run out and who meets the other conditions. -/
theorem collide_of (s : Applicant) (hi : s.measureImposed = true) (hf : s.decisionInForce = false) (hc : s.sharedConditionsFound = true) :
    Collide stateNorm rsNorm s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Bool.false_ne_true (hf.symm.trans h.2), hc⟩, Norm.applies_of_no_exceptions rfl trivial,
    .granted, rfl, fun h => Bool.false_ne_true ((h rfl).2.symm.trans hi)⟩

/-- The witness in words: a Chinese trader was removed from BiH in 2008 for one year. The measure ran out, the trader came back and has had permanent residence
in Bijeljina for ten years; everything else is found met. SL, read as meant, allows the grant, since no removal is in force. RL forbids it, since one was
imposed. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled⟩

/-! ## Controls -/

/-- A refusal breaks neither law. -/
theorem refusal_honours_both (s : Applicant) : ∀ f, rsNorm.deontic = .duty f → f s .refused := by
  intro f h
  cases h
  exact fun h => Outcome.noConfusion h

/-- SL as printed is met by nobody (BIH-2321), so it allows nothing that RL forbids. -/
theorem no_collision_as_printed (s : Applicant) : ¬ Collide (stateRule asPrinted) rsNorm s :=
  fun ⟨ha, _⟩ => Bool.false_ne_true (ha.1.1.1.symm.trans ha.1.1.2.1)

/-- With the last words of SL tač. d passed over, the two laws agree. -/
theorem no_collision_if_first_clause_only (s : Applicant) : ¬ Collide (stateRule firstClauseOnly) rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, ha.1.1⟩

/-- With 'still in force' read into RL, the two laws agree. -/
theorem no_collision_if_rs_means_in_force (s : Applicant) : ¬ Collide stateNorm (rsRule asMeant) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, ha.1.1⟩

end BihLaw.Findings.Bih3117
