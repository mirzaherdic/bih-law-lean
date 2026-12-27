import BihLaw.Defeasible

/-!
# BIH-3638, blind cross-check (MH-2529)

Independent second formalization, from the claim and the corpus text only. Čl. 212a st. 2 punishes whoever takes another person abroad in
order to force them to marry; čl. 207a st. 1 punishes whoever by deceit moves another person to exploit them through a forced marriage.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3638CrossCheck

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

/-- Why the person is recruited, moved or kept (čl. 207a st. 1). -/
inductive Purpose where
  /-- exploitation 'putem … sklapanja prisilnog ili ugovorenog braka' -/
  | exploitationByForcedMarriage
  | otherExploitation
  /-- no exploitation of the person's work or services -/
  | none
  deriving DecidableEq

/-- One person's dealing with one victim. -/
structure Situation where
  /-- the victim's age in full years; a child (čl. 2 st. 13) has čl. 207b -/
  age : Nat
  /-- 'odvede u inostranstvo' -/
  takesAbroad : Bool
  /-- 'navede da ode u inostranstvo' -/
  inducesToGoAbroad : Bool
  /-- 'radi učinjenja djela iz stava 1': to force the person to marry by force or threat -/
  toForceMarriage : Bool
  /-- 'silom ili prijetnjom … prevarom ili obmanom, zloupotrebom ovlaštenja …' or another means of čl. 207a st. 1 -/
  means : Bool
  /-- 'vrbuje, preveze, prebaci, preda, proda, kupi, …, primi ili drži' -/
  traffickingAct : Bool
  purpose : Purpose
  /-- čl. 207a st. 2 -/
  official : Bool
  /-- čl. 207a st. 5 -/
  graveResult : Bool
  /-- as organizer or member of a group (čl. 207c) -/
  inGroup : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 212a st. 2: 'Ko radi učinjenja djela iz stava 1 ovoga člana drugo lice odvede u inostranstvo ili je u istom cilju navede da ode u
inostranstvo, kaznit će se kaznom zatvora do tri godine'; st. 1: 'Ko upotrebom sile ili prijetnjom prisili drugo lice da zaključi brak'.
The least sentence is the general one of 30 days (čl. 43 st. 1). -/
def takingAbroad : Norm Situation Nat where
  source := kz "čl. 212a st. 1 i 2, čl. 43 st. 1, čl. 49 st. 1"
  scope s := (s.takesAbroad = true ∨ s.inducesToGoAbroad = true) ∧ s.toForceMarriage = true
  deontic := .duty fun s p => InRange s.mitigating 1 36 p

/-- Čl. 207a st. 1: 'Ko silom ili prijetnjom …, prevarom ili obmanom, … vrbuje, preveze, prebaci, … ili drži drugo lice … u svrhu
iskorištavanja ili eksploatacije njegovog rada i usluga putem …, sklapanja prisilnog ili ugovorenog braka, … kaznit će se kaznom zatvora
od najmanje pet godina.' A child has čl. 207b, the forms of st. 2 and 5 and čl. 207c their own ranges. -/
def trafficking : Norm Situation Nat where
  source := kz "čl. 207a st. 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.means = true ∧ s.traffickingAct = true ∧ s.purpose ≠ .none
  exceptions :=
    [{ source := kz "čl. 207b st. 1", holds := fun s => s.age < 18 },
     { source := kz "čl. 207a st. 2", holds := fun s => s.official = true },
     { source := kz "čl. 207a st. 5", holds := fun s => s.graveResult = true },
     { source := kz "čl. 207c", holds := fun s => s.inGroup = true }]
  deontic := .duty fun s p => InRange s.mitigating 60 240 p

/-- A man tells a woman of 22 that he has found her work abroad and drives her across the border. He means to force her there by threats to marry
him, so that she keeps his house and works for him. The marriage is not concluded. -/
def witness : Situation :=
  { age := 22, takesAbroad := true, inducesToGoAbroad := false, toForceMarriage := true, means := true, traffickingAct := true
    purpose := .exploitationByForcedMarriage, official := false, graveResult := false, inGroup := false, mitigating := false }

/-- Only čl. 212a: she goes along with no deceit or pressure, and nobody means to exploit her work or services. -/
def noMeans : Situation := { witness with means := false, purpose := .none }

/-- Only čl. 207a: the same inside the country. -/
def atHome : Situation := { witness with takesAbroad := false }

/-- The conditions cross within one act, with no clause on priority. `atHome` keeps them crossing also when only trafficking for a forced
marriage is compared. -/
theorem unsettled : ¬ Settled takingAbroad trafficking ∧ ¬ Settled trafficking takingAbroad :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noMeans) (by simp [takingAbroad, noMeans, witness]) (by simp [trafficking, noMeans, witness]))
    (not_moreSpecific_of (t := atHome) (by simp [trafficking, atHome, witness]) (by simp [takingAbroad, atHome, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The man who takes a woman abroad by deceit to force her to marry and work for him. One sentence has to be at most three years
(čl. 212a st. 2) and at least five (čl. 207a st. 1). -/
theorem conflict : GenuineConflict takingAbroad trafficking := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [takingAbroad, witness]
  · simp [takingAbroad]
  · simp [trafficking, witness]
  · simp [trafficking, witness]
  · intro p h
    simp [InRange, witness] at h
    omega

/-- Control: where nobody means to exploit the person's work or services, čl. 207a st. 1 does not apply and nothing collides. The witness
therefore needs that aim beside the marriage. -/
theorem no_collision_without_exploitation (s : Situation) (h : s.purpose = .none) : ¬ Collide takingAbroad trafficking s :=
  fun hc => hc.2.1.1.2.2 h

/-- Control: with particularly mitigating circumstances a sentence of two years honours both. -/
theorem no_clash_if_mitigated : InRange true 1 36 24 ∧ InRange true 60 240 24 := by simp [InRange, mitigatedFloor]

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 1 36 a ∧ InRange false 60 240 b := ⟨24, 72, by simp [InRange]⟩

end BihLaw.Findings.Bih3638CrossCheck
