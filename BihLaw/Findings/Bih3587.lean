import BihLaw.Defeasible

/-!
# BIH-3587: terrorist act in the Federation to seriously intimidate the population: at least five years (state čl. 201 st. 1) vs at least three years (FBiH čl. 201 st. 1)

Formalized in MH-2455.

**State Krivični zakon** (37/03 with every amending act to 47/23 applied in corpus/), čl. 201:
* st. 1: 'Ko počini teroristički čin s ciljem ozbiljnog zastrašivanja stanovništva ili prisiljavanja organa vlasti Bosne i Hercegovine … kaznit će kaznom zatvora najmanje pet godina.' At most twenty (čl. 42 st. 1).
* st. 5: 'Teroristički čin … podrazumijeva koju od sljedećih radnji, koja s obzirom na svoju prirodu ili kontekst može ozbiljno oštetiti državu ili međunarodnu organizaciju: a) napad na život osobe koji može prouzrokovati njezinu smrt; …'
* st. 2 and 3: heavier where a death follows or the offender kills on purpose.

**FBiH Krivični zakon** (36/03 with every amending act to 58/25), čl. 201:
* st. 1: 'Ko učini teroristički čin s ciljem ozbiljnog zastrašivanja stanovništva ili prisiljavanja organa vlasti u Federaciji … kaznit će kaznom zatvora najmanje tri godine.' At most twenty (čl. 43 st. 1).
* st. 4: the act must be one that 's obzirom na svoju prirodu ili okolnost može ozbiljno oštetiti državu ili međunarodnu organizaciju': the same harm as in the state code, not harm to the Federation. That speaks against reading each code as
  protecting its own level only.
* st. 2 and 3: heavier where a death follows or the offender kills on purpose.
* Čl. 1 limits the code to offences 'iz nadležnosti Federacije'; the fight against terrorism is among the Federation's powers (Ustav FBiH čl. III.1 tač. d).

**The act.** Both lists open with the attack on a life that can cause death, in the same words, so that act is taken; other listed acts are left out of the model (`attackOnLife` false). The aim taken is to intimidate the population; the other aims
name the level of government they protect and do not meet.

**Open terms.** Whether the intimidation is 'ozbiljno' and whether the act can do serious harm is for the court in each code; the theorems take both as given for the witness.

**Do both codes govern the case?** Each says so of itself, without looking at the other: 'Krivično zakonodavstvo Bosne i Hercegovine primjenjuje se prema svakome ko počini krivično djelo na teritoriji Bosne i Hercegovine' (state
čl. 8 st. 1); 'Krivično zakonodavstvo u Federaciji primjenjuje se prema svakom ko učini krivično djelo na teritoriji Federacije' (FBiH čl. 12 st. 1). Neither text has a clause that one gives way to the other, so `yields` and `overrides` stay empty.

**Which court?** The Court of BiH has the offences of the state code (Zakon o Sudu BiH čl. 7 st. 1) and, where the act endangers the security of BiH or does harm outside the entity, also those of the entity codes (st. 2). So one court can have
both before it, and that law does not say which it takes. If each code spoke only to the courts of its own level, nothing would collide: `no_collision_if_by_court`.

**How a band is read** (as in BIH-0096): a permission for the court to impose any sentence within it, and a duty to stay within it (state čl. 48 st. 1, FBiH čl. 49 st. 1: 'odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
As two duties only, the bands overlap and a sentence in the common part meets both: `common_sentence`.

**One offence or two?** The same person, the same act, the same harm: one offence that two codes describe. Čl. 4 of the state law on criminal procedure ('Niko ne može biti ponovno suđen za djelo za koje je već bio suđen') speaks for one punishment for
the act. Were they two offences, each band would bound its own sentence (state čl. 53 st. 1): `no_collision_if_two`.

**Priority.** Two legal orders, one rank: neither *lex specialis* nor *lex posterior* applies. Were the entity bound to follow the state code as a decision of the institutions of BiH (Ustav BiH čl. III st. 3 tač. b), the state band would be
the one to apply and the entity band still a defect; no priority is set here, because that clause names decisions beside the Constitution and not laws.
-/

namespace BihLaw.Findings.Bih3587

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The court that tries the case. -/
inductive Court where
  | ofBiH
  | ofEntity
  deriving Repr, DecidableEq

/-- An act committed on the territory of the Federation. -/
structure Case where
  /-- an attack on a person's life that can cause death -/
  attackOnLife : Bool
  /-- done to intimidate the population (how seriously is an open term) -/
  toIntimidate : Bool
  /-- somebody died, by negligence or on purpose -/
  graverResult : Bool
  /-- the court finds particularly mitigating circumstances -/
  mitigated : Bool
  court : Court
  deriving Repr

/-- The sentence: months of prison. -/
abbrev Months := Nat

/-- 'Ozbiljnog zastrašivanja stanovništva' in the state code. -/
def stateIntimidation : OpenTerm Case :=
  { term := "ozbiljnog zastrašivanja stanovništva", source := stateSource "čl. 201 st. 1", decidedBy := "the court that tries the case", why := "the code gives no measure of seriousness" }

/-- The capacity to harm a state in the state code. -/
def stateHarm : OpenTerm Case :=
  { term := "s obzirom na svoju prirodu ili kontekst može ozbiljno oštetiti državu ili međunarodnu organizaciju", source := stateSource "čl. 201 st. 5", decidedBy := "the court that tries the case", why := "the code gives no measure of serious harm" }

/-- 'Ozbiljnog zastrašivanja stanovništva' in the FBiH code. -/
def fbihIntimidation : OpenTerm Case :=
  { term := "ozbiljnog zastrašivanja stanovništva", source := fbihSource "čl. 201 st. 1", decidedBy := "the court that tries the case", why := "the code gives no measure of seriousness" }

/-- The capacity to harm a state in the FBiH code. -/
def fbihHarm : OpenTerm Case :=
  { term := "s obzirom na svoju prirodu ili okolnost može ozbiljno oštetiti državu ili međunarodnu organizaciju", source := fbihSource "čl. 201 st. 4", decidedBy := "the court that tries the case", why := "the code gives no measure of serious harm" }

/-- FBiH čl. 201 st. 2 and 3: the graver forms have their own bands. -/
def fbihGraver : Exception Case :=
  { source := fbihSource "čl. 201 st. 2, 3", holds := fun s => s.graverResult = true }


/-- State čl. 201 st. 2 and 3: the graver forms have their own bands. -/
def stateGraver : Exception Case :=
  { source := stateSource "čl. 201 st. 2, 3", holds := fun s => s.graverResult = true }

/-- FBiH čl. 201 st. 1. Conditions: a listed act, the aim to seriously intimidate the population, an act that can seriously harm a state; no graver form. The court may impose any sentence from three to twenty years. -/
def fbihBand : Norm Case Months :=
  { source := fbihSource "čl. 201 st. 1"
    scope := fun s => s.attackOnLife = true ∧ s.toIntimidate = true ∧ fbihIntimidation.Holds s ∧ fbihHarm.Holds s
    exceptions := [fbihGraver]
    deontic := .permission fun _ m => 36 ≤ m ∧ m ≤ 240 }

/-- State čl. 201 st. 1, the same conditions under the state code. The court must stay within five to twenty years; with particularly mitigating circumstances from one year (čl. 49, 50 st. 1 tač. b). -/
def stateBand : Norm Case Months :=
  { source := stateSource "čl. 201 st. 1"
    scope := fun s => s.attackOnLife = true ∧ s.toIntimidate = true ∧ stateIntimidation.Holds s ∧ stateHarm.Holds s
    exceptions := [stateGraver]
    deontic := .duty fun s m => (if s.mitigated then 12 else 60) ≤ m ∧ m ≤ 240 }

/-- An explosive device thrown at a person in a crowded street of Sarajevo to frighten the population; nobody dies; no particular mitigating circumstances. -/
def witness : Case := ⟨true, true, false, false, .ofBiH⟩

theorem no_graver {e : Exception Case} (he : e.holds = fun s => s.graverResult = true) {s : Case} (h : s.graverResult = false) :
    ∀ x ∈ [e], ¬ x.holds s := by
  intro x hx hs
  cases List.mem_singleton.1 hx
  rw [he] at hs
  exact Bool.noConfusion (h.symm.trans hs)

/-- The witness in words: the act is an attack on life meant to frighten the population, and the court finds the intimidation serious and the act able to harm the state. Both codes then describe it. Four years are within the band of the FBiH code
and under the floor of the state code. -/
theorem conflict (h : Determined [stateIntimidation, stateHarm, fbihIntimidation, fbihHarm] witness) : GenuineConflict fbihBand stateBand :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, h _ (by simp), h _ (by simp)⟩, no_graver rfl rfl⟩, ⟨⟨rfl, rfl, h _ (by simp), h _ (by simp)⟩, no_graver rfl rfl⟩,
      48, ⟨by decide, by decide⟩, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩


/-! ## Controls -/

/-- If each code spoke only to the courts of its own level, no case would fall under both. -/
theorem no_collision_if_by_court (s : Case) :
    ¬ Collide { fbihBand with scope := fun t => fbihBand.scope t ∧ t.court = .ofEntity } { stateBand with scope := fun t => stateBand.scope t ∧ t.court = .ofBiH } s :=
  fun h => Court.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  sentence : Months

/-- What a norm says when its band bounds only the sentence for its own offence. -/
def ownOffence (first : Bool) : Deontic Case Months → Deontic Case Fixing
  | .duty f => .duty fun s c => c.first = first → f s c.sentence
  | .permission p => .permission fun s c => c.first = first ∧ p s c.sentence

/-- Were the act two offences, nothing would collide. -/
theorem no_collision_if_two (s : Case) :
    ¬ Deontic.Clash (ownOffence true fbihBand.deontic) (ownOffence false stateBand.deontic) s := by
  intro ⟨_, h, hn⟩
  exact hn fun h' => Bool.noConfusion (h.1.symm.trans h')

/-- Six years stay within both bands. -/
theorem common_sentence : (36 ≤ 72 ∧ 72 ≤ 240) ∧ (60 ≤ 72 ∧ 72 ≤ 240) := by decide

/-- With particularly mitigating circumstances the state floor falls to one year and no sentence of the FBiH band is below it. -/
theorem no_collision_if_mitigated (s : Case) (hm : s.mitigated = true) : ¬ Collide fbihBand stateBand s := by
  intro ⟨_, _, m, hp, hn⟩
  apply hn
  simp only [hm]
  exact ⟨Nat.le_trans (by decide) hp.1, hp.2⟩

end BihLaw.Findings.Bih3587
