import BihLaw.Defeasible

/-!
# BIH-0591, cross-check (MH-681)

Second, blind formalization of BIH-0591: within the Pravilnik o praćenju neželjenih pojava vezanih za
medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava) (Službeni glasnik BiH 58/12),
a misuse of a medical device that is also unusual use and led to a death must be reported by the
manufacturer (čl. 12 st. 1) and need not be reported (čl. 13). Written from the claim and the articles in
`corpus/` only, before opening the first module or the finding's explanation.

## The text (58/12; no amendment, not consolidated)

* čl. 4 tač. 2: "Neželjena pojava vezana uz medicinsko sredstvo je svako nepravilno djelovanje (gubitak
  vrijednosti svojstava, izostanak ili smanjenje efikasnosti medicinskog sredstva u medicinskom ili
  tehničkom smislu ili drugo neželjeno djelovanje medicinskog sredstva), kao i svaka netačnost u
  označavanju ili uputstvu za upotrebu koja bi mogla prouzrokovati ili je već prouzrokovala smrt, ozbiljno
  pogoršanje zdravstvenog stanja bolesnika, korisnika ili trećih osoba."
* čl. 4 tač. 3: "Neuobičajena upotreba je upotreba medicinskog sredstva od strane onog ko rukuje sa
  medicinskim sredstvom ili korisnika, a koje nije u skladu sa namjenom medicinskog sredstva."
* čl. 4 tač. 12: "Ozbiljna prijetnja javnom zdravlju je svaki događaj koji dovodi do neposrednog rizika od
  smrti, ozbiljnog pogoršanja zdravstvenog stanja, ili ozbiljne bolesti koja zahtijeva hitnu korektivnu
  radnju."
* čl. 4 tač. 15: "Pogrešno korištenje medicinskog sredstva je postupak ili nedostatak postupka koji dovodi
  do rezultata drugačijeg od predviđenog od strane proizvođača, ili rezultata koji je rukovatelj očekivao
  od medicinskog sredstva."
* čl. 12 st. 1: "Proizvođač treba prijaviti Agenciji pogrešno korištenje medicinskog sredstva koje je
  dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje javnom
  zdravlju." (st. 2 adds trend and corrective-action cases; st. 3 frees misuse without those outcomes.)
* čl. 13: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog sredstva nije potrebno
  prijavljivati Agenciji."

"treba prijaviti" is read as a duty: the rulebook uses "treba" for its obligations (čl. 10 st. 1 tač. f
"potrebno ju je prijaviti", čl. 12 st. 3 "Odluka o neprijavljivanju mora biti opravdana") and st. 3 frees
from reporting only the misuse st. 1 does not reach. čl. 13 is a permission not to report.

**The overlap.** The two definitions are written independently: unusual use is use contrary to the
device's intended purpose (tač. 3); misuse is any act or omission leading to a result other than the one
the manufacturer intended or the handler expected (tač. 15). A use contrary to the intended purpose that
leads to an unintended result is both. Nothing in the rulebook makes them exclusive (no 'osim', no
definition of one by the absence of the other), so an event can be at once a misuse that led to a death
(čl. 12 st. 1) and an adverse event arising from unusual use (čl. 13).

**Conditions, as encoded.**

* čl. 12 st. 1: the manufacturer; a misuse (tač. 15) of a medical device; that led to death, a serious
  deterioration of health or a serious threat to public health. Compliant: the report.
* čl. 13: an adverse event (tač. 2: an undesired action of the device or an inaccuracy in labelling or
  instructions, with the potential for death or serious deterioration); arising from ("proizašle iz") an
  unusual use (tač. 3). Addressee: the manufacturer, as for čl. 12 (both sit in part II, "ULOGA
  PROIZVOĐAČA"), so that the addressee does not make either rule look special. Allowed: not reporting.
* Both on or after the rulebook's entry into force (čl. 37: 7. 8. 2012).

**Doubt.** A reader could take the two definitions as meant to divide uses into kinds (unusual use as use
outside the purpose, misuse as error within it), which would remove the overlap; the rulebook does not say
so, and the reading would need words it does not have.

## Priority

Two provisions of one act, rank and legal order, neither saying it yields or overrides. Their conditions
cross: a misuse within the intended purpose that led to a death falls under čl. 12 st. 1 and not čl. 13;
an adverse event from unusual use that only could have caused serious harm falls under čl. 13 and not
čl. 12 st. 1. Neither is the special rule, posterior does not order provisions of one act: the conflict is
genuine (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0591CrossCheck

open BihLaw

/-- An event in the use of a medical device, as known to its manufacturer. -/
structure Situation where
  /-- the date, `YYYYMMDD` -/
  date : Nat
  /-- the product is a medical device -/
  medicalDevice : Bool
  /-- the addressee is the device's manufacturer -/
  manufacturer : Bool
  /-- tač. 3: the handler or user used the device not in accordance with its intended purpose -/
  useAgainstPurpose : Bool
  /-- tač. 15: an act or omission led to a result other than the one the manufacturer intended or the
  handler expected -/
  resultOtherThanIntended : Bool
  /-- tač. 2: an undesired action of the device (malfunction, loss or lack of efficacy, other undesired
  action) -/
  undesiredAction : Bool
  /-- tač. 2: an inaccuracy in the labelling or instructions for use -/
  labellingInaccuracy : Bool
  /-- tač. 2: it could cause or caused death or a serious deterioration of health -/
  seriousPotential : Bool
  /-- the event arose from the use described (čl. 13 "proizašle iz") -/
  arisesFromThatUse : Bool
  /-- outcome: death -/
  death : Bool
  /-- outcome: serious deterioration of health -/
  seriousDeterioration : Bool
  /-- outcome: serious threat to public health (tač. 12) -/
  seriousThreat : Bool

/-- What is done: the event is reported to the Agency or not. -/
structure Conduct where
  reports : Bool

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava)",
    gazette := "Službeni glasnik BiH 58/12", article }

/-- čl. 12 st. 1 with čl. 4 tač. 15: "Proizvođač treba prijaviti Agenciji pogrešno korištenje medicinskog
sredstva koje je dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje
javnom zdravlju." Conditions: the manufacturer, a misuse of a medical device, that led to death, serious
deterioration or a serious threat to public health, on or after 7. 8. 2012. Compliant: the report. -/
def misuseDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 12 st. 1 (with čl. 4 tač. 15)"
    enacted := 20120807
    scope := fun s => 20120807 ≤ s.date ∧ s.medicalDevice = true ∧ s.manufacturer = true ∧
      s.resultOtherThanIntended = true ∧
      (s.death = true ∨ s.seriousDeterioration = true ∨ s.seriousThreat = true)
    deontic := .duty fun _ c => c.reports = true }

/-- čl. 13 with čl. 4 tač. 2 and 3: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog
sredstva nije potrebno prijavljivati Agenciji." Conditions: an adverse event of tač. 2 (undesired action
or labelling inaccuracy, with the potential for death or serious deterioration), arising from a use
against the intended purpose, the manufacturer, on or after 7. 8. 2012. Allowed: not reporting. -/
def unusualUseExemption : Norm Situation Conduct :=
  { source := pravilnik "čl. 13 (with čl. 4 tač. 2, tač. 3)"
    enacted := 20120807
    scope := fun s => 20120807 ≤ s.date ∧ s.medicalDevice = true ∧ s.manufacturer = true ∧
      (s.undesiredAction = true ∨ s.labellingInaccuracy = true) ∧ s.seriousPotential = true ∧
      s.useAgainstPurpose = true ∧ s.arisesFromThatUse = true
    deontic := .permission fun _ c => c.reports = false }

/-- The witness: on 1. 6. 2015 a nurse uses an infusion pump for a purpose its manufacturer did not
intend; the pump, so used, delivers a dose other than the one set (an undesired action), and the patient
dies. The use is unusual use (against the intended purpose, tač. 3) and misuse (an act leading to a result
other than the manufacturer intended, tač. 15); the death is an adverse event (tač. 2) arising from the
unusual use. čl. 12 st. 1 obliges the manufacturer to report the misuse that led to the death; čl. 13
frees it from reporting the adverse event. -/
def witness : Situation :=
  { date := 20150601, medicalDevice := true, manufacturer := true, useAgainstPurpose := true,
    resultOtherThanIntended := true, undesiredAction := true, labellingInaccuracy := false,
    seriousPotential := true, arisesFromThatUse := true, death := true,
    seriousDeterioration := false, seriousThreat := false }

theorem collide : Collide unusualUseExemption misuseDuty witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨false⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, rfl, Or.inl rfl, rfl, rfl, rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl, rfl, Or.inl rfl⟩
  · intro e he; cases he
  · simp [misuseDuty]

/-- A misuse within the intended purpose (a use error) that led to a death: čl. 12 st. 1, not čl. 13. -/
def useErrorDeath : Situation := { witness with useAgainstPurpose := false }

/-- An adverse event from unusual use that could have caused, but did not cause, serious harm, with no
unintended result: čl. 13, not čl. 12 st. 1. -/
def unusualUseNearMiss : Situation :=
  { witness with resultOtherThanIntended := false, death := false }

theorem conflict : GenuineConflict unusualUseExemption misuseDuty :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unusualUseNearMiss) ⟨by decide, rfl, rfl, Or.inl rfl, rfl, rfl, rfl⟩
        (by simp [misuseDuty, unusualUseNearMiss, witness]))
      (not_moreSpecific_of (t := useErrorDeath) ⟨by decide, rfl, rfl, rfl, Or.inl rfl⟩
        (by simp [unusualUseExemption, useErrorDeath, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0591CrossCheck
