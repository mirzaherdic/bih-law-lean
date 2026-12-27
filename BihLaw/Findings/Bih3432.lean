import BihLaw.Findings.Bih3429

/-!
# BIH-3432: Person in Zeničko-dobojski kanton charged with an offence punishable by up to five years: approval to acquire a weapon refused, and an approval or weapon already held taken away, once an investigation or criminal proceedings run (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 8 st. 2 tač. c, čl. 23 st. 1, čl. 37 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Zeničko-dobojskog kantona 9/13 –
prečišćeni tekst, 1/14, 13/18). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 8 st. 1: 'Nadležna policijska stanica izdat će fizičkom licu odobrenje za nabavljanje oružja ukoliko ispunjava opće i posebne uslove.'
* čl. 8 st. 2 tač. c: 'da lice nije osuđivano za krivično djelo, odnosno da se protiv lica ne vodi istraga ili krivični postupak, osim za krivična
  djela protiv bezbjednosti javnog saobraćaja'
* čl. 23 st. 1: 'Odobrenje za nabavljanje oružja ili municije oduzet će se ako poslije izdavanja odobrenja nastupi neki od razloga iz člana 8. stav
  (2) tačke b), c), d) i e)'
* čl. 37 st. 1: 'Oružje i municija, kao i oružni list, odnosno odobrenje za držanje oružja, oduzet će se uz rješenje ako nastupi neki od razloga iz
  člana 8. stav (2) tačke b), c), d) i e)'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval or the weapon loses it on the same condition, and there the conflict
stays on both readings (`conflict_withdrawal_on_narrow_reading`).

**The act names the investigation.** It bars before any indictment, so čl. 19 cannot be read as giving the first day of the bar (the way out in
BIH-3311, MH-2421). For the same reason it also collides with the first sentence of čl. 19, for offences punishable by more than five years
(`collision_heavier_under_investigation`).

**'Odnosno'** joins the two conditions here: a person who fails either is shut out. Čl. 9 st. 5 has the police establish the point as a whole.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 1 st. 2 (the armed forces, police officers and the other services named, 'kada drže i nose oružje i municiju po propisima
svoje službe') is an exception; the witness is not one of them.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3432

open BihLaw Bih3299 Bih3429

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article }

/-- The norm of čl. 8 st. 2 tač. c. Conditions: an applicant; the case the point excludes; no exception. The second exception (added in MH-2520): a
request for parts of a weapon that has its papers, for which 'nije potrebno utvrđivati uslove za nabavljanje oružja iz člana 8. stav (2) i (3)'. -/
def refusal : Norm Person Decision := bar (zdk "čl. 8 st. 2 tač. c") (Applicant InvestigatedNotTraffic)
  [service (zdk "čl. 1 st. 2"), unchecked (zdk "čl. 10 st. 7")]

/-- čl. 23 st. 1. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (zdk "čl. 23 st. 1") (Holder InvestigatedNotTraffic) [service (zdk "čl. 1 st. 2")]

/-- čl. 37 st. 1. Conditions: a person who has the weapon and its document; the case the point excludes has come about. -/
def weaponTaken : Norm Person Decision := bar (zdk "čl. 37 st. 1") (Holder InvestigatedNotTraffic) [service (zdk "čl. 1 st. 2")]

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years, not in traffic. There is no detention, no ban by the
court, no judgment, and every other condition is met. The point closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict refusal (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inr (Or.inl rfl), rfl⟩ trivial rfl rfl rfl rfl rfl (no_exception _ _ rfl rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict approvalWithdrawn (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inr (Or.inl rfl), rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same indictment of a person who has the weapon and its document: both are taken away. -/
theorem conflict_weapon_taken : GenuineConflict weaponTaken (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inr (Or.inl rfl), rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- Control: the withdrawals also collide on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading :
    GenuineConflict approvalWithdrawn (notBefore .heldRight) ∧ GenuineConflict weaponTaken (notBefore .heldRight) :=
  ⟨⟨negligentHolder, collision ⟨rfl, Or.inr (Or.inl rfl), rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩,
    ⟨negligentHolder, collision ⟨rfl, Or.inr (Or.inl rfl), rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩⟩

/-- An investigation alone already bars: also for an offence punishable by more than five years, before the indictment is confirmed. -/
theorem collision_heavier_under_investigation (s : Person) (hs : Applicant InvestigatedNotTraffic s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false) (he : s.exempt = false)
    (hn : s.notChecked = false) :
    Collide refusal (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho (no_exception _ _ he hn)

end BihLaw.Findings.Bih3432
