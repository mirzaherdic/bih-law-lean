import BihLaw.Findings.Bih3425

/-!
# BIH-3458: Candidate for a post in a primary or secondary school in Županija Zapadnohercegovačka charged with an offence punishable by up to five years: may not be employed once the indictment is confirmed (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2 tač. f, u srednjoj školi čl. 83 st. 2 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2433. Cantonal acts: Zakon o odgoju i obrazovanju u osnovnoj školi, Zakon o odgoju i obrazovanju u srednjoj školi (both Narodne novine Županije Zapadnohercegovačke 20/17, 11/24).
Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

* čl. 74 st. 2: 'Da bi određena osoba mogla zasnovati radni odnos u osnovnoj školi mora ispunjavati sljedeće opće uvjete: … f) da protiv nje nije potvrđena optužnica za kazneno djelo'
* čl. 83 st. 2 tač. f: the same for secondary schools.

**Shared parts.** The person, the decision, ZKP čl. 19 and the decision that a bar on a post is a 'ograničenje određenih prava' are in `BihLaw/Findings/Bih3299.lean`; the witness is in
`BihLaw/Findings/Bih3425.lean`.

**The provision names the stage itself**, the confirmed indictment. So čl. 19 cannot be read as giving the first day, the reading that weakens BIH-3425, 3426, 3443 and 3453. It is read as speaking of
proceedings that have not ended with a final judgment.

**Only candidates**: on the reading that čl. 19 covers only rights already held nothing collides (`no_conflict_on_narrow_reading`).

**Not claimed**: tač. h of both articles, which bars already on a filed ('podignuta') indictment for offences against children. **Other grounds** (tač. a to e, g, h) honour both laws
(`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3458

open BihLaw Bih3299 Bih3425

def primary : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article := "čl. 74 st. 2 tač. f" }

def secondary : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article := "čl. 83 st. 2 tač. f" }

/-- Conditions: a candidate for a post in the school; the indictment is confirmed, for any offence, and the proceedings have not ended. -/
def ChargedCandidate (s : Person) : Prop := s.holds = false ∧ s.indictmentConfirmed = true ∧ s.finalJudgment = false

/-- The witness in words: the indictment of a person who applies for a post in a primary school is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no detention, no ban
by the court, no judgment, and every other condition is met. Tač. f shuts the person out because of the indictment; under ZKP čl. 19 such a consequence begins only on the day of the convicting
judgment. -/
theorem conflict : GenuineConflict (bar primary ChargedCandidate) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a secondary school. -/
theorem conflict_secondary : GenuineConflict (bar secondary ChargedCandidate) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- Only offences punishable by up to five years or a fine: for heavier ones the two laws agree, because tač. f waits for the confirmation of the indictment. -/
theorem no_collision_heavier (src : Source) (r : Reading) (s : Person) (hy : 60 < s.maxPrisonMonths) : ¬ Collide (bar src ChargedCandidate) (notBefore r) s :=
  fun h => no_collision_heavier_confirmed _ r s hy h.1.1.2.1 h

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src ChargedCandidate) (notBefore .heldRight) :=
  no_conflict_for_candidates_on_narrow_reading src _ fun _ h => h.1

end BihLaw.Findings.Bih3458
