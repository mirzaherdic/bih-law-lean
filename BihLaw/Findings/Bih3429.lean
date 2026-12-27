import BihLaw.Findings.Bih3299

/-!
# BIH-3429: Person in Unsko-sanski kanton charged with an offence punishable by up to five years: approval to acquire a weapon refused, and an approval or weapon already held taken away, once criminal proceedings run (Zakon o oružju i municiji čl. 9 st. 2 tač. d, čl. 21 st. 3, čl. 48 st. 2) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Zakon o oružju i municiji Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 15/21, 16/22). Federal
act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in
`corpus/`.

* čl. 9 st. 1: 'Nadležna policijska uprava izdat će fizičkom licu odobrenje za nabavljanje i posjedovanje vatrenog oružja i bitnih dijelova kategorije
  B ukoliko ispunjava opće i posebne uvjete.'
* čl. 9 st. 2 tač. d: 'da nije osuđivan za krivično djelo ili da se protiv lica ne vodi krivični postupak, osim za krivična djela protiv sigurnosti
  javnog prometa'
* čl. 10 st. 6: 'Uvjet iz člana 9. stav (2) tačke d) ovog zakona, odnosno da se protiv lica ne vodi krivični postupak, dokazuje se na osnovu uvjerenja
  nadležnog suda …, a činjenica o neosuđivanosti utvrđuje se po službenoj dužnosti.'
* čl. 21 st. 3: 'Odobrenje iz stava (1) ovog člana će se ukinuti ako fizičko lice prestane ispunjavati uvjete iz člana 9. ovog zakona'
* čl. 48 st. 2: 'Vatreno oružje, bitni dijelovi, municija i isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz člana
  9.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; this module adds what the weapons laws
of BIH-3432, 3438, 3442, 3446, 3448, 3450 and 3456 share.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval or the weapon loses it on the same condition, and there the conflict
stays on both readings (`conflict_withdrawal_on_narrow_reading`).

**'Ne vodi se … postupak' names no stage.** With a confirmed indictment and no judgment the proceedings run on every reading, and the witness has
them. But the act does not say from which day it bars; čl. 19 can be read as giving that day, and then nothing collides
(`Bih3429.no_conflict_if_zkp_sets_the_day`; so BIH-3311, MH-2421). Not taken: the condition is a fact of the day of the decision, proved by a
certificate of the court (čl. 10 st. 6).

**'Ili'** (decided once for USK, K10, HNK and TK). 'Da nije osuđivan … ili da se … ne vodi' asks for both conditions. The article on proof has each of
the two established for every applicant (USK čl. 10 st. 6, K10 čl. 10 st. 5, HNK čl. 11 st. 4, TK čl. 11 st. 6), which would be idle if one sufficed;
and read as true alternatives the point would admit a convicted person against whom nothing runs, that is, nearly everyone the ban on convicted
persons is written for. The other reading is a control (`no_conflict_if_either_condition_suffices`).

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 4 st. 1 (weapons 'za potrebe' of the armed forces, the police and the other bodies named) is an exception; the witness is not
one of them.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3429

open BihLaw Bih3299

/-! ## Shared with BIH-3432, 3438, 3442, 3446, 3448, 3450 and 3456 -/

/-- USK, K10, HNK, TK: 'da nije osuđivan … ili da se … ne vodi krivični postupak, osim za' traffic offences. The excluded case: proceedings run, or the person is finally convicted; the offence is not one of
the traffic offences left out (`listed`). Both conditions are asked for (see "'Ili'" above). -/
def RunningNotTraffic (s : Person) : Prop := (s.started = true ∨ s.finalJudgment = true) ∧ s.listed = false

/-- SBK čl. 11 st. 2 tač. d: only the proceedings (the conviction has its own point, c). -/
def OnlyRunningNotTraffic (s : Person) : Prop := s.started = true ∧ s.listed = false

/-- ZDK čl. 8 st. 2 tač. c: an investigation is enough. -/
def InvestigatedNotTraffic (s : Person) : Prop := (s.investigated = true ∨ s.started = true ∨ s.finalJudgment = true) ∧ s.listed = false

/-- Posavina čl. 11 st. 2 tač. d: an investigation or proceedings, for an offence of a group of tač. c (`listed`). -/
def InvestigatedListed (s : Person) : Prop := (s.investigated = true ∨ s.started = true) ∧ s.listed = true

/-- BPK čl. 10 st. 4 tač. d: a confirmed indictment, not for a traffic offence. -/
def IndictedNotTraffic (s : Person) : Prop := s.indictmentConfirmed = true ∧ s.listed = false

/-- The refusal: a person who applies and does not hold the approval. -/
def Applicant (case : Person → Prop) (s : Person) : Prop := s.holds = false ∧ case s

/-- The withdrawal: a person who holds the approval, or the weapon and its document. -/
def Holder (case : Person → Prop) (s : Person) : Prop := s.holds = true ∧ case s

/-- The services to which each act does not apply. -/
def service (src : Source) : Exception Person := { source := src, holds := fun s => s.exempt = true }

/-- Applications for which the act does not have the general conditions checked. -/
def unchecked (src : Source) : Exception Person := { source := src, holds := fun s => s.notChecked = true }

theorem no_service (a : Source) {s : Person} (he : s.exempt = false) : ∀ e ∈ [service a], ¬ e.holds s := by
  intro e h
  cases List.mem_singleton.1 h
  exact fun hx => Bool.false_ne_true (he.symm.trans hx)

theorem no_exception (a b : Source) {s : Person} (he : s.exempt = false) (hn : s.notChecked = false) : ∀ e ∈ [service a, unchecked b], ¬ e.holds s := by
  intro e h
  rcases List.mem_cons.1 h with rfl | h
  · exact fun hx => Bool.false_ne_true (he.symm.trans hx)
  · cases List.mem_singleton.1 h
    exact fun hx => Bool.false_ne_true (hn.symm.trans hx)

/-- The indictment of an applicant for a grave bodily injury by negligence (Krivični zakon FBiH čl. 172 st. 5, 'kaznom zatvora do tri godine'), not in traffic, is confirmed. No detention, court ban or
judgment; no other ground. -/
def negligent : Person := { applicant with minPrisonMonths := 0, maxPrisonMonths := 36, violent := false, listed := false }

def negligentHolder : Person := { negligent with holds := true }

/-! ### Controls -/

/-- **The reading not taken for acts that name no stage** ('ne vodi se krivični postupak'): the act orders the refusal, and čl. 19 gives its first day. -/
def FromTheDayOfTheZkp (case : Person → Prop) (s : Person) : Prop := case s ∧ begun s = true

/-- On that reading the two laws complete each other: nothing collides. -/
theorem no_conflict_if_zkp_sets_the_day (src : Source) (case : Person → Prop) (ex : List (Exception Person)) (r : Reading) :
    ¬ GenuineConflict (bar src (FromTheDayOfTheZkp case) ex) (notBefore r) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.2.1.1.2.symm.trans h.1.1.2)

/-- **The other reading of 'ili'**: either of the two conditions is enough, so only a convicted person against whom proceedings also run is shut out. -/
def OnlyIfBothFail (s : Person) : Prop := (s.started = true ∧ s.finalJudgment = true) ∧ s.listed = false

/-- On that reading nothing collides: who was convicted can be refused for that. -/
theorem no_conflict_if_either_condition_suffices (src : Source) (ex : List (Exception Person)) (r : Reading) :
    ¬ GenuineConflict (bar src (Applicant OnlyIfBothFail) ex) (notBefore r) :=
  fun ⟨s, h, _⟩ => no_collision_with_other_ground src _ r s (Or.inl h.1.1.2.1.2) ex h

/-- The refusal falls on the reading that čl. 19 covers only rights already held. -/
theorem no_conflict_applicant_on_narrow_reading (src : Source) (case : Person → Prop) (ex : List (Exception Person)) :
    ¬ GenuineConflict (bar src (Applicant case) ex) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-! ## BIH-3429 -/

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o oružju i municiji Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", article }

/-- The norm of čl. 9 st. 2 tač. d. Conditions: an applicant; the case the point excludes; no exception. -/
def refusal : Norm Person Decision := bar (usk "čl. 9 st. 2 tač. d") (Applicant RunningNotTraffic) [service (usk "čl. 4 st. 1")]

/-- čl. 21 st. 3. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (usk "čl. 21 st. 3") (Holder RunningNotTraffic) [service (usk "čl. 4 st. 1")]

/-- čl. 48 st. 2. Conditions: a person who has the weapon and its document; the case the point excludes has come about. -/
def weaponTaken : Norm Person Decision := bar (usk "čl. 48 st. 2") (Holder RunningNotTraffic) [service (usk "čl. 4 st. 1")]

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

end BihLaw.Findings.Bih3429
