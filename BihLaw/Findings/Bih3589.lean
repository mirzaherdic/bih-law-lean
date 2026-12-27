import BihLaw.Defeasible

/-!
# BIH-3589: trafficking of a foreign citizen in Republika Srpska: at least five years, for a minor at least ten (state čl. 186 st. 1, 2) vs three to twenty years, for a child five to twenty (RS čl. 145 st. 1, 146 st. 1)

Formalized in MH-2455.

**State Krivični zakon** (37/03 with every amending act to 47/23 applied in corpus/), čl. 186 (text of 40/15):
* st. 1: 'Ko upotrebom sile … vrbuje, preveze, preda, sakrije ili primi lice u svrhu iskorištavanja tog lica u državi u kojoj to lice nema prebivalište ili čiji nije državljanin kaznit će se kaznom zatvora od najmanje pet godina.'
* st. 2: the same acts, without force or deceit, towards a person under 18: at least ten years. Both at most twenty (čl. 42 st. 1).
* st. 3 and 6: officials on duty, grave injury or death: their own bands; čl. 186a: groups.

**RS Krivični zakonik** (64/17 with every amending act to 78/26):
* čl. 145 st. 1: 'Ko silom, prijetnjom … vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakrije, primi ili drži drugo lice, a u cilju iskorištavanja ili eksploatacije njegovog rada … kazniće se kaznom zatvora od tri do dvadeset godina.'
* čl. 146 st. 1: the same towards a child ('lice koje nije navršilo osamnaest godina života', čl. 123 st. 1 tač. 7), without force: five to twenty years. With force st. 2 asks for at least eight.
* čl. 145 st. 3, 5, 6 and 146 st. 5 to 7: groups, officials, grave injury or death.
Neither article is limited to victims from BiH.

**The acts and the purpose.** Every act, means and purpose of state čl. 186 st. 1 is also one of RS čl. 145 st. 1 ('ili drugih oblika iskorištavanja'), so the model has one field for each. The acts only the RS code names (selling, buying,
holding) are left out of it.

**Do both codes govern the case?** Each says so of itself, without looking at the other: 'Krivično zakonodavstvo Bosne i Hercegovine primjenjuje se prema svakome ko počini krivično djelo na teritoriji Bosne i Hercegovine' (state
čl. 8 st. 1); 'Krivično zakonodavstvo Republike Srpske važi za svakog ko na njenoj teritoriji učini krivično djelo' (RS čl. 10 st. 1). Neither text has a clause that one gives way to the other, so `yields` and `overrides` stay empty.

**Which court?** The Court of BiH has the offences of the state code (Zakon o Sudu BiH čl. 7 st. 1) and, where the act endangers the security of BiH or does harm outside the entity, also those of the entity codes (st. 2). So one court can have
both before it, and that law does not say which it takes. If each code spoke only to the courts of its own level, nothing would collide: `no_collision_if_by_court`.

**How a band is read** (as in BIH-0096): a permission for the court to impose any sentence within it, and a duty to stay within it (state čl. 48 st. 1, RS čl. 52 st. 1: 'odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
As two duties only, the bands overlap and a sentence in the common part meets both: `common_sentence`.

**One offence or two?** The same person, the same act, the same harm: one offence that two codes describe. Čl. 4 of the state law on criminal procedure ('Niko ne može biti ponovno suđen za djelo za koje je već bio suđen') speaks for one punishment for
the act. Were they two offences, each band would bound its own sentence (state čl. 53 st. 1): `no_collision_if_two`.

**Priority.** Two legal orders, one rank. The state rule is the narrower one: it asks for a victim outside their own state (`state_narrower`). Within one legal order it would prevail (`settled_if_one_order`); between two, *lex specialis* does not
apply, and no text says that the RS articles leave foreign victims to the state code. That they are meant to is the strongest objection to this finding.
-/

namespace BihLaw.Findings.Bih3589

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The court that tries the case. -/
inductive Court where
  | ofBiH
  | ofEntity
  deriving Repr, DecidableEq

/-- A person recruits, transports, hands over, hides or receives another on the territory of Republika Srpska. -/
structure Case where
  /-- force, threat, deceit, abuse of a position or another means named in both codes -/
  byForce : Bool
  /-- for the exploitation of the victim -/
  forExploitation : Bool
  /-- the victim is exploited in a state where they have no residence or whose citizen they are not -/
  foreignVictim : Bool
  victimAge : Nat
  /-- an official on duty, a group, a grave injury or a death: other bands in both codes -/
  graverForm : Bool
  /-- the court finds particularly mitigating circumstances -/
  mitigated : Bool
  court : Court
  deriving Repr

/-- The sentence: months of prison. -/
abbrev Months := Nat

/-- The graver forms of both codes, with their own bands. -/
def graver (source : Source) : Exception Case := { source, holds := fun s => s.graverForm = true }

/-- RS čl. 145 st. 1. Conditions: an adult victim (a child: čl. 146), force or another means, exploitation; no graver form. The court may impose any sentence from three to twenty years. -/
def rsAdult : Norm Case Months :=
  { source := rsSource "čl. 145 st. 1"
    scope := fun s => s.byForce = true ∧ s.forExploitation = true ∧ 18 ≤ s.victimAge
    exceptions := [graver (rsSource "čl. 145 st. 3, 5, 6")]
    deontic := .permission fun _ m => 36 ≤ m ∧ m ≤ 240 }

/-- State čl. 186 st. 1. The same conditions (a victim under 18: st. 2), and the victim is outside their own state. The court must stay within five to twenty years; with particularly mitigating circumstances from one year (čl. 50 st. 1 tač. b). -/
def stateAdult : Norm Case Months :=
  { source := stateSource "čl. 186 st. 1"
    scope := fun s => s.byForce = true ∧ s.forExploitation = true ∧ 18 ≤ s.victimAge ∧ s.foreignVictim = true
    exceptions := [graver (stateSource "čl. 186 st. 3, 6; čl. 186a")]
    deontic := .duty fun s m => (if s.mitigated then 12 else 60) ≤ m ∧ m ≤ 240 }

/-- RS čl. 146 st. 1. Conditions: a victim under 18, exploitation, no force or other means (st. 2). Five to twenty years. -/
def rsChild : Norm Case Months :=
  { source := rsSource "čl. 146 st. 1"
    scope := fun s => s.byForce = false ∧ s.forExploitation = true ∧ s.victimAge < 18
    exceptions := [graver (rsSource "čl. 146 st. 5, 6, 7")]
    deontic := .permission fun _ m => 60 ≤ m ∧ m ≤ 240 }

/-- State čl. 186 st. 2. Conditions: a victim under 18 and outside their own state, exploitation; force does not matter. Ten to twenty years; with particularly mitigating circumstances from five (čl. 50 st. 1 tač. a). -/
def stateChild : Norm Case Months :=
  { source := stateSource "čl. 186 st. 2"
    scope := fun s => s.forExploitation = true ∧ s.victimAge < 18 ∧ s.foreignVictim = true
    exceptions := [graver (stateSource "čl. 186 st. 3, 6; čl. 186a")]
    deontic := .duty fun s m => (if s.mitigated then 60 else 120) ≤ m ∧ m ≤ 240 }

/-- A person in Bijeljina receives by force an adult citizen of another state for forced labour there. -/
def witness : Case := ⟨true, true, true, 30, false, false, .ofBiH⟩

/-- A person in Bijeljina receives a sixteen-year-old citizen of another state for forced labour, without force. -/
def childWitness : Case := ⟨false, true, true, 16, false, false, .ofBiH⟩

theorem no_graver {src : Source} {s : Case} (h : s.graverForm = false) : ∀ x ∈ [graver src], ¬ x.holds s := by
  intro x hx hs
  cases List.mem_singleton.1 hx
  exact Bool.noConfusion (h.symm.trans hs)

/-- The witness in words: a foreign adult is received by force for forced labour in Republika Srpska. RS čl. 145 st. 1 covers every victim, state čl. 186 st. 1 those outside their own state, so both describe the act. Four years are within the RS
band and under the floor of the state code. -/
theorem conflict : GenuineConflict rsAdult stateAdult :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, by decide⟩, no_graver rfl⟩, ⟨⟨rfl, rfl, by decide, rfl⟩, no_graver rfl⟩,
      48, ⟨by decide, by decide⟩, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A victim of sixteen: seven years are within RS čl. 146 st. 1 and under the ten of state čl. 186 st. 2. -/
theorem conflict_child : GenuineConflict rsChild stateChild :=
  ⟨childWitness,
    ⟨⟨⟨rfl, rfl, by decide⟩, no_graver rfl⟩, ⟨⟨rfl, by decide, rfl⟩, no_graver rfl⟩,
      84, ⟨by decide, by decide⟩, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If each code spoke only to the courts of its own level, no case would fall under both. -/
theorem no_collision_if_by_court (s : Case) :
    ¬ Collide { rsAdult with scope := fun t => rsAdult.scope t ∧ t.court = .ofEntity } { stateAdult with scope := fun t => stateAdult.scope t ∧ t.court = .ofBiH } s :=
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
    ¬ Deontic.Clash (ownOffence true rsAdult.deontic) (ownOffence false stateAdult.deontic) s := by
  intro ⟨_, h, hn⟩
  exact hn fun h' => Bool.noConfusion (h.1.symm.trans h')

/-- Six years stay within both bands for an adult victim. -/
theorem common_sentence : (36 ≤ 72 ∧ 72 ≤ 240) ∧ (60 ≤ 72 ∧ 72 ≤ 240) := by decide

/-- A victim exploited in their own state: the state code is silent. -/
theorem no_collision_if_own_state (s : Case) (h : s.foreignVictim = false) : ¬ Collide rsAdult stateAdult s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2)

/-- The state rule is strictly narrower than the RS rule. -/
theorem state_narrower : MoreSpecific stateAdult rsAdult :=
  ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1⟩, { witness with foreignVictim := false }, ⟨rfl, rfl, by decide⟩, fun h => Bool.noConfusion h.2.2.2⟩

/-- If both rules stood in one code, the rule on foreign victims would prevail and there would be no defect. -/
theorem settled_if_one_order : Settled { stateAdult with source := rsSource "čl. 186 st. 1" } rsAdult :=
  settled_specialis_within_act rfl rfl rfl state_narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3589
