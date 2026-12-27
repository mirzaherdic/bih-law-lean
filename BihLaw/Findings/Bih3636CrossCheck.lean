import BihLaw.Defeasible

/-!
# BIH-3636, blind cross-check (MH-2529)

Independent second formalization, from the claim and the corpus text only. Čl. 207h st. 2 and čl. 207b st. 3 both punish the person who uses
the sexual services of a child.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3636CrossCheck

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

/-- One person and the sexual services or other exploitation of one victim. -/
structure Situation where
  /-- the victim's age in full years; 'dijete' is a person under 18 (čl. 2 st. 13) -/
  age : Nat
  /-- 'znao je' that the victim is a child -/
  knewChild : Bool
  /-- 'bio dužan i mogao znati da se radi o djetetu' -/
  shouldKnowChild : Bool
  /-- 'koristi seksualne usluge' -/
  usesSexualServices : Bool
  /-- uses another form of exploitation of the child -/
  usesOtherExploitation : Bool
  /-- 'omogući drugom korištenje' -/
  enablesOther : Bool
  /-- 'uz davanje bilo kakve naknade ili protivusluge' -/
  pays : Bool
  /-- the child is a victim of trafficking -/
  victimOfTrafficking : Bool
  /-- 'bio svjestan da je riječ o žrtvi trgovine ljudima' -/
  awareOfTrafficking : Bool
  /-- čl. 207b st. 5 -/
  organizedGroup : Bool
  /-- čl. 207b st. 6 -/
  official : Bool
  /-- čl. 207b st. 7 -/
  graveResult : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 207h st. 2: 'Ko koristi seksualne usluge djeteta koje je navršilo 15 godina uz davanje bilo kakve naknade ili protivusluge, a znao je
ili je bio dužan i mogao znati da se radi o djetetu, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' -/
def payingUser : Norm Situation Nat where
  source := kz "čl. 207h st. 2, čl. 2 st. 13, čl. 49 st. 1"
  scope s := 15 ≤ s.age ∧ s.age < 18 ∧ s.usesSexualServices = true ∧ s.pays = true ∧
    (s.knewChild = true ∨ s.shouldKnowChild = true)
  deontic := .duty fun s p => InRange s.mitigating 6 60 p

/-- Čl. 207b st. 3: 'Ko koristi ili omogući drugom korištenje seksualnih usluga ili drugih vidova eksploatacije djeteta, a bio je svjestan da je
riječ o žrtvi trgovine ljudima, kaznit će se kaznom zatvora od deset do 20 godina.' Intent also as to the age, because the article does
not name negligence (čl. 35 st. 2). The graver forms of st. 5, 6 and 7 have ranges of their own. -/
def userOfVictim : Norm Situation Nat where
  source := kz "čl. 207b st. 3, čl. 2 st. 13, čl. 35 st. 2, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.knewChild = true ∧
    (s.usesSexualServices = true ∨ s.usesOtherExploitation = true ∨ s.enablesOther = true) ∧
    s.victimOfTrafficking = true ∧ s.awareOfTrafficking = true
  exceptions :=
    [{ source := kz "čl. 207b st. 5", holds := fun s => s.organizedGroup = true },
     { source := kz "čl. 207b st. 6", holds := fun s => s.official = true },
     { source := kz "čl. 207b st. 7", holds := fun s => s.graveResult = true }]
  deontic := .duty fun s p => InRange s.mitigating 120 240 p

/-- A man pays for sex with a girl of 16. He knows her age and that she was recruited and is kept for prostitution. -/
def witness : Situation :=
  { age := 16, knewChild := true, shouldKnowChild := true, usesSexualServices := true, usesOtherExploitation := false
    enablesOther := false, pays := true, victimOfTrafficking := true, awareOfTrafficking := true
    organizedGroup := false, official := false, graveResult := false, mitigating := false }

/-- Only čl. 207h: the girl is no victim of trafficking. -/
def notTrafficked : Situation := { witness with victimOfTrafficking := false, awareOfTrafficking := false }

/-- Only čl. 207b: he gives nothing in return. -/
def unpaid : Situation := { witness with pays := false }

/-- The conditions cross within one act, with no clause on priority; `unpaid` keeps them crossing also when only the use of sexual
services of a child of 15 or more is compared. -/
theorem unsettled : ¬ Settled payingUser userOfVictim ∧ ¬ Settled userOfVictim payingUser :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := notTrafficked) (by simp [payingUser, notTrafficked, witness]) (by simp [userOfVictim, notTrafficked, witness]))
    (not_moreSpecific_of (t := unpaid) (by simp [userOfVictim, unpaid, witness]) (by simp [payingUser, unpaid, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The man who pays for sex with a girl of 16 he knows to be a victim of trafficking. One sentence has to be at most five years
(čl. 207h st. 2) and at least ten (čl. 207b st. 3). -/
theorem conflict : GenuineConflict payingUser userOfVictim := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [payingUser, witness]
  · simp [payingUser]
  · simp [userOfVictim, witness]
  · simp [userOfVictim, witness]
  · intro p h
    simp [InRange, witness] at h
    omega

/-- Čl. 207b st. 3 for paid use of the sexual services of a child of 15 or more only. -/
def paidUseOfVictim : Norm Situation Nat :=
  { userOfVictim with scope := fun s => userOfVictim.scope s ∧ s.usesSexualServices = true ∧ s.pays = true ∧ 15 ≤ s.age }

/-- Control: if čl. 207b st. 3 reached paid use only, it would be the special rule and prevail. Its words have no such condition. -/
theorem settled_if_paid_only : Settled paidUseOfVictim payingUser :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨ha, hk, _⟩, hu, hp, h15⟩ := h
      exact ⟨h15, ha, hu, hp, Or.inl hk⟩,
     notTrafficked, by simp [payingUser, notTrafficked, witness],
     by simp [paidUseOfVictim, userOfVictim, notTrafficked, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with particularly mitigating circumstances the two ranges meet, in five years exactly. -/
theorem no_clash_if_mitigated : InRange true 6 60 60 ∧ InRange true 120 240 60 := by simp [InRange, mitigatedFloor]

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 6 60 a ∧ InRange false 120 240 b := ⟨48, 144, by simp [InRange]⟩

end BihLaw.Findings.Bih3636CrossCheck
