import BihLaw.Findings.Bih3429

/-!
# BIH-3450: Person in Srednjobosanski kanton charged with an offence punishable by up to five years: approval to acquire a weapon refused, and an approval already held withdrawn, once criminal proceedings run (Zakon o nabavci, držanju i nošenju oružja i municije čl. 11 st. 2 tač. d, čl. 22 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Zakon o nabavci, držanju i nošenju oružja i municije (Službene novine Srednjobosanskog kantona 12/14, 9/15,
10/22). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

* čl. 11 st. 1: 'Nadležna policijska stanica izdat će fizičkom licu odobrenje za nabavku oružja B kategorije ako ispunjava opće i posebne uvjete.'
* čl. 11 st. 2 tač. d: 'da se protiv lica ne vodi krivični postupak, osim za krivična djela protiv sigurnosti saobraćaja'
* čl. 12 st. 4: 'Postojanje uvjeta … dokazuje se …, a za tačku d) potvrdom nadležnoga suda.'
* čl. 22 st. 1: 'Odobrenje za nabavku oružja oduzet će se ako nakon izdavanja odobrenja nastupi neki od slučajeva koji bi bio u suprotnosti s uvjetima
  utvrđenim tačkama b), c), d), e) i f) stava (2)'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval loses it on the same condition, and there the conflict stays on both
readings (`conflict_withdrawal_on_narrow_reading`).

**'Ne vodi se … postupak' names no stage.** With a confirmed indictment and no judgment the proceedings run on every reading, and the witness has
them. But the act does not say from which day it bars; čl. 19 can be read as giving that day, and then nothing collides
(`Bih3429.no_conflict_if_zkp_sets_the_day`; so BIH-3311, MH-2421). Not taken: the condition is a fact of the day of the decision, proved by a
certificate of the court (čl. 12 st. 4), and čl. 46 st. 3 of the act lets the taking of weapons begin with 'pokretanje' of the proceedings.

**The taking of weapons** is not claimed here: čl. 46 st. 3 has its own rule for started proceedings (BIH-3451). **'Može izdati'** in čl. 17 st. 1
speaks of an applicant who meets the conditions; one who does not cannot get the approval under čl. 11 st. 1 either way.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 2 st. 3 (the armed forces, police officers and the other services named, 'kada drže i nose oružje i municiju prema propisima
svojih službi') and, for the application only, čl. 17 st. 2 (for a further weapon of the same kind on a valid weapon list only the good reason is
checked, 'dok se ostali uvjeti iz člana 11. ne utvrđuju') are exceptions; the witness is neither.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3450

open BihLaw Bih3299 Bih3429

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

/-- The norm of čl. 11 st. 2 tač. d. Conditions: an applicant; the case the point excludes; no exception. -/
def refusal : Norm Person Decision := bar (sbk "čl. 11 st. 2 tač. d") (Applicant OnlyRunningNotTraffic) [service (sbk "čl. 2 st. 3"), unchecked (sbk "čl. 17 st. 2")]

/-- čl. 22 st. 1. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (sbk "čl. 22 st. 1") (Holder OnlyRunningNotTraffic) [service (sbk "čl. 2 st. 3")]

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years, not in traffic. There is no detention, no ban by the
court, no judgment, and every other condition is met. The point closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict refusal (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_exception _ _ rfl rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict approvalWithdrawn (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- Control: the withdrawal also collides on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading : GenuineConflict approvalWithdrawn (notBefore .heldRight) :=
  ⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

end BihLaw.Findings.Bih3450
