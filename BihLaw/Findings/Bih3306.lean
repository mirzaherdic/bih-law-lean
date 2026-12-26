import BihLaw.Findings.Bih3302

/-!
# BIH-3306: Candidate for the police in Kanton 10 charged with an offence punishable by up to five years: not eligible once criminal proceedings are started (Zakon o policijskim službenicima čl. 58 st. 1 tač. e) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o policijskim službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 58 st. 1 tač. e: 'Kandidat za upošljavanje u policijsko tijelo iz članka 53. stavka (1) točke a) i b) Zakona, mora ispunjavati sljedeće opće uvjete: … da protiv njega nije pokrenut kazneni postupak;'
* čl. 57 st. 1: the police body 'osigurava isključenje iz postupka kandidata koji ne ispunjavaju uvjete'.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`. This module also holds what BIH-3307, 3308 and 3309 share.

**'Nije pokrenut kazneni postupak'**: with a confirmed indictment proceedings are started on every reading, and the witness has one. If they can be 'pokrenut' before that, the bar collides with the first
sentence of čl. 19 too, for heavier offences (`collision_heavier_before_indictment`); the claim does not rest on it.

**Only applicants** for the two entry ranks (čl. 53 st. 1 tač. a, b), so on the reading that čl. 19 covers only rights already held nothing collides (`no_conflict_on_narrow_reading`).

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`): the other points of čl. 58, a better applicant, and unworthiness under čl. 59 st. 2 ('dosadašnje ponašanje, navike ili
sklonosti ukazuju na nepouzdanost'), which weighs the conduct itself. The witness has none, and the offence is one of negligence, so that it does not itself point to that.
-/

namespace BihLaw.Findings.Bih3306

open BihLaw Bih3299 Bih3302

/-! ## Shared with BIH-3307, 3308 and 3309 -/

/-- Conditions: an applicant for an entry rank of the police; criminal proceedings are started, for any offence. -/
def Started (s : Person) : Prop := s.holds = false ∧ s.started = true

/-- The point of the other three acts: 'da protiv nje nije pokrenut … postupak i da nije izrečena pravomoćna kazna zatvora za … djelo, osim za … djela protiv sigurnosti saobraćaja'. Conditions: an applicant
for an entry rank; proceedings are started, or a prison sentence is final; the offence is not one against traffic safety (`listed`). The exception is read here as reaching both limbs, the reading that bars
fewer people. -/
def StartedNotTraffic (s : Person) : Prop := s.holds = false ∧ (s.started = true ∨ s.finalJudgment = true) ∧ s.listed = false

theorem conflict_of {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src Started) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

theorem conflict_not_traffic {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src StartedNotTraffic) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-! ### Controls -/

/-- The other reading of the exception, that it reaches convictions only: the conflict stays. -/
theorem conflict_if_exception_for_convictions_only {src : Source} {c : String} (hs : src.jurisdiction = .canton c) :
    GenuineConflict (bar src fun s => s.holds = false ∧ (s.started = true ∨ (s.finalJudgment = true ∧ s.listed = false))) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inl rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading (src : Source) :
    ¬ GenuineConflict (bar src Started) (notBefore .heldRight) ∧ ¬ GenuineConflict (bar src StartedNotTraffic) (notBefore .heldRight) :=
  ⟨fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h, fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h⟩

/-- Proceedings started before the indictment is confirmed, where that is possible: the bar also collides for offences punishable by more than five years. -/
theorem collision_heavier_before_indictment (src : Source) (s : Person) (hs : Started s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false) :
    Collide (bar src Started) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho

/-! ## BIH-3306 -/

def k10police : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article := "čl. 58 st. 1 tač. e" }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Tač. e shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar k10police Started) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3306
