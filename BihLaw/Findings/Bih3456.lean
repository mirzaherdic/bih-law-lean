import BihLaw.Findings.Bih3429

/-!
# BIH-3456: Owner of a weapon in Tuzlanski kanton charged with an offence punishable by up to five years: weapon and papers are taken at once, before the criminal proceedings end (Zakon o oružju i municiji čl. 50 st. 2, čl. 10 st. 2 tač. d) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

**Narrowed in the cross-check (MH-2521)** to čl. 50 st. 2 (`conflict_weapon_taken_at_once`). The refusal and the withdrawals under čl. 22 and 48
(`conflict`, `conflict_approval_withdrawn`, `conflict_weapon_taken`) name no day, so čl. 19 can be read as giving it; they are not part of the finding.

Formalized in MH-2436. Cantonal act: Zakon o oružju i municiji (Službene novine Tuzlanskog kantona 3/25, 10/26). Federal act: Zakon o krivičnom
postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 10 st. 1: 'Nadležna policijska uprava izdat će fizičkoj osobi odobrenje za nabavljanje i posjedovanje vatrenog oružja i bitnih dijelova
  kategorije B ukoliko ispunjava opće i posebne uvjete iz stavaka (2) i (3) ovog članka.'
* čl. 10 st. 2 tač. d: 'da nije osuđivana za kazneno djelo ili da se protiv iste osobe ne vodi kazneni postupak, osim za kaznena djela protiv
  sigurnosti javnog prometa učinjena iz nehata, koja za posljedicu imaju tjelesnu povredu ili materijalnu štetu'
* čl. 11 st. 6: 'Uvjeti iz članka 10. stavak (2) točke d) ovog zakona utvrđuju se na temelju uvjerenja o neosuđivanosti, …, odnosno uvjerenja o
  nevođenju kaznenog postupka izdatog od nadležnog suda'
* čl. 22 st. 3: 'Odobrenje iz stavka (1) ovog članka, će se ukinuti ako fizička osoba prestane ispunjavati uvjete iz članka 10. ovog zakona'
* čl. 48 st. 2: 'Vatreno oružje, bitni dijelovi, municija i isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz članka
  10.'
* čl. 50 st. 2: 'Oružje, bitni dijelovi, municija i isprave o oružju će se privremeno oduzeti odmah i prije okončanja upravnog, prekršajnog ili
  kaznenog postupka za kaznena djela i prekršaje iz članka 10. stavak (2) točke d) i e) ovog zakona'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval or the weapon loses it on the same condition, and there the conflict
stays on both readings (`conflict_withdrawal_on_narrow_reading`).

**'Ne vodi se … postupak' names no stage.** With a confirmed indictment and no judgment the proceedings run on every reading, and the witness has
them. But the act does not say from which day it bars; čl. 19 can be read as giving that day, and then nothing collides
(`Bih3429.no_conflict_if_zkp_sets_the_day`; so BIH-3311, MH-2421). Not taken: the condition is a fact of the day of the decision, proved by a
certificate of the court not older than 30 days (čl. 11 st. 6), and čl. 50 st. 2 has the weapon taken 'odmah i prije okončanja' of the proceedings for
the same offences. That article names the time itself, so there the other reading is not open (`conflict_weapon_taken_at_once`).

**'Ili'** is read as asking for both conditions, as decided for the four laws with these words in `Bih3429`: čl. 11 st. 6 has both established. The
other reading is `Bih3429.no_conflict_if_either_condition_suffices`.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 4 st. 3 (weapons 'za potrebe' of the armed forces, the police and the other bodies named) and, for the application only, čl.
11 st. 9 (who holds a weapon list and applies for another weapon 'опште услове … доказује предочавањем оружног листа') are exceptions; the witness is
neither.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3456

open BihLaw Bih3299 Bih3429

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

/-- The norm of čl. 10 st. 2 tač. d. Conditions: an applicant; the case the point excludes; no exception. -/
def refusal : Norm Person Decision := bar (tk "čl. 10 st. 2 tač. d") (Applicant RunningNotTraffic) [service (tk "čl. 4 st. 3"), unchecked (tk "čl. 11 st. 9")]

/-- čl. 22 st. 3. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (tk "čl. 22 st. 3") (Holder RunningNotTraffic) [service (tk "čl. 4 st. 3")]

/-- čl. 48 st. 2. Conditions: a person who has the weapon and its document; the case the point excludes has come about. -/
def weaponTaken : Norm Person Decision := bar (tk "čl. 48 st. 2") (Holder RunningNotTraffic) [service (tk "čl. 4 st. 3")]

/-- čl. 50 st. 2. Conditions: a person who has the weapon; proceedings for an offence of čl. 10 st. 2 tač. d are not ended. The other cases of the paragraph (misdemeanours, danger, urgency) are left out.
The closing words 'a postojanje činjenica na kojima se zasniva rješenje je utvrđeno ili su učinjene vjerojatnim' are met by the witness: an indictment is confirmed only on 'osnovana sumnja' (ZKP čl. 243 st. 3). -/
def weaponTakenAtOnce : Norm Person Decision := bar (tk "čl. 50 st. 2") (Holder OnlyRunningNotTraffic) [service (tk "čl. 4 st. 3")]

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years, not in traffic. There is no detention, no ban by the
court, no judgment, and every other condition is met. The point closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict refusal (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_exception _ _ rfl rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict approvalWithdrawn (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same indictment of a person who has the weapon and its document: both are taken away. -/
theorem conflict_weapon_taken : GenuineConflict weaponTaken (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same person: the weapon is taken 'odmah', before the proceedings end. -/
theorem conflict_weapon_taken_at_once : GenuineConflict weaponTakenAtOnce (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- Control: the withdrawals also collide on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading :
    GenuineConflict approvalWithdrawn (notBefore .heldRight) ∧ GenuineConflict weaponTaken (notBefore .heldRight) :=
  ⟨⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩,
    ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩⟩

end BihLaw.Findings.Bih3456
