import BihLaw.Findings.Bih3429

/-!
# BIH-3448: Person in Hercegovačko-neretvanski kanton charged with an offence punishable by up to five years: approval to acquire a weapon refused, and an approval or weapon already held taken away, once criminal proceedings run (Zakon o oružju i municiji čl. 10 st. 2 tač. c, čl. 21 st. 3, čl. 46 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona
5/17, 5/20). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an
unofficial consolidation in `corpus/`.

* čl. 10 st. 1: 'Nadležni organ izdaje fizičkom licu odobrenje za nabavku oružja ukoliko ispunjava opšte i posebne uslove.'
* čl. 10 st. 2 tač. c: 'nije osuđivano za krivično djelo ili da se protiv lica ne vodi krivični postupak, izuzev za krivična djela bezbjednosti javnog
  saobraćaja'
* čl. 11 st. 4: 'Postojanje uslova iz člana 10. stava (2) tačke c) ovog Zakona dokazuje se na osnovu uvjerenja nadležnog suda i uvjerenja organa
  nadležnog za vođenje krivičnih evidencija'
* čl. 21 st. 3: 'Odobrenje za nabavku oružja oduzet će se ako nakon izdavanja odobrenja stranka prestane ispunjavati jedan od uslova za izdavanje
  odobrenja utvrđenim članom 10. Zakona.'
* čl. 46 st. 1: 'Oružje, municija i isprave o oružju oduzimaju se od fizičkog lica ako prestane ispunjavati uslove iz člana 10. stava (2) tački b),
  c), d) i e)'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval or the weapon loses it on the same condition, and there the conflict
stays on both readings (`conflict_withdrawal_on_narrow_reading`).

**'Ne vodi se … postupak' names no stage.** With a confirmed indictment and no judgment the proceedings run on every reading, and the witness has
them. But the act does not say from which day it bars; čl. 19 can be read as giving that day, and then nothing collides
(`Bih3429.no_conflict_if_zkp_sets_the_day`; so BIH-3311, MH-2421). Not taken: the condition is a fact of the day of the decision, proved by a
certificate of the court (čl. 11 st. 4).

**'Ili'** is read as asking for both conditions, as decided for the four laws with these words in `Bih3429`: čl. 11 st. 4 has both established. The
other reading is `Bih3429.no_conflict_if_either_condition_suffices`.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 2 st. 3 (members of 'agencija, organa i institucija u Bosni i Hercegovini, koji nabavljaju i nose oružje i municiju u skladu
sa propisima') is an exception; the witness is not one of them.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3448

open BihLaw Bih3299 Bih3429

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article }

/-- The norm of čl. 10 st. 2 tač. c. Conditions: an applicant; the case the point excludes; no exception. -/
def refusal : Norm Person Decision := bar (hnk "čl. 10 st. 2 tač. c") (Applicant RunningNotTraffic) [service (hnk "čl. 2 st. 3")]

/-- čl. 21 st. 3. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (hnk "čl. 21 st. 3") (Holder RunningNotTraffic) [service (hnk "čl. 2 st. 3")]

/-- čl. 46 st. 1. Conditions: a person who has the weapon and its document; the case the point excludes has come about. -/
def weaponTaken : Norm Person Decision := bar (hnk "čl. 46 st. 1") (Holder RunningNotTraffic) [service (hnk "čl. 2 st. 3")]

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years, not in traffic. There is no detention, no ban by the
court, no judgment, and every other condition is met. The point closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict refusal (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict approvalWithdrawn (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same indictment of a person who has the weapon and its document: both are taken away. -/
theorem conflict_weapon_taken : GenuineConflict weaponTaken (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- Control: the withdrawals also collide on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading :
    GenuineConflict approvalWithdrawn (notBefore .heldRight) ∧ GenuineConflict weaponTaken (notBefore .heldRight) :=
  ⟨⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩,
    ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩⟩

end BihLaw.Findings.Bih3448
