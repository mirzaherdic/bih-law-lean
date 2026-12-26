import BihLaw.Defeasible

/-!
# BIH-2237, blind cross-check (MH-1948)

Independent second formalization, from the claim and the corpus text only. Čl. 272 st. 1 (money laundering) and čl. 300 st. 1
(concealment) both punish the person who takes over and hides a thing known to come from a criminal offence, in different bands.
Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. Mitigation (čl. 50, 51) lowers
floors only and is not needed: the witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2237CrossCheck

/-- The sentence for the one offence. A fine added as 'sporedna kazna' (čl. 41 st. 2) changes neither band. -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- What is handled. -/
inductive Asset where
  | cash
  | movable
  | land
  /-- a balance on an account, a share, a claim: 'imovina', but no 'stvar' -/
  | rightOrClaim
  deriving DecidableEq

/-- 'stvar' (čl. 300) -/
def Asset.IsThing (a : Asset) : Prop := a ≠ .rightOrClaim

/-- What the person knew of the criminal origin (čl. 37, 38, 300). -/
inductive Awareness where
  /-- 'zna' -/
  | knew
  /-- thought it possible and accepted it -/
  | accepted
  /-- 'svjesni nehat': thought it possible, lightly trusted it was not so (čl. 38 st. 2) -/
  | lightlyDismissed
  /-- 'nesvjesni nehat': not aware, though 'bio dužan i mogao biti svjestan' (čl. 38 st. 3) -/
  | shouldAndCould
  /-- not aware, could have known by the circumstances, but had no duty to think of it -/
  | couldOnly
  /-- not aware and could not have known -/
  | couldNot
  deriving DecidableEq

/-- One person's dealing with one asset that comes from a criminal offence. -/
structure Situation where
  asset : Asset
  awareness : Awareness
  /-- the offence it comes from is 'propisano zakonom u Federaciji' (not, for example, only by a law of the RS) -/
  fbihOffence : Bool
  /-- the asset is what was got for the stolen thing by sale or exchange -/
  gotInExchange : Bool
  /-- buys it, takes it in pledge or gets it in another way -/
  acquires : Bool
  holds : Bool
  /-- sells it or disposes of it otherwise -/
  disposes : Bool
  /-- uses it in business, converts it or transfers it -/
  usesOrConverts : Bool
  /-- hides the thing itself, and with that its location -/
  hides : Bool
  /-- hides its nature, source, movement, ownership or another right, without hiding the thing -/
  hidesOrigin : Bool
  attemptsToHide : Bool
  /-- took part in the offence the asset comes from (čl. 272 st. 2) -/
  tookPart : Bool
  /-- 'velike vrijednosti' (čl. 272 st. 3) -/
  greatValue : Bool
  /-- several persons 'udružila za vršenje takvih djela' (čl. 272 st. 4) -/
  associated : Bool

/-- Two readings of 'direktno ili indirektno primi, zamijeni, drži, raspolaže njima, koristi … ili na drugi način prikrije ili
pokuša prikriti njihovu prirodu, izvor, lokaciju …' (čl. 272 st. 1). -/
inductive Reading where
  /-- the acts before 'ili na drugi način' are ways of hiding, or trying to hide -/
  | waysOfHiding
  /-- each act is enough by itself -/
  | eachAct
  deriving DecidableEq

/-- The acts of čl. 272 st. 1, on each reading. -/
def LaunderingAct (r : Reading) (s : Situation) : Prop :=
  match r with
  | .waysOfHiding => s.hides = true ∨ s.hidesOrigin = true ∨ s.attemptsToHide = true
  | .eachAct => s.acquires = true ∨ s.holds = true ∨ s.disposes = true ∨ s.usesOrConverts = true ∨
      s.hides = true ∨ s.hidesOrigin = true ∨ s.attemptsToHide = true

/-- The acts of čl. 300 st. 1: 'kupi, primi u zalog ili na drugi način pribavi, prikrije ili proda'. Every selling counts as
'proda', and so does any other disposal, which only widens the norm. -/
def ConcealingAct (s : Situation) : Prop := s.acquires = true ∨ s.hides = true ∨ s.disposes = true

/-- Čl. 272 st. 1: 'kaznom zatvora od šest mjeseci do pet godina'. -/
def LaunderingBand : Penalty → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 272 st. 1: 'Ko novac ili drugu imovinu za koje zna da su pribavljeni učinjenjem krivičnog djela … primi, zamijeni, drži,
raspolaže njima, koristi … ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju …, a takav novac ili
imovinska korist su pribavljeni učinjenjem krivičnog djela koje je propisano zakonom u Federaciji'. Any asset will do. The graver
forms of st. 2 (the offender took part in the first offence), st. 3 (great value) and st. 4 (association) have their own bands. -/
def laundering (r : Reading) : Norm Situation Penalty where
  source := kz "čl. 272 st. 1, čl. 49 st. 1"
  scope s := s.awareness = .knew ∧ s.fbihOffence = true ∧ LaunderingAct r s
  exceptions :=
    [{ source := kz "čl. 272 st. 2", holds := fun s => s.tookPart = true },
     { source := kz "čl. 272 st. 3", holds := fun s => s.greatValue = true },
     { source := kz "čl. 272 st. 4", holds := fun s => s.associated = true }]
  deontic := .permission fun _ p => LaunderingBand p

/-- Čl. 300 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def ConcealmentBand : Penalty → Prop
  | .fine => True
  | .prison m => m ≤ 36

/-- Čl. 300 st. 1: 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju dobiveno prodajom ili zamjenom,
kupi, primi u zalog ili na drugi način pribavi, prikrije ili proda'. Only a thing; any criminal offence, whichever law lays it
down. What was got for the thing counts as the thing does, so `gotInExchange` is no condition. -/
def concealment : Norm Situation Penalty where
  source := kz "čl. 300 st. 1, čl. 49 st. 1"
  scope s := s.awareness = .knew ∧ s.asset.IsThing ∧ ConcealingAct s
  deontic := .duty fun _ p => ConcealmentBand p

/-- A person buys a bicycle knowing that it was stolen in the Federation, and hides it in a cellar. -/
def witness : Situation :=
  { asset := .movable, awareness := .knew, fbihOffence := true, gotInExchange := false, acquires := true, holds := true
    disposes := false, usesOrConverts := false, hides := true, hidesOrigin := false, attemptsToHide := false
    tookPart := false, greatValue := false, associated := false }

/-- Only čl. 272: the origin of money on an account is hidden; there is no 'stvar'. -/
def accountMoney : Situation :=
  { witness with asset := .rightOrClaim, acquires := false, hides := false, hidesOrigin := true }

/-- Only čl. 300: the thing comes from an offence that no law in the Federation lays down. -/
def foreignOffence : Situation := { witness with fbihOffence := false }

/-- The conditions cross on both readings and one act holds both articles, with no clause on priority. -/
theorem unsettled (r : Reading) : ¬ Settled (laundering r) concealment ∧ ¬ Settled concealment (laundering r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := accountMoney)
      (by cases r <;> simp [laundering, LaunderingAct, accountMoney, witness])
      (by simp [concealment, Asset.IsThing, accountMoney]))
    (not_moreSpecific_of (t := foreignOffence)
      (by simp [concealment, Asset.IsThing, ConcealingAct, foreignOffence, witness])
      (by simp [laundering, foreignOffence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision does not depend on how čl. 272 st. 1 is read. -/
theorem conflict_on_each_reading (r : Reading) : GenuineConflict (laundering r) concealment := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled r⟩
  · cases r <;> simp [laundering, LaunderingAct, witness]
  · simp [laundering, witness]
  · simp [concealment, Asset.IsThing, ConcealingAct, witness]
  · simp [concealment]
  · simp [LaunderingBand]
  · simp [ConcealmentBand]

/-- A person buys a bicycle knowing that it was stolen in the Federation, and hides it in a cellar. The act falls under both articles whichever way
'ili na drugi način prikrije' is read, because the person both buys and hides. The sentence `.prison 48` lies in the band of
čl. 272 st. 1 and above the ceiling of čl. 300 st. 1. -/
theorem conflict : GenuineConflict (laundering .waysOfHiding) concealment := conflict_on_each_reading .waysOfHiding

/-- Čl. 300 restricted to things from offences laid down by a law in the Federation. -/
def homeOffencesOnly : Norm Situation Penalty :=
  { concealment with scope := fun s => concealment.scope s ∧ s.fbihOffence = true }

/-- Control: if each act of čl. 272 st. 1 were enough by itself and čl. 300 reached no other offences than čl. 272 does, čl. 300
would be the special rule and prevail. The words 'propisano zakonom u Federaciji', which čl. 300 lacks, or the reading as ways of
hiding, keep the conditions crossing. -/
theorem settled_if_each_act_and_home_offences_only : Settled homeOffencesOnly (laundering .eachAct) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨ha, _, hc⟩, hf⟩ := h
      refine ⟨ha, hf, ?_⟩
      rcases hc with hc | hc | hc <;> simp [LaunderingAct, hc],
     accountMoney, by simp [laundering, LaunderingAct, accountMoney, witness],
     by simp [homeOffencesOnly, concealment, Asset.IsThing, accountMoney]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in
its own band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Penalty, LaunderingBand a ∧ ConcealmentBand b :=
  ⟨.prison 48, .fine, by simp [LaunderingBand], by simp [ConcealmentBand]⟩

end BihLaw.Findings.Bih2237CrossCheck
