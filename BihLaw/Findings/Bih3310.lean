import BihLaw.Findings.Bih3299

/-!
# BIH-3310: Person in Kanton Sarajevo charged with a violent offence punishable by up to five years: approval to acquire a weapon refused, and an approval or weapon already held taken away, once an investigation runs or the indictment is confirmed (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 11 st. 4 tač. d, čl. 28 st. 1, čl. 51 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2333. Cantonal act: Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Kantona Sarajevo 18/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i
Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 11 st. 3: 'Nadležna policijska uprava izdaje fizičkom licu odobrenje za nabavljanje oružja kategorije A1 i B ukoliko ispunjava opće i posebne uslove.'
* čl. 11 st. 4 tač. d: 'da protiv lica nije u Bosni i Hercegovini potvrđena optužnica, niti da se vodi krivična istraga za krivična djela propisana krivičnim zakonodavstvom u Bosni i Hercegovini za koja je
  propisana kazna zatvora od pet godina ili više, za druga djela kod kojih je radnja izvršenja nasilje, …'
* čl. 28 st. 1: 'Odobrenje za nabavljanje oružja kategorije A1 i/ili B oduzima se fizičkom licu ako nakon izdavanja odobrenja nastupi neki od slučajeva koji bi bio u suprotnosti sa uslovima propisanim u
  članu 11. st. (4) tač. a), c), d), e) i f), …'
* čl. 51 st. 1: 'Nadležna policijska uprava donosi rješenje o oduzimanju oružja i municije i isprava o oružju od fizičkog lica ako nastupi neki od slučajeva koji bi bili u suprotnosti sa uslovima utvrđenim u
  čl. 11. st. (4) tač. a), c), d), e) i f), …'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls (`no_conflict_applicant_on_narrow_reading`). Who already has the approval
or the weapon loses it on the same condition (`conflict_approval_withdrawn`, `conflict_weapon_taken`), and there the conflict stays on both readings.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances (tač. f). Tač. d weighs nothing: the state of the proceedings suffices. So it is
read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**The list of offences** is read as limiting the indictment and the investigation alike. If any indictment barred, the witness would be covered too. Offences in another state are left out: the ZKP does not
govern proceedings there. **Persons exempt**: čl. 3 (persons who carry weapons under special rules) and čl. 11 st. 7, 8 and 13 (no check of the general conditions) are written as exceptions; the witness is none of them. For čl. 28 and 51 only čl. 3 is one.

**Other grounds** (tač. a, b, c, e, f, st. 5 and 6) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3310

open BihLaw Bih3299

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article }

/-- The case tač. d excludes: the indictment is confirmed or an investigation runs, for an offence with a prescribed punishment of five years or more or one whose act is violence. -/
def Circumstances (s : Person) : Prop :=
  (s.indictmentConfirmed = true ∨ s.investigated = true) ∧ (60 ≤ s.maxPrisonMonths ∨ s.violent = true)

/-- Čl. 11 st. 3 and st. 4 tač. d. Conditions: an applicant; the case tač. d excludes. -/
def Applicant (s : Person) : Prop := s.holds = false ∧ Circumstances s

/-- Čl. 28 st. 1, čl. 51 st. 1. Conditions: a person who holds the approval, or the weapon and its document; the case tač. d excludes has come about. -/
def Holder (s : Person) : Prop := s.holds = true ∧ Circumstances s

/-- Čl. 3: 'Odredbe ovog zakona ne odnose se na pripadnike Oružanih snaga Bosne i Hercegovine, policijske službenike, … kada nabavljaju, drže i nose oružje i municiju po posebnim propisima.' -/
def service : Exception Person := { source := ks "čl. 3", holds := fun s => s.exempt = true }

/-- Čl. 11 st. 7 ('neće se provoditi postupak za utvrđivanje općih i posebnih uslova'), st. 8 (only the special conditions), st. 13: a further weapon for who holds one, and the persons of čl. 3. -/
def unchecked : Exception Person := { source := ks "čl. 11 st. 7, 8, 13", holds := fun s => s.notChecked = true }

theorem no_exception {s : Person} (he : s.exempt = false) (hn : s.notChecked = false) : ∀ e ∈ [service, unchecked], ¬ e.holds s := by
  intro e h
  rcases List.mem_cons.1 h with rfl | h
  · exact fun hx => Bool.false_ne_true (he.symm.trans hx)
  · cases List.mem_singleton.1 h
    exact fun hx => Bool.false_ne_true (hn.symm.trans hx)

theorem no_service {s : Person} (he : s.exempt = false) : ∀ e ∈ [service], ¬ e.holds s := by
  intro e h
  cases List.mem_singleton.1 h
  exact fun hx => Bool.false_ne_true (he.symm.trans hx)

/-- An indictment for violent behaviour (Krivični zakon FBiH čl. 362 st. 1: 'nasiljem prema drugom … ugrožava građanski mir', 'od tri mjeseca do tri godine') is confirmed. -/
def violentApplicant : Person := { applicant with minPrisonMonths := 3, maxPrisonMonths := 36, listed := false }

def violentHolder : Person := { violentApplicant with holds := true }

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for violent behaviour by violence towards another, punishable by three months to three years. There is no
detention, no ban by the court, no judgment, and every other condition is met. Tač. d closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (ks "čl. 11 st. 4 tač. d") Applicant [service, unchecked]) (notBefore .anyRight) :=
  ⟨violentApplicant, collision ⟨rfl, Or.inl rfl, Or.inr rfl⟩ trivial rfl rfl rfl rfl rfl (no_exception rfl rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict (bar (ks "čl. 28 st. 1") Holder [service]) (notBefore .anyRight) :=
  ⟨violentHolder, collision ⟨rfl, Or.inl rfl, Or.inr rfl⟩ trivial rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-- The same indictment of a person who has the weapon and its document: both are taken away. -/
theorem conflict_weapon_taken : GenuineConflict (bar (ks "čl. 51 st. 1") Holder [service]) (notBefore .anyRight) :=
  ⟨violentHolder, collision ⟨rfl, Or.inl rfl, Or.inr rfl⟩ trivial rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-! ## Controls -/

/-- The withdrawals also collide on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading :
    GenuineConflict (bar (ks "čl. 28 st. 1") Holder [service]) (notBefore .heldRight) ∧ GenuineConflict (bar (ks "čl. 51 st. 1") Holder [service]) (notBefore .heldRight) :=
  ⟨⟨violentHolder, collision ⟨rfl, Or.inl rfl, Or.inr rfl⟩ rfl rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩,
    ⟨violentHolder, collision ⟨rfl, Or.inl rfl, Or.inr rfl⟩ rfl rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩⟩

/-- The refusal does not, on that reading. -/
theorem no_conflict_applicant_on_narrow_reading : ¬ GenuineConflict (bar (ks "čl. 11 st. 4 tač. d") Applicant [service, unchecked]) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-- An investigation alone already bars: also for an offence punishable by more than five years, before the indictment is confirmed. -/
theorem collision_heavier_under_investigation (src : Source) (s : Person) (hs : Applicant s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false)
    (he : s.exempt = false) (hn : s.notChecked = false) :
    Collide (bar src Applicant [service, unchecked]) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho (no_exception he hn)

end BihLaw.Findings.Bih3310
