import BihLaw.Findings.Bih3425

/-!
# BIH-3426: Founder of a private preschool institution or a playroom in Unsko-sanski kanton charged with an offence punishable by up to five years: may not be the founder once criminal proceedings run (Zakon o predškolskom odgoju i obrazovanju čl. 13 st. 6, čl. 23 st. 2) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2433. Cantonal act: Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

* čl. 13 st. 6: 'Ukoliko je osnivač predškolske ustanove fizičko lice, to lice ne može biti lice protiv koga se vodi krivični postupak, ni lice koje je pravosnažno osuđeno na kaznu propisanu Krivičnim
  zakonom Federacije Bosne i Hercegovine …, ni lice koje se vodi u registru osoba pravosnažno osuđenih za kaznena djela protiv spolne slobode i morala prema djeci i maloljetnicima …'
* čl. 23 st. 2: the same for the founder of a playroom ('igraonica').
* Who decides: the minister, on the commission's record, whether the conditions for founding an institution are met (čl. 16 st. 3 to 8); for a playroom the body that registers the company or craft
  (čl. 23 st. 5), then the inspectorate (st. 11 to 13).

**Shared parts.** The person, the decision, ZKP čl. 19 and the decision that a bar is a 'ograničenje određenih prava' are in `BihLaw/Findings/Bih3299.lean`; the running proceedings, the witness and the
reading that čl. 19 gives the first day (`Bih3425.no_collision_if_zkp_sets_the_day`, the weakest point: these provisions name no day) in `BihLaw/Findings/Bih3425.lean`.

**The situation** is a founder who is a natural person. The limbs on convicted persons are BIH-1803 and are left out; a final judgment is another ground here.

**A person who wants to be founder, and one who already is.** 'Ne može biti' has no condition that the founding lies ahead. The claim is about the first; the second is a control, because the act does not
say in so many words what follows when proceedings start later (the ministry may close an institution that no longer meets the conditions, čl. 19 st. 3, 4; the inspectorate a playroom, čl. 23 st. 12, 13).
-/

namespace BihLaw.Findings.Bih3426

open BihLaw Bih3299 Bih3425

def institution : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 13 st. 6" }

def playroom : Source := { institution with article := "čl. 23 st. 2" }

/-- The witness in words: a natural person asks to found a private preschool institution; their indictment for a light bodily injury, punishable by a fine or up to one year, is confirmed. There is no
detention, no ban by the court, no judgment, and every other condition is met. Čl. 13 st. 6 shuts the person out because of the proceedings; under ZKP čl. 19 such a consequence begins only on the day of
the convicting judgment. -/
theorem conflict : GenuineConflict (bar institution Running) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a playroom. -/
theorem conflict_playroom : GenuineConflict (bar playroom Running) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- If 'ne može biti' is read as reaching only a person who is not yet the founder, the conflict stays. -/
theorem conflict_if_only_new_founders : GenuineConflict (bar institution RunningCandidate) (notBefore .anyRight) := conflict_of rfl

/-- On the reading that čl. 19 covers only rights already held, nothing collides for a new founder. -/
theorem no_conflict_new_founder_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src RunningCandidate) (notBefore .heldRight) :=
  Bih3425.no_conflict_on_narrow_reading src

/-- On that reading a founder already in place, if 'ne može biti' reaches one, still loses the position too early. -/
theorem conflict_founder_in_place_on_narrow_reading : GenuineConflict (bar institution Running) (notBefore .heldRight) :=
  ⟨{ lightInjury with holds := true }, collision ⟨rfl, rfl⟩ rfl rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

end BihLaw.Findings.Bih3426
