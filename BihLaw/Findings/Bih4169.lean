import BihLaw.Defeasible

/-!
# BIH-4169: who lays down the definitions, nomenclatures and classifications for health reports

Formalized in MH-3668.

* FBiH Zakon o evidencijama u oblasti zdravstva (37/12) čl. 5: 'pri vođenju evidencije primjenjuju se jedinstveni metodološki principi, statistički standardi (definicije, klasifikacije, nomenklature) i standardni postupci … koje propisuje Federalno
  ministarstvo zdravstva …, na prijedlog Zavoda za javno zdravstvo Federacije Bosne i Hercegovine … za evidencije iz oblasti zdravstvene zaštite'.
* Pravilnik o obliku, sadržaju i načinu vođenja individualnih izvještajnih obrazaca … (61/18, 72/22) čl. 7 st. 1: 'Pri vođenju individualnih izvještajnih obrazaca i drugih pomoćnih obrazaca za obradu evidencija primjenjuju se jedinstvene definicije,
  nomenklature, klasifikacije i drugi elementi statističke metodologije, a koje utvrđuje i objavljuje Federalni zavod, uz prethodno pribavljenu saglasnost federalnog ministra zdravstva.' Čl. 11 tač. 2 has the Institute lay them down in a 'metodološko uputstvo' within three months.

**Does the minister's consent count as the Ministry prescribing them? The reading adopted is no.** Čl. 5 keeps two roles apart, one who proposes and one who 'propisuje'; the rulebook gives the second to the proposer. A ministry prescribes by a rulebook, instruction or
order (Zakon o organizaciji organa uprave 35/05 čl. 66 st. 2), issued by its head (čl. 67 st. 3) and published in the official gazette (čl. 68 st. 6); a consent is none of these, and powers to make such acts come only from a law (čl. 67 st. 1). Where the records law returns to the
matter it again asks for a 'propis ministra' (čl. 57 st. 3: 'nomenklature', 'definicije podataka'). An inference; if the consent is enough, nothing collides (`no_collision_if_consent_prescribes`).

**One act or two.** The pair is compared by the act from which the standards in use take their force: under čl. 5 a regulation of the Ministry, under čl. 7 an act of the Institute. If both acts may stand side by side, the Ministry prescribing the same set that the Institute has laid down and
published, both rules are honoured (`no_collision_if_two_acts`). No words of the rulebook provide for the Ministry's act, and none forbid it. So the finding stays a candidate.

**Not known from the corpus**: whether the Ministry has prescribed such standards, what the Institute's instruction holds, and the text of the instruction of 1979 that čl. 76 of the law keeps in use. The theorem is about who lays the standards down, not about their content.

**Priority.** A bylaw against its law: nothing reconciles them.
-/

namespace BihLaw.Findings.Bih4169

open BihLaw

inductive Form where
  /-- an individual report form or auxiliary form of the rulebook (law čl. 54, 55) -/
  | individualOrAuxiliary
  /-- another record of health care -/
  | otherHealthCare
  /-- a record of health insurance, for which the insurance institute proposes -/
  | insurance
  deriving DecidableEq, Repr

/-- A record for which a uniform definition, nomenclature or classification is needed. -/
structure Need where
  form : Form
  deriving Repr

inductive Author where
  | ministry
  | publicHealthInstitute
  deriving DecidableEq, Repr

/-- How the standard in use was laid down. -/
structure Adoption where
  author : Author
  proposedByInstitute : Bool
  ministersConsent : Bool
  deriving Repr

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o evidencijama u oblasti zdravstva", gazette := "Službene novine Federacije BiH 37/12", article := "čl. 5" }

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o obliku, sadržaju i načinu vođenja individualnih izvještajnih obrazaca i drugih pomoćnih obrazaca za vođenje evidencija"
    gazette := "Službene novine Federacije BiH 61/18, 72/22", article := "čl. 7 st. 1" }

/-- Law čl. 5 (quoted above). Condition: a record of health care (for insurance another institute proposes). Compliant: prescribed by the Ministry on the Institute's proposal. -/
def ministryPrescribes : Norm Need Adoption :=
  { source := lawSource
    enacted := 20120511
    scope := fun n => n.form ≠ .insurance
    deontic := .duty fun _ a => a.author = .ministry ∧ a.proposedByInstitute = true }

/-- Rulebook čl. 7 st. 1 (quoted above). Condition: an individual report form or auxiliary form. Compliant: laid down by the Institute with the minister's prior consent. -/
def instituteLaysDown : Norm Need Adoption :=
  { source := rulebookSource
    enacted := 20180811
    scope := fun n => n.form = .individualOrAuxiliary
    deontic := .duty fun _ a => a.author = .publicHealthInstitute ∧ a.ministersConsent = true }

/-- Witness: a classification is needed to fill in the report of a birth. -/
def witness : Need := { form := .individualOrAuxiliary }

/-- The law wants the classification used in the form to be one the Ministry has prescribed; the rulebook wants it to be one the Institute has laid down. -/
theorem conflict : GenuineConflict ministryPrescribes instituteLaysDown := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [ministryPrescribes, witness]), Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by simp [ministryPrescribes, instituteLaysDown, lawSource, rulebookSource]) (fun h => h) (fun h => h)⟩
  intro a ha
  have h1 : a.author = .ministry := ha.1.1
  have h2 : a.author = .publicHealthInstitute := ha.2.1
  exact Author.noConfusion (h1.symm.trans h2)

/-! ## The readings not taken -/

/-- Čl. 5 met also by an act of the Institute to which the minister has consented. -/
def consentPrescribes : Norm Need Adoption :=
  { ministryPrescribes with deontic := .duty fun _ a => a.proposedByInstitute = true ∧ (a.author = .ministry ∨ a.ministersConsent = true) }

/-- Control: if the consent counts as prescribing, the Institute's act with that consent honours both rules. -/
theorem no_collision_if_consent_prescribes (n : Need) : ¬ Collide consentPrescribes instituteLaysDown n :=
  fun h => h.2.2 { author := .publicHealthInstitute, proposedByInstitute := true, ministersConsent := true } ⟨⟨rfl, Or.inr rfl⟩, rfl, rfl⟩

/-- Two acts on one set of standards. -/
structure TwoActs where
  ministryPrescribes : Bool
  instituteLaysDown : Bool
  ministersConsent : Bool

def lawTwoActs : Norm Need TwoActs :=
  { source := lawSource, scope := fun n => n.form ≠ .insurance, deontic := .duty fun _ a => a.ministryPrescribes = true }

def rulebookTwoActs : Norm Need TwoActs :=
  { source := rulebookSource, scope := fun n => n.form = .individualOrAuxiliary, deontic := .duty fun _ a => a.instituteLaysDown = true ∧ a.ministersConsent = true }

/-- Control: if the Ministry may prescribe the same set beside the Institute's act, both rules can be honoured. -/
theorem no_collision_if_two_acts (n : Need) : ¬ Collide lawTwoActs rulebookTwoActs n :=
  fun h => h.2.2 { ministryPrescribes := true, instituteLaysDown := true, ministersConsent := true } ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4169
