import BihLaw.Defeasible

/-!
# BIH-3540, blind cross-check (MH-2552)

Independent second formalization, from the claim and the corpus text only. Čl. 255 st. 1 (concluding a harmful contract) and čl. 234 st. 2 (breach of trust,
over 10.000 KM) both punish the representative who harms the company by a contract. Čl. 52 st. 1 binds the court to 'granicama koje su
zakonom propisane za to krivično djelo'. Čl. 249 (abuse by a responsible person) gives way to any other offence by its own words.
-/

namespace BihLaw.Findings.Bih3540CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for one offence: 'kazna zatvora' in full months, and whether a 'novčana kazna' is imposed beside it. A fine
as the only punishment is lawful under neither article. -/
structure Sentence where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- Prison between two limits. A band that lays down no fine leaves `fine` open, because čl. 44 st. 5 allows one for offences 'iz
koristoljublja'. A missing lower limit is three months (čl. 46 st. 1). -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := lo ≤ p.months ∧ p.months ≤ hi

/-- '… i novčanom kaznom': both punishments. -/
def PrisonAndFine (lo hi : Nat) (p : Sentence) : Prop := Prison lo hi p ∧ p.fine = true

/-- One person's conclusion of one contract. Cases in which the punishment may be mitigated (čl. 53) are left out. -/
structure Situation where
  /-- 'predstavnik ili zastupnik pravnog lica koje obavlja privrednu djelatnost' -/
  representsBusiness : Bool
  /-- represents someone's property interests or looks after their property (čl. 234); true of every representative of a company
  in a contract about its property -/
  trustedWithProperty : Bool
  concludesContract : Bool
  /-- 'za koji zna da je štetan za pravno lice' -/
  knowsHarmful : Bool
  /-- 'suprotno ovlaštenjima' -/
  againstAuthority : Bool
  /-- 'ne ispuni svoju dužnost ili zloupotrijebi data mu ovlaštenja' -/
  breachesTrust : Bool
  /-- 'u namjeri da time pribavi sebi ili drugom imovinsku korist' -/
  aimsAtGain : Bool
  /-- 'ili da ošteti lice čije imovinske interese zastupa' -/
  aimsAtHarm : Bool
  /-- the damage, in whole KM -/
  damage : Nat
  /-- the property gain, in whole KM -/
  gain : Nat
  /-- 'staralac ili advokat' (čl. 234 st. 3) -/
  guardianOrLawyer : Bool

/-- 'velika šteta' (čl. 255 st. 2). -/
def greatHarm : OpenTerm Situation :=
  { term := "velika šteta", source := kz "čl. 255 st. 2", decidedBy := "krivični sud"
    why := "The code gives no amount for čl. 255 st. 2, while čl. 234 st. 2 and čl. 249 st. 2 give amounts." }

/-- Čl. 255: 'kaznom zatvora do tri godine i novčanom kaznom' (st. 1), or 'od jedne do deset godina i novčanom kaznom' where a
'velika šteta' came about (st. 2). -/
def HarmfulContractBand (s : Situation) (p : Sentence) : Prop :=
  (¬ greatHarm.Holds s → PrisonAndFine 3 36 p) ∧ (greatHarm.Holds s → PrisonAndFine 12 120 p)

/-- Čl. 255 st. 1: 'Ko kao predstavnik ili zastupnik pravnog lica koje obavlja privrednu djelatnost, zaključi ugovor za koji zna
da je štetan za pravno lice ili zaključi ugovor suprotno ovlaštenjima i time nanese štetu pravnom licu'. The damage is read as a condition
of both ways of acting, the narrower reading. No aim is asked for. -/
def harmfulContract : Norm Situation Sentence where
  source := kz "čl. 255 st. 1, 2, čl. 52 st. 1"
  scope s := s.representsBusiness = true ∧ s.concludesContract = true ∧
    (s.knowsHarmful = true ∨ s.againstAuthority = true) ∧ 0 < s.damage
  deontic := .duty HarmfulContractBand

/-- Čl. 234 st. 2: 'od jedne do pet godina', and over 50.000 KM 'od dvije do osam godina'. -/
def BreachOfTrustBand (s : Situation) (p : Sentence) : Prop :=
  if 50000 < s.damage ∨ 50000 < s.gain then Prison 24 96 p else Prison 12 60 p

/-- Čl. 234 st. 1: 'Ko zastupajući imovinske interese nekog lica ili starajući se o njegovoj imovini ne ispuni svoju dužnost ili
zloupotrijebi data mu ovlaštenja u namjeri da time pribavi sebi ili drugom imovinsku korist ili da ošteti lice …'; st. 2: 'Ako je ovim
djelom pribavljena imovinska korist ili prouzrokovana šteta u iznosu koji prelazi 10.000 KM'. Guardians and lawyers: st. 3. -/
def breachOfTrust : Norm Situation Sentence where
  source := kz "čl. 234 st. 1, 2, čl. 52 st. 1"
  scope s := s.trustedWithProperty = true ∧ s.breachesTrust = true ∧ (s.aimsAtGain = true ∨ s.aimsAtHarm = true) ∧
    (10000 < s.damage ∨ 10000 < s.gain)
  exceptions := [{ source := kz "čl. 234 st. 3", holds := fun s => s.guardianOrLawyer = true }]
  deontic := .permission BreachOfTrustBand

/-- A director sells goods of the company to a friend's firm far below their price, knowing the contract harms the company and wanting
the friend to gain; the company loses 20.000 KM. -/
def witness : Situation :=
  { representsBusiness := true, trustedWithProperty := true, concludesContract := true, knowsHarmful := true
    againstAuthority := false, breachesTrust := true, aimsAtGain := true, aimsAtHarm := false, damage := 20000, gain := 20000
    guardianOrLawyer := false }

/-- Only čl. 255: the representative knows of the harm but aims neither at a gain nor at the harm. -/
def noAim : Situation := { witness with aimsAtGain := false }

/-- Only čl. 234: the manager of a private person's property. -/
def privateProperty : Situation := { witness with representsBusiness := false }

/-- The conditions cross, and no clause on priority orders the two articles. -/
theorem unsettled : ¬ Settled breachOfTrust harmfulContract ∧ ¬ Settled harmfulContract breachOfTrust :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := privateProperty)
      (by simp [breachOfTrust, privateProperty, witness]) (by simp [harmfulContract, privateProperty]))
    (not_moreSpecific_of (t := noAim)
      (by simp [harmfulContract, noAim, witness]) (by simp [breachOfTrust, noAim, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem breach_applies : breachOfTrust.applies witness := by
  constructor <;> simp [breachOfTrust, witness]

theorem contract_applies : harmfulContract.applies witness := by
  constructor <;> simp [harmfulContract, witness]

/-- The director of `witness` falls under čl. 255 (representative, knows the contract is harmful, damage) and under čl. 234 st. 2
(abuse of the authority given, aim of gain for another, 20.000 KM). Four years of prison without a fine is a sentence čl. 234
st. 2 allows. If 20.000 KM is no 'velika šteta', it is above the three years of čl. 255 st. 1; if it is, čl. 255 st. 2 asks for a fine
beside it. So the conflict needs no answer on the open term. -/
theorem conflict : GenuineConflict breachOfTrust harmfulContract := by
  refine ⟨witness, ⟨breach_applies, contract_applies, ⟨48, false⟩, ?_, ?_⟩, unsettled⟩
  · simp [BreachOfTrustBand, Prison, witness]
  · intro ⟨h1, h2⟩
    by_cases hg : greatHarm.Holds witness
    · exact absurd (h2 hg).2 (by decide)
    · exact absurd (h1 hg).1.2 (by decide)

/-- Without the fine: if the harm is a 'velika šteta', čl. 255 st. 2 allows eight years, above the ceiling of čl. 234 st. 2. -/
theorem ceilings_differ_if_great (h : greatHarm.Holds witness) :
    HarmfulContractBand witness ⟨96, true⟩ ∧ ¬ BreachOfTrustBand witness ⟨96, true⟩ :=
  ⟨⟨fun hn => absurd h hn, fun _ => by simp [PrisonAndFine, Prison]⟩, by simp [BreachOfTrustBand, Prison, witness]⟩

/-- Čl. 255 with its first way of acting alone. -/
def knowingOnly : Norm Situation Sentence :=
  { harmfulContract with scope := fun s => s.representsBusiness = true ∧ s.concludesContract = true ∧
      s.knowsHarmful = true ∧ 0 < s.damage }

/-- Control: the conditions still cross if only 'ugovor za koji zna da je štetan' is compared, because knowing of the harm is not
the aim ('namjera') that čl. 234 asks for. -/
theorem unsettled_knowing_only : ¬ Settled breachOfTrust knowingOnly ∧ ¬ Settled knowingOnly breachOfTrust :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := privateProperty)
      (by simp [breachOfTrust, privateProperty, witness]) (by simp [knowingOnly, privateProperty]))
    (not_moreSpecific_of (t := noAim)
      (by simp [knowingOnly, noAim, witness]) (by simp [breachOfTrust, noAim, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 56 st. 1), each would have its own sentence. -/
theorem no_collision_if_two : ∃ a b : Sentence, BreachOfTrustBand witness a ∧ HarmfulContractBand witness b :=
  ⟨⟨48, false⟩, ⟨24, true⟩, by simp [BreachOfTrustBand, Prison, witness],
    fun _ => by simp [PrisonAndFine, Prison], fun _ => by simp [PrisonAndFine, Prison]⟩

end BihLaw.Findings.Bih3540CrossCheck
