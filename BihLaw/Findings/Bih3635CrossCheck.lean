import BihLaw.Defeasible

/-!
# BIH-3635, blind cross-check (MH-2529)

Independent second formalization, from the claim and the corpus text only. Čl. 207h st. 1 punishes whoever for gain leads a child to
prostitution; čl. 207b st. 1 punishes whoever recruits, moves or keeps a child for exploitation through prostitution.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3635CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three years to
one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- What the person knew of the victim's age. -/
inductive AgeAwareness where
  /-- 'znao je', or accepted it as possible (čl. 37) -/
  | knew
  /-- 'morao i mogao znati' -/
  | shouldAndCould
  | couldNot
  deriving DecidableEq

/-- Why a child is recruited, moved or kept (čl. 207b st. 1). -/
inductive Purpose where
  /-- exploitation through 'prostitucije' -/
  | prostitution
  /-- another listed exploitation (labour, begging, removal of organs …) -/
  | otherExploitation
  | none
  deriving DecidableEq

/-- One person's dealing with one victim. -/
structure Situation where
  /-- the victim's age in full years; 'dijete' is a person under 18 (čl. 2 st. 13) -/
  age : Nat
  awareness : AgeAwareness
  /-- 'radi zarade ili druge koristi' -/
  forGain : Bool
  /-- 'navodi, podstiče ili namamljuje na pružanje seksualnih usluga' -/
  leads : Bool
  /-- 'na drugi način omogući njegovu predaju drugome radi pružanja seksualnih usluga' -/
  enablesHandover : Bool
  /-- 'na bilo koji način učestvuje u organizovanju ili vođenju pružanja seksualnih usluga' -/
  organizes : Bool
  /-- 'prema više lica' (čl. 207h st. 3) -/
  severalVictims : Bool
  /-- 'vrbuje' -/
  recruits : Bool
  /-- 'preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati' -/
  movesOrKeeps : Bool
  purpose : Purpose
  /-- force, threat, deceit, abuse of position or another means of čl. 207b st. 2 -/
  means : Bool
  /-- in an organized criminal group (čl. 207b st. 5) -/
  organizedGroup : Bool
  /-- an official on duty (čl. 207b st. 6) -/
  official : Bool
  /-- grave injury, grave damage to health or death (čl. 207b st. 7) -/
  graveResult : Bool
  /-- the child agreed; no condition of either article (čl. 207b st. 8) -/
  childConsents : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 207h st. 1: 'Ko radi zarade ili druge koristi dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na drugi
način omogući njegovu predaju drugome radi pružanja seksualnih usluga ili na bilo koji način učestvuje u organizovanju ili vođenju
pružanja seksualnih usluga, a znao je ili je morao i mogao znati da se radi o djetetu, kaznit će se kaznom zatvora od jedne do osam
godina.' Several victims fall under st. 3 (one to ten years). -/
def procuring : Norm Situation Nat where
  source := kz "čl. 207h st. 1, čl. 2 st. 13, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.forGain = true ∧ (s.leads = true ∨ s.enablesHandover = true ∨ s.organizes = true) ∧
    s.awareness ≠ .couldNot
  exceptions := [{ source := kz "čl. 207h st. 3", holds := fun s => s.severalVictims = true }]
  deontic := .duty fun s p => InRange s.mitigating 12 96 p

/-- Čl. 207b st. 1: 'Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi
iskorištavanja ili eksploatacije njegovog rada, …, prostitucije ili drugih oblika seksualnog iskorištavanja, …, kaznit će se kaznom
zatvora od najmanje deset godina.' Intent is needed, because the article does not name negligence (čl. 35 st. 2). The graver forms of
st. 2, 5, 6 and 7 have ranges of their own. -/
def trafficking : Norm Situation Nat where
  source := kz "čl. 207b st. 1, čl. 2 st. 13, čl. 35 st. 2, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.awareness = .knew ∧ (s.recruits = true ∨ s.movesOrKeeps = true) ∧ s.purpose ≠ .none
  exceptions :=
    [{ source := kz "čl. 207b st. 2", holds := fun s => s.means = true },
     { source := kz "čl. 207b st. 5", holds := fun s => s.organizedGroup = true },
     { source := kz "čl. 207b st. 6", holds := fun s => s.official = true },
     { source := kz "čl. 207b st. 7", holds := fun s => s.graveResult = true }]
  deontic := .duty fun s p => InRange s.mitigating 120 240 p

/-- A man talks a girl of 16, whose age he knows, into prostitution, and recruits her so that he can live from her earnings. She agrees;
he uses no force, deceit or position. -/
def witness : Situation :=
  { age := 16, awareness := .knew, forGain := true, leads := true, enablesHandover := false, organizes := true
    severalVictims := false, recruits := true, movesOrKeeps := false, purpose := .prostitution, means := false
    organizedGroup := false, official := false, graveResult := false, childConsents := true, mitigating := false }

/-- Only čl. 207h: he helps to run the business, recruits and keeps nobody, and only should have known the age. -/
def helper : Situation :=
  { witness with awareness := .shouldAndCould, leads := false, recruits := false, purpose := .none }

/-- Only čl. 207b: a child recruited for labour. -/
def labour : Situation := { witness with leads := false, organizes := false, purpose := .otherExploitation }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled procuring trafficking ∧ ¬ Settled trafficking procuring :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := helper) (by simp [procuring, helper, witness]) (by simp [trafficking, helper, witness]))
    (not_moreSpecific_of (t := labour) (by simp [trafficking, labour, witness]) (by simp [procuring, labour, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The man who recruits the girl of 16 into prostitution for his own gain. One sentence has to be at most eight years (čl. 207h st. 1) and at
least ten (čl. 207b st. 1). -/
theorem conflict : GenuineConflict procuring trafficking := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [procuring, witness]
  · simp [procuring, witness]
  · simp [trafficking, witness]
  · simp [trafficking, witness]
  · intro p h
    simp [InRange, witness] at h
    omega

/-- Čl. 207b st. 1 for prostitution alone: the comparison purpose by purpose. -/
def traffickingForProstitution : Norm Situation Nat :=
  { trafficking with scope := fun s => trafficking.scope s ∧ s.purpose = .prostitution }

/-- A child kept for prostitution without gain for the person who keeps it. -/
def withoutGain : Situation := { witness with forGain := false }

/-- Control: the conditions cross also when only trafficking for prostitution is compared ('radi zarade ili druge koristi' is no condition
of čl. 207b). -/
theorem unsettled_for_prostitution_alone :
    ¬ Settled procuring traffickingForProstitution ∧ ¬ Settled traffickingForProstitution procuring :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := helper) (by simp [procuring, helper, witness]) (by simp [traffickingForProstitution, trafficking, helper, witness]))
    (not_moreSpecific_of (t := withoutGain) (by simp [traffickingForProstitution, trafficking, withoutGain, witness]) (by simp [procuring, withoutGain, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with particularly mitigating circumstances a sentence of six years honours both. -/
theorem no_clash_if_mitigated : InRange true 12 96 72 ∧ InRange true 120 240 72 := by simp [InRange, mitigatedFloor]

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 12 96 a ∧ InRange false 120 240 b := ⟨60, 144, by simp [InRange]⟩

end BihLaw.Findings.Bih3635CrossCheck
