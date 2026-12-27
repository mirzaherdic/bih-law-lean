import BihLaw.Defeasible

/-!
# BIH-3538, blind cross-check (MH-2551)

Independent second formalization, from the claim and the corpus text only. Čl. 267 (improper setting aside of the funds of legal
persons) and čl. 248 st. 1 tač. 4 (unlawful conduct in business) both punish the responsible person who puts the company's money to other uses
so that its tax is not paid: a fine or up to three years, and six months to five years with a fine. The court keeps to the limits laid
down for the offence (čl. 52 st. 1).
-/

namespace BihLaw.Findings.Bih3538CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence: prison in full months (`none`: no prison) and whether a fine is imposed. -/
structure Sentence where
  prison : Option Nat
  fine : Bool

/-- Prison of `lo` to `hi` months is part of the sentence. -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := ∃ m, p.prison = some m ∧ lo ≤ m ∧ m ≤ hi

/-- One tax debt of one legal person, and what one person does with the money for it. -/
structure Situation where
  /-- 'Odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja' (čl. 123 st. 1 tač. 6) -/
  responsiblePerson : Bool
  /-- 'u namjeri pribavljanja protivpravne imovinske koristi za svoje ili drugo pravno lice' -/
  aimUnlawfulGainForLegalPerson : Bool
  /-- 'pri izvršavanju poreskih ili drugih zakonskih obaveza uskrati sredstva koja predstavljaju javni prihod' -/
  withholdsPublicRevenue : Bool
  /-- 'po propisima kojima se uređuje oblast poreza Republike Srpske lično odgovorno za poreske obaveze pravnog lica' -/
  personallyLiableForTax : Bool
  /-- 'odobrilo izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje poreskih obaveze' -/
  approvedOtherUse : Bool
  /-- 'pa je time prouzrokovana nesposobnost pravnog lica za pravovremeno podmirenje poreske obaveze' -/
  causedInabilityToPay : Bool
  /-- the conditions of čl. 53 for a milder sentence are met -/
  mitigated : Bool

/-- 'Znatna imovinska korist' or 'znatna šteta' (čl. 248 st. 2). The code gives no amount. -/
def large : OpenTerm Situation :=
  { term := "znatna imovinska korist ili … znatna šteta"
    source := kz "čl. 248 st. 2"
    decidedBy := "the criminal court"
    why := "the code gives no amount for it in this article" }

/-- Čl. 53 and 54: a sentence below the band, where the law allows it or the court finds specially mitigating circumstances. -/
def mitigation : Exception Situation :=
  { source := kz "čl. 53, čl. 54 st. 1", holds := fun s => s.mitigated = true }

/-- Čl. 248: st. 1 'od šest mjeseci do pet godina i novčanom kaznom'; st. 2, with a considerable gain or harm, 'od jedne do deset godina i
novčanom kaznom'. -/
def AbuseBand (s : Situation) (p : Sentence) : Prop :=
  p.fine = true ∧ (¬ large.Holds s → Prison 6 60 p) ∧ (large.Holds s → Prison 12 120 p)

/-- Čl. 248 st. 1 tač. 4, with st. 2 in its band. -/
def AbuseScope (s : Situation) : Prop :=
  s.responsiblePerson = true ∧ s.aimUnlawfulGainForLegalPerson = true ∧ s.withholdsPublicRevenue = true

def abuse : Norm Situation Sentence where
  source := kz "čl. 248 st. 1 tač. 4, čl. 52 st. 1"
  scope := AbuseScope
  exceptions := [mitigation]
  deontic := .duty AbuseBand

/-- Čl. 267: 'novčanom kaznom ili kaznom zatvora do tri godine': a fine, or prison of three months (čl. 46 st. 1) to three years. -/
def DiversionBand (p : Sentence) : Prop := (p.prison = none ∧ p.fine = true) ∨ Prison 3 36 p

/-- Čl. 267. No aim is named. -/
def DiversionScope (s : Situation) : Prop :=
  s.responsiblePerson = true ∧ s.personallyLiableForTax = true ∧ s.approvedOtherUse = true ∧ s.causedInabilityToPay = true

def diversion : Norm Situation Sentence where
  source := kz "čl. 267, čl. 52 st. 1"
  scope := DiversionScope
  exceptions := [mitigation]
  deontic := .permission fun _ p => DiversionBand p

/-- The director, personally liable for the company's taxes, spends the money for its due tax on the company's own expansion so that it gains
by not paying; nothing is left for the tax. Nothing calls for mitigation. -/
def witness : Situation :=
  { responsiblePerson := true, aimUnlawfulGainForLegalPerson := true, withholdsPublicRevenue := true, personallyLiableForTax := true
    approvedOtherUse := true, causedInabilityToPay := true, mitigated := false }

/-- Only čl. 248: the tax is withheld though the company could pay it. -/
def ableToPay : Situation := { witness with approvedOtherUse := false, causedInabilityToPay := false }

/-- Only čl. 267: the money goes to wages, with no aim of unlawful gain. -/
def noGain : Situation := { witness with aimUnlawfulGainForLegalPerson := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled diversion abuse ∧ ¬ Settled abuse diversion :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noGain)
      (by simp [diversion, DiversionScope, noGain, witness]) (by simp [abuse, AbuseScope, noGain, witness]))
    (not_moreSpecific_of (t := ableToPay)
      (by simp [abuse, AbuseScope, ableToPay, witness]) (by simp [diversion, DiversionScope, ableToPay, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem diversion_applies : diversion.applies witness :=
  ⟨by simp [diversion, DiversionScope, witness], by simp [diversion, mitigation, witness]⟩

theorem abuse_applies : abuse.applies witness :=
  ⟨by simp [abuse, AbuseScope, witness], by simp [abuse, mitigation, witness]⟩

/-- Both articles cover the witness. Čl. 267 allows a fine alone; čl. 248 demands prison, whether or not the gain or harm is considerable. -/
theorem conflict : GenuineConflict diversion abuse := by
  refine ⟨witness, ⟨diversion_applies, abuse_applies, ⟨none, true⟩, Or.inl ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro ⟨_, h1, h2⟩
  by_cases h : large.Holds witness
  · obtain ⟨_, e, _⟩ := h2 h
    cases e
  · obtain ⟨_, e, _⟩ := h1 h
    cases e

/-- The two articles with the roles exchanged and without the exception for mitigation, which never lifts a ceiling. -/
def abuseAllows : Norm Situation Sentence := { abuse with exceptions := [], deontic := .permission AbuseBand }

def diversionBinds : Norm Situation Sentence := { diversion with exceptions := [], deontic := .duty fun _ p => DiversionBand p }

/-- The same collision above a ceiling: four years with a fine lie in both bands of čl. 248 and above the three years of čl. 267. It
does not depend on mitigation. -/
theorem conflict_above_ceiling : GenuineConflict abuseAllows diversionBinds := by
  refine ⟨witness, ⟨⟨abuse_applies.1, by simp [abuseAllows]⟩, ⟨diversion_applies.1, by simp [diversionBinds]⟩, ⟨some 48, true⟩, ?_, ?_⟩, ?_⟩
  · exact ⟨rfl, fun _ => ⟨48, rfl, by decide, by decide⟩, fun _ => ⟨48, rfl, by decide, by decide⟩⟩
  · simp [DiversionBand, Prison]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ableToPay)
        (by simp [abuseAllows, abuse, AbuseScope, ableToPay, witness])
        (by simp [diversionBinds, diversion, DiversionScope, ableToPay, witness]))
      (not_moreSpecific_of (t := noGain)
        (by simp [diversionBinds, diversion, DiversionScope, noGain, witness])
        (by simp [abuseAllows, abuse, AbuseScope, noGain, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 56 st. 1), a sentence would be fixed for each in its own band and nothing would collide.
Here the person, the money, the tax debt and the harmed public revenue are the same, so it is read as one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Sentence, DiversionBand a ∧ AbuseBand witness b :=
  ⟨⟨none, true⟩, ⟨some 24, true⟩, Or.inl ⟨rfl, rfl⟩,
    ⟨rfl, fun _ => ⟨24, rfl, by decide, by decide⟩, fun _ => ⟨24, rfl, by decide, by decide⟩⟩⟩

end BihLaw.Findings.Bih3538CrossCheck
