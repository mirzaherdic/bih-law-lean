import BihLaw.Defeasible

/-!
# BIH-3590: laundering the proceeds of an offence committed in both entities: one to eight years (state čl. 209 st. 1) vs six months to five years (FBiH čl. 272 st. 1) or one to five years with a fine (RS čl. 263 st. 1)

Formalized in MH-2455.

**State Krivični zakon** (37/03 with every amending act to 47/23 applied in corpus/), čl. 209 st. 1: 'Ko novac ili drugu imovinu za koje zna da su pribavljeni počinjenjem krivičnog djela primi, zamijeni, drži, raspolaže njima … a takav novac ili
imovinska korist su pribavljeni počinjenjem krivičnog djela: a) u inozemstvu ili na teritoriji cijele Bosne i Hercegovine ili na teritoriji dva entiteta … ili b) koje je propisano Krivičnim zakonom Bosne i Hercegovine …, kaznit će se kaznom
zatvora u trajanju od jedne do osam godina.'

**FBiH Krivični zakon** (36/03 with every amending act to 58/25), čl. 272 st. 1: the same acts, where the money comes from an offence 'koje je propisano zakonom u Federaciji': 'kaznom zatvora od šest mjeseci do pet godina'.

**RS Krivični zakonik** (64/17 with every amending act to 78/26), čl. 263 st. 1: the same acts, where it comes from an offence 'propisanog zakonima Republike Srpske': 'kaznom zatvora od jedne do pet godina i novčanom kaznom'.

**The conditions cross.** The state code asks where the first offence was committed (or whether state law lays it down), the entity codes under whose law it is an offence. A fraud carried out in both entities meets all three.

**Left to other paragraphs** (exceptions): the launderer took part in the first offence (st. 2 of all three); over 200,000 KM (state and RS st. 3); 'velike vrijednosti' (FBiH st. 3, up to ten years); several persons joined to launder (FBiH and RS
st. 4), and in the RS code the financing of terrorism (st. 4). Negligence is outside every st. 1 ('za koje zna').

**Open term.** The FBiH code does not say from what amount the value is 'velika'; the theorem for that code takes it that a court does not find it so for 3,000 KM. The theorem for the RS code needs no open term.

**Territory.** The two entity codes are not set against each other: laundering in Mostar is judged with the FBiH code, laundering in Trebinje with the RS code. 'Krivično zakonodavstvo u Federaciji primjenjuje se prema svakom ko učini krivično djelo na teritoriji Federacije' (FBiH čl. 12 st. 1); 'Krivično zakonodavstvo Republike Srpske važi za svakog ko na njenoj teritoriji učini krivično djelo' (RS čl. 10 st. 1).

**Do both codes govern the case?** Each says so of itself, without looking at the other: 'Krivično zakonodavstvo Bosne i Hercegovine primjenjuje se prema svakome ko počini krivično djelo na teritoriji Bosne i Hercegovine' (state
čl. 8 st. 1); each entity code covers whoever commits an offence on the territory of its entity (quoted above). Neither text has a clause that one gives way to the other, so `yields` and `overrides` stay empty.

**Which court?** The Court of BiH has the offences of the state code (Zakon o Sudu BiH čl. 7 st. 1) and, where the act endangers the security of BiH or does harm outside the entity, also those of the entity codes (st. 2). So one court can have
both before it, and that law does not say which it takes. If each code spoke only to the courts of its own level, nothing would collide: `no_collision_if_by_court`.

**How a band is read** (as in BIH-0096): a permission for the court to impose any sentence within it, and a duty to stay within it (state čl. 48 st. 1, FBiH čl. 49 st. 1, RS čl. 52 st. 1: 'odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo').
As two duties only, the bands overlap and a sentence in the common part meets both: `common_sentence`.

**One offence or two?** The same person, the same act, the same harm: one offence that two codes describe. Čl. 4 of the state law on criminal procedure ('Niko ne može biti ponovno suđen za djelo za koje je već bio suđen') speaks for one punishment for
the act. Were they two offences, each band would bound its own sentence (state čl. 53 st. 1): `no_collision_if_two`.

**Mitigation** lowers a floor and never lifts a ceiling: the witness sentence is above the ceiling of both entity codes, so it plays no part.

**The fine.** The RS code lays a fine down beside prison; under the state code a fine is only possible, for offences done for gain (čl. 41 st. 4). `conflict_fine`: three years without a fine.

**Priority.** Two legal orders, one rank: neither *lex specialis* nor *lex posterior* applies.
-/

namespace BihLaw.Findings.Bih3590

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The court that tries the case. -/
inductive Court where
  | ofBiH
  | ofEntity
  deriving Repr, DecidableEq

/-- Where the laundering was committed. -/
inductive Territory where
  | federation
  | rs
  deriving Repr, DecidableEq

/-- A person receives, exchanges, holds, uses or moves money or other property that comes from an offence. -/
structure Case where
  /-- the person knows that it comes from an offence -/
  knows : Bool
  laundered : Territory
  /-- the first offence was committed abroad, in the whole of BiH, in both entities or in one entity and Brčko, or state law lays it down (state čl. 209 st. 1 tač. a, b) -/
  crossEntityOrState : Bool
  /-- a law in the Federation lays the first offence down -/
  underFbihLaw : Bool
  /-- a law of Republika Srpska lays the first offence down -/
  underRsLaw : Bool
  /-- the person committed the first offence or took part in it -/
  tookPart : Bool
  /-- the value in KM -/
  value : Nat
  /-- several persons joined to launder money -/
  joined : Bool
  /-- the money was laundered to finance terrorism -/
  financesTerrorism : Bool
  court : Court
  deriving Repr

/-- The punishment: months of prison, and whether a fine is added. -/
structure Punishment where
  months : Nat
  fine : Bool

/-- 'Velike vrijednosti' in the FBiH code. -/
def greatValue : OpenTerm Case :=
  { term := "velike vrijednosti", source := fbihSource "čl. 272 st. 3", decidedBy := "the court that tries the case", why := "the code gives no amount" }

def stateExceptions : List (Exception Case) :=
  [ { source := stateSource "čl. 209 st. 2", holds := fun s => s.tookPart = true },
    { source := stateSource "čl. 209 st. 3", holds := fun s => 200000 < s.value } ]

def fbihExceptions : List (Exception Case) :=
  [ { source := fbihSource "čl. 272 st. 2", holds := fun s => s.tookPart = true },
    { source := fbihSource "čl. 272 st. 3", holds := fun s => greatValue.Holds s },
    { source := fbihSource "čl. 272 st. 4", holds := fun s => s.joined = true } ]

def rsExceptions : List (Exception Case) :=
  [ { source := rsSource "čl. 263 st. 2", holds := fun s => s.tookPart = true },
    { source := rsSource "čl. 263 st. 3", holds := fun s => 200000 < s.value },
    { source := rsSource "čl. 263 st. 4", holds := fun s => s.joined = true ∨ s.financesTerrorism = true } ]

/-- State čl. 209 st. 1. Conditions: knowledge, and a first offence of tač. a or b. The court may impose any sentence from one to eight years; a fine beside it is possible, not required (čl. 41 st. 4). -/
def stateBand : Norm Case Punishment :=
  { source := stateSource "čl. 209 st. 1"
    scope := fun s => s.knows = true ∧ s.crossEntityOrState = true
    exceptions := stateExceptions
    deontic := .permission fun _ p => 12 ≤ p.months ∧ p.months ≤ 96 }

/-- FBiH čl. 272 st. 1. Conditions: knowledge, laundering in the Federation, a first offence under a law in the Federation. The court must stay within six months to five years (with mitigation from less, never more). -/
def fbihBand : Norm Case Punishment :=
  { source := fbihSource "čl. 272 st. 1"
    scope := fun s => s.knows = true ∧ s.laundered = .federation ∧ s.underFbihLaw = true
    exceptions := fbihExceptions
    deontic := .duty fun _ p => 6 ≤ p.months ∧ p.months ≤ 60 }

/-- RS čl. 263 st. 1. Conditions: knowledge, laundering in Republika Srpska, a first offence under a law of Republika Srpska. The court must impose one to five years and a fine. -/
def rsBand : Norm Case Punishment :=
  { source := rsSource "čl. 263 st. 1"
    scope := fun s => s.knows = true ∧ s.laundered = .rs ∧ s.underRsLaw = true
    exceptions := rsExceptions
    deontic := .duty fun _ p => 12 ≤ p.months ∧ p.months ≤ 60 ∧ p.fine = true }

/-- A person in Mostar moves through their account 3,000 KM that they know come from a fraud others carried out in both entities. -/
def witness : Case := ⟨true, .federation, true, true, true, false, 3000, false, false, .ofBiH⟩

/-- The same in Trebinje. -/
def rsWitness : Case := { witness with laundered := .rs }

theorem state_free {s : Case} (hp : s.tookPart = false) (hv : s.value ≤ 200000) : ∀ e ∈ stateExceptions, ¬ e.holds s := by
  intro e he hs
  simp only [stateExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.noConfusion (hp.symm.trans hs)
  · exact Nat.not_lt.2 hv hs

theorem fbih_free {s : Case} (hp : s.tookPart = false) (hv : ¬ greatValue.Holds s) (hj : s.joined = false) : ∀ e ∈ fbihExceptions, ¬ e.holds s := by
  intro e he hs
  simp only [fbihExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion (hp.symm.trans hs)
  · exact hv hs
  · exact Bool.noConfusion (hj.symm.trans hs)

theorem rs_free {s : Case} (hp : s.tookPart = false) (hv : s.value ≤ 200000) (hj : s.joined = false) (ht : s.financesTerrorism = false) : ∀ e ∈ rsExceptions, ¬ e.holds s := by
  intro e he hs
  simp only [rsExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion (hp.symm.trans hs)
  · exact Nat.not_lt.2 hv hs
  · exact hs.elim (fun h => Bool.noConfusion (hj.symm.trans h)) (fun h => Bool.noConfusion (ht.symm.trans h))

/-- The witness in words: the fraud was committed on the territory of both entities (state čl. 209 st. 1 tač. a) and is an offence of the FBiH code (čl. 272 st. 1). The person knew it, took no part in it, and 3,000 KM are not of great value. Seven
years are within the state band and above the ceiling of the FBiH code. -/
theorem conflict (hv : ¬ greatValue.Holds witness) : GenuineConflict stateBand fbihBand :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl⟩, state_free rfl (by decide)⟩, ⟨⟨rfl, rfl, rfl⟩, fbih_free rfl hv rfl⟩,
      ⟨84, false⟩, ⟨by decide, by decide⟩, fun hc => absurd hc.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same money moved in Trebinje: seven years, also with a fine, are above the ceiling of RS čl. 263 st. 1. No open term. -/
theorem conflict_rs : GenuineConflict stateBand rsBand :=
  ⟨rsWitness,
    ⟨⟨⟨rfl, rfl⟩, state_free rfl (by decide)⟩, ⟨⟨rfl, rfl, rfl⟩, rs_free rfl (by decide) rfl rfl⟩,
      ⟨84, true⟩, ⟨by decide, by decide⟩, fun hc => absurd hc.2.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Three years without a fine: allowed by the state code, not by the RS code. -/
theorem conflict_fine : GenuineConflict stateBand rsBand :=
  ⟨rsWitness,
    ⟨⟨⟨rfl, rfl⟩, state_free rfl (by decide)⟩, ⟨⟨rfl, rfl, rfl⟩, rs_free rfl (by decide) rfl rfl⟩,
      ⟨36, false⟩, ⟨by decide, by decide⟩, fun hc => Bool.noConfusion hc.2.2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If each code spoke only to the courts of its own level, no case would fall under both. -/
theorem no_collision_if_by_court (s : Case) :
    ¬ Collide { stateBand with scope := fun t => stateBand.scope t ∧ t.court = .ofBiH } { fbihBand with scope := fun t => fbihBand.scope t ∧ t.court = .ofEntity } s :=
  fun h => Court.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  sentence : Punishment

/-- What a norm says when its band bounds only the sentence for its own offence. -/
def ownOffence (first : Bool) : Deontic Case Punishment → Deontic Case Fixing
  | .duty f => .duty fun s c => c.first = first → f s c.sentence
  | .permission p => .permission fun s c => c.first = first ∧ p s c.sentence

/-- Were the act two offences, nothing would collide. -/
theorem no_collision_if_two (s : Case) :
    ¬ Deontic.Clash (ownOffence true stateBand.deontic) (ownOffence false fbihBand.deontic) s := by
  intro ⟨_, h, hn⟩
  exact hn fun h' => Bool.noConfusion (h.1.symm.trans h')

/-- Three years with a fine stay within all three bands. -/
theorem common_sentence : (12 ≤ 36 ∧ 36 ≤ 96) ∧ (6 ≤ 36 ∧ 36 ≤ 60) ∧ (12 ≤ 36 ∧ 36 ≤ 60) := by decide

/-- A first offence of one entity only, not laid down by state law: the state code is silent. -/
theorem no_collision_if_one_entity (s : Case) (h : s.crossEntityOrState = false) : ¬ Collide stateBand fbihBand s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

/-- Of the state and FBiH rules neither is the narrower: money from a fraud in the Federation alone, and money from a fraud in both entities moved in Trebinje. -/
theorem conditions_cross : ¬ MoreSpecific stateBand fbihBand ∧ ¬ MoreSpecific fbihBand stateBand :=
  ⟨not_moreSpecific_of (t := rsWitness) ⟨rfl, rfl⟩ (fun h => Territory.noConfusion h.2.1),
   not_moreSpecific_of (t := { witness with crossEntityOrState := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2)⟩

end BihLaw.Findings.Bih3590
