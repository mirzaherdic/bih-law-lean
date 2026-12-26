import BihLaw.Findings.Bih3299

/-!
# BIH-3301: Head or assistant head of a school in Kanton Sarajevo, or candidate for the post, charged with an offence punishable by three months to five years: may not be appointed, and a head is dismissed, once the indictment is confirmed (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 109 st. 10, 14) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2333. Cantonal act: Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24). Federal act: Zakon o krivičnom postupku
Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 109 st. 10: 'Za direktora i pomoćnika direktora/voditelja dijela nastavnog procesa ne može biti imenovano lice protiv kojeg je potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno
  ili više krivičnih djela za koja se odredbama Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više.'
* čl. 109 st. 14: 'Školski odbor obavezan je razriješiti dužnosti direktora i prije isteka mandata zbog dokazanog kršenja zakona ili profesionalne nekompetentnosti ili u slučaju nastupanja okolnosti iz st.
  (8), (9) i (10) ovog člana.' It names the head only, not the assistant.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`.

**Two cases.** The candidate (st. 10, `conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls (`no_conflict_candidate_on_narrow_reading`). The head in office
(st. 14, `conflict_dismissal`) loses a post already held, so the conflict stays on both readings. It falls only if čl. 19 does not reach the provision at all (`Bih3299.no_conflict_if_outside`).

**Other grounds** (st. 8, 9, 11, a proven breach of law, professional incompetence, the choice between candidates) honour both laws (`Bih3299.no_collision_with_other_ground`). A confirmed indictment is
no 'dokazano kršenje zakona' (ZKP čl. 3 st. 1). The witnesses have none.
-/

namespace BihLaw.Findings.Bih3301

open BihLaw Bih3299

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- 'Okolnosti iz stava (10)': the indictment is confirmed, or a final judgment or measure imposed; the offence is one of the Krivični zakon FBiH; prison of three months or more can be imposed. -/
def Circumstances (s : Person) : Prop :=
  (s.indictmentConfirmed = true ∨ s.finalJudgment = true) ∧ s.inNamedCode = true ∧ 3 ≤ s.maxPrisonMonths

/-- St. 10. Conditions: a candidate for head or assistant head; the circumstances. -/
def Candidate (s : Person) : Prop := s.holds = false ∧ Circumstances s

/-- St. 14. Conditions: the head in office (here `holds` means that post); the circumstances of st. 10. -/
def HeadInOffice (s : Person) : Prop := s.holds = true ∧ Circumstances s

/-- The witness in words: the indictment of a teacher who applies for the post of head, or of assistant head, is confirmed for a grave bodily injury (Krivični zakon FBiH čl. 172 st. 1), punishable by six
months to five years. There is no detention, no ban by the court, no judgment, and the board would otherwise appoint the teacher. St. 10 forbids the appointment; under ZKP čl. 19 such a consequence begins
only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (ks "čl. 109 st. 10") Candidate) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same indictment of a head in office: st. 14 obliges the board to dismiss the head, čl. 19 forbids it before the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (ks "čl. 109 st. 14") HeadInOffice) (notBefore .anyRight) :=
  ⟨holder, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- The dismissal also collides on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (ks "čl. 109 st. 14") HeadInOffice) (notBefore .heldRight) :=
  ⟨holder, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ rfl rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The bar on candidates does not, on that reading. -/
theorem no_conflict_candidate_on_narrow_reading : ¬ GenuineConflict (bar (ks "čl. 109 st. 10") Candidate) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-- The other reading of the threshold, that the lowest prescribed punishment is three months or more: the conflict stays. -/
theorem conflict_if_lowest_punishment :
    GenuineConflict (bar (ks "čl. 109 st. 10") fun s =>
      s.holds = false ∧ (s.indictmentConfirmed = true ∨ s.finalJudgment = true) ∧ s.inNamedCode = true ∧ 3 ≤ s.minPrisonMonths) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

end BihLaw.Findings.Bih3301
