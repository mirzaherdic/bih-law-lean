import BihLaw.Findings.Bih3302

/-!
# BIH-3440: Candidate for or member of the independent board or the public complaints office in Županija Posavska charged with an offence punishable by up to five years: not eligible, and dismissed, once the indictment is confirmed (Zakon o unutarnjim poslovima čl. 28 tač. h, čl. 32 st. 1 tač. a, čl. 57 tač. g, čl. 61 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutarnjim poslovima Županije Posavske (Narodne novine Županije Posavske 14/21). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 28 tač. h: 'Član Neovisnog odbora može biti svaka osoba: … protiv koje nije pokrenut kazneni postupak i potvrđena optužnica sukladno zakonima o kaznenom postupku u Bosni i Hercegovini;'
* čl. 32 st. 1 tač. a: the Assembly 'će razriješiti člana Neovisnog odbora prije isteka mandata u slučajevima ako: a) prestane ispunjavati bilo koji od uvjeta na temelju kojih je imenovan'
* čl. 57 tač. g: 'Član Ureda mora ispunjavati sljedeće uvjete: … da protiv njega nije pokrenut kazneni postupak i potvrđena optužnica sukladno zakonima o kaznenom postupku u Bosni i Hercegovini;'
* čl. 61 st. 1: 'Ministar razrješuje predsjedavajućeg ili člana Ureda ako više ne ispunjavaju bilo koji od uvjeta predviđenih za imenovanje.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the condition for candidates and
its controls are there too.

**'Nije pokrenut … i potvrđena optužnica'** is read as one bar that needs both; if one of the two sufficed the witness would be covered too (`Bih3302.conflict_if_either_suffices`).

**The day is named.** The act itself sets the confirmation of the indictment, whatever the offence, so čl. 19 cannot be read as giving the first day (MH-2421).

**Two cases.** A candidate is not eligible (nothing collides if čl. 19 covers only rights already held, `Bih3302.no_conflict_on_narrow_reading`); a member in office is dismissed, which takes away a post already
held and does not depend on that reading. Both fall if the condition lies outside čl. 19 (`Bih3299.no_conflict_if_outside`).

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3440

open BihLaw Bih3299 Bih3302

def posavina (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o unutarnjim poslovima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 14/21", article }

/-- A member in office: proceedings are started and the indictment is confirmed, for any offence. -/
def ChargedMember (s : Person) : Prop := s.holds = true ∧ s.started = true ∧ s.indictmentConfirmed = true

/-- `Bih3302.negligent`, already in the post. -/
def member : Person := { negligent with holds := true }

theorem conflict_member {article : String} {r : Reading} (hl : r.Limits member) : GenuineConflict (bar (posavina article) ChargedMember) (notBefore r) :=
  ⟨member, collision ⟨rfl, rfl, rfl⟩ hl rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (posavina "čl. 28 tač. h") ChargedCandidate) (notBefore .anyRight) := conflict_of rfl

/-- The same for a candidate for the public complaints office. -/
theorem conflict_office : GenuineConflict (bar (posavina "čl. 57 tač. g") ChargedCandidate) (notBefore .anyRight) := conflict_of rfl

/-- The same person, already a member of the independent board: the proceedings came after the appointment, the condition is no longer met, and the Assembly has to dismiss. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (posavina "čl. 32 st. 1 tač. a") ChargedMember) (notBefore .anyRight) := conflict_member trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (posavina "čl. 32 st. 1 tač. a") ChargedMember) (notBefore .heldRight) := conflict_member rfl

/-- The same person, already a member of the complaints office: the proceedings came after the appointment, the condition is no longer met, and the minister dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal_office : GenuineConflict (bar (posavina "čl. 61 st. 1") ChargedMember) (notBefore .anyRight) := conflict_member trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_office_on_narrow_reading : GenuineConflict (bar (posavina "čl. 61 st. 1") ChargedMember) (notBefore .heldRight) := conflict_member rfl

end BihLaw.Findings.Bih3440
