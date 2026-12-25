import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2053 (rejected): specialisation of a health worker aged 40 or more: under 40 only (ZP Zakon o zdravstvenoj zaštiti čl. 84 st. 1) vs no age limit (FBiH Zakon o zdravstvenoj zaštiti čl. 154 st. 1, Pravilnik 75/20 čl. 12 st. 1)

Kanton Posavski: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26). Federation: Zakon o
zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13). Formalized in MH-1486.

**Why the finding is rejected.** Both paragraphs are the same sentence, 'Specijalizacija se može odobriti zdravstvenom
djelatniku / radniku … koji …', with a list of conditions. The candidate read it as a prohibition in the cantonal law (whoever
fails a condition may not be approved) and as a permission in the federal one (whoever meets the conditions may be, whatever
else is asked). Read alike, both state what a worker must have to be approved, and the lists add up: an approval honours both
laws exactly when the worker meets both (`approval_honours_both_iff`). A worker of 45 is not approved in Posavina, and the federal
law is not broken by that: 'može' gives no right to an approval, which also depends on the plan (čl. 154 st. 3) and on the
employer's choice (rulebook 75/20, čl. 13). The federal law is silent on age; it does not say that age may not be asked about.
Same ground as BIH-0922 and as MH-232 for Kanton 10 čl. 88 st. 1 (two years in the canton, under 35), which therefore stays dropped.

**What the candidate held against it.**
* The decision is the federal minister's, whom a cantonal law here binds, and federal čl. 155 st. 2 has him set 'kriterijume za
  prijem specijalizanata' by rulebook. Whether a canton may add a criterion is a question of competence, not of two norms that
  cannot both be honoured.
* 13/19 čl. 13 removed the earlier exception for older workers ('Iznimno, zdravstvenom djelatniku …'). That makes the cantonal
  limit strict; it does not make the federal text a permission free of further conditions.

They collide only if the federal conditions are all that may be asked (`collide_if_complete`). BIH-2054 differs: there the federal
text names the very place of training that the cantonal 'samo' shuts out.
-/

namespace BihLaw.Findings.Bih2053

/-- A health worker of Kanton Posavski for whom a specialisation is sought through the employer or as a practitioner. -/
structure Applicant where
  /-- Employed in a health institution, in private practice or with a practitioner (both st. 1). -/
  works : Bool
  /-- The employer awards the specialisation, or the worker has a private practice of their own (federal). -/
  awarded : Bool
  /-- 'izdato odobrenje za samostalan rad' (federal). -/
  licence : Bool
  professionalExam : Bool
  /-- Full years of experience in the profession (cantonal: at least one). -/
  yearsInProfession : Nat
  /-- Full years of them after the exam (federal law and rulebook: at least one). -/
  yearsAfterExam : Nat
  age : Nat
  deriving DecidableEq, Repr

def MeetsCantonal (a : Applicant) : Prop :=
  a.professionalExam = true ∧ 1 ≤ a.yearsInProfession ∧ a.works = true ∧ a.age < 40

def MeetsFederal (a : Applicant) : Prop :=
  a.licence = true ∧ a.professionalExam = true ∧ a.works = true ∧ a.awarded = true ∧ 1 ≤ a.yearsAfterExam

def cantonSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article := "čl. 84 st. 1" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 154 st. 1" }

/-- Cantonal čl. 84 st. 1: "Specijalizacija se može odobriti zdravstvenom djelatniku s položenim stručnim ispitom, najmanje
jednom godinom radnog iskustva u struci, koji je u radnom odnosu u zdravstvenoj ustanovi ili ima privatnu praksu ili radi kod
zdravstvenog djelatnika visoke stručne spreme privatne prakse, a mlađi je od 40 godina." The conduct is whether the
specialisation is approved. -/
def cantonalConditions : Norm Applicant Bool :=
  { source := cantonSource
    enacted := 20031211
    scope := fun _ => True
    deontic := .duty fun a approved => approved = true → MeetsCantonal a }

/-- Federal čl. 154 st. 1: "Specijalizacija se može odobriti zdravstvenom radniku i zdravstvenom saradniku koji ima izdato
odobrenje za samostalan rad, te koji je u radnom odnosu u zdravstvenoj ustanovi koja dodjeljuje specijalizaciju ili ima privatnu
praksu ili radi kod zdravstvenog radnika visoke stručne spreme privatne prakse koji dodjeljuje specijalizaciju i koji ima najmanje
godinu dana radnog iskustva u struci nakon položenog stručnog ispita." The rulebook 75/20 čl. 12 st. 1 repeats the last
condition and adds none. -/
def federalConditions : Norm Applicant Bool :=
  { source := fbihSource
    enacted := 20100810
    scope := fun _ => True
    deontic := .duty fun a approved => approved = true → MeetsFederal a }

/-- An approval honours both laws exactly when the worker meets both lists. -/
theorem approval_honours_both_iff (a : Applicant) :
    ((true = true → MeetsCantonal a) ∧ (true = true → MeetsFederal a)) ↔ MeetsCantonal a ∧ MeetsFederal a :=
  ⟨fun h => ⟨h.1 rfl, h.2 rfl⟩, fun h => ⟨fun _ => h.1, fun _ => h.2⟩⟩

/-- For every worker some decision honours both laws. -/
theorem no_collision (a : Applicant) : ¬ Collide cantonalConditions federalConditions a :=
  fun ⟨_, _, h⟩ => h false ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- No situation is a genuine conflict: the rejection of BIH-2053. -/
theorem not_genuine : ∀ a, ¬ GenuineConflictAt cantonalConditions federalConditions a :=
  fun a h => no_collision a h.1

/-- Both norms govern every such worker (the theorem above is not vacuous). -/
theorem both_apply (a : Applicant) : cantonalConditions.applies a ∧ federalConditions.applies a :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's witness: a licensed doctor of 45, employed for fifteen years. -/
def older : Applicant :=
  { works := true, awarded := true, licence := true, professionalExam := true, yearsInProfession := 15,
    yearsAfterExam := 15, age := 45 }

/-- The two lists can be met together: the same doctor at 35. -/
theorem lists_meet : MeetsCantonal { older with age := 35 } ∧ MeetsFederal { older with age := 35 } := by
  simp [MeetsCantonal, MeetsFederal, older]

/-- The candidate's reading, not taken: whoever meets the federal list may be approved, whatever else is asked. -/
def federalCompleteList : Norm Applicant Bool :=
  { federalConditions with deontic := .permission fun a approved => approved = true ∧ MeetsFederal a }

/-- What the rejection rests on: were the federal list complete, the doctor of 45 might be approved under one law only. -/
theorem collide_if_complete : Collide cantonalConditions federalCompleteList older := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, true, ?_, ?_⟩
  · exact ⟨rfl, by simp [MeetsFederal, older]⟩
  · intro h
    exact absurd (h rfl).2.2.2 (by decide)

end BihLaw.Findings.Bih2053
