import BihLaw.Defects

/-!
# BIH-0581: fine for failing to submit a periodic safety report on a medical device "(član 121. stav (1))", a provision that lays down no such report (state Zakon o lijekovima i medicinskim sredstvima čl. 133 st. 1 tač. c, device branch)

Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; no amending act found, `meta.json`).
Formalized in MH-648.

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
system by bylaw (the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva, 58/12, is not in
`corpus/` and was not read), but the offence names čl. 121 st. 1, not a bylaw.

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

end BihLaw.Findings.Bih0581
