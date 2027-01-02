import BihLaw.Defeasible

/-!
# BIH-2848 (rejected): the permit for an experiment on animals for a plant protection product: the Veterinary Office's (Zakon o fitofarmaceutskim sredstvima BiH čl. 17 st. 6) and the ministry's (Zakon o zaštiti i dobrobiti životinja čl. 31 st. 1)

Formalized in MH-2013. State laws: "ZFFS" 49/04, "ZDŽ" 25/09, 9/18.

* ZFFS čl. 17 st. 6: 'Za obavljanje eksperimenata na životinjama treba prethodno dobiti dozvolu Ureda za veterinarstvo Bosne i Hercegovine.' The article is on the file for the registration of a plant protection product.
* ZDŽ čl. 31 st. 1: 'Oglede na životinjama mogu obavljati pravna lica, koja su registrirana za izvođenje ogleda i imaju dozvolu nadležnog ministarstva za obavljanje ogleda na životinjama.' Čl. 2 tač. i: the ministry is the
  Ministry of Foreign Trade and Economic Relations. Čl. 2 tač. l: 'ogled' is a procedure 'u naučnoistraživačke ili nastavne svrhe koji može uzrokovati bol, patnju, trpljenje, nepopravljivu štetu ili smrt'.

**Why nothing collides.** Each law asks for one permit, and both can be obtained (`docs/method/conflicts--two-decisions.md`). ZFFS says 'treba prethodno dobiti', a condition, and not that the Office's permit is enough. ZDŽ says 'mogu
obavljati pravna lica, koja … imaju dozvolu', which could sound like enough; but the same law asks for more: a favourable opinion of the Ethics Commission (čl. 34 st. 4, 'Zabranjeno je izvoditi oglede … bez pozitivnog mišljenja Etičke
komisije') and an employed expert (čl. 32 st. 2). So the permit is one condition among several there too. An inference from the words, no clause. The Office is an administrative organisation within the ministry (Zakon o
ministarstvima i drugim organima uprave BiH čl. 9); the result does not need that.

**The readings not taken.** If each law named the only body that may give the one permit, the norms would collide, but the later ZDŽ would prevail (`settled_if_exclusive`): the conditions cross, for ZFFS speaks of every experiment, also a
feeding trial that cannot hurt, and ZDŽ of every painful one, whatever it is for. Only with ZFFS confined to painful experiments as well would it be the special law and the conflict genuine (`conflict_if_exclusive_and_painful`).
-/

namespace BihLaw.Findings.Bih2848

open BihLaw

/-- An experiment on animals, for science or teaching. -/
structure Experiment where
  /-- for the file with which a plant protection product is registered -/
  forPlantProduct : Bool
  /-- it may cause pain, suffering, lasting harm or death -/
  mayHurt : Bool
  deriving DecidableEq, Repr

/-- The permits held when the experiment begins. -/
structure Permits where
  office : Bool
  ministry : Bool
  deriving DecidableEq, Repr

def plantProductSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine", gazette := "Službeni glasnik BiH 49/04", article := "čl. 17 st. 6" }

def welfareSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18", article := "čl. 31 st. 1" }

/-- ZFFS čl. 17 st. 6 (quoted above). Condition: an experiment on animals for the registration of a plant protection product. Compliant: the Office has given its permit. -/
def officePermit : Norm Experiment Permits :=
  { source := plantProductSrc, enacted := 20041110
    scope := fun s => s.forPlantProduct = true
    deontic := .duty fun _ c => c.office = true }

/-- ZDŽ čl. 31 st. 1 with čl. 2 tač. i, l (quoted above). Condition: an 'ogled', so a procedure that may hurt. Compliant: the ministry has given its permit. -/
def ministryPermit : Norm Experiment Permits :=
  { source := welfareSrc, enacted := 20090408
    scope := fun s => s.mayHurt = true
    deontic := .duty fun _ c => c.ministry = true }

/-- With both permits both laws are honoured, in every experiment. -/
theorem no_collision (s : Experiment) : ¬ Collide officePermit ministryPermit s :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict officePermit ministryPermit :=
  fun ⟨s, hc, _⟩ => no_collision s hc

/-! ## Controls: each law names the only body -/

/-- A test of the toxicity of a new product on rats. -/
def witness : Experiment := { forPlantProduct := true, mayHurt := true }

def officeAlone : Norm Experiment Permits :=
  { officePermit with deontic := .duty fun _ c => c = ⟨true, false⟩ }

def ministryAlone : Norm Experiment Permits :=
  { ministryPermit with deontic := .duty fun _ c => c = ⟨false, true⟩ }

theorem clash_if_exclusive (s : Experiment) : Deontic.Clash officeAlone.deontic ministryAlone.deontic s :=
  fun _ ⟨h, h'⟩ => by rw [h] at h'; exact absurd h' (by decide)

theorem collide_if_exclusive : Collide officeAlone ministryAlone witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash_if_exclusive _⟩

/-- Even then the later law prevails: the conditions cross. -/
theorem settled_if_exclusive : Settled ministryAlone officeAlone := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact not_moreSpecific_of (t := ⟨true, false⟩) rfl (fun h => Bool.noConfusion h) p.2.2
  | posterior => exact absurd p.2.2.2.2 (by decide)
  | superior =>
    rcases p.1 with ⟨_, p⟩ | ⟨_, p, _⟩ | p
    · exact absurd p (by decide)
    · exact absurd p (by decide)
    · exact p
  | express =>
    rcases p with p | p
    · exact p
    · exact p.1

/-- ZFFS čl. 17 st. 6 read as meaning only experiments that may hurt. -/
def officeAlonePainful : Norm Experiment Permits :=
  { officeAlone with scope := fun s => s.forPlantProduct = true ∧ s.mayHurt = true }

/-- Only with both readings, one permit and painful experiments alone, does an earlier special law stand against a later general one. -/
theorem conflict_if_exclusive_and_painful : GenuineConflict officeAlonePainful ministryAlone :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, clash_if_exclusive _⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, ⟨false, true⟩, rfl, fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2848
