import BihLaw.Defeasible

/-!
# BIH-3654, blind cross-check (MH-2718)

Independent second formalization, from the claim and the corpus text only. Čl. 246 st. 1 punishes the representative of a legal person who
concludes a contract known to be harmful to it; čl. 291 st. 1 punishes whoever, for gain, abuses powers over another's interests and harms that person.

Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days
to 20 years (čl. 43 st. 1). Under čl. 50 the court may go below a minimum, to the limits of čl. 51 st. 1. Sentences are counted in full months;
30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3654CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for one offence: months of prison (0: none), and whether a fine is imposed. -/
structure Sentence where
  prison : Nat
  fine : Bool

/-- 'novčanom kaznom ili kaznom zatvora do …': a fine alone, or prison up to `hi` months. A fine beside prison is possible only for an offence
'iz koristoljublja' (čl. 41 st. 5). -/
def FineOrPrison (forGain : Bool) (hi : Nat) (c : Sentence) : Prop :=
  (c.prison = 0 ∧ c.fine = true) ∨ (1 ≤ c.prison ∧ c.prison ≤ hi ∧ (c.fine = true → forGain = true))

/-- 'kaznom zatvora od … do …': prison from `lo` (`low` where čl. 50 is met) to `hi` months. A fine alone is never enough: čl. 51 st. 1 allows it only
where no minimum is laid down (f). -/
def PrisonFrom (mitigating forGain : Bool) (lo low hi : Nat) (c : Sentence) : Prop :=
  (if mitigating then low else lo) ≤ c.prison ∧ 1 ≤ c.prison ∧ c.prison ≤ hi ∧ (c.fine = true → forGain = true)

/-- One act of a person who acts for somebody else. -/
structure Situation where
  /-- 'kao zastupnik ili predstavnik pravnog lica u njegovoj privrednoj djelatnosti' -/
  actsForCompany : Bool
  /-- 'zastupajući interese nekog lica ili brinući se o njegovoj imovini': any person, a legal one too (čl. 2 st. 15) -/
  representsOrCares : Bool
  concludesContract : Bool
  /-- 'za koji zna da je za to pravno lice štetan' -/
  knowsHarmful : Bool
  /-- 'protivno ovlasti' -/
  againstAuthority : Bool
  /-- 'ne ispuni svoju na zakonu utemeljenu dužnost ili zloupotrijebi zakonom ili ugovorom date mu ovlasti' -/
  abusesPowersOrDuty : Bool
  /-- 's ciljem da sebi ili drugome pribavi protivpravnu imovinsku korist' -/
  aimsAtGain : Bool
  /-- the harm to the person represented, in KM (0: none) -/
  damage : Nat
  /-- the offender received or was promised an unlawful benefit for it (čl. 246 st. 2) -/
  bribed : Bool
  /-- 'Staralac ili advokat' (čl. 291 st. 2) -/
  guardianOrLawyer : Bool
  /-- 'iz koristoljublja' (čl. 41 st. 5) -/
  forGain : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 291 st. 1: 'Ko s ciljem da sebi ili drugome pribavi protivpravnu imovinsku korist, zastupajući interese nekog lica ili brinući se o njegovoj imovini ne
ispuni svoju na zakonu utemeljenu dužnost ili zloupotrijebi zakonom ili ugovorom date mu ovlasti, pa ošteti lice čije interese zastupa ili o čijoj se imovini
brine, kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.' St. 2 has its own range for a guardian or lawyer. St. 3 (the harm made good before
discovery) only lets the court waive the penalty; it is left out of the model, and nothing was made good in the witness. -/
def abuseOfTrust : Norm Situation Sentence where
  source := kz "čl. 291 st. 1, čl. 49 st. 1"
  scope s := s.aimsAtGain = true ∧ s.representsOrCares = true ∧ s.abusesPowersOrDuty = true ∧ 0 < s.damage
  exceptions := [{ source := kz "čl. 291 st. 2", holds := fun s => s.guardianOrLawyer = true }]
  deontic := .permission fun s c => FineOrPrison s.forGain 12 c

/-- Čl. 246 st. 1: 'Ko kao zastupnik ili predstavnik pravnog lica u njegovoj privrednoj djelatnosti sklopi ugovor za koji zna da je za to pravno lice štetan, ili
sklopi ugovor protivno ovlasti i time prouzrokuje štetu pravnom licu, kaznit će se kaznom zatvora od tri mjeseca do tri godine.' St. 2 (a benefit for the
offender, or harm over 200.000 KM) has its own range. -/
def harmfulContract : Norm Situation Sentence where
  source := kz "čl. 246 st. 1, čl. 49 st. 1"
  scope s := s.actsForCompany = true ∧ s.concludesContract = true ∧
    (s.knowsHarmful = true ∨ (s.againstAuthority = true ∧ 0 < s.damage))
  exceptions := [{ source := kz "čl. 246 st. 2", holds := fun s => s.bribed = true ∨ 200000 < s.damage }]
  deontic := .duty fun s c => PrisonFrom s.mitigating s.forGain 3 1 36 c

/-- The director of a company buys goods for it from a cousin's firm at twice the market price, knowing that the company loses by it, so that the cousin gains.
The loss is 30.000 KM. The director got and was promised nothing, and is neither a guardian nor a lawyer. -/
def witness : Situation :=
  { actsForCompany := true, representsOrCares := true, concludesContract := true, knowsHarmful := true, againstAuthority := false
    abusesPowersOrDuty := true, aimsAtGain := true, damage := 30000, bribed := false, guardianOrLawyer := false, forGain := false
    mitigating := false }

/-- Only čl. 291: a person who looks after a neighbour's money keeps some of it for a friend, with no contract. -/
def caretaker : Situation := { witness with actsForCompany := false, concludesContract := false, knowsHarmful := false }

/-- Only čl. 246: a director signs a contract known to be harmful, but not for anybody's gain. -/
def noGain : Situation := { witness with aimsAtGain := false }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled abuseOfTrust harmfulContract ∧ ¬ Settled harmfulContract abuseOfTrust :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := caretaker) (by simp [abuseOfTrust, caretaker, witness]) (by simp [harmfulContract, caretaker, witness]))
    (not_moreSpecific_of (t := noGain) (by simp [harmfulContract, noGain, witness]) (by simp [abuseOfTrust, noGain, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director who overpays the cousin's firm. One sentence has to be prison of at least three months (čl. 246 st. 1), and may be a fine alone (čl. 291 st. 1). -/
theorem conflict : GenuineConflict abuseOfTrust harmfulContract := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨0, true⟩, ?_, ?_⟩⟩, unsettled⟩
  · simp [abuseOfTrust, witness]
  · simp [abuseOfTrust, witness]
  · simp [harmfulContract, witness]
  · simp [harmfulContract, witness]
  · simp [FineOrPrison, PrisonFrom, witness]
  · simp [FineOrPrison, PrisonFrom, witness]

/-- Čl. 246 st. 1 for the contract known to be harmful alone: the comparison form by form. -/
def knownHarmful : Norm Situation Sentence :=
  { harmfulContract with scope := fun s => harmfulContract.scope s ∧ s.knowsHarmful = true }

/-- Control: the conditions cross also in that comparison. -/
theorem unsettled_knownHarmful : ¬ Settled abuseOfTrust knownHarmful ∧ ¬ Settled knownHarmful abuseOfTrust :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := caretaker) (by simp [abuseOfTrust, caretaker, witness]) (by simp [knownHarmful, harmfulContract, caretaker, witness]))
    (not_moreSpecific_of (t := noGain) (by simp [knownHarmful, harmfulContract, noGain, witness]) (by simp [abuseOfTrust, noGain, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Only čl. 246, second form: a contract against authority, for nobody's gain. -/
def noGainAgainstAuthority : Situation := { noGain with knowsHarmful := false, againstAuthority := true }

/-- Čl. 246 st. 1 for the contract against authority that causes harm alone. -/
def againstAuthorityOnly : Norm Situation Sentence :=
  { harmfulContract with scope := fun s => harmfulContract.scope s ∧ s.againstAuthority = true }

/-- Control: the conditions cross also in that comparison. -/
theorem unsettled_againstAuthorityOnly : ¬ Settled abuseOfTrust againstAuthorityOnly ∧ ¬ Settled againstAuthorityOnly abuseOfTrust :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := caretaker) (by simp [abuseOfTrust, caretaker, witness]) (by simp [againstAuthorityOnly, harmfulContract, caretaker, witness]))
    (not_moreSpecific_of (t := noGainAgainstAuthority) (by simp [againstAuthorityOnly, harmfulContract, noGainAgainstAuthority, noGain, witness]) (by simp [abuseOfTrust, noGainAgainstAuthority, noGain, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the clash does not depend on the absence of mitigating circumstances. Čl. 51 st. 1 lowers the prison sentence and gives no fine in its place,
whatever the case. -/
theorem fine_never_enough (m g h : Bool) :
    FineOrPrison g 12 ⟨0, true⟩ ∧ ¬ PrisonFrom m h 3 1 36 ⟨0, true⟩ := by
  simp [FineOrPrison, PrisonFrom]

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ x y, FineOrPrison false 12 x ∧ PrisonFrom false false 3 1 36 y :=
  ⟨⟨0, true⟩, ⟨12, false⟩, by simp [FineOrPrison], by simp [PrisonFrom]⟩

end BihLaw.Findings.Bih3654CrossCheck
