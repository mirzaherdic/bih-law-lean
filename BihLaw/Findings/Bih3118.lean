import BihLaw.Defeasible

/-!
# BIH-3118: Applicant sentenced outside Republika Srpska to more than three years of prison: naturalisation open (Zakon o državljanstvu RS čl. 11 st. 1 tač. d) vs excluded wherever the sentence was passed (Zakon o državljanstvu BiH čl. 9 st. 1 tač. e)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* RL čl. 11 st. 1 tač. d: 'da nije osuđivan u Republici Srpskoj na izdržavanje kazne za krivična djela sa umišljajem na duže od tri godine u periodu od osam
  godina prije podnošenja zahtjeva'.
* SL čl. 9 st. 1 tač. e: 'da nije osuđivan na izdržavanje kazne za krivična djela sa predumišljajem na duže od tri godine u periodu od 8 godina od podnošenja
  zahtjeva'. No place is named.

**Readings of SL tač. e, each taken so that the bar is narrow**, which makes the collision harder to prove: 'predumišljaj' is read as premeditation, though it
may stand for intent as RL's 'umišljaj' (the witness acted with both); 'od podnošenja' is read as counted back from the application, the only sense in which a condition for
the grant can be checked, and as RL and CL say. That SL means sentences of courts in BiH only is the reading not taken; a sentence passed in the
Federation collides on it too (`conflict_if_only_domestic_sentences`).

**No other ground of SL.** Čl. 12, 13, 14 and 15 keep tač. e. Only the spouse of a citizen (čl. 10) is free of it; the field `spouseGround` keeps those out.

**'Može steći'** gives no right, and the ministry may refuse under RL čl. 11 st. 2 for security, public order or the interests of BiH. That is a judgment on the
case; tač. d says that the sentence itself is no bar. The clash is between what RL allows and what SL excludes. A refusal breaks neither law
(`refusal_honours_both`). The RS rulebook 86/14 čl. 4 asks for proof of no conviction from the country of origin; a bylaw cannot add a condition to RL, and
that proof says nothing of a sentence passed in the Federation.

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3118

/-- Where a sentence was passed. -/
inductive Place where
  | republikaSrpska
  | elsewhereInBiH
  | abroad
  deriving DecidableEq, Repr

/-- A final sentence of prison. -/
structure Sentence where
  passedIn : Place
  /-- For an offence committed with intent ('umišljaj'). -/
  intent : Bool
  /-- For an offence planned in advance ('predumišljaj', read narrowly). -/
  premeditated : Bool
  /-- Length in months. -/
  months : Nat
  /-- Months between the sentence and the application. -/
  monthsBeforeApplication : Nat
  deriving Repr

/-- A foreigner with one sentence of prison who applies in Republika Srpska for ordinary naturalisation. -/
structure Applicant where
  sentence : Sentence
  /-- Months of approved permanent residence in Republika Srpska before the application. -/
  residenceMonths : Nat
  /-- Meets SL čl. 10 as the spouse of a citizen of BiH, a ground without a condition on sentences. -/
  spouseGround : Bool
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

/-- Longer than three years, and within the eight years before the application. -/
def Sentence.longAndRecent (x : Sentence) : Prop := 36 < x.months ∧ x.monthsBeforeApplication ≤ 96

/-- RL tač. d: the sentence bars the applicant. -/
def Sentence.barsInRs (x : Sentence) : Prop := x.passedIn = .republikaSrpska ∧ x.intent = true ∧ x.longAndRecent

/-- SL tač. e, `counts` saying which places count: the sentence bars the applicant. -/
def Sentence.barsInState (counts : Place → Prop) (x : Sentence) : Prop := counts x.passedIn ∧ x.premeditated = true ∧ x.longAndRecent

/-- RL čl. 11 st. 1 (quoted above). Conditions: tač. b, tač. d, the others as found. Allowed: the citizenship is granted. -/
def rsNorm : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. d"
    scope := fun s => 36 ≤ s.residenceMonths ∧ ¬ s.sentence.barsInRs ∧ s.sharedConditionsFound = true
    deontic := .permission fun _ c => c = .granted }

/-- SL čl. 9 st. 1 tač. e with čl. 10. It governs every application. Compliant: granted only to one whom no such sentence bars, or on the spouse's ground. -/
def stateRule (counts : Place → Prop) : Norm Applicant Outcome :=
  { source := stateSource "čl. 9 st. 1 tač. e"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted → ¬ s.sentence.barsInState counts ∨ s.spouseGround = true }

/-- As written: wherever the sentence was passed. -/
def stateNorm : Norm Applicant Outcome := stateRule fun _ => True

/-- The reading not taken: only sentences passed in BiH. -/
def stateNormDomestic : Norm Applicant Outcome := stateRule fun p => p ≠ .abroad

/-- Sentenced in Zenica seven years before the application to three and a half years. The permanent residence is older than the sentence: with a sentence
not yet deleted it would not be approved (state law on foreigners, Zakon o strancima, čl. 88 st. 1 tač. d), while a conviction as such is no ground to cancel it
(čl. 96 st. 3 leaves out st. 1 tač. m). Corrected in the cross-check (MH-2387); before, the residence began after release. -/
def witness : Applicant :=
  { sentence := { passedIn := .elsewhereInBiH, intent := true, premeditated := true, months := 42, monthsBeforeApplication := 84 },
    residenceMonths := 144, spouseGround := false, sharedConditionsFound := true }

/-- The same sentence passed in Vienna. -/
def witnessAbroad : Applicant := { witness with sentence := { witness.sentence with passedIn := .abroad } }

theorem unsettled (p : Place → Prop) : ¬ Settled rsNorm (stateRule p) ∧ ¬ Settled (stateRule p) rsNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every applicant with a long and recent sentence for a premeditated offence that was passed outside Republika Srpska, where SL counts it. -/
theorem collide_of (counts : Place → Prop) (s : Applicant) (hp : s.sentence.passedIn ≠ .republikaSrpska) (hk : counts s.sentence.passedIn)
    (hm : s.sentence.premeditated = true) (hl : s.sentence.longAndRecent) (hr : 36 ≤ s.residenceMonths) (hg : s.spouseGround = false)
    (hc : s.sharedConditionsFound = true) : Collide rsNorm (stateRule counts) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, fun h => hp h.1, hc⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  rcases h rfl with h | h
  · exact h ⟨hk, hm, hl⟩
  · exact Bool.false_ne_true (hg.symm.trans h)

/-- The witness in words: a foreigner was sentenced in Zenica seven years ago to three and a half years of prison for a robbery planned in advance, served the sentence,
and has had approved permanent residence in Banja Luka for twelve years; everything else is found met. For RL the sentence is no bar, because it was not passed in
Republika Srpska, and the ministry may grant citizenship. SL excludes the grant: more than three years, within the last eight. -/
theorem conflict : GenuineConflict rsNorm stateNorm :=
  ⟨witness, collide_of _ witness (fun h => Place.noConfusion h) trivial rfl ⟨by decide, by decide⟩ (by decide) rfl rfl, unsettled _⟩

/-- The same with a sentence passed abroad. -/
theorem conflict_abroad : GenuineConflict rsNorm stateNorm :=
  ⟨witnessAbroad, collide_of _ witnessAbroad (fun h => Place.noConfusion h) trivial rfl ⟨by decide, by decide⟩ (by decide) rfl rfl, unsettled _⟩

/-- If SL counted only sentences passed in BiH, the one passed in Zenica would still collide. -/
theorem conflict_if_only_domestic_sentences : GenuineConflict rsNorm stateNormDomestic :=
  ⟨witness, collide_of _ witness (fun h => Place.noConfusion h) (fun h => Place.noConfusion h) rfl ⟨by decide, by decide⟩ (by decide) rfl rfl,
    unsettled _⟩

/-! ## Controls -/

/-- A refusal breaks neither law. -/
theorem refusal_honours_both (s : Applicant) : ∀ f, stateNorm.deontic = .duty f → f s .refused := by
  intro f h
  cases h
  exact fun h => Outcome.noConfusion h

/-- For sentences passed in Republika Srpska the two laws agree (what is premeditated is also intended). -/
theorem no_collision_for_sentence_in_rs (s : Applicant) (hp : s.sentence.passedIn = .republikaSrpska)
    (hi : s.sentence.premeditated = true → s.sentence.intent = true) : ¬ Collide rsNorm stateNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl fun hb => ha.1.2.1 ⟨hp, hi hb.2.1, hb.2.2⟩

end BihLaw.Findings.Bih3118
