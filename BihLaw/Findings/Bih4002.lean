import BihLaw.Findings.Bih3999

/-!
# BIH-4002: a weapon owner in Hercegovačko-neretvanski kanton convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu čl. 10 st. 2 tač. c, čl. 21 st. 3, čl. 10 st. 1, čl. 46 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3529, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu, Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20.
* čl. 10 st. 1: 'Nadležni organ izdaje fizičkom licu odobrenje za nabavku oružja ukoliko ispunjava opšte i posebne uslove.' St. 2 tač. c: 'nije osuđivano za
  krivično djelo ili da se protiv lica ne vodi krivični postupak, izuzev za krivična djela bezbjednosti javnog saobraćaja'.
* čl. 21 st. 3: 'Odobrenje za nabavku oružja oduzet će se ako nakon izdavanja odobrenja stranka prestane ispunjavati jedan od uslova za izdavanje odobrenja
  utvrđenim članom 10. Zakona.'
* čl. 46 st. 1: 'Oružje, municija i isprave o oružju oduzimaju se od fizičkog lica ako prestane ispunjavati uslove iz člana 10. stava (2) tački b), c), …'.
* čl. 2 st. 3: the law does not cover members of bodies 'koji nabavljaju i nose oružje i municiju u skladu sa propisima'.

Every traffic offence is left out. 'Ili' is read as asking for both conditions, as there; čl. 11 st. 4 has each of the two proved. The act has no article that
orders a refusal: it follows from 'ukoliko ispunjava' in čl. 10 st. 1. The commission of čl. 10 st. 5 weighs whether an application is justified, not the
conviction.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4002

open BihLaw Bih1792 Bih3999

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article }

/-- čl. 46 st. 1 with čl. 10 st. 2 tač. c. Conditions: the owner has the papers; convicted since, not of a traffic offence. -/
def papersTaken : Norm Person Measure := loss (hnk "čl. 46 st. 1") (hnk "čl. 2 st. 3") .weaponPapers (NotMet AnyTraffic)

/-- čl. 21 st. 3 with čl. 10 st. 2 tač. c. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (hnk "čl. 21 st. 3") (hnk "čl. 2 st. 3") .approval (NotMet AnyTraffic)

/-- čl. 10 st. 1 with čl. 10 st. 2 tač. c. Conditions: an application; convicted, as above. -/
def applicationRefused : Norm Person Decision := refusal (hnk "čl. 10 st. 1") (hnk "čl. 2 st. 3") (NotMet AnyTraffic)

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; no proceedings run
and nothing else speaks against them. čl. 46 st. 1 orders the police to take the papers because čl. 10 st. 2 tač. c is no longer met; KZ čl. 117 st. 2 with
čl. 118 st. 1 tač. c lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Hercegovačko-neretvanski" rfl (by simp [AnyTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Hercegovačko-neretvanski" rfl (by simp [AnyTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Hercegovačko-neretvanski" rfl (by simp [AnyTraffic]) .approval .fine trivial (by decide)

/-- A person who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Hercegovačko-neretvanski" rfl (by simp [AnyTraffic]) (fun _ h => nomatch h)

/-- A person who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Hercegovačko-neretvanski" rfl (by simp [AnyTraffic]) (fun _ h => nomatch h)

end BihLaw.Findings.Bih4002
