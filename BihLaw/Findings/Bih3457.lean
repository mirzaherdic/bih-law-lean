import BihLaw.Findings.Bih3424

/-!
# BIH-3457: Candidate for civil servant in Županija Zapadnohercegovačka charged with an offence punishable by up to five years: may not be admitted once the indictment is confirmed (Zakon o državnim službenicima čl. 28 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432. Cantonal act: Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13). Federal
act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 28 tač. g: 'Da bi određena osoba mogla biti primljena u radni odnos i postavljena na radno mjesto državnog službenika, mora ispunjavati sljedeće opće uvjete: … da nije potvrđena optužnica za kazneno djelo.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3424.lean`.

**The bar names the stage itself**, the confirmed indictment, for every offence. So čl. 19 cannot be read as supplying its first day, unlike BIH-3424. For offences punishable by more than five years the
two laws agree (`no_collision_heavier`).

**Other grounds** honour both laws; the witness has none.
-/

namespace BihLaw.Findings.Bih3457

open BihLaw Bih3299 Bih3424

def zzh : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article := "čl. 28 tač. g" }

/-- Conditions: a candidate for a post as civil servant; an indictment for a criminal offence is confirmed. -/
def Indicted (s : Person) : Prop := s.holds = false ∧ s.indictmentConfirmed = true

/-- The witness in words: the indictment of a person who applies for a post as civil servant is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no detention, no ban by
the court, no judgment, and every other condition is met. Tač. g shuts the person out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar zzh Indicted) (notBefore .anyRight) :=
  ⟨lightInjury, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-! ## Controls -/

/-- Offences punishable by more than five years: the two laws agree on the day. -/
theorem no_collision_heavier (r : Reading) (s : Person) (hy : 60 < s.maxPrisonMonths) : ¬ Collide (bar zzh Indicted) (notBefore r) s :=
  fun h => no_collision_heavier_confirmed _ r s hy h.1.1.2 h

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading : ¬ GenuineConflict (bar zzh Indicted) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

end BihLaw.Findings.Bih3457
