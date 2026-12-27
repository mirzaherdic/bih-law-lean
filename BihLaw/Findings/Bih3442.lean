import BihLaw.Findings.Bih3429

/-!
# BIH-3442: Person in Županija Posavska charged with a listed offence punishable by up to five years: approval to acquire a weapon refused, and an approval already held withdrawn, once an investigation or criminal proceedings run (Zakon o oružju i streljivu čl. 11 st. 2 tač. c, d, čl. 20 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Zakon o oružju i streljivu (Narodne novine Županije Posavske 4/18, 11/22, 8/25). Federal act: Zakon o krivičnom
postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 11 st. 1: 'Nadležni organ izdaje fizičkoj osobi odobrenje za nabavku oružja ukoliko ispunjava opće i posebne uvjete.'
* čl. 11 st. 2 tač. d: 'da se protiv njega ne vodi istraga ili kazneni postupak za kaznena djela iz stavka (2). točke c) ovoga članka'
* čl. 11 st. 2 tač. c: 'da nije pravomoćno osuđena za kaznena djela protiv: BiH, FBiH, vrijednosti zaštićenih međunarodnim pravom, života i tijela, …'
* čl. 20 st. 1: 'Odobrenje za nabavku oružja oduzet će se ako poslije izdavanja odobrenja nastupi neki od razloga iz članka 11. stavak (2) točke b),
  c), d), e) i f)'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval loses it on the same condition, and there the conflict stays on both
readings (`conflict_withdrawal_on_narrow_reading`).

**The act names the investigation.** It bars before any indictment, so čl. 19 cannot be read as giving the first day of the bar (the way out in
BIH-3311, MH-2421). For the same reason it also collides with the first sentence of čl. 19, for offences punishable by more than five years
(`collision_heavier_under_investigation`).

**The taking of weapons** (čl. 42 st. 1) is not claimed: under st. 2 the police weigh the need in the cases of tač. c, d and f 'za delikte s blažim
posljedicama' of persons who are no repeat offenders. Čl. 11 and 20 have no such clause.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 3 (weapons 'za potrebe' of the armed forces, the police and the other bodies named) is an exception; the witness is not one of
them.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3442

open BihLaw Bih3299 Bih3429

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

/-- The witness offence stands in chapter XVI of the Krivični zakon FBiH, 'krivična djela protiv života i tijela', a group of tač. c. -/
def listedApplicant : Person := { negligent with listed := true }

def listedHolder : Person := { listedApplicant with holds := true }

/-- The norm of čl. 11 st. 2 tač. d. Conditions: an applicant; the case the point excludes; no exception. -/
def refusal : Norm Person Decision := bar (zp "čl. 11 st. 2 tač. d") (Applicant InvestigatedListed) [service (zp "čl. 3")]

/-- čl. 20 st. 1. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (zp "čl. 20 st. 1") (Holder InvestigatedListed) [service (zp "čl. 3")]

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years, not in traffic. There is no detention, no ban by the
court, no judgment, and every other condition is met. The point closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict refusal (notBefore .anyRight) :=
  ⟨listedApplicant, collision ⟨rfl, Or.inr rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict approvalWithdrawn (notBefore .anyRight) :=
  ⟨listedHolder, collision ⟨rfl, Or.inr rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- Control: the withdrawal also collides on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading : GenuineConflict approvalWithdrawn (notBefore .heldRight) :=
  ⟨listedHolder, collision ⟨rfl, Or.inr rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- An investigation alone already bars: also for an offence punishable by more than five years, before the indictment is confirmed. -/
theorem collision_heavier_under_investigation (s : Person) (hs : Applicant InvestigatedListed s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false) (he : s.exempt = false) :
    Collide refusal (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho (no_service _ he)

end BihLaw.Findings.Bih3442
