import BihLaw.Defeasible

/-!
# BIH-2238, blind cross-check (MH-1948)

Independent second formalization, from the claim and the corpus text only. Čl. 272 st. 5 (money laundering, negligent as to the
origin) and čl. 300 st. 2 (concealment without knowing, though one could have known) both punish the person who takes over and
hides a thing without knowing that it comes from an offence, with different ceilings. Čl. 49 st. 1 binds the court to the band of
the offence. Mitigation (čl. 50, 51) lowers floors only and is not needed.
-/

namespace BihLaw.Findings.Bih2238CrossCheck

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

/-- Čl. 272 st. 5: 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def LaunderingBand : Penalty → Prop
  | .fine => True
  | .prison m => m ≤ 36

/-- Čl. 272 st. 5: 'Ako je pri učinjenju krivičnog djela iz st. (1) i (2) ovog člana učinitelj postupio iz nehata u odnosu na
okolnost da su novac ili imovinska korist pribavljeni krivičnim djelom'. The acts, the asset and the origin are those of st. 1;
'nehat' is that of čl. 38 st. 2 or 3. St. 3 and 4 are left out by the words 'iz st. (1) i (2)', so a dealing of great value or by
an association is taken out. -/
def negligentLaundering (r : Reading) : Norm Situation Penalty where
  source := kz "čl. 272 st. 5, čl. 49 st. 1"
  scope s := (s.awareness = .lightlyDismissed ∨ s.awareness = .shouldAndCould) ∧ s.fbihOffence = true ∧ LaunderingAct r s
  exceptions :=
    [{ source := kz "čl. 272 st. 3", holds := fun s => s.greatValue = true },
     { source := kz "čl. 272 st. 4", holds := fun s => s.associated = true }]
  deontic := .permission fun _ p => LaunderingBand p

/-- Čl. 300 st. 2: 'novčanom kaznom ili kaznom zatvora do šest mjeseci'. -/
def ConcealmentBand : Penalty → Prop
  | .fine => True
  | .prison m => m ≤ 6

/-- Čl. 300 st. 2: 'Ko krivično djelo iz stava 1. ovog člana učini ne znajući da je stvar pribavljena krivičnim djelom, iako je to
po okolnostima slučaja mogao znati'. The acts and the thing are those of st. 1; every state of mind short of knowledge in which
the person could have known. -/
def negligentConcealment : Norm Situation Penalty where
  source := kz "čl. 300 st. 2, čl. 49 st. 1"
  scope s := (s.awareness = .accepted ∨ s.awareness = .lightlyDismissed ∨ s.awareness = .shouldAndCould ∨ s.awareness = .couldOnly) ∧ s.asset.IsThing ∧ ConcealingAct s
  deontic := .duty fun _ p => ConcealmentBand p

/-- A person buys a bicycle far below its price from a stranger in the street and keeps it out of sight in a cellar; it was stolen in
the Federation, which the person did not think of, though they should and could have. -/
def witness : Situation :=
  { asset := .movable, awareness := .shouldAndCould, fbihOffence := true, gotInExchange := false, acquires := true, holds := true
    disposes := false, usesOrConverts := false, hides := true, hidesOrigin := false, attemptsToHide := false
    tookPart := false, greatValue := false, associated := false }

/-- Only čl. 272: the origin of money on an account is hidden; there is no 'stvar'. -/
def accountMoney : Situation :=
  { witness with asset := .rightOrClaim, acquires := false, hides := false, hidesOrigin := true }

/-- Only čl. 300: the thing comes from an offence that no law in the Federation lays down. -/
def foreignOffence : Situation := { witness with fbihOffence := false }

/-- The conditions cross on both readings and one act holds both articles, with no clause on priority. -/
theorem unsettled (r : Reading) : ¬ Settled (negligentLaundering r) negligentConcealment ∧ ¬ Settled negligentConcealment (negligentLaundering r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := accountMoney)
      (by cases r <;> simp [negligentLaundering, LaunderingAct, accountMoney, witness])
      (by simp [negligentConcealment, Asset.IsThing, accountMoney]))
    (not_moreSpecific_of (t := foreignOffence)
      (by simp [negligentConcealment, Asset.IsThing, ConcealingAct, foreignOffence, witness])
      (by simp [negligentLaundering, foreignOffence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision does not depend on how čl. 272 st. 1 is read. -/
theorem conflict_on_each_reading (r : Reading) : GenuineConflict (negligentLaundering r) negligentConcealment := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 12, ?_, ?_⟩, unsettled r⟩
  · cases r <;> simp [negligentLaundering, LaunderingAct, witness]
  · simp [negligentLaundering, witness]
  · simp [negligentConcealment, Asset.IsThing, ConcealingAct, witness]
  · simp [negligentConcealment]
  · simp [LaunderingBand]
  · simp [ConcealmentBand]

/-- A person buys a bicycle far below its price from a stranger in the street and keeps it out of sight in a cellar; it was stolen in
the Federation, which the person did not think of, though they should and could have. The act falls under both articles whichever way
'ili na drugi način prikrije' is read, because the person both buys and hides. The sentence `.prison 12` lies in the band of
čl. 272 st. 5 and above the ceiling of čl. 300 st. 2. -/
theorem conflict : GenuineConflict (negligentLaundering .waysOfHiding) negligentConcealment := conflict_on_each_reading .waysOfHiding

/-- Čl. 300 st. 2 restricted to negligence in the sense of čl. 38 and to things from offences laid down by a law in the Federation. -/
def homeOffencesOnly : Norm Situation Penalty :=
  { negligentConcealment with scope := fun s => negligentConcealment.scope s ∧ s.fbihOffence = true ∧
    (s.awareness = .lightlyDismissed ∨ s.awareness = .shouldAndCould) }

/-- Control: if each act of čl. 272 st. 1 were enough by itself and čl. 300 st. 2 reached no other offences and no other states of
mind than čl. 272 st. 5 does, it would be the special rule and prevail. The words 'propisano zakonom u Federaciji', which čl. 300 lacks, or the reading as ways of
hiding, keep the conditions crossing. -/
theorem settled_if_each_act_and_home_offences_only :
    Settled homeOffencesOnly (negligentLaundering .eachAct) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨_, _, hc⟩, hf, ha⟩ := h
      refine ⟨ha, hf, ?_⟩
      rcases hc with hc | hc | hc <;> simp [LaunderingAct, hc],
     accountMoney, by simp [negligentLaundering, LaunderingAct, accountMoney, witness],
     by simp [homeOffencesOnly, negligentConcealment, Asset.IsThing, accountMoney]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in
its own band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Penalty, LaunderingBand a ∧ ConcealmentBand b :=
  ⟨.fine, .fine, by simp [LaunderingBand], by simp [ConcealmentBand]⟩

end BihLaw.Findings.Bih2238CrossCheck
