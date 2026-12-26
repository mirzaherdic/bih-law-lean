import BihLaw.Defeasible

/-!
# BIH-2247, blind cross-check (MH-1965)

Independent second formalization, from the claim and the corpus text only. Čl. 252 st. 1 (harmful contract) and čl. 297 st. 1
(abuse of trust) both punish the representative who, for another's unlawful gain, concludes a contract they know to be harmful to the
company they represent: three months to three years, and a fine or up to one year. The court must keep to the band of the offence
(čl. 49 st. 1). Mitigation (čl. 50, 51) only lowers a sentence; the witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2247CrossCheck

/-- The main punishment for the one offence. A fine added as 'sporedna kazna' (čl. 41 st. 2) changes neither band. -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in full months; at least 30 days (čl. 43 st. 1), written as one month -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One intentional act of one person towards one person whose interests or property they look after. -/
structure Situation where
  /-- 'kao zastupnik ili predstavnik pravne osobe' -/
  representsLegalPerson : Bool
  /-- 'u njezinoj privrednoj aktivnosti' -/
  inItsBusiness : Bool
  /-- 'sklopi ugovor' -/
  concludesContract : Bool
  /-- 'za koji zna da je za tu pravnu osobu štetan' -/
  knowsContractHarmful : Bool
  /-- the contract is concluded 'protivno ovlašćenju' -/
  contractAgainstAuthority : Bool
  /-- 'zastupajući interese neke osobe ili brinući se o njezinoj imovini' -/
  looksAfterInterestsOrProperty : Bool
  /-- 's ciljem da sebi ili drugom pribavi protupravnu imovinsku korist' -/
  aimUnlawfulGain : Bool
  /-- 'ne ispuni svoju na zakonu zasnovanu dužnost' -/
  failsLegalDuty : Bool
  /-- 'zloupotrijebi zakonom ili ugovorom data mu ovlašćenja' -/
  abusesPowers : Bool
  /-- the damage to the person represented, in KM -/
  damage : Nat
  /-- 'za to primio protupravnu korist ili obećanje koristi' -/
  bribed : Bool
  /-- 'Staratelj ili advokat' -/
  guardianOrAttorney : Bool

/-- Čl. 252 st. 1: 'kaznom zatvora od tri mjeseca do tri godine'. -/
def ContractBand : Penalty → Prop
  | .fine => False
  | .prison m => 3 ≤ m ∧ m ≤ 36

/-- Čl. 252 st. 1: 'Ko kao zastupnik ili predstavnik pravne osobe u njezinoj privrednoj aktivnosti sklopi ugovor za koji zna da je za
tu pravnu osobu štetan, ili sklopi ugovor protivno ovlašćenju i time prouzrokuje štetu pravnoj osobi'. No aim of gain is named. The
damage is read with the second limb; the witness has damage, so it meets the other reading too. With a bribe, or damage over
200.000 KM, st. 2 applies with its own band. -/
def harmfulContract : Norm Situation Penalty where
  source := kz "čl. 252 st. 1, čl. 49 st. 1"
  scope s := s.representsLegalPerson = true ∧ s.inItsBusiness = true ∧ s.concludesContract = true ∧
    (s.knowsContractHarmful = true ∨ (s.contractAgainstAuthority = true ∧ 0 < s.damage))
  exceptions := [{ source := kz "čl. 252 st. 2", holds := fun s => s.bribed = true ∨ 200000 < s.damage }]
  deontic := .permission fun _ p => ContractBand p

/-- Čl. 297 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'. -/
def TrustBand : Penalty → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ 12

/-- Čl. 297 st. 1: 'Ko s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist, zastupajući interese neke osobe ili brinući se
o njezinoj imovini ne ispuni svoju na zakonu zasnovanu dužnost ili zloupotrijebi zakonom ili ugovorom data mu ovlašćenja, pa ošteti
osobu čije interese zastupa ili o čijoj se imovini brine'. 'Osoba' is any person, natural or legal. For a guardian or attorney st. 2
applies. St. 3 (damage made good before discovery) only lets the court remit the punishment and lifts no ceiling. -/
def abuseOfTrust : Norm Situation Penalty where
  source := kz "čl. 297 st. 1, čl. 49 st. 1"
  scope s := s.aimUnlawfulGain = true ∧ s.looksAfterInterestsOrProperty = true ∧
    (s.failsLegalDuty = true ∨ s.abusesPowers = true) ∧ 0 < s.damage
  exceptions := [{ source := kz "čl. 297 st. 2", holds := fun s => s.guardianOrAttorney = true }]
  deontic := .duty fun _ p => TrustBand p

/-- The director of a company, within their powers, sells its goods to a friend's firm far below their price, so that the friend gains
and knowing that the company loses: 50.000 KM of damage, no bribe. -/
def witness : Situation :=
  { representsLegalPerson := true, inItsBusiness := true, concludesContract := true, knowsContractHarmful := true
    contractAgainstAuthority := false, looksAfterInterestsOrProperty := true, aimUnlawfulGain := true
    failsLegalDuty := false, abusesPowers := true, damage := 50000, bribed := false, guardianOrAttorney := false }

/-- Only čl. 252: the same contract, concluded without an aim of gain (to spite the owners, say). -/
def noGain : Situation := { witness with aimUnlawfulGain := false }

/-- Only čl. 297: someone looking after a natural person's property takes from it, without a contract. -/
def privateProperty : Situation :=
  { witness with representsLegalPerson := false, inItsBusiness := false, concludesContract := false
                 knowsContractHarmful := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled harmfulContract abuseOfTrust ∧ ¬ Settled abuseOfTrust harmfulContract :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noGain)
      (by simp [harmfulContract, noGain, witness]) (by simp [abuseOfTrust, noGain, witness]))
    (not_moreSpecific_of (t := privateProperty)
      (by simp [abuseOfTrust, privateProperty, witness]) (by simp [harmfulContract, privateProperty, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director represents the company in its business and concludes a contract they know to be harmful to it (čl. 252 st. 1); for
another's unlawful gain they abuse their powers and damage the company they represent (čl. 297 st. 1). Two years of prison lie in the
band of čl. 252 st. 1 and above the ceiling of čl. 297 st. 1. -/
theorem conflict : GenuineConflict harmfulContract abuseOfTrust := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩, unsettled⟩
  · simp [harmfulContract, witness]
  · simp [harmfulContract, witness]
  · simp [abuseOfTrust, witness]
  · simp [abuseOfTrust, witness]
  · simp [ContractBand]
  · simp [TrustBand]

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in its own
band. The finding rests on their being one offence described twice: one act, one victim, one loss. -/
theorem no_collision_if_two : ∃ a b : Penalty, ContractBand a ∧ TrustBand b :=
  ⟨.prison 24, .prison 6, by simp [ContractBand], by simp [TrustBand]⟩

end BihLaw.Findings.Bih2247CrossCheck
