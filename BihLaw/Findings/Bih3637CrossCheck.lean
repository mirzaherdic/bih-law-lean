import BihLaw.Defeasible

/-!
# BIH-3637, blind cross-check (MH-2529)

Independent second formalization, from the claim and the corpus text only. Čl. 216 st. 2 punishes the parent who forces a child to beg;
čl. 207b punishes whoever moves or keeps a child to exploit it by forcing it to beg. Forcing is close to the means of čl. 207b st. 2
('drugim oblicima prinude', 'zloupotrebom … odnosa povjerenja, zavisnosti'), so st. 1 and st. 2 are written as one norm with both minimums.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3637CrossCheck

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

/-- What a person does to a child in their care (čl. 216 st. 2). -/
inductive Treatment where
  /-- 'prisili ga na … prosjačenje' -/
  | forcesToBeg
  /-- 'zlostavi', forces it to unsuitable or excessive work, or for greed leads it to harmful behaviour -/
  | otherAbuse
  | none
  deriving DecidableEq

/-- Why the child is moved or kept (čl. 207b st. 1). -/
inductive Purpose where
  /-- 'prisiljavanje na prosjačenje' -/
  | begging
  | otherExploitation
  | none
  deriving DecidableEq

/-- One person's dealing with one child. -/
structure Situation where
  /-- the victim's age in full years; 'dijete' is a person under 18 (čl. 2 st. 13) -/
  age : Nat
  /-- 'roditelj, usvojilac, staralac ili drugo lice' with duties of care for the child -/
  carer : Bool
  treatment : Treatment
  /-- grave injury or damage to health, or the child took to begging or the like (čl. 216 st. 3) -/
  graveForm216 : Bool
  /-- 'vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati' -/
  traffickingAct : Bool
  purpose : Purpose
  /-- force, serious threat, other coercion, abuse of trust or dependence, or another means of čl. 207b st. 2 -/
  means : Bool
  /-- čl. 207b st. 5 -/
  organizedGroup : Bool
  /-- čl. 207b st. 6 -/
  official : Bool
  /-- čl. 207b st. 7 -/
  graveResult : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 216 st. 2: 'Kaznom iz stava 1 ovoga člana [zatvora od tri mjeseca do tri godine] kaznit će se roditelj, usvojilac, staralac ili drugo
lice koje zlostavi dijete, prisili ga na rad …, ili na pretjerani rad, ili na prosjačenje, ili ga iz koristoljublja navodi na ponašanje
koje je štetno za njegov razvoj.' St. 3 has its own range for the graver form. -/
def childAbuse : Norm Situation Nat where
  source := kz "čl. 216 st. 1 i 2, čl. 2 st. 13, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.carer = true ∧ s.treatment ≠ .none
  exceptions := [{ source := kz "čl. 216 st. 3", holds := fun s => s.graveForm216 = true }]
  deontic := .duty fun s p => InRange s.mitigating 3 36 p

/-- Čl. 207b st. 1: 'Ko vrbuje, preveze, …, drži ili prihvati dijete radi iskorištavanja ili eksploatacije njegovog rada, …, prisiljavanje na
prosjačenje, … kaznit će se kaznom zatvora od najmanje deset godina'; st. 2: whoever commits 'djelo iz stava 1' by force, threat, other
coercion or abuse of trust or dependence, 'najmanje 12 godina'. The forms of st. 5, 6 and 7 have ranges of their own. -/
def trafficking : Norm Situation Nat where
  source := kz "čl. 207b st. 1 i 2, čl. 2 st. 13, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.traffickingAct = true ∧ s.purpose ≠ .none
  exceptions :=
    [{ source := kz "čl. 207b st. 5", holds := fun s => s.organizedGroup = true },
     { source := kz "čl. 207b st. 6", holds := fun s => s.official = true },
     { source := kz "čl. 207b st. 7", holds := fun s => s.graveResult = true }]
  deontic := .duty fun s p => InRange s.mitigating (if s.means then 144 else 120) 240 p

/-- A father drives his son of ten to a crossroads, makes him beg there and keeps the money. The boy is unhurt and does not take to begging.
`m`: whether the compulsion counts as a means of the transport itself (st. 2) or only as its purpose (st. 1). -/
def witness (m : Bool) : Situation :=
  { age := 10, carer := true, treatment := .forcesToBeg, graveForm216 := false, traffickingAct := true, purpose := .begging
    means := m, organizedGroup := false, official := false, graveResult := false, mitigating := false }

/-- Only čl. 216: an aunt who minds the child in the afternoon sends it out to beg; she neither moves, takes in nor keeps it for that. -/
def noTraffickingAct : Situation := { witness false with traffickingAct := false, purpose := .none }

/-- Only čl. 207b: a stranger with no duty of care drives the child to beg. -/
def stranger : Situation := { witness false with carer := false, treatment := .none }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled childAbuse trafficking ∧ ¬ Settled trafficking childAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noTraffickingAct) (by simp [childAbuse, noTraffickingAct, witness]) (by simp [trafficking, noTraffickingAct, witness]))
    (not_moreSpecific_of (t := stranger) (by simp [trafficking, stranger, witness]) (by simp [childAbuse, stranger, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision does not depend on whether čl. 207b st. 1 or st. 2 applies. -/
theorem conflict_at (m : Bool) : GenuineConflictAt childAbuse trafficking (witness m) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [childAbuse, witness]
  · simp [childAbuse, witness]
  · simp [trafficking, witness]
  · simp [trafficking, witness]
  · intro p h
    cases m <;> simp [InRange, witness] at h <;> omega

/-- The father who drives his son to beg. One sentence has to be at most three years (čl. 216 st. 2) and at least ten (čl. 207b st. 1; twelve
on st. 2). -/
theorem conflict : GenuineConflict childAbuse trafficking := ⟨witness false, conflict_at false⟩

/-- Čl. 216 st. 2 for forced begging alone, compared as a fact of its own. -/
def forcedBegging : Norm Situation Nat :=
  { childAbuse with scope := fun s => childAbuse.scope s ∧ s.treatment = .forcesToBeg }

/-- Čl. 207b for begging alone. -/
def traffickingForBegging : Norm Situation Nat :=
  { trafficking with scope := fun s => trafficking.scope s ∧ s.purpose = .begging }

/-- Control: compared for begging alone the conditions still cross, since a carer can force a child to beg without any act of čl. 207b st. 1. -/
theorem unsettled_for_begging_alone :
    ¬ Settled forcedBegging traffickingForBegging ∧ ¬ Settled traffickingForBegging forcedBegging :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noTraffickingAct) (by simp [forcedBegging, childAbuse, noTraffickingAct, witness]) (by simp [traffickingForBegging, trafficking, noTraffickingAct, witness]))
    (not_moreSpecific_of (t := stranger) (by simp [traffickingForBegging, trafficking, stranger, witness]) (by simp [forcedBegging, childAbuse, stranger, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Forced begging where every carer who forces a child to beg also 'drži' it for that purpose. -/
def forcedBeggingAsKeeping : Norm Situation Nat :=
  { forcedBegging with scope := fun s => forcedBegging.scope s ∧ s.traffickingAct = true ∧ s.purpose = .begging }

/-- Control: if every carer who forces a child to beg 'held' it for that purpose, čl. 216 st. 2 compared for begging alone would be the special
rule and prevail. 'Drži' does not say that: having a child in one's care is not keeping it in order to exploit it. -/
theorem settled_if_care_is_keeping : Settled forcedBeggingAsKeeping traffickingForBegging :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨⟨ha, _, _⟩, _⟩, hk, hp⟩ := h
      exact ⟨⟨ha, hk, by simp [hp]⟩, hp⟩,
     stranger, by simp [traffickingForBegging, trafficking, stranger, witness],
     by simp [forcedBeggingAsKeeping, forcedBegging, childAbuse, stranger, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: even with particularly mitigating circumstances (five years at least under čl. 207b) nothing honours both. -/
theorem clash_if_mitigated (p : Nat) : ¬ (InRange true 3 36 p ∧ InRange true 120 240 p) := by
  simp [InRange, mitigatedFloor]
  omega

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 3 36 a ∧ InRange false 120 240 b := ⟨24, 144, by simp [InRange]⟩

end BihLaw.Findings.Bih3637CrossCheck
