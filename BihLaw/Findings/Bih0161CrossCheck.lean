import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0161, cross-check (MH-446)

Second formalization, written without reading `BihLaw.Findings.Bih0161` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-zdravstvenom-osiguranju/` and
`corpus/fbih/pravilnik-o-nacinu-ostvarivanja-prava-iz-obaveznog-zdravstvenog-osiguranja/`.

**The law.** Zakon o zdravstvenom osiguranju (Službene novine Federacije BiH 30/97, 7/02, 70/08,
48/11, 36/18, 61/22; no official consolidated text; čl. 42, 43, 45 and 61 as 30/97 enacted them, no
amending act changes them; paragraphs unnumbered, cited by position):

* čl. 42 st. 1: insured persons "iz člana 19. tač. 1. do 7. i tač. 16. i 17." have the right to wage
  compensation during temporary incapacity, "ako su: 1. privremeno spriječeni za rad zbog bolesti ili
  povrede …" (and t. 2–5); st. 2: only "za dane za koje bi mu pripadala plata ili naknada plaće u smislu
  propisa o radnim odnosima".
* čl. 43 st. 1: "Naknada plaće u slučajevima iz člana 42. ovog zakona pripada osiguraniku od prvog dana
  privremene spriječenosti za rad i dok ta spriječenost traje."
* čl. 45 st. 1: "Osiguranik nema pravo na naknadu plaće ako: - svjesno prouzrokuje privremenu
  nesposobnost za rad, - namjerno sprječava ozdravljenje, odnosno osposobljavanje, - prima plaću ili
  obavlja drugu djelatnost, - se bez opravdanog razloga ne odazove na poziv za ljekarski pregled
  izabranog doktora medicine primarne zdravstvene zaštite, - … ne pridržava uputa za liječenje, odnosno
  bez dozvole izabranog doktora medicine otputuje iz mjesta prebivališta, - se u roku od tri dana nakon
  početka bolesti ne javi izabranom dokroru medicine …"; st. 2: no compensation "od momenta kada su
  nastupile okolnosti iz stava 1. ovog člana, pa sve dok one traju".
* čl. 61 st. 1: "Kad se utvrdi da postoje činjenice iz člana 45. stav 1. ovog zakona, kantonalni zavod
  osiguranja odnosno pravno ili fizičko lice koje vrši isplatu naknade plaće …, obustavlja isplatu te
  naknade."
* čl. 35 st. 4: the minister of health adopts the "Pravilnik o načinu ostvarivanja prava iz obaveznog
  zdravstvenog osiguranja" (the manner of exercising rights; no power to add grounds to čl. 45).

**The bylaw.** Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (Službene
novine Federacije BiH 31/02, 20/19; 20/19 only inserts čl. 38a):

* čl. 2 st. 1: it applies to all persons insured with the cantonal institutes.
* čl. 14 st. 1: "Osigurano lice je dužno da se javlja u zakazano vrijeme radi pregleda, kontrolnih
  pregleda odnosno liječenja u smislu odredaba ovog pravilnika i da se najkasnije u roku od 48 časova po
  obavljenom kontrolnom pregledu odnosno liječenju ili u zakazanom terminu javi izabranom doktoru
  medicine."
* čl. 14 st. 2: "Nepridržavanje obaveza iz stava 1. ovog člana, bez opravdanog razloga, smatra se
  namjernim spriječavanjem ozdravljenja odnosno osposobljavanja, u smislu člana 45. stav 1. alineja druga
  Zakona o zdravstvenom osiguranju."

**The collision.** An employee (čl. 19 t. 1) is temporarily unable to work because of illness and
receives wage compensation. After a control examination at a specialist, the employee reports to the
chosen doctor only on the fourth day (after 48 hours, no appointment fixed), without a justified reason,
through forgetfulness and with no intention of preventing recovery; no other ground of čl. 45 holds. The
law: compensation is due while the incapacity lasts, as no ground of čl. 45 st. 1 holds in fact (the
insured does not *intend* to prevent recovery), so the payer must pay. The bylaw deems the late report an
intentional prevention of recovery under čl. 45 st. 1 al. 2, so (with čl. 45 st. 2 and čl. 61 st. 1) the
payer must suspend payment. No conduct does both. A bylaw against its law, neither yielding: genuine
(`conflict`), on the determination that there was no justified reason; the law is applied
(`law_prevails`).

**Readings.**

* "namjerno sprječava ozdravljenje" (čl. 45 st. 1 al. 2) requires the insured's intention, a fact the
  payer establishes ("Kad se utvrdi da postoje činjenice", čl. 61 st. 1). The bylaw's "smatra se" is a
  fiction that replaces that fact by a late report without a justified reason; the law gives the
  minister no power to widen the grounds of čl. 45 (čl. 35 st. 4 delegates "način ostvarivanja prava").
  The witness's lack of intention is a fact of the case, not an open term.
* The law's own al. 4 ("bez opravdanog razloga ne odazove na poziv za ljekarski pregled izabranog doktora
  medicine") is not the same case: the witness was not called by the chosen doctor and missed no
  appointment; the bylaw's 48-hour report after an examination elsewhere has no counterpart in čl. 45.
* "bez opravdanog razloga" (Pravilnik čl. 14 st. 2) is an `OpenTerm`, decided by the controller of the
  payer on the chosen doctor's opinion (čl. 61 st. 2); the theorem takes its determination as a
  hypothesis. The same words in the law's al. 4 are a second `OpenTerm`; the witness is not a case of
  al. 4 whatever it is determined to be.
* The duty to pay is the payer's side of the right of čl. 43 st. 1 ("pripada osiguraniku"); the bylaw's
  side is the suspension of čl. 61 st. 1. The conduct is whether the payer pays compensation for the
  days after the late report.
* Both norms are encoded with the conditions of the right (čl. 42 st. 1–2, čl. 43) alike; the bylaw's
  scope (čl. 2) adds insurance with a cantonal institute.
* Both govern together since the bylaw entered into force in 2002 (31/02, eighth day after
  publication); not dated in Lean.
-/

namespace BihLaw.Findings.Bih0161CrossCheck

open BihLaw

/-- An insured person in temporary incapacity, on a day after a control examination or treatment. -/
structure Situation where
  /-- an insured of čl. 19 t. 1–7, 16 or 17 (čl. 42 st. 1) -/
  entitledCategory : Bool
  /-- insured with a cantonal institute (Pravilnik čl. 2 st. 1) -/
  insuredWithCantonalInstitute : Bool
  /-- temporarily unable to work in a case of čl. 42 st. 1 t. 1–5 -/
  incapacityCase : Bool
  /-- the incapacity still lasts (čl. 43 st. 2: not ended by the doctor, the commission or a final
  invalidity decision) -/
  incapacityLasts : Bool
  /-- a day for which a wage or compensation would be due under labour rules (čl. 42 st. 2) -/
  wageDay : Bool
  /-- the insured missed a scheduled time for an examination, control or treatment (Pravilnik čl. 14
  st. 1, first duty) -/
  missedScheduledAppointment : Bool
  /-- a control examination or treatment took place (Pravilnik čl. 14 st. 1, second duty) -/
  controlExamOrTreatmentDone : Bool
  /-- the insured reported to the chosen doctor within 48 hours after it, or at the fixed term -/
  reportedToChosenDoctorInTime : Bool
  /-- čl. 45 st. 1 al. 1: knowingly caused the incapacity -/
  knowinglyCausedIncapacity : Bool
  /-- čl. 45 st. 1 al. 2: intends to prevent recovery or rehabilitation (in fact) -/
  intendsToPreventRecovery : Bool
  /-- čl. 45 st. 1 al. 3: receives a wage or carries on another activity -/
  receivesWageOrOtherActivity : Bool
  /-- čl. 45 st. 1 al. 4: did not respond to a call of the chosen doctor for a medical examination -/
  ignoredChosenDoctorsCall : Bool
  /-- čl. 45 st. 1 al. 5: established not to follow treatment instructions, or left the place of
  residence without the chosen doctor's permission -/
  disregardsInstructionsOrTravelled : Bool
  /-- čl. 45 st. 1 al. 6: did not report the illness to the chosen doctor within three days -/
  lateFirstReport : Bool
  deriving Repr, DecidableEq

/-- What the payer (the cantonal institute, or the employer paying at its own cost) does. -/
structure Conduct where
  paysCompensation : Bool
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja",
    gazette := "Službene novine Federacije BiH 31/02, 20/19", article }

/-- "bez opravdanog razloga" in Pravilnik čl. 14 st. 2. -/
def noJustifiedReason : OpenTerm Situation :=
  { term := "bez opravdanog razloga",
    source := pravSrc "čl. 14 st. 2",
    decidedBy := "the controller of the cantonal institute or of the paying employer, on the opinion of the chosen doctor (ZZO čl. 61 st. 2), under review in the procedure of čl. 61 st. 4 and čl. 62",
    why := "the rulebook gives no criteria for a justified reason for missing the 48-hour report" }

/-- "bez opravdanog razloga" in ZZO čl. 45 st. 1 al. 4. -/
def noJustifiedReasonForMissedCall : OpenTerm Situation :=
  { term := "bez opravdanog razloga",
    source := zzoSrc "čl. 45 st. 1 al. 4",
    decidedBy := "the controller of the cantonal institute or of the paying employer, on the opinion of the chosen doctor (ZZO čl. 61 st. 2)",
    why := "the law gives no criteria for a justified reason for not responding to the call" }

/-- ZZO čl. 45 st. 1–2: the grounds on which the insured has no right to compensation, as facts. -/
def lawGrounds : Exception Situation :=
  { source := zzoSrc "čl. 45 st. 1; čl. 45 st. 2",
    holds := fun s => s.knowinglyCausedIncapacity = true ∨ s.intendsToPreventRecovery = true ∨
      s.receivesWageOrOtherActivity = true ∨
      (s.ignoredChosenDoctorsCall = true ∧ noJustifiedReasonForMissedCall.Holds s) ∨
      s.disregardsInstructionsOrTravelled = true ∨ s.lateFirstReport = true }

/-- ZZO čl. 43 st. 1 with čl. 42 st. 1–2. Conditions: an insured "iz člana 19. tač. 1. do 7. i tač. 16.
i 17.", temporarily unable to work in a case of čl. 42 st. 1, while "ta spriječenost traje", for days
for which a wage would be due. Exception: the grounds of čl. 45 st. 1. Duty: the compensation
"pripada osiguraniku", so the payer pays it. -/
def lawPayment : Norm Situation Conduct :=
  { source := zzoSrc "čl. 43 st. 1; čl. 42 st. 1; čl. 42 st. 2",
    scope := fun s => s.entitledCategory = true ∧ s.incapacityCase = true ∧
      s.incapacityLasts = true ∧ s.wageDay = true,
    exceptions := [lawGrounds],
    deontic := .duty fun _ c => c.paysCompensation = true }

/-- Pravilnik čl. 14 st. 1–2, with ZZO čl. 45 st. 1 al. 2, st. 2 and čl. 61 st. 1. Conditions: an
insured with a cantonal institute receiving compensation (the conditions of čl. 42–43 as above) who
did not keep the duties of st. 1 (missed a scheduled time, or did not report to the chosen doctor "u
roku od 48 časova po obavljenom kontrolnom pregledu odnosno liječenju ili u zakazanom terminu"), "bez
opravdanog razloga". Deemed "namjernim spriječavanjem ozdravljenja", so the payer "obustavlja isplatu". -/
def bylawSuspension : Norm Situation Conduct :=
  { source := pravSrc "čl. 14 st. 1; čl. 14 st. 2",
    scope := fun s => s.insuredWithCantonalInstitute = true ∧ s.entitledCategory = true ∧
      s.incapacityCase = true ∧ s.incapacityLasts = true ∧ s.wageDay = true ∧
      (s.missedScheduledAppointment = true ∨
        (s.controlExamOrTreatmentDone = true ∧ s.reportedToChosenDoctorInTime = false)) ∧
      noJustifiedReason.Holds s,
    deontic := .duty fun _ c => c.paysCompensation = false }

/-- The witness: an employee insured with a cantonal institute, ill and still unable to work, on a
working day, who after a control examination reported to the chosen doctor after 48 hours, without
intending to prevent recovery and with no other ground of čl. 45. -/
def witness : Situation :=
  { entitledCategory := true, insuredWithCantonalInstitute := true, incapacityCase := true,
    incapacityLasts := true, wageDay := true, missedScheduledAppointment := false,
    controlExamOrTreatmentDone := true, reportedToChosenDoctorInTime := false,
    knowinglyCausedIncapacity := false, intendsToPreventRecovery := false,
    receivesWageOrOtherActivity := false, ignoredChosenDoctorsCall := false,
    disregardsInstructionsOrTravelled := false, lateFirstReport := false }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled bylawSuspension lawPayment ∧ ¬ Settled lawPayment bylawSuspension :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law governs the witness: no ground of čl. 45 st. 1 holds. -/
theorem law_applies : lawPayment.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawPayment, List.mem_singleton] at he
  subst he
  intro h
  rcases h with h | h | h | ⟨h, _⟩ | h | h <;> cases h

theorem collide (hd : Determined [noJustifiedReason] witness) :
    Collide bylawSuspension lawPayment witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, rfl, rfl, rfl, Or.inr ⟨rfl, rfl⟩, hd noJustifiedReason (List.mem_singleton.2 rfl)⟩,
    law_applies,
    fun c ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; cases h2⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails (hd : Determined [noJustifiedReason] witness) :
    Prevails lawPayment bylawSuspension witness :=
  (superior_beats_posterior (a := lawPayment) (b := bylawSuspension) rfl (by decide)
    (fun h => h) (fun h => h) (collide hd).2.1 (collide hd).1).2

/-- An employee, ill and receiving wage compensation, reports to the chosen doctor only on the fourth
day after a control examination, without a justified reason (as determined) but without intending to
prevent recovery. ZZO čl. 43 st. 1 keeps the compensation due, as no ground of čl. 45 st. 1 holds;
Pravilnik čl. 14 st. 2 deems the late report an intentional prevention of recovery, so the payer must
suspend payment (čl. 61 st. 1). Paying and suspending cannot both be done. -/
theorem conflict (hd : Determined [noJustifiedReason] witness) :
    GenuineConflict bylawSuspension lawPayment :=
  ⟨witness, collide hd, unsettled⟩

/-- Control: an insured who in fact intends to prevent recovery falls under the law's own ground, so
the law does not govern and there is no collision. -/
theorem no_collision_if_intent (s : Situation) (h : s.intendsToPreventRecovery = true) :
    ¬ Collide bylawSuspension lawPayment s :=
  not_collide_of_defeated_right ⟨lawGrounds, List.mem_singleton.2 rfl, Or.inr (Or.inl h)⟩

/-- Control: an insured who reported in time and kept the appointments is outside the bylaw. -/
theorem no_collision_if_in_time (s : Situation) (h1 : s.missedScheduledAppointment = false)
    (h2 : s.reportedToChosenDoctorInTime = true) : ¬ Collide bylawSuspension lawPayment s := by
  intro hc
  rcases hc.1.1.2.2.2.2.2.1 with h | ⟨_, h⟩
  · rw [h1] at h; cases h
  · rw [h2] at h; cases h

end BihLaw.Findings.Bih0161CrossCheck
