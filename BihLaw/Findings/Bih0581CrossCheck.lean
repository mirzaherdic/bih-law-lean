import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0581, cross-check (MH-652)

Second formalization, written without reading `BihLaw.Findings.Bih0581` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-652 (the finding's `defect`) and the text in
`corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima/` (Službeni glasnik BiH 58/08, no amendment found, see its
`meta.json`), the device chapter (čl. 96-123) and the penal chapter (čl. 131-135) read in full.

**The texts.**

* čl. 133 st. 1: "Novčanom kaznom u iznosu od 10.000 KM do 20.000 KM kaznit će se pravno lice, nosilac dozvole za
  stavljanje lijeka, odnosno medicinskog sredstva u promet ili drugo pravno lice koje: … b) propusti izvijestiti
  Agenciju o neželjenim efektima lijeka, odnosno medicinskog sredstva ili sumnji na njih (član 72. stav (1));
  c) propusti podnijeti periodični izvještaj o sigurnosti lijeka, odnosno medicinskog sredstva (član 121. stav (1))."
  st. 2 fines the responsible person "za prekršaj iz stava (1)".
* čl. 121 st. 1: "Odredbe člana 72. stav (1) ovog Zakona koje se odnose na farmakovigilancu na odgovarajući način
  primjenjuju se i na medicinska sredstva, odnosno postupak materiovigilance." st. 2: the Expert Council prescribes
  "Način i postupak obavještavanja o neželjenim pojavama prilikom korištenja medicinskih sredstava, načini reagiranja
  na njih, obaveze medicinskog osoblja, dobavljača i način organizacije sistema praćenja neželjenih pojava …".
* čl. 72 st. 1: "Nosilac dozvole za stavljanje lijeka u promet, medicinsko osoblje, kao i svako pravno i fizičko lice
  koje pri svom radu otkrije neželjene efekte lijeka ili na njih posumnja, dužno je o tome izvijestiti Agenciju …"
  st. 2: "Nosioci dozvole za promet dužni su podnositi Agenciji periodične izvještaje o sigurnosti lijeka u utvrđenim
  periodima ili na njen zahtjev." st. 3 (for medicines) delegates, among others, "način podnošenja i sadržaj
  periodičnog izvještaja"; čl. 121 st. 2, its counterpart for devices, leaves the periodic report out.
* Devices have no marketing authorisation: they are entered in the register (čl. 112 st. 1, čl. 108 st. 2, čl. 111
  st. 1); čl. 2 tač. ss and tt define the "dozvola za stavljanje lijeka u promet" and its holder for medicines only.
  No article of čl. 96-123 asks for a periodic safety report on a device.

**The rule.** The offence of tač. c sanctions an omission: a legal person fails to submit a periodic safety report
that the cited provision, čl. 121 st. 1, requires of it. For a device that provision requires what čl. 72 st. 1
requires, applied to devices: a report on an adverse effect discovered or suspected. It requires no periodic report,
so no legal person ever omits a periodic safety report on a device "under čl. 121 st. 1" (`defect`, from the formal
conditions: `deadRule_of_formal`).

**Situations.** A legal person (`actor` of tač. c: any legal person, the three names are alternatives), a product
(`Subject`) and a kind of report (`ReportKind`) it did not submit. `requires p subj k` says whether provision `p`
requires reports of kind `k` on `subj`; it is read from each paragraph's words.

**Readings.**

* The offence is read with its citation: "(član 121. stav (1))" names the duty breached, as every point of čl. 131-135
  names one. The medicine branch of tač. c has the same citation and is dead on the same reading (`medicine_branch_dead`):
  čl. 121 st. 1 says nothing about medicines; read with čl. 72 st. 2 it is live (`medicine_branch_live_cl72_2`). So the
  citation is a drafting slip for medicines at least; the device branch, read with any provision of the law, is still
  empty, because no provision of the law asks for a periodic report on a device (`requires_device_periodic_none`).
* Read as if čl. 121 st. 1 applied all of čl. 72 (st. 2 too) to devices, the device branch would be live
  (`whole_cl72_reading_live`); the text applies only "stav (1)".
* A bylaw under čl. 121 st. 2 is not in `corpus/` (Pravilnik čl. 86 st. 2 names a "Pravilnik o načinu prikupljanja i
  praćenja neželjenih djejstava lijekova i medicinskih sredstava"); it could not be the duty tač. c cites, and čl. 121
  st. 2 does not delegate periodic reports.
-/

namespace BihLaw.Findings.Bih0581CrossCheck

open BihLaw

/-- What a report is about. -/
inductive Subject where
  | medicine
  | device
  deriving Repr, DecidableEq

/-- The kinds of report the law asks for in pharmacovigilance and materiovigilance. -/
inductive ReportKind where
  /-- a report of an adverse effect discovered or suspected (čl. 72 st. 1) -/
  | adverseEffect
  /-- a periodic safety report (čl. 72 st. 2) -/
  | periodicSafety
  deriving Repr, DecidableEq

/-- The provisions of the law that ask for vigilance reports. -/
inductive Provision where
  | cl72st1
  | cl72st2
  | cl121st1
  deriving Repr, DecidableEq

/-- What čl. 72 st. 1 requires on a medicine: reports of adverse effects ("neželjene efekte lijeka"). -/
def cl72st1Medicine (k : ReportKind) : Bool := k == .adverseEffect

/-- Whether provision `p` requires reports of kind `k` on `subj`.

* čl. 72 st. 1: adverse effects of a medicine ("neželjene efekte lijeka").
* čl. 72 st. 2: periodic safety reports on a medicine ("periodične izvještaje o sigurnosti lijeka").
* čl. 121 st. 1: "Odredbe člana 72. stav (1) … primjenjuju se i na medicinska sredstva": what čl. 72 st. 1 requires
  for a medicine, required for a device. -/
def requires : Provision → Subject → ReportKind → Bool
  | .cl72st1, .medicine, k => k == .adverseEffect
  | .cl72st2, .medicine, k => k == .periodicSafety
  | .cl121st1, .device, k => cl72st1Medicine k
  | _, _, _ => false

/-- No provision of the law asks for a periodic safety report on a device. -/
theorem requires_device_periodic_none (p : Provision) : requires p .device .periodicSafety = false := by
  cases p <;> rfl

/-- An omission by a legal person. -/
structure Situation where
  /-- a legal person ("pravno lice, nosilac dozvole …, ili drugo pravno lice") -/
  legalPerson : Bool
  subject : Subject
  /-- the kind of report not submitted -/
  omitted : ReportKind
  deriving Repr, DecidableEq

/-- The fine; its content plays no part in a dead rule. -/
abbrev Conduct := Unit

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- A branch of čl. 133 st. 1 tač. c, for subject `subj`, with the duty read from provision `p`. Conditions: a legal
person that "propusti podnijeti periodični izvještaj o sigurnosti" of the subject, where `p` requires that report. -/
def branch (subj : Subject) (p : Provision) : Norm Situation Conduct :=
  { source := zakon "čl. 133 st. 1 tač. c"
    scope := fun s => s.legalPerson = true ∧ s.subject = subj ∧ s.omitted = .periodicSafety ∧
      requires p s.subject s.omitted = true
    deontic := .duty fun _ _ => True }

/-- The device branch as written: "odnosno medicinskog sredstva (član 121. stav (1))". -/
def deviceBranch : Norm Situation Conduct := branch .device .cl121st1

/-- The device branch of čl. 133 st. 1 tač. c has no case: čl. 121 st. 1 asks no periodic safety report on a device. -/
theorem defect : DeadRule deviceBranch :=
  deadRule_of_formal (P := fun s => s.subject = .device ∧ requires .cl121st1 s.subject .periodicSafety = true)
    (fun _ ⟨_, h1, h2, h3⟩ => ⟨h1, by rw [h2] at h3; exact h3⟩)
    (fun s ⟨h1, h2⟩ => by rw [h1] at h2; cases h2)

/-- Whatever provision of the law the device branch is read with, it has no case. -/
theorem deviceBranch_dead_any (p : Provision) : DeadRule (branch .device p) :=
  fun s ⟨_, h1, h2, h3⟩ => by
    rw [h1, h2, requires_device_periodic_none] at h3
    cases h3

/-- The medicine branch read with the citation as written is dead too: čl. 121 st. 1 says nothing of medicines. -/
theorem medicine_branch_dead : DeadRule (branch .medicine .cl121st1) :=
  fun s ⟨_, h1, _, h3⟩ => by rw [h1] at h3; cases h3

/-- The medicine branch read with čl. 72 st. 2 is live. -/
theorem medicine_branch_live_cl72_2 : ¬ DeadRule (branch .medicine .cl72st2) :=
  not_deadRule_of_scope (s := { legalPerson := true, subject := .medicine, omitted := .periodicSafety })
    ⟨rfl, rfl, rfl, by decide⟩

/-- Control: had čl. 121 st. 1 applied the whole of čl. 72 (st. 2 too) to devices, the device branch would be live. -/
def requiresWhole72 (subj : Subject) (k : ReportKind) : Bool :=
  match subj with
  | .device => requires .cl72st1 .medicine k || requires .cl72st2 .medicine k
  | .medicine => false

theorem whole_cl72_reading_live :
    ¬ DeadRule ({ deviceBranch with
      scope := fun s => s.legalPerson = true ∧ s.subject = .device ∧ s.omitted = .periodicSafety ∧
        requiresWhole72 s.subject s.omitted = true } : Norm Situation Conduct) :=
  not_deadRule_of_scope (s := { legalPerson := true, subject := .device, omitted := .periodicSafety })
    ⟨rfl, rfl, rfl, by decide⟩

end BihLaw.Findings.Bih0581CrossCheck
