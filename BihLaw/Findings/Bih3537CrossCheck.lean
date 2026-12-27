import BihLaw.Defeasible

/-!
# BIH-3537, blind cross-check (MH-2551)

Independent second formalization, from the claim and the corpus text only. Čl. 248 st. 1 tač. 4 (unlawful conduct in business) and
čl. 264 st. 1 (tax evasion) both punish the responsible person of a company who by false data keeps its tax from being paid: from six months,
and from one year. The court keeps to the limits laid down for the offence (čl. 52 st. 1).
-/

namespace BihLaw.Findings.Bih3537CrossCheck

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

/-- One tax debt of one payer that one person keeps from being paid. -/
structure Situation where
  /-- 'Odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja' (čl. 123 st. 1 tač. 6) -/
  responsiblePerson : Bool
  /-- 'u namjeri pribavljanja protivpravne imovinske koristi za svoje ili drugo pravno lice' -/
  aimUnlawfulGainForLegalPerson : Bool
  /-- 'pri izvršavanju poreskih ili drugih zakonskih obaveza uskrati sredstva koja predstavljaju javni prihod' -/
  withholdsPublicRevenue : Bool
  /-- 'u namjeri da on ili neko drugo lice potpuno ili djelimično izbjegne plaćanje poreza …' -/
  aimAvoidTax : Bool
  /-- a tax of the Republic's tax acts, or a health or pension insurance contribution -/
  republicTaxOrContribution : Bool
  /-- 'daje netačne ili nepotpune podatke …' or does not report what must be reported -/
  falseOrMissingData : Bool
  /-- the reduction of the tax debt, or the debt not established, because of it, in KM ('u iznosu koji prelazi 10.000 KM') -/
  shortfall : Nat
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

/-- Čl. 248 st. 1 tač. 4, with st. 2 in its band. It names no amount and no way of withholding. -/
def abuse : Norm Situation Sentence where
  source := kz "čl. 248 st. 1 tač. 4, čl. 52 st. 1"
  scope s := s.responsiblePerson = true ∧ s.aimUnlawfulGainForLegalPerson = true ∧ s.withholdsPublicRevenue = true
  exceptions := [mitigation]
  deontic := .permission AbuseBand

/-- Čl. 264 st. 1: 'kaznom zatvora od jedne do pet godina i novčanom kaznom'. -/
def EvasionBand (p : Sentence) : Prop := p.fine = true ∧ Prison 12 60 p

/-- Čl. 264 st. 1. Above 50.000 KM st. 3 has its own bands. -/
def evasion : Norm Situation Sentence where
  source := kz "čl. 264 st. 1, čl. 52 st. 1"
  scope s := s.aimAvoidTax = true ∧ s.republicTaxOrContribution = true ∧ s.falseOrMissingData = true ∧ 10000 < s.shortfall
  exceptions := [mitigation, { source := kz "čl. 264 st. 3", holds := fun s => 50000 < s.shortfall }]
  deontic := .duty fun _ p => EvasionBand p

/-- The director of a company declares too low a profit so that it keeps the money; 20.000 KM of its profit tax stay unestablished and
unpaid. Nothing calls for mitigation. -/
def witness : Situation :=
  { responsiblePerson := true, aimUnlawfulGainForLegalPerson := true, withholdsPublicRevenue := true, aimAvoidTax := true
    republicTaxOrContribution := true, falseOrMissingData := true, shortfall := 20000, mitigated := false }

/-- Only čl. 248: the tax is declared truly and withheld. -/
def declaredButWithheld : Situation := { witness with falseOrMissingData := false, shortfall := 0 }

/-- Only čl. 264: a natural person hides their own income. -/
def privateTaxpayer : Situation := { witness with responsiblePerson := false, aimUnlawfulGainForLegalPerson := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled abuse evasion ∧ ¬ Settled evasion abuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := declaredButWithheld)
      (by simp [abuse, declaredButWithheld, witness]) (by simp [evasion, declaredButWithheld, witness]))
    (not_moreSpecific_of (t := privateTaxpayer)
      (by simp [evasion, privateTaxpayer, witness]) (by simp [abuse, privateTaxpayer, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both articles cover the witness. If the gain is not considerable, čl. 248 st. 1 allows eight months, below the floor of čl. 264 st. 1. If
the court calls it considerable, čl. 248 st. 2 allows seven years, above its ceiling. So the bands part whatever the court finds. -/
theorem conflict : GenuineConflict abuse evasion := by
  have ha : abuse.applies witness := ⟨by simp [abuse, witness], by simp [abuse, mitigation, witness]⟩
  have he : evasion.applies witness := ⟨by simp [evasion, witness], by simp [evasion, mitigation, witness]⟩
  refine ⟨witness, ⟨ha, he, ?_⟩, unsettled⟩
  by_cases h : large.Holds witness
  · exact ⟨⟨some 84, true⟩, ⟨rfl, fun n => absurd h n, fun _ => ⟨84, rfl, by decide, by decide⟩⟩, by simp [EvasionBand, Prison]⟩
  · exact ⟨⟨some 8, true⟩, ⟨rfl, fun _ => ⟨8, rfl, by decide, by decide⟩, fun y => absurd y h⟩, by simp [EvasionBand, Prison]⟩

/-- Control: were the act two offences (čl. 56 st. 1), a sentence would be fixed for each in its own band and nothing would collide.
Here the person, the act, the tax debt and the harmed public revenue are the same, so it is read as one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Sentence, AbuseBand witness a ∧ EvasionBand b :=
  ⟨⟨some 24, true⟩, ⟨some 24, true⟩,
    ⟨rfl, fun _ => ⟨24, rfl, by decide, by decide⟩, fun _ => ⟨24, rfl, by decide, by decide⟩⟩, by simp [EvasionBand, Prison]⟩

end BihLaw.Findings.Bih3537CrossCheck
