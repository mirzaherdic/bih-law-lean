import BihLaw.Defects

/-!
# BIH-2023: the injury report delivered to 'radniku koji je pretrpio povredu' where the worker died (FBiH injury report rulebook 9/23 čl. 7; Zakon o zaštiti na radu čl. 62 st. 1): no impossible duty

Formalized in MH-1444. **Rejected.** "Rulebook": Pravilnik o sadržaju i načinu podnošenja izvještaja o povredi na radu i profesionalnom oboljenju, Službene novine
Federacije BiH 9/23, in force 9. 2. 2023. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20.

* Rulebook čl. 7: 'Izvještaj u koji su upisani svi podaci propisani ovim pravilnikom poslodavac je dužan odmah, bez odlaganja, dostaviti radniku koji je pretrpio
  povredu na radu, odnosno kod kojeg je utvrđeno profesionalno oboljenje, nadležnom zavodu zdravstvenog osiguranja kod kojeg je radnik zdravstveno osiguran,
  ovlaštenoj zdravstvenoj ustanovi koja obavlja usluge specifične zdravstvene zaštite/medicine rada kod poslodavca, kao i nadležnoj inspekciji rada, odnosno
  zaštite na radu.' ZZNR čl. 62 st. 1 has the same recipients.
* Rulebook čl. 6 st. 5 takes 'smrtnih slučajeva' into the procedure of the report.

**The reading.** The article lists recipients, and the employer owes the report to each of them who is there to receive it.
1. The list describes its recipients by a relation: the institute 'kod kojeg je radnik zdravstveno osiguran', the institution 'koja obavlja usluge … kod poslodavca'.
   Where the relation is missing nobody would say that the employer breaks the article. The delivery to the worker is of the same kind.
2. 'Radnik' is a person 'koje radi kod poslodavca' (ZZNR čl. 3 st. 1 tač. b, rulebook čl. 2); the contract of work ends 'smrću radnika' (Zakon o radu čl. 94 st. 1 tač. a).
3. Because čl. 6 st. 5 brings fatal cases in, the authors had them in view, and čl. 7 keeps its full use there: the institute, the institution and the inspection
   get the report. The other reading would make the employer liable in every fatal case (ZZNR čl. 86 st. 1 tač. 9) whatever the employer does.
4. That a dead person cannot receive a document is a fact of nature. No provision makes the duty impossible, as an impossible duty needs (docs/method/defects.md).

**What the rejection rests on.** The text has no exception for a death. Read as asking for all four deliveries in every case, it could not be met
(`impossible_if_unconditional`). That nobody in the worker's place, such as the family, gets the report is an omission, not an impossible duty.
-/

namespace BihLaw.Findings.Bih2023

open BihLaw

/-- The recipients of čl. 7. -/
inductive Recipient where
  | worker
  | insuranceInstitute
  | healthInstitution
  | inspection
  deriving DecidableEq, Repr

/-- A completed report on an injury at work. -/
structure Case where
  /-- all prescribed data are entered -/
  complete : Bool
  workerAlive : Bool
  /-- the worker is insured with an institute -/
  insured : Bool
  /-- an authorised institution provides services of occupational medicine at the employer -/
  hasInstitution : Bool
  deriving Repr

/-- The recipient is there to receive the report. -/
def Case.Present (s : Case) : Recipient → Prop
  | .worker => s.workerAlive = true
  | .insuranceInstitute => s.insured = true
  | .healthInstitution => s.hasInstitution = true
  | .inspection => True

/-- Rulebook čl. 7 (quoted above), with the recipients to whom the report is owed left open as `owed`. Condition: a report with all data entered. Conduct: the
recipients to whom the employer delivers. Compliant: everyone owed the report gets it, and nothing is delivered to one who is not there. -/
def deliver (owed : Case → Recipient → Prop) : Norm Case (Recipient → Prop) :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o sadržaju i načinu podnošenja izvještaja o povredi na radu i profesionalnom oboljenju",
        gazette := "Službene novine Federacije BiH 9/23", article := "čl. 7" }
    enacted := 20230209
    scope := fun s => s.complete = true
    deontic := .duty fun s c => (∀ r, owed s r → c r) ∧ ∀ r, c r → s.Present r }

/-- Čl. 7 as read here: the report is owed to each recipient who is there. -/
def duty : Norm Case (Recipient → Prop) := deliver Case.Present

/-- The rejection: the employer can always deliver to every recipient who is there. -/
theorem not_defect : ¬ ImpossibleDuty duty :=
  not_impossibleDuty_of_meetable (n := duty) rfl fun s _ => ⟨s.Present, fun _ h => h, fun _ h => h⟩

/-- The duty still governs a fatal case, and there it asks for the delivery to the inspection, the institute and the institution. -/
theorem fatal_case_governed :
    duty.applies ⟨true, false, true, true⟩ ∧
      ∀ c : Recipient → Prop, (∀ r, Case.Present ⟨true, false, true, true⟩ r → c r) →
        c .inspection ∧ c .insuranceInstitute ∧ c .healthInstitution :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, fun _ h => ⟨h .inspection trivial, h .insuranceInstitute rfl, h .healthInstitution rfl⟩⟩

/-- The reading **not** taken, that of the candidate: all four deliveries in every case. Then no conduct complies where the worker has died. -/
theorem impossible_if_unconditional : ImpossibleDuty (deliver fun _ _ => True) :=
  (impossibleDuty_iff (n := deliver fun _ _ => True) rfl).2
    ⟨⟨true, false, true, true⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ hc => nomatch hc.2 .worker (hc.1 .worker trivial)⟩

end BihLaw.Findings.Bih2023
