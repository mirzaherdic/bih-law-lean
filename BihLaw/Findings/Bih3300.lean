import BihLaw.Findings.Bih3299

/-!
# BIH-3300: Candidate for head or acting head of a school in Zeničko-dobojski kanton charged with an offence punishable by up to five years: may not be appointed once proceedings are started or the indictment confirmed (Zakon o osnovnoj školi čl. 98 st. 10 tač. b, c, Zakon o srednjoj školi čl. 141 st. 12 tač. b, d) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2333. Cantonal acts: Zakon o osnovnoj školi (Službene novine Zeničko-dobojskog kantona 3/18); Zakon o srednjoj školi (Službene novine Zeničko-dobojskog kantona 9/17). Federal act:
Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 98 st. 10: 'Za direktora osnovne škole i vršioca dužnosti direktora osnovne škole ne može se konačno imenovati: … b) osoba protiv koje je potvrđena optužnica ili izrečena pravosnažna presuda ili
  mjera za jedno ili više krivičnih djela za koja se odredbama važećeg Krivičnog zakona Federacije Bosne i Hercegovine i Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više;
  c) osoba protiv koje je pokrenut krivični postupak; …'
* čl. 141 st. 12 tač. b and d: the same for secondary schools ('ne može se imenovati').

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`. On the reading that čl. 19 covers only rights already held nothing collides here: the acts forbid the appointment only, so everyone they
bar is a candidate (`no_conflict_on_narrow_reading`).

**'Ne može se konačno imenovati'** is read as forbidding the appointment. **Tač. c and d** need no threshold; if proceedings can be 'pokrenut' before the indictment is confirmed, they collide with the
first sentence of čl. 19 too (`collision_heavier_before_indictment`). The witnesses do not need that.

**Other grounds** (tač. a, d; for secondary schools tač. a, c; the choice between candidates) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3300

open BihLaw Bih3299

def primary (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article }

def secondary (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article }

/-- Tač. b. Conditions: a candidate for the appointment; the indictment is confirmed, or a final judgment or measure imposed; the offence is one of the two codes named; prison of three months or more
can be imposed. -/
def Charged (s : Person) : Prop :=
  s.holds = false ∧ (s.indictmentConfirmed = true ∨ s.finalJudgment = true) ∧ s.inNamedCode = true ∧ 3 ≤ s.maxPrisonMonths

/-- Tač. c (primary), tač. d (secondary). Conditions: a candidate; criminal proceedings are started, for any offence. -/
def Started (s : Person) : Prop := s.holds = false ∧ s.started = true

/-- The witness in words: the indictment of a teacher who applies for the post of head of a primary school is confirmed for a grave bodily injury (Krivični zakon FBiH čl. 172 st. 1), punishable by six
months to five years. There is no detention, no ban by the court, no judgment, and the board would otherwise appoint the teacher. Tač. b forbids the appointment; under ZKP čl. 19 such a consequence
begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (primary "čl. 98 st. 10 tač. b") Charged) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same under tač. c. -/
theorem conflict_started : GenuineConflict (bar (primary "čl. 98 st. 10 tač. c") Started) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a secondary school, tač. b. -/
theorem conflict_secondary : GenuineConflict (bar (secondary "čl. 141 st. 12 tač. b") Charged) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a secondary school, tač. d. -/
theorem conflict_secondary_started : GenuineConflict (bar (secondary "čl. 141 st. 12 tač. d") Started) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- The other reading of the threshold in tač. b, that the lowest prescribed punishment is three months or more: the conflict stays. -/
theorem conflict_if_lowest_punishment :
    GenuineConflict (bar (primary "čl. 98 st. 10 tač. b") fun s =>
      s.holds = false ∧ (s.indictmentConfirmed = true ∨ s.finalJudgment = true) ∧ s.inNamedCode = true ∧ 3 ≤ s.minPrisonMonths) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨rfl, Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The reading not taken, that čl. 19 covers only rights already held: neither bar collides with it. -/
theorem no_conflict_on_narrow_reading (src : Source) :
    ¬ GenuineConflict (bar src Charged) (notBefore .heldRight) ∧ ¬ GenuineConflict (bar src Started) (notBefore .heldRight) :=
  ⟨fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h, fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h⟩

/-- A heavier offence before the indictment is confirmed, on the reading that proceedings can be 'pokrenut' earlier: tač. c and d break the first sentence of čl. 19 too. -/
theorem collision_heavier_before_indictment (src : Source) (s : Person) (hs : Started s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false) :
    Collide (bar src Started) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho

end BihLaw.Findings.Bih3300
