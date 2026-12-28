import BihLaw.Defeasible

/-!
# BIH-3663, blind cross-check (MH-2727)

Independent second formalization, from the claim and the corpus text only. Čl. 376b st. 5 (added by 3/24) punishes whoever in office breaks
their duty because of a bribe; čl. 377 punishes the official who, overstepping or not doing their duty, gains a benefit, and st. 3 grades that
offence where the property benefit is over 50.000 KM. That a bribe counts as such a benefit is read from čl. 377 st. 4 ('Primljena nagrada ili kakva druga
korist bit će oduzeta').

Sentences are counted in full months (čl. 49 st. 1; at most twenty years, čl. 43 st. 1). The fine čl. 376b adds is left out: čl. 41 st. 5 allows one
beside prison for any offence for gain. The proof uses a sentence above the lower ceiling, which mitigation (čl. 50, 51) does not move.
-/

namespace BihLaw.Findings.Bih3663CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The improper incentive without which the person would not have acted (čl. 376b st. 5: 'kad ne bi bilo novca …'). -/
inductive Incentive where
  | none
  /-- 'obećan' and not received -/
  | promised
  /-- 'zaprimljen'; its value in KM, 0 where it is not material -/
  | received (km : Nat)
  deriving DecidableEq

/-- The value in KM of a bribe received. -/
def Incentive.value : Incentive → Nat
  | .received km => km
  | _ => 0

/-- One person's act or omission. -/
structure Situation where
  /-- 'Službeno … lice' (čl. 2 st. 3) -/
  official : Bool
  /-- '… ili odgovorno lice' (čl. 2 st. 5) -/
  responsible : Bool
  /-- acting 'u vršenju službene dužnosti u … organu koji se u cijelosti ili djelimično finansira iz javnih sredstava na nivou Brčko distrikta' -/
  publicOrgan : Bool
  /-- does what they may not do or leaves out what they must do, and so uses their position 'prekoračivši granice svoje službene ovlasti ili ne
  obavivši svoje službene dužnosti'; čl. 376b st. 5 and čl. 377 st. 1 describe this in different words, read here as one fact -/
  breach : Bool
  incentive : Incentive
  /-- property benefit, in KM, gained by the act in another way than through the bribe, for oneself or another -/
  otherGain : Nat
  /-- harm to another, or a grave violation of another's rights (čl. 377 st. 1) -/
  harm : Bool
  /-- intent (čl. 37) -/
  intentional : Bool

/-- Čl. 376b st. 5: 'Ko u vršenju službene dužnosti u zakonodavnom, izvršnom, pravosudnom, upravnom ili bilo kojem organu koji se u cijelosti ili
djelimično finansira iz javnih sredstava …, učini nešto što inače ne bi smio učiniti ili propusti da učini nešto što bi inače bio dužan učiniti,
kad ne bi bilo novca … ili bilo kakve vrste podsticaja za sebe ili za drugoga, …, bez obzira kada je takav neprikladan podsticaj zaprimljen ili
obećan, kaznit će se kaznom zatvora od jedne do deset godina i novčanom kaznom.' -/
def bribedBreach : Norm Situation Nat where
  source := kz "čl. 376b st. 5, čl. 2 st. 3, čl. 49 st. 1"
  scope s := s.official = true ∧ s.publicOrgan = true ∧ s.breach = true ∧ s.incentive ≠ .none ∧ s.intentional = true
  deontic := .duty fun _ p => 12 ≤ p ∧ p ≤ 120

/-- The conditions of čl. 377 st. 1: 'Službeno ili odgovorno lice u Brčko distriktu … koje iskorištavanjem svog službenog položaja ili ovlasti,
prekoračivši granice svoje službene ovlasti ili ne obavivši svoje službene dužnosti, pribavi sebi ili drugome kakvu korist, drugome nanese kakvu
štetu ili teže povrijedi prava drugoga'. -/
def Abuses (s : Situation) : Prop :=
  (s.official = true ∨ s.responsible = true) ∧ s.breach = true ∧ s.intentional = true ∧
    ((∃ km, s.incentive = .received km) ∨ 0 < s.otherGain ∨ s.harm = true)

/-- The property benefit of the offence. -/
def benefit (s : Situation) : Nat := s.incentive.value + s.otherGain

/-- Čl. 377 st. 3: 'Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, počinilac će se kazniti
kaznom zatvora najmanje tri godine.' The court may choose any sentence from there to twenty years. -/
def graveAbuse : Norm Situation Nat where
  source := kz "čl. 377 st. 1 i 3, čl. 43 st. 1, čl. 49 st. 1"
  scope s := Abuses s ∧ 50000 < benefit s
  deontic := .permission fun _ p => 36 ≤ p ∧ p ≤ 240

/-- An official of the District's administration issues a building permit that the plan forbids, for 60.000 KM paid by the investor. -/
def witness : Situation :=
  { official := true, responsible := false, publicOrgan := true, breach := true, incentive := .received 60000, otherGain := 0
    harm := false, intentional := true }

/-- Only čl. 376b: the same for 1.000 KM. -/
def smallBribe : Situation := { witness with incentive := .received 1000 }

/-- Only čl. 377: an official pays 60.000 KM from the budget to their own firm; nobody bribed them. -/
def selfDealing : Situation := { witness with incentive := .none, otherGain := 60000 }

theorem unsettled : ¬ Settled graveAbuse bribedBreach ∧ ¬ Settled bribedBreach graveAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := selfDealing) (by simp [graveAbuse, Abuses, benefit, Incentive.value, selfDealing, witness])
      (by simp [bribedBreach, selfDealing, witness]))
    (not_moreSpecific_of (t := smallBribe) (by simp [bribedBreach, smallBribe, witness])
      (by simp [graveAbuse, benefit, Incentive.value, smallBribe, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The official who sells a forbidden permit for 60.000 KM. Čl. 377 st. 3 lets the court impose fifteen years, čl. 376b st. 5 at most ten. -/
theorem conflict : GenuineConflict graveAbuse bribedBreach := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 180, ?_, ?_⟩, unsettled⟩
  · simp [graveAbuse, Abuses, benefit, Incentive.value, witness]
  · simp [graveAbuse]
  · simp [bribedBreach, witness]
  · simp [bribedBreach]
  · simp
  · simp

/-- Čl. 377 as a whole: the basic form and the ranges st. 2 and 3 set by the amount gained. -/
def wholeAbuse : Norm Situation Nat where
  source := kz "čl. 377 st. 1, 2 i 3, čl. 43 st. 1, čl. 49 st. 1"
  scope := Abuses
  deontic := .permission fun s p =>
    if 50000 < benefit s then 36 ≤ p ∧ p ≤ 240 else if 10000 < benefit s then 12 ≤ p ∧ p ≤ 120 else 6 ≤ p ∧ p ≤ 60

/-- Only čl. 376b: a breach for a promise that was not kept, from which nobody gained and nobody was harmed. -/
def brokenPromise : Situation := { witness with incentive := .promised }

/-- Control: compared with čl. 377 as a whole, čl. 376b st. 5 is still not the narrower rule: a bribe only promised brings no benefit. -/
theorem unsettled_against_whole_article : ¬ Settled wholeAbuse bribedBreach ∧ ¬ Settled bribedBreach wholeAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := selfDealing) (by simp [wholeAbuse, Abuses, selfDealing, witness]) (by simp [bribedBreach, selfDealing, witness]))
    (not_moreSpecific_of (t := brokenPromise) (by simp [bribedBreach, brokenPromise, witness]) (by simp [wholeAbuse, Abuses, brokenPromise, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 376b st. 5 for bribes received alone, compared as a case of its own. -/
def paidBreach : Norm Situation Nat :=
  { bribedBreach with scope := fun s => bribedBreach.scope s ∧ ∃ km, s.incentive = .received km }

/-- Control, the main objection: if received and promised bribes are compared one by one, and with čl. 377 as a whole because st. 3 grades 'krivično
djelo iz stava 1', the bribe received is the narrower rule and prevails. St. 5 has one condition, the incentive, 'bez obzira kada' it was
received or promised, so the main theorem compares it whole. -/
theorem settled_if_received_alone_against_whole : Settled paidBreach wholeAbuse :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨ho, _, hb, _, hi⟩, hr⟩ := h
      exact ⟨Or.inl ho, hb, hi, Or.inl hr⟩,
     selfDealing, by simp [wholeAbuse, Abuses, selfDealing, witness],
     by simp [paidBreach, bribedBreach, selfDealing, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: compared with st. 3 alone, the bribe received still crosses with it (a small bribe; self-dealing). -/
theorem unsettled_if_received_alone_against_st3 : ¬ Settled graveAbuse paidBreach ∧ ¬ Settled paidBreach graveAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := selfDealing) (by simp [graveAbuse, Abuses, benefit, Incentive.value, selfDealing, witness])
      (by simp [paidBreach, bribedBreach, selfDealing, witness]))
    (not_moreSpecific_of (t := smallBribe) (by simp [paidBreach, bribedBreach, smallBribe, witness])
      (by simp [graveAbuse, benefit, Incentive.value, smallBribe, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Nat, (12 ≤ a ∧ a ≤ 120) ∧ (36 ≤ b ∧ b ≤ 240) := ⟨60, 180, by omega⟩

end BihLaw.Findings.Bih3663CrossCheck
