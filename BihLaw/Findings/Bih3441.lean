import BihLaw.Findings.Bih3427

/-!
# BIH-3441: Candidate for the police in Županija Posavska charged with an offence punishable by up to five years: not eligible once the indictment is confirmed (Zakon o policijskim službenicima čl. 57 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Županije Posavske (Narodne novine Županije Posavske 17/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i
Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 57 tač. f: 'Opći uvjeti koje moraju ispunjavati kandidati za policijskog službenika su: … da protiv njega nije pokrenut kazneni postupak ili potvrđena optužnica;' Čl. 56 st. 1:
  candidates who do not meet the conditions are excluded.
* čl. 84 st. 1 tač. e: 'Policijski službenik može biti unapređen u viši čin pod uvjetom da je: … da se protiv njega ne vodi kazneni ili stegovni postupak za težu povredu službene dužnosti;'

**Narrowed in the cross-check (MH-2516)** to čl. 57 tač. f. The promotion rule of čl. 84 names no day, so the reading that čl. 19 gives it stays open; it is proved below on the
literal reading (`conflict_promotion`) and is not part of the certified claim.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`.

**'Pokrenut … ili potvrđena optužnica'**: either of the two defeats the condition. The act thus sets the day itself, and the way out that čl. 19 gives the first day is closed for the entry
rule (`conflict_even_if_zkp_sets_the_day_of_started`). It stays open for the promotion rule, which says only 'ne vodi' (`Bih3427.no_collision_if_zkp_sets_the_day`).

**'Kazneni ili stegovni postupak za težu povredu službene dužnosti'**: the last words go with 'stegovni', because criminal proceedings are conducted for an offence, not for a breach of duty.
If they went with both, the witness would be an offence in office (`conflict_promotion_if_only_offences_in_office`).

**'Može biti unapređen … pod uvjetom'**: whether to promote is open, but not where the condition fails.

**Other grounds** (the other criteria, disciplinary proceedings, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3441

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

/-- Čl. 57 tač. f. Conditions: a candidate for the police; proceedings are started, or the indictment is confirmed, for any offence. -/
def StartedOrIndicted (s : Person) : Prop := s.holds = false ∧ (s.started = true ∨ s.indictmentConfirmed = true)

def posavina (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o policijskim službenicima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 17/25", article }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Čl. 57 tač. f shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (posavina "čl. 57 tač. f") StartedOrIndicted) (notBefore .anyRight) :=
  Bih3302.conflict_if_either_suffices rfl

/-- The entry rule names the confirmed indictment itself. Even if čl. 19 gave the first day to the words 'nije pokrenut', the second limb would still bar the candidate before the judgment. -/
theorem conflict_even_if_zkp_sets_the_day_of_started :
    GenuineConflict (bar (posavina "čl. 57 tač. f") fun s => s.holds = false ∧ ((s.started = true ∧ begun s = true) ∨ s.indictmentConfirmed = true)) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inr rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- Promotion: the same indictment of a police officer who applies for a higher rank and meets every other criterion. Tač. e rules the promotion out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict_promotion : GenuineConflict (bar (posavina "čl. 84 st. 1 tač. e") Started) (notBefore .anyRight) := conflict_of rfl

/-- The indictment of an officer for negligent work in the service (Krivični zakon FBiH čl. 387 st. 1, 'od tri mjeseca do pet godina') is confirmed. `listed`: the offence is a breach of official duty. -/
def inOffice : Person := { applicant with minPrisonMonths := 3, maxPrisonMonths := 60, violent := false, listed := true }

/-- The other reading of čl. 84, that 'za težu povredu službene dužnosti' limits the criminal proceedings too: the conflict stays, for an offence in office. -/
theorem conflict_promotion_if_only_offences_in_office :
    GenuineConflict (bar (posavina "čl. 84 st. 1 tač. e") fun s => Started s ∧ s.listed = true) (notBefore .anyRight) :=
  ⟨inOffice, collision ⟨⟨rfl, rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

end BihLaw.Findings.Bih3441
