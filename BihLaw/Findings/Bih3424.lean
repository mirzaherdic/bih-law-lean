import BihLaw.Findings.Bih3299

/-!
# BIH-3424: Candidate for civil servant or employee in Unsko-sanski kanton charged with an offence punishable by up to five years: may not be admitted once criminal proceedings run (Zakon o državnoj službi čl. 35 st. 1 tač. g, čl. 76 st. 1 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432. Cantonal act: Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i
Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 35 st. 1 tač. g: 'Da bi bilo postavljeno na radno mjesto državnog službenika lice mora ispunjavati sljedeće opće uvjete: … da se protiv njega ne vodi krivični postupak.'
* čl. 76 st. 1 tač. g: 'U radni odnos u organ državne službe na radno mjesto namještenika može biti primljeno lice koje ispunjava sljedeće opće uvjete: … da se ne vodi krivični postupak protiv tog lica.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`. This module also holds what BIH-3435, 3439, 3452 and 3457 share.

**'Ne vodi se krivični postupak'**: proceedings that are started and have not ended (`started`). With a confirmed indictment they run on every reading, and the witness has one. If they run already before
that, the bar collides with the first sentence of čl. 19 too, for heavier offences (`collision_heavier_before_indictment`); the claim does not rest on it.

**Does čl. 19 supply the first day of the bar?** The condition names no stage of the proceedings. Read together with čl. 19 it could bar only from the day that article gives, and then nothing collides
(`no_collision_if_zkp_sets_the_day`; this keeps BIH-3311 a candidate). It is **not** taken here: the point describes a fact on the day the body checks the conditions, that proceedings are running, and does not
use the words 'pokretanje postupka'; from the convicting judgment on it would add little. The words do not exclude the other reading.

**Only candidates**, so on the reading that čl. 19 covers only rights already held nothing collides (`no_conflict_on_narrow_reading`).

**Other grounds** (the other points, a better candidate) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none. Persons outside the act (čl. 10) are outside the situation type.
-/

namespace BihLaw.Findings.Bih3424

open BihLaw Bih3299

/-! ## Shared with BIH-3435, 3439, 3452 and 3457 -/

/-- Conditions: a candidate for a post in the civil service; criminal proceedings run against the person, for any offence. -/
def Running (s : Person) : Prop := s.holds = false ∧ s.started = true

/-- The indictment of a candidate for a light bodily injury (Krivični zakon FBiH čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine') is confirmed. No detention, court ban or judgment; no
other ground. -/
def lightInjury : Person := { applicant with minPrisonMonths := 0, maxPrisonMonths := 12 }

theorem conflict_of {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src Running) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-! ### Controls -/

/-- A bar whose first day is the one čl. 19 gives. -/
def barFromDay (src : Source) (case : Person → Prop) (ex : List (Exception Person) := []) : Norm Person Decision :=
  bar src (fun s => case s ∧ begun s = true) ex

/-- The reading not taken: čl. 19 gives the first day of a rule that names none. Then nothing collides. -/
theorem no_collision_if_zkp_sets_the_day (src : Source) (case : Person → Prop) (r : Reading) (s : Person) (ex : List (Exception Person) := []) :
    ¬ Collide (barFromDay src case ex) (notBefore r) s :=
  fun ⟨ha, hb, _⟩ => Bool.false_ne_true (hb.1.2.symm.trans ha.1.2)

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src Running) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-- Proceedings that run before the indictment is confirmed, where that is possible: the bar also collides for offences punishable by more than five years. -/
theorem collision_heavier_before_indictment (src : Source) (s : Person) (hs : Running s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false) :
    Collide (bar src Running) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho

/-! ## BIH-3424 -/

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

/-- The witness in words: the indictment of a person who applies for a post as civil servant is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no detention, no ban by
the court, no judgment, and every other condition is met. Tač. g shuts the person out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (usk "čl. 35 st. 1 tač. g") Running) (notBefore .anyRight) := conflict_of rfl

/-- The same for a post as employee ('namještenik'). -/
theorem conflict_employee : GenuineConflict (bar (usk "čl. 76 st. 1 tač. g") Running) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3424
