import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0591: misuse of a medical device that is also unusual use and led to a death: to be reported by the manufacturer under the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva čl. 12 st. 1, not to be reported under its čl. 13

Formalized in MH-678; the lead is the finite-case search `BihLaw.Discovery.PnpMsPrijava` (schedule
`pnp-ms-prijava`). Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa
medicinskih sredstava) (Službeni glasnik BiH 58/12; no amending act found; in force from 7. 8. 2012, čl. 37), one act
of one date.

čl. 4 tač. 2: "Neželjena pojava vezana uz medicinsko sredstvo je svako nepravilno djelovanje (gubitak vrijednosti
svojstava, izostanak ili smanjenje efikasnosti medicinskog sredstva u medicinskom ili tehničkom smislu ili drugo
neželjeno djelovanje medicinskog sredstva), kao i svaka netačnost u označavanju ili uputstvu za upotrebu koja bi mogla
prouzrokovati ili je već prouzrokovala smrt, ozbiljno pogoršanje zdravstvenog stanja bolesnika, korisnika ili trećih
osoba." Tač. 3: "Neuobičajena upotreba je upotreba medicinskog sredstva od strane onog ko rukuje sa medicinskim
sredstvom ili korisnika, a koje nije u skladu sa namjenom medicinskog sredstva." Tač. 15: "Pogrešno korištenje
medicinskog sredstva je postupak ili nedostatak postupka koji dovodi do rezultata drugačijeg od predviđenog od strane
proizvođača, ili rezultata koji je rukovatelj očekivao od medicinskog sredstva."
čl. 12 st. 1: "Proizvođač treba prijaviti Agenciji pogrešno korištenje medicinskog sredstva koje je dovelo do smrti ili
do ozbiljnog pogoršanja zdravstvenog stanja ili do ozbiljne prijetnje javnom zdravlju." St. 3: "Pogrešno korištenje
medicinskih sredstava koje nije dovelo do smrti ili do ozbiljnog pogoršanja zdravstvenog stanja, niti do ozbiljne
prijetnje javnom zdravlju, nije potrebno prijavljivati. …"
čl. 13: "Neželjene pojave proizašle iz neuobičajene upotrebe medicinskog sredstva nije potrebno prijavljivati
Agenciji."
čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su: …" (items a–f).

Modelling choices.
* Situation: an event with a medical device that its manufacturer learns of. Both rules stand in Chapter II ('ULOGA
  PROIZVOĐAČA U SISTEMU MATERIOVIGILANSE') and čl. 12 st. 1 names the manufacturer, so the addressee is fixed in the
  situation type, for both norms alike. Fields: the event is an adverse event of the device (čl. 4 tač. 2); it arose
  from unusual use (tač. 3); it is a misuse (tač. 15); the misuse led to death, serious deterioration of health or a
  serious threat to public health (čl. 12 st. 1); it is of a kind čl. 10 st. 1 lists. Conduct: whether it is reported.
* The definitions are applied as written: a use outside the device's purpose that led to a result other than the one
  the manufacturer intended is both unusual use (tač. 3) and misuse (tač. 15). The EU guidance (MEDDEV 2.12-1, not
  BiH law, not in `corpus/`) separates reportable use error from non-reportable abnormal use; the rulebook does not.
* čl. 10 st. 1 is written as an exception to čl. 12 st. 1, to stay on the safe side (it is a release of its own, and
  the witness is none of its cases). čl. 12 st. 3 releases only misuse that was not serious: it does not reach the
  witness and is part of no condition here.
* Priority: one act, rank and legal order; neither rule's conditions lie inside the other's (a serious misuse within
  the device's purpose is under čl. 12 st. 1 only; an adverse event from unusual use that could have caused, but did
  not cause, serious harm is under čl. 13 only); no clause orders them: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0591

open BihLaw

/-- An event with a medical device that its manufacturer learns of. -/
structure Event where
  /-- An adverse event of the device (čl. 4 tač. 2). -/
  adverseEvent : Bool
  /-- It arose from unusual use: use not in accordance with the device's purpose (čl. 4 tač. 3, čl. 13). -/
  unusualUse : Bool
  /-- It is a misuse: an act or omission leading to a result other than the manufacturer intended or the operator
  expected (čl. 4 tač. 15, čl. 12). -/
  misuse : Bool
  /-- The misuse led to death, serious deterioration of health or a serious threat to public health (čl. 12 st. 1). -/
  seriousOutcome : Bool
  /-- The event is of a kind čl. 10 st. 1 lists (tač. a–f). -/
  cl10Kind : Bool
  deriving Repr

/-- Whether the manufacturer reports the event to the Agency. -/
structure Conduct where
  reported : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava)",
    gazette := "Službeni glasnik BiH 58/12", article }

/-- čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su: …". Safe side. -/
def cl10Release : Exception Event := { source := src "čl. 10 st. 1", holds := fun e => e.cl10Kind = true }

/-- čl. 12 st. 1 (quoted in the module header).

Conditions encoded: a misuse of the device (čl. 4 tač. 15) that led to death, serious deterioration of health or a
serious threat to public health; the addressee, the manufacturer, is fixed in the situation type. Exception (safe
side): the kinds of čl. 10 st. 1. Compliant: reported to the Agency. -/
def mustReportMisuse : Norm Event Conduct :=
  { source := src "čl. 12 st. 1"
    scope := fun e => e.misuse = true ∧ e.seriousOutcome = true
    exceptions := [cl10Release]
    deontic := .duty fun _ c => c.reported = true }

/-- čl. 13 (quoted in the module header).

Conditions encoded: an adverse event (čl. 4 tač. 2) that arose from unusual use (čl. 4 tač. 3). Allowed: not
reporting. -/
def unusualUseRelease : Norm Event Conduct :=
  { source := src "čl. 13"
    scope := fun e => e.adverseEvent = true ∧ e.unusualUse = true
    deontic := .permission fun _ c => c.reported = false }

/-- Witness: in a hospital an operator uses on a newborn a ventilator intended and labelled for adults only; the
setting gives a volume the newborn cannot take, and the newborn dies; the manufacturer learns of it. The use is not in
accordance with the device's purpose (unusual use), it led to a result other than the manufacturer intended (misuse),
the device's action caused the death (an adverse event, "drugo neželjeno djelovanje medicinskog sredstva" that caused
death), and none of the kinds of čl. 10 st. 1 applies (no defect detectable before use, not the patient's condition,
not expiry, no protective design that prevented harm, not an expected effect stated in the labelling, no quantified
negligible risk). -/
def witness : Event :=
  { adverseEvent := true, unusualUse := true, misuse := true, seriousOutcome := true, cl10Kind := false }

theorem duty_applies : mustReportMisuse.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro x hx
  simp only [mustReportMisuse, List.mem_cons, List.not_mem_nil, or_false] at hx
  subst hx
  exact fun h => Bool.noConfusion h

theorem release_applies : unusualUseRelease.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem collide : Collide unusualUseRelease mustReportMisuse witness :=
  ⟨release_applies, duty_applies, ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- A serious misuse within the device's purpose (a wrong setting on an adult): under čl. 12 st. 1 only. -/
def misuseWithinPurpose : Event := { witness with unusualUse := false }

/-- An adverse event from unusual use that could have caused serious harm but did not: under čl. 13 only. -/
def unusualNotSerious : Event := { witness with seriousOutcome := false }

theorem not_moreSpecific_release : ¬ MoreSpecific unusualUseRelease mustReportMisuse :=
  not_moreSpecific_of (t := unusualNotSerious) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2)

theorem not_moreSpecific_duty : ¬ MoreSpecific mustReportMisuse unusualUseRelease :=
  not_moreSpecific_of (t := misuseWithinPurpose) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2)

/-- The witness in words: an adult ventilator used on a newborn kills the child; the manufacturer learns of it. The use
is outside the device's purpose (unusual use, čl. 4 tač. 3) and an act leading to a result the manufacturer did not
intend (misuse, tač. 15). čl. 12 st. 1 requires the manufacturer to report a misuse that led to a death; čl. 13 says
adverse events arising from unusual use need not be reported. One act requires the report and releases from it.
Neither rule's conditions lie inside the other's, both are of one act (no *lex posterior*) and no clause orders them:
no reconciling rule decides. -/
theorem conflict : GenuineConflict unusualUseRelease mustReportMisuse :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_moreSpecific_release not_moreSpecific_duty
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a misuse that caused no serious outcome is not under čl. 12 st. 1 (st. 3 releases it); nothing collides. -/
theorem no_collision_not_serious (e : Event) (h : e.seriousOutcome = false) :
    ¬ Collide unusualUseRelease mustReportMisuse e := by
  intro ⟨_, ⟨⟨_, hs⟩, _⟩, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

/-- Control: use within the device's purpose is no unusual use; čl. 13 does not govern. -/
theorem no_collision_within_purpose (e : Event) (h : e.unusualUse = false) :
    ¬ Collide unusualUseRelease mustReportMisuse e := by
  intro ⟨⟨⟨_, hu⟩, _⟩, _, _⟩
  rw [h] at hu
  exact Bool.noConfusion hu

end BihLaw.Findings.Bih0591
