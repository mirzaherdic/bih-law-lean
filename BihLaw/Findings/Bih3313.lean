import BihLaw.Findings.Bih3312

/-!
# BIH-3313: Civil servant in Srednjobosanski kanton charged with an offence in office punishable by up to five years: must be suspended at once when criminal proceedings start (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a, taken over as cantonal law by SBK 7/11) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2335. Cantonal act: Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine (Službene novine Srednjobosanskog kantona 7/11).
Čl. 58, 59 and ZKP čl. 19 are quoted in `BihLaw/Findings/Bih3312.lean`, whose norms, readings and controls are used here.

* SBK čl. 1: 'Preuzima se u Srednjobosanskom kantonu, kao kantonalni zakon, Zakon o državnoj službi u Federaciji Bosne i Hercegovine' (29/03 to 8/06, 77/06).
* SBK čl. 2: it applies 'u kantonalnim i općinskim organima državne službe u Srednjobosanskom kantonu do donošenja kantonalnog zakona o državnoj službi'.
  None was found (`meta.json`). In force on 2. 7. 2011 (čl. 3).

The takeover names the text before 4/12, which did not touch čl. 58 and 59.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair. If the law taken over is seen as the
federal law itself, the pair is that of BIH-3312.
-/

namespace BihLaw.Findings.Bih3313

open BihLaw.Findings.Bih3312 (Person Decision suspendBy notBefore witness witness_mustSuspend collision powerGround)

def cantonalSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Srednjobosanskog kantona 7/11", article := "čl. 1, 2 (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a)" }

/-- čl. 59 st. 1 tač. a, taken over as a law of the canton. Conditions: those of `MustSuspend`. -/
def suspend : Norm Person Decision := suspendBy cantonalSource 20110702 True

theorem unsettled (p : Prop) : ¬ Settled suspend (notBefore True p) ∧ ¬ Settled (notBefore True p) suspend :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: the indictment of a civil servant (Srednjobosanski kanton) for negligent work in office (Krivični zakon FBiH čl. 387 st. 1, 'od tri
mjeseca do pet godina') is confirmed, on the facts of disciplinary proceedings already open. There is no detention, no ban by the court and no judgment.
Čl. 59 st. 1 tač. a orders the suspension at once; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict suspend (notBefore True False) :=
  ⟨witness, collision _ _ witness witness_mustSuspend rfl rfl rfl, unsettled False⟩

/-! ## Controls -/

/-- The reading not taken: the suspension is a measure of the service and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_service_measure (p : Prop) : ¬ GenuineConflict suspend (notBefore False p) :=
  Bih3312.no_conflict_if_service_measure _ _ True p

/-- The other reading of čl. 59 st. 2: with a ground of its own, a suspension under it honours both laws. -/
theorem no_collision_if_power_independent (s : Person) (hg : powerGround s = true) : ¬ Collide suspend (notBefore True True) s :=
  Bih3312.no_collision_if_power_independent _ _ s hg

end BihLaw.Findings.Bih3313
