import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0796: an institution with too few teachers may not issue public documents (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 20 st. 4), though it may be licensed (st. 5), vs on a student's request the institution issues a public document on the completed part of the programme (čl. 39 st. 2)

Formalized in MH-801.

Zakon o visokom obrazovanju (Narodne novine Županije Zapadnohercegovačke 10/09, no amendment found):
* čl. 20 st. 1: an institution may start work 'ako ispunjava kriterije i standarde i normative za visoko obrazovanje …'.
* čl. 20 st. 2: 'Sveučilište može početi s radom … ako ispunjava kadrovske uvjete i ima u radnom odnosu najmanje dvije
  trećine od ukupnog broja nastavnika potrebnih …, osim na umjetničkim akademijama, a visoka škola … najmanje jednu
  trećinu …, osim na umjetničkim akademijama.'
* čl. 20 st. 3: in medical studies the staff engaged from a health institution 'ulazi u broj nastavnika iz stavka (2)'.
* čl. 20 st. 4: 'Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne isprave.'
* čl. 20 st. 5: a university with less than two thirds but at least one third, and a visoka škola with less than one third
  but at least one quarter, 'može se izdati rješenje o odobrenju … i dozvola za rad, uz uvjet da u razdoblju od pet godina
  zapošljava nastavnike do potrebnog broja'.
* čl. 23 st. 2–3: an institution found not to meet the conditions gets at least six months to put it right, in which it may
  not enrol first-year students; its other students go on.
* čl. 39 st. 2: 'Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog programa, …'

Modelling choices.
* Situation: an institution (its kind, the teachers it needs and has, whether it meets the other conditions of st. 1–2,
  whether it works on a licence under st. 5) and a student who has completed part of a programme and may ask for the
  document. Teachers are those employed plus those st. 3 counts. Conduct: whether the document is issued.
* The document of čl. 39 st. 2 is by its own words a 'javna isprava', so st. 4 covers it.
* St. 4 is read as reaching an institution that fails any of the conditions (`Reading.anyUnmet`): each of st. 1 and 2 is a
  condition of starting work by itself. Read as reaching only one that fails them all (`.allUnmet`), it spares an institution
  that is only short of teachers (`no_collision_allUnmet`).
* St. 5 names the institution as one that has not the share st. 2 asks, and lifts only the bar to the decision and the
  licence. If a st. 5 licence were nevertheless taken to stand for the conditions (`.licenceCounts`), the witness would fall
  outside st. 4 (`no_collision_licenceCounts`), but not an institution that lost its teachers later and works on within the
  time limit of čl. 23 st. 2 (`conflict_licenceCounts`).
* Čl. 160 (theological institutions) is an `Exception` of both norms.
* Priority: one act, no clause; the scopes cross, so *specialis* does not decide.
-/

namespace BihLaw.Findings.Bih0796

inductive Kind where
  /-- sveučilište -/
  | university
  /-- visoka škola -/
  | college
  deriving DecidableEq, Repr

/-- An institution and one of its students. -/
structure Case where
  kind : Kind
  /-- Teachers needed for the obligatory subjects of all its cycles (čl. 20 st. 2). -/
  needed : Nat
  /-- Teachers it has: employed, and those čl. 20 st. 3 counts with them. -/
  teachers : Nat
  /-- An art academy, exempt from the shares of čl. 20 st. 2. -/
  artAcademy : Bool
  /-- It meets the criteria, standards and norms of čl. 20 st. 1 and the other staffing conditions of st. 2. -/
  otherConditions : Bool
  /-- It works on a decision and licence issued under čl. 20 st. 5, within the five years. -/
  licensedSt5 : Bool
  /-- A theological institution, outside the law (čl. 160). -/
  theological : Bool
  /-- The student has completed part of the study programme. -/
  partCompleted : Bool
  /-- The student asks for the public document on it. -/
  requested : Bool
  deriving Repr

/-- The institution has the share of teachers čl. 20 st. 2 asks: two thirds (university), one third (visoka škola). -/
def Case.hasShare (s : Case) : Prop :=
  s.artAcademy = true ∨
    match s.kind with
    | .university => 2 * s.needed ≤ 3 * s.teachers
    | .college => s.needed ≤ 3 * s.teachers

/-- The range of čl. 20 st. 5: below the share of st. 2, but at least one third (university), one quarter (visoka škola). -/
def Case.inSt5Range (s : Case) : Prop :=
  ¬ s.hasShare ∧
    match s.kind with
    | .university => s.needed ≤ 3 * s.teachers
    | .college => s.needed ≤ 4 * s.teachers

/-- How čl. 20 st. 4 is read. -/
inductive Reading where
  /-- It reaches an institution that fails any of the conditions. -/
  | anyUnmet
  /-- It reaches only an institution that fails all of them. -/
  | allUnmet
  /-- As `anyUnmet`, but a licence under st. 5 stands for the share of teachers. -/
  | licenceCounts
  deriving DecidableEq, Repr

/-- 'ne ispunjava uvjete iz stavka (1), (2) i (3)'. -/
def Case.fails (s : Case) : Reading → Prop
  | .anyUnmet => s.otherConditions = false ∨ ¬ s.hasShare
  | .allUnmet => s.otherConditions = false ∧ ¬ s.hasShare
  | .licenceCounts => s.otherConditions = false ∨ (¬ s.hasShare ∧ s.licensedSt5 = false)

/-- Whether the institution issues the public document on the completed part. -/
inductive Act where
  | issues
  | refuses
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article }

/-- Čl. 160: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def theologicalException : Exception Case :=
  { source := src "čl. 160", holds := fun s => s.theological = true }

/-- Čl. 20 st. 4: 'Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne isprave.'

Conditions encoded: the institution fails the conditions, on the reading `r`. Exception: čl. 160. Compliant: it does not
issue the document. -/
def noDocuments (r : Reading) : Norm Case Act :=
  { source := src "čl. 20 st. 4"
    enacted := 20090714
    scope := fun s => s.fails r
    exceptions := [theologicalException]
    deontic := .duty fun _ a => a = .refuses }

/-- Čl. 39 st. 2: 'Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog programa,
koja sadrži podatke o razini, prirodi i sadržaju studija, kao i postignute rezultate.'

Conditions encoded: the student has completed part of the programme and asks. Exception: čl. 160. Compliant: the
institution issues the document. -/
def onRequest : Norm Case Act :=
  { source := src "čl. 39 st. 2"
    enacted := 20090714
    scope := fun s => s.partCompleted = true ∧ s.requested = true
    exceptions := [theologicalException]
    deontic := .duty fun _ a => a = .issues }

/-- Witness: a visoka škola with 30 of the 100 teachers it needs, licensed under čl. 20 st. 5; a student who has passed the
first year asks for the document. -/
def witness : Case :=
  { kind := .college, needed := 100, teachers := 30, artAcademy := false, otherConditions := true, licensedSt5 := true,
    theological := false, partCompleted := true, requested := true }

/-- The same institution without a st. 5 licence: it had its teachers when it was licensed, lost some, and works on within
the time limit of čl. 23 st. 2. -/
def lapsed : Case := { witness with licensedSt5 := false }

/-- An institution with all its teachers and a student's request: under čl. 39 st. 2 only. -/
def fullStaff : Case := { witness with teachers := 100, licensedSt5 := false }

/-- The institution short of teachers, no request: under čl. 20 st. 4 only. -/
def noRequest : Case := { lapsed with requested := false }

theorem witness_no_share : ¬ witness.hasShare := by simp [Case.hasShare, witness]
theorem lapsed_no_share : ¬ lapsed.hasShare := by simp [Case.hasShare, lapsed, witness]
theorem noRequest_no_share : ¬ noRequest.hasShare := by simp [Case.hasShare, noRequest, lapsed, witness]
theorem fullStaff_share : fullStaff.hasShare := by simp [Case.hasShare, fullStaff, witness]

/-- The witness is an institution čl. 20 st. 5 allows to be licensed. -/
theorem witness_licensable : witness.inSt5Range :=
  ⟨witness_no_share, by simp [witness]⟩

/-- Neither norm is narrower and no clause orders them, on the two readings that reach an institution short of teachers. -/
theorem unsettled (r : Reading) (hr : r ≠ .allUnmet) :
    ¬ Settled (noDocuments r) onRequest ∧ ¬ Settled onRequest (noDocuments r) := by
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noRequest) ?_ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := fullStaff) ⟨rfl, rfl⟩ ?_)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · cases r with
    | anyUnmet => exact Or.inr noRequest_no_share
    | allUnmet => exact absurd rfl hr
    | licenceCounts => exact Or.inr ⟨noRequest_no_share, rfl⟩
  · intro h
    cases r with
    | anyUnmet => exact h.elim (fun h => Bool.noConfusion h) (fun h => h fullStaff_share)
    | allUnmet => exact hr rfl
    | licenceCounts => exact h.elim (fun h => Bool.noConfusion h) (fun h => h.1 fullStaff_share)

/-- A visoka škola with 30 % of the teachers it needs works on a licence under čl. 20 st. 5; a student who has passed the
first year asks for a public document on it. Čl. 39 st. 2 has the institution issue it; čl. 20 st. 4 forbids an
institution without the share of st. 2 to issue public documents. No conduct honours both, and no rule decides. -/
theorem conflict : GenuineConflict (noDocuments .anyUnmet) onRequest :=
  ⟨witness, ⟨⟨Or.inr witness_no_share, by simp [noDocuments, theologicalException, witness]⟩,
    ⟨⟨rfl, rfl⟩, by simp [onRequest, theologicalException, witness]⟩,
    fun _ h => Act.noConfusion (h.1.symm.trans h.2)⟩, unsettled _ (by decide)⟩

/-- Even if a st. 5 licence stood for the share, the norms collide for the institution that lost its teachers later. -/
theorem conflict_licenceCounts : GenuineConflict (noDocuments .licenceCounts) onRequest :=
  ⟨lapsed, ⟨⟨Or.inr ⟨lapsed_no_share, rfl⟩, by simp [noDocuments, theologicalException, lapsed, witness]⟩,
    ⟨⟨rfl, rfl⟩, by simp [onRequest, theologicalException, lapsed, witness]⟩,
    fun _ h => Act.noConfusion (h.1.symm.trans h.2)⟩, unsettled _ (by decide)⟩

/-- Control: on that reading the witness itself is no collision. -/
theorem no_collision_licenceCounts : ¬ Collide (noDocuments .licenceCounts) onRequest witness :=
  fun ⟨⟨h, _⟩, _⟩ => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.2)

/-- Control: if st. 4 reaches only an institution that fails every condition, one that is only short of teachers is free. -/
theorem no_collision_allUnmet (s : Case) (h : s.otherConditions = true) :
    ¬ Collide (noDocuments .allUnmet) onRequest s :=
  fun ⟨⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.1)

end BihLaw.Findings.Bih0796
