import BihLaw.Findings.Bih3312

/-!
# BIH-3315: Civil servant in Hercegovačko-neretvanski kanton charged with an offence in office punishable by up to five years: must be suspended at once when criminal proceedings start (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a, applied as cantonal law by the HNK decree 1/12) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2335. Cantonal act: Uredba o primjeni Zakona o državnoj službi u Federaciji Bosne i Hercegovine u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 1/12, 1/14).
Čl. 58, 59 and ZKP čl. 19 are quoted in `BihLaw/Findings/Bih3312.lean`, whose norms, readings and controls are used here.

* Decree čl. 1 st. 1: the federal law 'primjenjivat će se kao kantonalni zakon u Hercegovačko-neretvanskom kantonu, osim' čl. 37, čl. 22c and čl. 9 of 4/12.
  Čl. 59 is not excepted. In force on 15. 2. 2012, the day it was adopted (čl. 4).
* FBiH Zakon o državnoj službi čl. 74a: 'Odredbe ovog zakona mogu se primjenjivati u kantonima u skladu sa zakonima kantona.'

**May a decree do this? (BIH-1392)** Čl. 74a asks for laws of the canton, and this is a decree of its Government. The question is open, so it is a parameter
(`decreeValid`): the conflict holds for the decree as it stands and is applied. If the decree has no effect, čl. 59 binds nobody in this canton and nothing
collides (`no_conflict_if_decree_void`).

**Priority.** The suspension rests on a decree of the canton, the ZKP is a law of the Federation: two legal orders, different ranks and no clause of either act on the other. Nothing settles the pair.
-/

namespace BihLaw.Findings.Bih3315

open BihLaw.Findings.Bih3312 (Person Decision suspendBy notBefore witness witness_mustSuspend collision powerGround)

def cantonalSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .bylaw, act := "Uredba o primjeni Zakona o državnoj službi u Federaciji Bosne i Hercegovine u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 1/12, 1/14", article := "čl. 1 st. 1 (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a)" }

/-- čl. 59 st. 1 tač. a, applied in the canton by the decree. Conditions: the decree has effect (`decreeValid`), and those of `MustSuspend`. -/
def suspend (decreeValid : Prop) : Norm Person Decision := suspendBy cantonalSource 20120215 decreeValid

theorem unsettled (d p : Prop) : ¬ Settled (suspend d) (notBefore True p) ∧ ¬ Settled (notBefore True p) (suspend d) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: the indictment of a civil servant (Hercegovačko-neretvanski kanton) for negligent work in office (Krivični zakon FBiH čl. 387 st. 1, 'od tri
mjeseca do pet godina') is confirmed, on the facts of disciplinary proceedings already open. There is no detention, no ban by the court and no judgment.
Čl. 59 st. 1 tač. a orders the suspension at once; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (suspend True) (notBefore True False) :=
  ⟨witness, collision _ _ witness witness_mustSuspend rfl rfl rfl, unsettled True False⟩

/-! ## Controls -/

/-- BIH-1392 decided against the decree: čl. 59 does not bind in the canton. -/
theorem no_conflict_if_decree_void (p : Prop) : ¬ GenuineConflict (suspend False) (notBefore True p) :=
  fun ⟨_, h, _⟩ => h.1.1.1

/-- The reading not taken: the suspension is a measure of the service and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_service_measure (d p : Prop) : ¬ GenuineConflict (suspend d) (notBefore False p) :=
  Bih3312.no_conflict_if_service_measure _ _ d p

/-- The other reading of čl. 59 st. 2: with a ground of its own, a suspension under it honours both laws. -/
theorem no_collision_if_power_independent (s : Person) (hg : powerGround s = true) : ¬ Collide (suspend True) (notBefore True True) s :=
  Bih3312.no_collision_if_power_independent _ _ s hg

end BihLaw.Findings.Bih3315
