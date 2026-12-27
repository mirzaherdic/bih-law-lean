import BihLaw.Findings.Bih3425

/-!
# BIH-3453: Candidate for a post in a primary or secondary school in Tuzlanski kanton charged with a listed offence punishable by up to five years: may not be employed once criminal proceedings run (Zakon o osnovnom odgoju i obrazovanju čl. 75a st. 1 tač. e, Zakon o srednjem obrazovanju i odgoju čl. 94a st. 1 tač. e) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2433. Cantonal acts: Закон о основном одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst to 5/25); Закон о средњем образовању и одгоју (Službene
novine Tuzlanskog kantona 10/20 – prečišćeni tekst to 18/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

* čl. 75a st. 1: 'Da bi zasnovala radni odnos u školi, osoba mora ispunjavati sljedeće opće uvjete: … e) da se protiv nje ne vodi kazneni postupak za neko od kaznenih djela iz članka 88. stavak (1).'
* čl. 94a st. 1 tač. e: the same, 'iz članka 106. stavak (1) ovog zakona'.
* čl. 88 st. 1, čl. 106 st. 1 (suspension of staff once the indictment is confirmed): bribery and offences against official duty, offences against sexual freedom and morals, other offences punishable by
  more than five years, 'kao i za krivična djela … Krivotvorenje isprave i Posebni slučajevi krivotvorenja isprave, … bez obzira na visinu zaprijećene kazne'.

**Shared parts.** The person, the decision, ZKP čl. 19 and the decision that a bar on a post is a 'ograničenje određenih prava' are in `BihLaw/Findings/Bih3299.lean`; the running proceedings and the
reading that čl. 19 gives the first day (`Bih3425.no_collision_if_zkp_sets_the_day`, the weakest point) in `BihLaw/Findings/Bih3425.lean`.

**What the reference takes over**: the offences ('kaznenih djela iz članka 88'), not the stage that article names. If it took over the stage as well, the bar would begin with the confirmed indictment; the
witness is still a case (`conflict_if_reference_takes_the_stage`), and the provision would then name its day itself.

**Only candidates**: on the reading that čl. 19 covers only rights already held nothing collides (`no_conflict_on_narrow_reading`).

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none. St. 3 lifts the age limit only.
-/

namespace BihLaw.Findings.Bih3453

open BihLaw Bih3299 Bih3425

def primary : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25",
    article := "čl. 75a st. 1 tač. e" }

def secondary : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25", article := "čl. 94a st. 1 tač. e" }

/-- Conditions: a candidate for a post in the school; criminal proceedings run; the offence is one of those of čl. 88 st. 1 (čl. 106 st. 1), quoted above (`listed`). -/
def RunningListed (s : Person) : Prop := s.holds = false ∧ Running s ∧ s.listed = true

/-- The indictment of a candidate for forging a document (Krivični zakon FBiH čl. 373 st. 1, 'novčanom kaznom ili kaznom zatvora do tri godine') is confirmed. No detention, court ban or judgment; no other
ground. -/
def forger : Person := { applicant with minPrisonMonths := 0, maxPrisonMonths := 36, violent := false, listed := true }

/-- The witness in words: the indictment of a person who applies for a post in a primary school is confirmed for forging a document, a listed offence punishable by a fine or up to three years. There is no
detention, no ban by the court, no judgment, and every other condition is met. Tač. e shuts the person out because of the proceedings; under ZKP čl. 19 such a consequence begins only on the day of the
convicting judgment. -/
theorem conflict : GenuineConflict (bar primary RunningListed) (notBefore .anyRight) :=
  ⟨forger, collision ⟨rfl, ⟨rfl, rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a secondary school. -/
theorem conflict_secondary : GenuineConflict (bar secondary RunningListed) (notBefore .anyRight) :=
  ⟨forger, collision ⟨rfl, ⟨rfl, rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- The other reading of the reference, that it takes over the confirmed indictment too: the conflict stays. -/
theorem conflict_if_reference_takes_the_stage :
    GenuineConflict (bar primary fun s => RunningListed s ∧ s.indictmentConfirmed = true) (notBefore .anyRight) :=
  ⟨forger, collision ⟨⟨rfl, ⟨rfl, rfl⟩, rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src RunningListed) (notBefore .heldRight) :=
  no_conflict_for_candidates_on_narrow_reading src _ fun _ h => h.1

end BihLaw.Findings.Bih3453
