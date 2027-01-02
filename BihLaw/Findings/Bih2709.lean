import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2709: act on internal organisation and job systematisation of a federal institution of social protection: adopted without prior consent (law 64/22 čl. 5 st. 5) vs only with the ministry's prior consent (rulebook 96/23 čl. 59 st. 5)

Formalized in MH-3078.

Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine (Službene novine Federacije BiH 64/22):
* čl. 5 st. 1 to 3: the basic general act is the rules ('pravila'), for which the Government's prior consent is obtained; the institution 'ima i druge opšte akte'.
* čl. 5 st. 5: 'Druge opšte akte iz stava (2) ovoga člana federalna ustanova socijalne zaštite dužna je, bez obaveze pribavljanja prethodne
  saglasnosti, dostaviti na upoznavanje nadležnim federalnim ministarstvima u skladu s odredbama ovoga zakona.'
* čl. 44 st. 1 tač. b: the board 'donosi druge opšte akte'; čl. 60 st. 2 tač. b: the director proposes to it 'unutrašnju organizaciju i
  sistematizaciju, osnove planova rada i razvoja i druge opšte akte'. So the systematisation is one of the other general acts.

Pravilnik o minimalnim standardima … (Službene novine Federacije BiH 96/23), made under čl. 6 st. 5 of the law:
* čl. 59 st. 5: 'Prije njihovog donošenja, na akte o unutrašnjoj organizaciji i sistematizaciji poslova i radnih zadataka iz stava (4) ovoga člana
  pribavlja se prethodna saglasnost Federalnog ministarstva.'

**Modelling choices.** The law's 'bez obaveze pribavljanja prethodne saglasnosti' is a permission: the board may adopt such an act without having
asked, if it sends it to the ministries. It names no paragraph that it lifts; it frees from any duty of prior consent. An institution that asks all
the same breaks neither text, so the clash is between the freedom and the duty (`asking_honours_both`). If the words only said that čl. 5 itself
asks for no consent, nothing would collide (`no_conflict_if_only_silent`); but then they would add nothing to st. 3, which names the rules alone.
-/

namespace BihLaw.Findings.Bih2709

open BihLaw

/-- The general acts of a federal institution of social protection. -/
inductive GeneralAct where
  /-- 'pravila', the basic general act (čl. 5 st. 1). -/
  | rules
  /-- The act on internal organisation and job systematisation. -/
  | systematisation
  /-- Any other general act (house rules, video surveillance, …). -/
  | other
  deriving DecidableEq, Repr

/-- How the board adopts the act. -/
structure Adoption where
  /-- The federal ministry's prior consent was obtained. -/
  ministryConsent : Bool
  /-- The act is sent to the competent federal ministries for information. -/
  sentToMinistries : Bool
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 64/22", article }

/-- Law čl. 5 st. 5 with st. 2, čl. 44 st. 1 tač. b and čl. 60 st. 2 tač. b (quoted above). Conditions encoded: a general act other than the rules.
Allowed: to adopt it with or without prior consent, if it is sent to the ministries. -/
def withoutConsent : Norm GeneralAct Adoption :=
  { source := lawSource "čl. 5 st. 5"
    enacted := 20220820
    scope := fun a => a ≠ .rules
    deontic := .permission fun _ c => c.sentToMinistries = true }

/-- Rulebook čl. 59 st. 5 (quoted above). Conditions encoded: the act on internal organisation and systematisation. Compliant: the ministry's consent
was obtained before the adoption. -/
def priorConsent : Norm GeneralAct Adoption :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 96/23", article := "čl. 59 st. 5" }
    enacted := 20231214
    scope := fun a => a = .systematisation
    deontic := .duty fun _ c => c.ministryConsent = true }

/-- The witness in words: the board of a federal institution adopts a new act on systematisation without asking anybody and sends it to the ministries. The
act is a general act other than the rules, so the law allows this; it is an act on systematisation, so the rulebook forbids adopting it without the
ministry's consent. The bylaw is later and narrower, but below the law, so no rule reconciles the two. -/
theorem conflict : GenuineConflict withoutConsent priorConsent :=
  ⟨.systematisation,
    ⟨Norm.applies_of_no_exceptions rfl (fun h => GeneralAct.noConfusion h), Norm.applies_of_no_exceptions rfl rfl,
      ⟨false, true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails withoutConsent priorConsent .systematisation :=
  (superior_beats_posterior (a := withoutConsent) (b := priorConsent) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (fun h => GeneralAct.noConfusion h)) (Norm.applies_of_no_exceptions rfl rfl)).2

/-! ## Controls -/

/-- An institution that asks for the consent and sends the act acts within both texts. -/
theorem asking_honours_both : ∃ c : Adoption, c.sentToMinistries = true ∧ c.ministryConsent = true := ⟨⟨true, true⟩, rfl, rfl⟩

/-- The reading not taken: čl. 5 st. 5 only orders the act to be sent, and is silent on consent asked for elsewhere. -/
def onlySend : Norm GeneralAct Adoption := { withoutConsent with deontic := .duty fun _ c => c.sentToMinistries = true }

theorem no_conflict_if_only_silent : ¬ GenuineConflict onlySend priorConsent :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- For the other general acts the rulebook asks for no consent. -/
theorem no_collision_other (a : GeneralAct) (h : a ≠ .systematisation) : ¬ Collide withoutConsent priorConsent a :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih2709
