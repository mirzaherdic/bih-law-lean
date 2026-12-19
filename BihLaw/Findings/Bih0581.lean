import BihLaw.Defects

/-!
# BIH-0581: fine for failing to submit a periodic safety report on a medical device "(član 121. stav (1))", a provision that lays down no such report (state Zakon o lijekovima i medicinskim sredstvima čl. 133 st. 1 tač. c, device branch)

Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; no amending act found, `meta.json`).
Formalized in MH-648; the rulebook reading added in MH-669.

čl. 133 st. 1: "Novčanom kaznom u iznosu od 10.000 KM do 20.000 KM kaznit će se pravno lice, nosilac dozvole za
stavljanje lijeka, odnosno medicinskog sredstva u promet ili drugo pravno lice koje: … c) propusti podnijeti
periodični izvještaj o sigurnosti lijeka, odnosno medicinskog sredstva (član 121. stav (1))."

čl. 121 st. 1: "Odredbe člana 72. stav (1) ovog Zakona koje se odnose na farmakovigilancu na odgovarajući način
primjenjuju se i na medicinska sredstva, odnosno postupak materiovigilance." čl. 72 st. 1 is the duty of everyone
who detects or suspects adverse effects to report them to the Agency ("… dužno je o tome izvijestiti Agenciju"); the
periodic safety report is a separate duty in čl. 72 st. 2: "Nosioci dozvole za promet dužni su podnositi Agenciji
periodične izvještaje o sigurnosti lijeka u utvrđenim periodima ili na njen zahtjev." – of a medicine, and not
applied to devices by čl. 121 st. 1, which names st. 1 only. The device chapter (čl. 96–123, read in full in MH-648)
lays down no periodic safety report on a device; čl. 121 st. 2 lets the Expert Council prescribe the materiovigilance
system by bylaw (the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva, 58/12, was not in
`corpus/` when this module was written; MH-669 read it and added the reading `rulebook` at the end of the module,
on which the device branch has a case and the finding is rejected), but the offence names čl. 121 st. 1.

**The readings** (`Reading`), of the words "(član 121. stav (1))", which name the duty whose omission is fined:
* `literal`: the omitted report is one čl. 121 st. 1 requires. It requires, for devices, only adverse-effect reports
  (čl. 72 st. 1 applied), so no person ever omits a periodic safety report čl. 121 st. 1 requires, and the device
  branch has no case (`defect`). The literal reading kills the medicine branch too; the finding concerns the device
  branch, which the corrected reading does not revive. The reading on which BIH-0429, 0430 and 0538 were proved.
* `corrected`: the citation read as a slip for čl. 72 st. 2, where the periodic safety report is laid down. That
  duty concerns medicines only, so the device branch is still dead (`dead_corrected`) and the medicine branch lives
  (`medicine_live_corrected`).

Modelling choices. A situation is a legal person charged with failing to submit a report. Its fields: whether the
report concerns a medicine or a device; whether it is a periodic safety report or an adverse-effect report; the
provision under which the person was bound to submit it, constrained by what each provision requires
(`Provision.requires`, from the articles quoted above): a duty to report arises only under a provision that lays it
down. The addressee words ("pravno lice, nosilac dozvole … ili drugo pravno lice") cover every legal person.
-/

namespace BihLaw.Findings.Bih0581

open BihLaw

/-- What the report concerns. -/
inductive Product where
  | medicine
  | device
  deriving DecidableEq

/-- The kind of report. -/
inductive ReportKind where
  /-- a report of adverse effects detected or suspected (čl. 72 st. 1) -/
  | adverseEffect
  /-- a periodic safety report (čl. 72 st. 2) -/
  | periodicSafety
  deriving DecidableEq

/-- The provisions that lay down a duty to report to the Agency, as far as tač. c needs them. -/
inductive Provision where
  /-- čl. 72 st. 1: adverse effects of a medicine -/
  | cl72st1
  /-- čl. 72 st. 2: periodic safety reports on a medicine -/
  | cl72st2
  /-- čl. 121 st. 1: čl. 72 st. 1 applied to devices -/
  | cl121st1
  deriving DecidableEq

/-- Whether the provision requires a report of this kind on this product (read from the articles quoted in the
module header). -/
def Provision.requires : Provision → Product → ReportKind → Bool
  | .cl72st1, .medicine, .adverseEffect => true
  | .cl72st2, .medicine, .periodicSafety => true
  | .cl121st1, .device, .adverseEffect => true
  | _, _, _ => false

/-- A legal person charged with failing to submit a report to the Agency. -/
structure Situation where
  /-- the person charged is a legal person -/
  legalPerson : Bool
  product : Product
  kind : ReportKind
  /-- the provision under which the person was bound to submit that report; `none` if no provision bound it -/
  boundUnder : Option Provision
  /-- a duty to report arises only under a provision that requires that report -/
  underRequiringProvision : ∀ p, boundUnder = some p → p.requires product kind = true
  /-- the report was not submitted ("propusti podnijeti") -/
  omitted : Bool

/-- What "(član 121. stav (1))" names, on each reading. -/
inductive Reading where
  /-- the provision cited, čl. 121 st. 1 -/
  | literal
  /-- the citation read as one to čl. 72 st. 2 -/
  | corrected
  deriving DecidableEq

def Reading.provision : Reading → Provision
  | .literal => .cl121st1
  | .corrected => .cl72st2

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- čl. 133 st. 1 tač. c (quoted in the module header), the branch for `p` ("lijeka, odnosno medicinskog sredstva"),
on reading `r`.

Conditions encoded, all joined: a legal person; a periodic safety report on `p`; the person was bound to submit it
under the provision the citation names (read by `r`); it was not submitted. No exception is written elsewhere.
Compliant: the fine is imposed. -/
def fineAt (p : Product) (r : Reading) : Norm Situation Bool :=
  { source := src "čl. 133 st. 1 tač. c",
    enacted := 20080729,
    scope := fun s => s.legalPerson = true ∧ s.product = p ∧ s.kind = .periodicSafety ∧
      s.boundUnder = some r.provision ∧ s.omitted = true,
    deontic := .duty fun _ fined => fined = true }

/-- The device branch on the reading the finding rests on. -/
def fineDevice : Norm Situation Bool := fineAt .device .literal

/-- On the literal reading the device branch needs a periodic safety report on a device that čl. 121 st. 1 required;
čl. 121 st. 1 requires only adverse-effect reports on devices, so no situation has it, and the offence never applies.
The proof uses the formal conditions alone. -/
theorem defect : DeadRule fineDevice := by
  intro s ⟨_, hp, hk, hb, _⟩
  have h := s.underRequiringProvision _ hb
  rw [hp, hk] at h
  exact Bool.noConfusion h

/-- Control: with the citation read as one to čl. 72 st. 2, the device branch is still dead (that duty concerns
medicines). -/
theorem dead_corrected : DeadRule (fineAt .device .corrected) := by
  intro s ⟨_, hp, hk, hb, _⟩
  have h := s.underRequiringProvision _ hb
  rw [hp, hk] at h
  exact Bool.noConfusion h

/-- A medicine-authorisation holder that did not submit the periodic safety report čl. 72 st. 2 requires. -/
def medicineHolder : Situation :=
  { legalPerson := true, product := .medicine, kind := .periodicSafety, boundUnder := some .cl72st2,
    underRequiringProvision := fun p h => by cases h; rfl, omitted := true }

/-- Control: with the citation read as one to čl. 72 st. 2, the medicine branch has a case. -/
theorem medicine_live_corrected : ¬ DeadRule (fineAt .medicine .corrected) :=
  not_deadRule_of_scope (s := medicineHolder) ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## The materiovigilance rulebook 58/12 (MH-669)

Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih
sredstava), Službeni glasnik BiH 58/12, adopted "Na osnovu člana 121." of the law, in force 7. 8. 2012 ('osmog dana
od dana objave', čl. 37; published 30. 7. 2012); no amending act (`meta.json`). Read whole in MH-653, čl. 1–21
reread in MH-669.

čl. 4 tač. 11: "Periodični izvještaj je alternativni način izvještavanja, dogovoren između proizvođača i Agencije,
radi izvještavanja o sličnim neželjenim pojavama s istim proizvodom ili tipom proizvoda na konsolidiran način kada je
poznat osnovni uzrok ili je proveden postupak sigurnosne korektivne radnje."

čl. 8: "Agencija može od proizvođača prihvatiti periodični izvještaj ili izvještaj o trendu nakon što je uslijedila
jedna ili više prijava koju su ocijenili proizvođač i Agencija. Proizvođač i Agencija dogovaraju oblik i učestalost
izvješćivanja za određene tipove medicinskog sredstva i neželjene pojave."

čl. 9 st. 1 lists the cases where "Periodično izvješćivanje ili izvješćivanje o trendu prihvatljivo je"; čl. 9 st. 2
"Kada se proizvođač usaglasio s Agencijom oko prelaska na periodično sažeto izvješćivanje …".

The rulebook carries out the adverse-event duty čl. 121 st. 1 applies to devices (čl. 5 st. 2: "sudionici u sistemu
vigilanse medicinskih sredstava su dužni prijaviti Agenciji tu neželjenu pojavu"; čl. 6 st. 3 tač. b for
manufacturers), and the periodic report is, by its definition, an agreed way of discharging that duty ("alternativni
način izvještavanja … o sličnim neželjenim pojavama"), in a frequency the manufacturer and the Agency fix
("učestalost"). So, from 7. 8. 2012, a manufacturer that agreed periodic reporting is bound, under čl. 121 st. 1 as
the rulebook carries it out, to submit a periodic report on its device's adverse events, that is on the device's
safety (čl. 2: the system's purpose is "poboljšanje zaštite zdravlja i sigurnosti pacijenta"); a manufacturer that
does not submit it meets every condition of the device branch of tač. c on its own words.

**The reading** `rulebook`: the literal reading of the citation (the omitted report is one čl. 121 st. 1 requires),
with what čl. 121 st. 1 requires read together with the rulebook that carries it out. The device branch then has a
case (`live_rulebook`); it stays dead only where no periodic reporting was agreed or before 58/12 was in force
(`dead_rulebook_unagreed`). The finding's claim could survive only if "periodični izvještaj o sigurnosti" were read
to exclude the rulebook's periodic report (a court's reading of the offence's words, which no formal condition
fixes; `docs/method/defects.md`: an open term can never be what kills a rule).
-/

/-- The day 58/12 entered into force, `YYYYMMDD` (čl. 37: the eighth day from publication on 30. 7. 2012). -/
def rulebookInForce : Nat := 20120807

/-- What each provision requires, with čl. 121 st. 1 read together with the rulebook 58/12 that carries it out:
besides adverse-effect reports on a device, a periodic report on a device where the manufacturer and the Agency
agreed periodic reporting (58/12 čl. 4 tač. 11, čl. 8, čl. 9), on a day the rulebook governs. -/
def Provision.requiresR (agreed : Bool) (date : Nat) : Provision → Product → ReportKind → Bool
  | .cl121st1, .device, .periodicSafety => agreed && decide (rulebookInForce ≤ date)
  | p, prod, k => p.requires prod k

/-- A legal person charged with failing to submit a report, on a day `date`, with the rulebook read. -/
structure SituationR where
  legalPerson : Bool
  product : Product
  kind : ReportKind
  /-- the date of the omission, `YYYYMMDD` -/
  date : Nat
  /-- the manufacturer and the Agency agreed periodic reporting (58/12 čl. 8, "dogovaraju oblik i učestalost") -/
  agreedPeriodic : Bool
  boundUnder : Option Provision
  /-- a duty to report arises only under a provision that requires that report (with the rulebook read) -/
  underRequiringProvision : ∀ p, boundUnder = some p → p.requiresR agreedPeriodic date product kind = true
  omitted : Bool

/-- čl. 133 st. 1 tač. c, the device branch, on the literal reading of the citation, with čl. 121 st. 1 read
together with 58/12. The same conditions as `fineAt .device .literal`. -/
def fineDeviceRulebook : Norm SituationR Bool :=
  { source := src "čl. 133 st. 1 tač. c",
    enacted := 20080729,
    scope := fun s => s.legalPerson = true ∧ s.product = .device ∧ s.kind = .periodicSafety ∧
      s.boundUnder = some .cl121st1 ∧ s.omitted = true,
    deontic := .duty fun _ fined => fined = true }

/-- A device manufacturer (a legal person) that agreed periodic reporting with the Agency under 58/12 čl. 8 and, on
1. 1. 2013, did not submit the agreed periodic report. -/
def agreedManufacturer : SituationR :=
  { legalPerson := true, product := .device, kind := .periodicSafety, date := 20130101, agreedPeriodic := true,
    boundUnder := some .cl121st1,
    underRequiringProvision := fun p h => by cases h; decide, omitted := true }

/-- With the rulebook read, the device branch of tač. c has a case: the agreed periodic report not submitted. -/
theorem live_rulebook : ¬ DeadRule fineDeviceRulebook :=
  not_deadRule_of_scope (s := agreedManufacturer) ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Control: without an agreement on periodic reporting, or before 58/12 governs, the device branch has no case
with the rulebook read either: the rulebook adds a periodic report only where one was agreed. -/
theorem dead_rulebook_unagreed (s : SituationR) (h : s.agreedPeriodic = false ∨ s.date < rulebookInForce) :
    ¬ fineDeviceRulebook.scope s := by
  intro ⟨_, hp, hk, hb, _⟩
  have hr := s.underRequiringProvision _ hb
  rw [hp, hk] at hr
  simp only [Provision.requiresR] at hr
  rcases h with h | h
  · rw [h] at hr; exact Bool.noConfusion hr
  · have : ¬ (rulebookInForce ≤ s.date) := Nat.not_le.mpr h
    simp [this] at hr

end BihLaw.Findings.Bih0581
