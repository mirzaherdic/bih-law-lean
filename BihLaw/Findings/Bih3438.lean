import BihLaw.Findings.Bih3429

/-!
# BIH-3438: Person in Kanton 10 charged with an offence punishable by up to five years: approval to acquire a weapon refused, and an approval or weapon already held taken away, once criminal proceedings run (Zakon o oružju i streljivu čl. 9 st. 2 tač. d, čl. 21 st. 3, čl. 48 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Zakon o oružju i streljivu Hercegbosanske županije (Narodne novine Hercegbosanske županije 7/26). Federal act:
Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in
`corpus/`.

* čl. 9 st. 1: 'Nadležna policijska postaja izdat će fizičkoj osobi odobrenje za nabavljanje vatrenog oružja i bitnih dijelova kategorije B, ukoliko
  ispunjava opće i posebne uvjete.'
* čl. 9 st. 2 tač. d: 'da nije osuđivana za kazneno djelo ili da se protiv osobe ne vodi kazneni postupak, osim za kaznena djela protiv sigurnosti
  javnog prometa učinjena iz nehaja, koja za posljedicu imaju tjelesnu povredu ili materijalnu štetu'
* čl. 10 st. 5: 'Uvjet iz članka 9. stavak (2) točke d) ovog zakona, odnosno da se protiv osobe ne vodi kazneni postupak, dokazuje se na temelju
  uvjerenja nadležnog suda …, a činjenica o neosuđivanosti utvrđuje se pribavljanjem podataka po službenoj dužnosti.'
* čl. 21 st. 3: 'Odobrenje iz stavka (1) ovog članka, rješenjem će se ukinuti ako fizička osoba prestane ispunjavati uvjete iz članka 9. ovog zakona'
* čl. 48 st. 1: 'Vatreno oružje, bitni dijelovi, streljivo i isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz
  članka 9.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval or the weapon loses it on the same condition, and there the conflict
stays on both readings (`conflict_withdrawal_on_narrow_reading`).

**'Ne vodi se … postupak' names no stage.** With a confirmed indictment and no judgment the proceedings run on every reading, and the witness has
them. But the act does not say from which day it bars; čl. 19 can be read as giving that day, and then nothing collides
(`Bih3429.no_conflict_if_zkp_sets_the_day`; so BIH-3311, MH-2421). Not taken: the condition is a fact of the day of the decision, proved by a
certificate of the court not older than 30 days (čl. 10 st. 5).

**'Ili'** is read as asking for both conditions, as decided for the four laws with these words in `Bih3429`: čl. 10 st. 5 has both established. The
other reading is `Bih3429.no_conflict_if_either_condition_suffices`.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 5 (the armed forces, police officers and the other services named, 'kada drže i nose oružje i streljivo prema posebnim
propisima') and, for the application only, čl. 9 st. 6 (who applies for the same kind of weapon on a valid weapon list 'ne dokazuje ispunjenost općih
i posebnih uvjeta') are exceptions; the witness is neither.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3438

open BihLaw Bih3299 Bih3429

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 7/26", article }

/-- The norm of čl. 9 st. 2 tač. d. Conditions: an applicant; the case the point excludes; no exception. -/
def refusal : Norm Person Decision := bar (k10 "čl. 9 st. 2 tač. d") (Applicant RunningNotTraffic) [service (k10 "čl. 5"), unchecked (k10 "čl. 9 st. 6")]

/-- čl. 21 st. 3. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (k10 "čl. 21 st. 3") (Holder RunningNotTraffic) [service (k10 "čl. 5")]

/-- čl. 48 st. 1. Conditions: a person who has the weapon and its document; the case the point excludes has come about. -/
def weaponTaken : Norm Person Decision := bar (k10 "čl. 48 st. 1") (Holder RunningNotTraffic) [service (k10 "čl. 5")]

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

/-- Control: the withdrawals also collide on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading :
    GenuineConflict approvalWithdrawn (notBefore .heldRight) ∧ GenuineConflict weaponTaken (notBefore .heldRight) :=
  ⟨⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩,
    ⟨negligentHolder, collision ⟨rfl, Or.inl rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩⟩

end BihLaw.Findings.Bih3438
