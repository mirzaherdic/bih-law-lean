import BihLaw.Findings.Bih3424

/-!
# BIH-3451: Owner of a weapon in Srednjobosanski kanton charged with an offence punishable by up to five years: weapon, ammunition and papers are taken away until the proceedings end (Zakon o nabavci, držanju i nošenju oružja i municije čl. 46 st. 3) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432. Cantonal act: Zakon o nabavci, držanju i nošenju oružja i municije (Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22). Federal act: Zakon o krivičnom postupku Federacije
Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 46 st. 3: 'Izuzetno od stava (1) ovoga člana, oružje, municiju i isprave o oružju privremeno će se oduzeti fizičkom licu u slučaju pokretanja krivičnoga ili prekršajnoga postupka, do njihova okončanja.
  Nakon okončanja navedenih postupaka nadležna policijska stanica donijet će odgovarajuću odluku u skladu sa stavom (1) ovoga člana.'
* čl. 46 st. 1: weapon, ammunition and papers are taken from a person who no longer meets, among others, čl. 11 st. 2 tač. d: 'da se protiv lica ne vodi krivični postupak, osim za krivična djela protiv
  sigurnosti saobraćaja'.
* čl. 2 st. 3: the act does not apply to the armed forces, police and other listed bodies when they carry weapons under the rules of their service.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness offence and the
reading on the first day are in `BihLaw/Findings/Bih3424.lean`.

**A right already held.** The owner loses the weapon and its papers, so the conflict does not depend on whether čl. 19 covers rights still to be acquired (`conflict_on_narrow_reading`). It falls if the
taking is a measure of public safety outside čl. 19 (`Bih3299.no_conflict_if_outside`). Against that: st. 3 weighs nothing, neither the offence nor a danger; the act has its own ground for persons who may
misuse a weapon (čl. 11 st. 2 tač. f). The Krivični zakon FBiH counts the taking of permits among the consequences of a conviction (čl. 118 st. 1 tač. c).

**Does čl. 19 supply the first day?** The weakest point. St. 3 speaks of 'pokretanje' of the proceedings, the words of čl. 19, and names no day. If čl. 19 gives the first day, nothing collides
(`no_collision_if_zkp_sets_the_day`), as in BIH-2682 and 3311. Not taken: st. 3 gives the whole period itself, from the start 'do njihova okončanja', and a taking that begins with the judgment would leave
out most of it. The words do not exclude the other reading.

**St. 1 and 3.** St. 3 is an exception to st. 1 for the time of the proceedings, so st. 1 with tač. d gives no second ground then; its taking too would be one because of the proceedings. St. 3 names no
offence it leaves out; if the exception of tač. d for traffic offences reached it, the witness would still be a case (`conflict_if_traffic_left_out`).

**Other grounds**: misdemeanour proceedings, the other points of čl. 11 and 12, a medical check (čl. 47), and seizure of a weapon used for an offence (čl. 51) honour both laws
(`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3451

open BihLaw Bih3299 Bih3424

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

/-- Čl. 46 st. 3, criminal proceedings. Conditions: a natural person who has the weapon and its papers; criminal proceedings are started and have not ended. -/
def Owner (s : Person) : Prop := s.holds = true ∧ s.started = true

/-- Čl. 2 st. 3: 'Odredbe ovoga zakona ne odnose se na pripadnike Oružanih snaga Bosne i Hercegovine, policijske službenike, … kada drže i nose oružje i municiju prema propisima svojih službi.' -/
def service : Exception Person := { source := sbk "čl. 2 st. 3", holds := fun s => s.exempt = true }

theorem no_service {s : Person} (he : s.exempt = false) : ∀ e ∈ [service], ¬ e.holds s := by
  intro e h
  cases List.mem_singleton.1 h
  exact fun hx => Bool.false_ne_true (he.symm.trans hx)

/-- The indictment of an owner for a light bodily injury is confirmed. The offence is not one against traffic safety (`listed`), and no weapon was used. -/
def owner : Person := { lightInjury with holds := true, listed := false }

/-- The witness in words: the indictment of a person who lawfully holds a hunting weapon is confirmed for a light bodily injury, punishable by a fine or up to one year. No weapon was used; there is no
detention, no ban by the court, no judgment and no other ground. Čl. 46 st. 3 orders the weapon taken away until the proceedings end; under ZKP čl. 19 such a consequence begins only on the day of the
convicting judgment. -/
theorem conflict : GenuineConflict (bar (sbk "čl. 46 st. 3") Owner [service]) (notBefore .anyRight) :=
  ⟨owner, collision ⟨rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-! ## Controls -/

/-- The conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_on_narrow_reading : GenuineConflict (bar (sbk "čl. 46 st. 3") Owner [service]) (notBefore .heldRight) :=
  ⟨owner, collision ⟨rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-- The exception of čl. 11 st. 2 tač. d for traffic offences read into st. 3: the conflict stays. -/
theorem conflict_if_traffic_left_out : GenuineConflict (bar (sbk "čl. 46 st. 3") (fun s => Owner s ∧ s.listed = false) [service]) (notBefore .anyRight) :=
  ⟨owner, collision ⟨⟨rfl, rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service rfl), unsettled rfl _ _⟩

/-- The reading not taken: čl. 19 gives the first day of the taking. Then nothing collides. -/
theorem no_collision_if_zkp_sets_the_day (r : Reading) (s : Person) : ¬ Collide (barFromDay (sbk "čl. 46 st. 3") Owner [service]) (notBefore r) s :=
  Bih3424.no_collision_if_zkp_sets_the_day _ _ r s [service]

/-- Proceedings started before the indictment is confirmed, where that is possible: also for offences punishable by more than five years. -/
theorem collision_heavier_before_indictment (s : Person) (hs : Owner s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false) (he : s.exempt = false) :
    Collide (bar (sbk "čl. 46 st. 3") Owner [service]) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hj ho (no_service he)

end BihLaw.Findings.Bih3451
