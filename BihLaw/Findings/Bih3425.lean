import BihLaw.Findings.Bih3299

/-!
# BIH-3425: Candidate for a post in a primary school or preschool institution in Unsko-sanski kanton charged with an offence punishable by up to five years: may not be employed once criminal proceedings run (Zakon o osnovnom odgoju i obrazovanju čl. 110 st. 1 tač. g, Zakon o predškolskom odgoju i obrazovanju čl. 42 st. 1 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2433. Cantonal acts: Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26); Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik
Unsko-sanskog kantona 5/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

* čl. 110 st. 1: 'Kandidati koji konkurišu na radna mjesta u osnovnim školama moraju ispunjavati sljedeće opće uvjete: … g) da se protiv njega ne vodi krivični postupak.'
* čl. 42 st. 1 tač. g: the same words for 'radna mjesta u predškolskim ustanovama'.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`. This module also holds what BIH-3426, 3443, 3453 and 3458 share.

**'Ne vodi [se] krivični postupak'** is a state on the day of the decision: proceedings run and have not ended. With a confirmed indictment they run on every reading. If an investigation is enough, the
bar collides with the first sentence of čl. 19 too, for heavier offences (`collision_heavier_before_indictment`); the claim does not rest on it.

**The weakest point: the provision names no day and no stage.** Čl. 19 is written for a rule that ties a limitation to the proceedings and says from which day it begins. Read together, the canton orders
the bar, čl. 19 gives its first day, and nothing collides (`no_collision_if_zkp_sets_the_day`; MH-2421). Against it: the condition is a fact about the candidate at the competition ('kandidati koji konkurišu …
moraju ispunjavati'), and 'ne vodi' is untrue of an accused before the judgment. The words do not decide between the two.

**'Protiv njega'** beside the plural 'kandidati' is read as each candidate. **Only candidates**: on the reading that čl. 19 covers only rights already held nothing collides
(`no_conflict_on_narrow_reading`).

**Other grounds** (the other points, a better candidate) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none. Tač. f is about convictions.
-/

namespace BihLaw.Findings.Bih3425

open BihLaw Bih3299

/-! ## Shared with BIH-3426, 3443, 3453 and 3458 -/

/-- 'Vodi se krivični postupak': proceedings are started and have not ended with a final judgment. -/
def Running (s : Person) : Prop := s.started = true ∧ s.finalJudgment = false

/-- Conditions: a candidate for the post; criminal proceedings run, for any offence. -/
def RunningCandidate (s : Person) : Prop := s.holds = false ∧ Running s

/-- The indictment of a candidate for a light bodily injury (Krivični zakon FBiH čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine') is confirmed. No detention, court ban or judgment; no
other ground. -/
def lightInjury : Person := { applicant with minPrisonMonths := 0, maxPrisonMonths := 12, listed := false }

/-- The witness in a canton: the bar shuts the candidate out, čl. 19 forbids it before the convicting judgment. -/
theorem conflict_of {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src RunningCandidate) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-! ### Controls -/

/-- The other reading of a provision that names no day: it orders the bar, and čl. 19 gives the first day. The bar then applies only once that day has come. -/
def fromDayOfZkp (case : Person → Prop) (s : Person) : Prop := case s ∧ begun s = true

/-- On that reading the two laws complete each other and never collide. -/
theorem no_collision_if_zkp_sets_the_day (src : Source) (case : Person → Prop) (r : Reading) (s : Person) (ex : List (Exception Person) := []) :
    ¬ Collide (bar src (fromDayOfZkp case) ex) (notBefore r) s :=
  fun ⟨ha, hb, _⟩ => Bool.false_ne_true (hb.1.2.symm.trans ha.1.2)

/-- On the reading that čl. 19 covers only rights already held nothing collides, for every bar on candidates. -/
theorem no_conflict_for_candidates_on_narrow_reading (src : Source) (case : Person → Prop) (h : ∀ s, case s → s.holds = false) :
    ¬ GenuineConflict (bar src case) (notBefore .heldRight) :=
  fun ⟨s, hc, _⟩ => no_collision_for_candidate_on_narrow_reading _ s (h s hc.1.1) hc

theorem no_conflict_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src RunningCandidate) (notBefore .heldRight) :=
  no_conflict_for_candidates_on_narrow_reading src _ fun _ h => h.1

/-- Proceedings that run before the indictment is confirmed, where that is possible: the bar also collides for offences punishable by more than five years. -/
theorem collision_heavier_before_indictment (src : Source) (s : Person) (hs : RunningCandidate s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (ho : s.otherGround = false) :
    Collide (bar src RunningCandidate) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hs.2.2 ho

/-! ## BIH-3425 -/

def school : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article := "čl. 110 st. 1 tač. g" }

def preschool : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 42 st. 1 tač. g" }

/-- The witness in words: the indictment of a person who applies for a post in a primary school is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no detention, no ban
by the court, no judgment, and every other condition is met. Tač. g shuts the candidate out because of the proceedings; under ZKP čl. 19 such a consequence begins only on the day of the convicting
judgment. -/
theorem conflict : GenuineConflict (bar school RunningCandidate) (notBefore .anyRight) := conflict_of rfl

/-- The same for a preschool institution. -/
theorem conflict_preschool : GenuineConflict (bar preschool RunningCandidate) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3425
