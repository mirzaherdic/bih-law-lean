import BihLaw.Findings.Bih3299

/-!
# BIH-3311: Person in Županija Zapadnohercegovačka charged with a listed offence punishable by up to five years: approval to acquire a weapon refused, and a weapon already held taken away, once criminal proceedings are started (Zakon o oružju i streljivu čl. 12 st. 1 tač. b, čl. 54 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2333. Cantonal act: Zakon o oružju i streljivu (Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21). Federal act: Zakon o krivičnom postupku Federacije Bosne i
Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 11 st. 2: 'Policijska uprava izdat će podnositelju zahtjeva … odobrenje za nabavu vatrenog oružja kategorije B … ako ispunjava opće i posebne uvjete.'
* čl. 12 st. 1 tač. b: 'da nije pravomoćno osuđen, odnosno da nije pokrenut kazneni postupak za kaznena dijela protiv: … kaznena djela protiv života i tijela, …'
* čl. 54 st. 1: 'Oružje i streljivo, kao i isprave o oružju, oduzet će se rješenjem od fizičke osobe ako prestanu ispunjavati uvjete utvrđene u članku 12. stavak (1) točke b), c), d) i e) …'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls (`no_conflict_applicant_on_narrow_reading`). Who already has the weapon
loses it on the same condition (`conflict_weapon_taken`), and there the conflict stays on both readings.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances (tač. d). Tač. b weighs nothing: started proceedings suffice. So it is read as a
consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**'Pokrenut kazneni postupak'**: with a confirmed indictment proceedings are started on every reading, and the witness has one. **'Odnosno'** is read as 'or'. **Persons exempt**: čl. 2 (persons who carry weapons under
the rules of their services) and čl. 36 st. 2 (tač. b is not checked for them) are written as exceptions; the witness is neither.

**Other grounds** (tač. a, c, d, e, čl. 13) honour both laws (`Bih3299.no_collision_with_other_ground`). The witness offence is one of negligence, so that it does not itself point to 'agresivno i ekscesno
ponašanje' (tač. d).
-/

namespace BihLaw.Findings.Bih3311

open BihLaw Bih3299

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article }

/-- The case tač. b excludes: a final conviction, or started proceedings, for an offence of a listed group. -/
def Circumstances (s : Person) : Prop := (s.finalJudgment = true ∨ s.started = true) ∧ s.listed = true

/-- Čl. 11 st. 2 and čl. 12 st. 1 tač. b. Conditions: an applicant; the case tač. b excludes. -/
def Applicant (s : Person) : Prop := s.holds = false ∧ Circumstances s

/-- Čl. 54 st. 1. Conditions: a natural person who has the weapon and its document; the condition of tač. b is no longer met. -/
def Holder (s : Person) : Prop := s.holds = true ∧ Circumstances s

/-- Čl. 2: 'Odredbe ovoga Zakona ne primjenjuju se na pripadnike: a) Oružanih snaga Bosne i Hercegovine, b) policije, … kada nose oružje i streljivo prema propisima svojih službi.' -/
def service : Exception Person := { source := zzh "čl. 2", holds := fun s => s.exempt = true }

/-- Čl. 36 st. 2: for the persons of čl. 2 and čl. 46 st. 1 and 5 'ne provjeravaju se opći uvjeti iz članka 12. stavak (1) točke a), b), c) i d)'. -/
def unchecked : Exception Person := { source := zzh "čl. 36 st. 2", holds := fun s => s.notChecked = true }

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

/-- An indictment for a grave bodily injury by negligence (Krivični zakon FBiH čl. 172 st. 5, 'kaznom zatvora do tri godine'), an offence against life and body (chapter XVI), is confirmed. -/
def negligentApplicant : Person := { applicant with minPrisonMonths := 0, maxPrisonMonths := 36, violent := false }

def negligentHolder : Person := { negligentApplicant with holds := true }

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Tač. b closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (zzh "čl. 12 st. 1 tač. b") Applicant [service, unchecked]) (notBefore .anyRight) :=
  ⟨negligentApplicant, collision ⟨rfl, Or.inr rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_exception rfl rfl), unsettled rfl _ _⟩

/-- The same indictment of a person who has the weapon and its document: both are taken away. -/
theorem conflict_weapon_taken : GenuineConflict (bar (zzh "čl. 54 st. 1") Holder [service]) (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inr rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-! ## Controls -/

/-- Taking the weapon also collides on the reading that čl. 19 covers only rights already held. -/
theorem conflict_weapon_taken_on_narrow_reading : GenuineConflict (bar (zzh "čl. 54 st. 1") Holder [service]) (notBefore .heldRight) :=
  ⟨negligentHolder, collision ⟨rfl, Or.inr rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-- The refusal does not, on that reading. -/
theorem no_conflict_applicant_on_narrow_reading : ¬ GenuineConflict (bar (zzh "čl. 12 st. 1 tač. b") Applicant [service, unchecked]) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

end BihLaw.Findings.Bih3311
