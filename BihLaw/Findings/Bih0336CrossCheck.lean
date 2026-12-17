import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0336, cross-check (MH-504)

Second formalization, written without reading `BihLaw.Findings.Bih0336` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-visokom-obrazovanju/` (67/20 with 107/24 applied by hand).

**The prohibition.** Zakon o visokom obrazovanju:

* čl. 40 st. 3: "Javne isprave mogu izdavati samo akreditovane visokoškolske ustanove."
* čl. 114 st. 2: "Javne isprave u smislu ovog zakona su: 1) studentska knjižica – indeks, … 5) uvjerenje o
  stečenom zvanju, … 9) certifikat o završenom kratkom programu studija i stečenim kompetencijama."
* čl. 40 st. 1: "Visokoškolska ustanova koja je dobila dozvolu za rad dužna je, bez odlaganja, da podnese
  Agenciji zahtjev za akreditaciju visokoškolske ustanove i studijskih programa za koje je dobila dozvolu
  za rad nakon isteka roka od dvije godine od dana upisa u Registar visokoškolskih ustanova."
* čl. 135 (transitional): until the standards for initial accreditation (čl. 37 st. 2), the accreditation
  standards and the law on quality assurance in higher education "iz čl. 37. i 40." enter into force,
  "primjenjivaće se odredbe iz ranije važećeg Zakona o visokom obrazovanju." Encoded as an exception to
  čl. 40 st. 3; the witness lies after that day.

**The duties.**

* čl. 39 st. 2: "Visokoškolska ustanova može početi da radi i obavlja djelatnost visokog obrazovanja nakon
  upisa u Registar iz stava 1. ovog člana." čl. 68 st. 1: "Status studenta stiče se upisom na odgovarajući
  studijski program visokoškolske ustanove."
* čl. 68 st. 7: "Studentu koji je upisan na visokoškolsku ustanovu izdaje se studentska knjižica – indeks."
* čl. 16 st. 4: "Za kratki program studija iz stava 2. ovog člana visokoškolska ustanova izdaje certifikat o
  završenom kratkom programu studija i stečenim kompetencijama."
* čl. 114 st. 9: "Visokoškolska ustanova izdaje uvjerenje o stečenom zvanju do izdavanja diplome …"; st. 10:
  "Uvjerenje iz stava 9. ovog člana izdaje se u roku od sedam dana od dana završetka ciklusa studija …"

**The collision.** An institution entered in the Register six months ago, licensed and working (čl. 39
st. 2), not accredited (under čl. 40 st. 1 it applies for accreditation only after two years), enrols a
student. The law requires it to issue the student an indeks (čl. 68 st. 7) and forbids it, as a
non-accredited institution, to issue any public document, the indeks being one (čl. 40 st. 3, čl. 114 st. 2
t. 1). The same holds for the certificate of a short programme (one to two years, čl. 16 st. 2) and for the
certificate of the title of a one-year second cycle (čl. 16 st. 5), both of which can be completed before
accreditation. Norms of one act whose conditions cross, no clause on priority: genuine
(`unsettled_within_act_of_incomparable`).

**Readings.**

* 'Akreditovane' in čl. 40 st. 3 is the accreditation of čl. 40 st. 1 (by the Agency, on the institution's
  request after the licence). The external evaluation "u svrhu početne akreditacije" (čl. 36 st. 4, čl. 37)
  ends in a report recommending the licence (čl. 37 st. 3), not in an accreditation, and čl. 40 st. 1 asks
  the licensed institution to seek accreditation afterwards. A licensed, registered institution is not yet
  accredited.
* Whatever čl. 40 st. 1 means for an earlier request (the claim reads it as no request before two years),
  the witness needs only that the institution is not yet accredited while it works and enrols lawfully.
* The passive 'izdaje se' of čl. 68 st. 7 is read as a duty of the institution where the student is
  enrolled (čl. 114 st. 1: the institution issues public documents).
-/

namespace BihLaw.Findings.Bih0336CrossCheck

open BihLaw

/-- The documents at issue. -/
inductive Doc where
  /-- studentska knjižica – indeks (čl. 114 st. 2 t. 1) -/
  | indeks
  /-- certifikat o završenom kratkom programu studija (čl. 114 st. 2 t. 9) -/
  | shortCertificate
  /-- uvjerenje o stečenom zvanju (čl. 114 st. 2 t. 5) -/
  | titleCertificate
  /-- a paper that is not a public document of čl. 114 st. 2 -/
  | other
  deriving Repr, DecidableEq

/-- čl. 114 st. 2: the document is a public document in the sense of the law. -/
def Doc.isPublic : Doc → Bool
  | .other => false
  | _ => true

/-- A higher-education institution and a student, at the moment a document is due. -/
structure Situation where
  /-- entered in the Register on the basis of its licence (čl. 39 st. 1, 2) -/
  registered : Bool
  /-- accredited under čl. 40 st. 1 -/
  accredited : Bool
  /-- months since the entry in the Register -/
  monthsSinceRegistration : Nat
  /-- čl. 135: the standards and the quality-assurance law of čl. 37 and 40 are in force -/
  newRegimeInForce : Bool
  /-- the student is enrolled in a study programme of the institution (čl. 68 st. 1) -/
  enrolled : Bool
  /-- the student completed a short programme (čl. 16 st. 2) -/
  shortProgrammeCompleted : Bool
  /-- the student completed a cycle of study (čl. 114 st. 9) -/
  cycleCompleted : Bool
  /-- the document in question -/
  doc : Doc
  deriving Repr, DecidableEq

/-- Whether the institution issues the document. -/
structure Conduct where
  issue : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- čl. 135: before the standards and the quality-assurance law enter into force, the earlier law's
provisions apply instead. -/
def transitional : Exception Situation :=
  { source := src "čl. 135", holds := fun s => s.newRegimeInForce = false }

/-- čl. 40 st. 3 with čl. 114 st. 2: "Javne isprave mogu izdavati samo akreditovane visokoškolske
ustanove." Conditions: a public document, an institution not accredited. Exception: čl. 135. Duty: do not
issue it. -/
def onlyAccredited : Norm Situation Conduct :=
  { source := src "čl. 40 st. 3",
    scope := fun s => s.doc.isPublic = true ∧ s.accredited = false,
    exceptions := [transitional],
    deontic := .duty fun _ c => c.issue = false }

/-- čl. 68 st. 7 (with čl. 39 st. 2, čl. 68 st. 1): "Studentu koji je upisan na visokoškolsku ustanovu
izdaje se studentska knjižica – indeks." Conditions: a registered institution, an enrolled student, the
indeks. Duty: issue it. -/
def issueIndeks : Norm Situation Conduct :=
  { source := src "čl. 68 st. 7",
    scope := fun s => s.registered = true ∧ s.enrolled = true ∧ s.doc = .indeks,
    deontic := .duty fun _ c => c.issue = true }

/-- čl. 16 st. 4: "Za kratki program studija … visokoškolska ustanova izdaje certifikat o završenom kratkom
programu studija i stečenim kompetencijama." Conditions: a registered institution, a student who completed a
short programme, the certificate. Duty: issue it. -/
def issueShortCertificate : Norm Situation Conduct :=
  { source := src "čl. 16 st. 4",
    scope := fun s => s.registered = true ∧ s.shortProgrammeCompleted = true ∧ s.doc = .shortCertificate,
    deontic := .duty fun _ c => c.issue = true }

/-- čl. 114 st. 9, 10: "Visokoškolska ustanova izdaje uvjerenje o stečenom zvanju do izdavanja diplome …",
"u roku od sedam dana od dana završetka ciklusa studija". Conditions: a registered institution, a student who
completed a cycle, the certificate. Duty: issue it (within the seven days). -/
def issueTitleCertificate : Norm Situation Conduct :=
  { source := src "čl. 114 st. 10",
    scope := fun s => s.registered = true ∧ s.cycleCompleted = true ∧ s.doc = .titleCertificate,
    deontic := .duty fun _ c => c.issue = true }

/-- An institution registered six months ago, not accredited, after the transitional period; an enrolled
student who is due the indeks. -/
def witness : Situation :=
  { registered := true, accredited := false, monthsSinceRegistration := 6, newRegimeInForce := true,
    enrolled := true, shortProgrammeCompleted := false, cycleCompleted := false, doc := .indeks }

/-- The exception of čl. 135 does not hold once the new regime is in force. -/
theorem onlyAccredited_applies {s : Situation} (hp : s.doc.isPublic = true) (ha : s.accredited = false)
    (hn : s.newRegimeInForce = true) : onlyAccredited.applies s := by
  refine ⟨⟨hp, ha⟩, ?_⟩
  intro e he
  simp only [onlyAccredited, List.mem_singleton] at he
  subst he
  simp [transitional, hn]

theorem collide : Collide onlyAccredited issueIndeks witness := by
  refine ⟨onlyAccredited_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  exact Bool.false_ne_true (h1.symm.trans h2)

/-- The institution may not issue the indeks (čl. 40 st. 3), and must (čl. 68 st. 7). -/
theorem conflict : GenuineConflict onlyAccredited issueIndeks :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with registered := false }) ⟨rfl, rfl⟩ (by simp [issueIndeks, issueShortCertificate, issueTitleCertificate]))
      (not_moreSpecific_of (t := { witness with accredited := true }) ⟨rfl, rfl, rfl⟩ (by simp [onlyAccredited]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A one-year short programme completed before accreditation. -/
def witnessShort : Situation :=
  { witness with monthsSinceRegistration := 13, shortProgrammeCompleted := true, doc := .shortCertificate }

theorem conflict_short_certificate : GenuineConflict onlyAccredited issueShortCertificate :=
  ⟨witnessShort,
    ⟨onlyAccredited_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun c ⟨h1, h2⟩ => Bool.false_ne_true (h1.symm.trans h2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witnessShort with registered := false }) ⟨rfl, rfl⟩ (by simp [issueIndeks, issueShortCertificate, issueTitleCertificate]))
      (not_moreSpecific_of (t := { witnessShort with accredited := true }) ⟨rfl, rfl, rfl⟩ (by simp [onlyAccredited]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A one-year second cycle (60 ECTS, čl. 16 st. 5) completed before accreditation. -/
def witnessTitle : Situation :=
  { witness with monthsSinceRegistration := 13, cycleCompleted := true, doc := .titleCertificate }

theorem conflict_title_certificate : GenuineConflict onlyAccredited issueTitleCertificate :=
  ⟨witnessTitle,
    ⟨onlyAccredited_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun c ⟨h1, h2⟩ => Bool.false_ne_true (h1.symm.trans h2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witnessTitle with registered := false }) ⟨rfl, rfl⟩ (by simp [issueIndeks, issueShortCertificate, issueTitleCertificate]))
      (not_moreSpecific_of (t := { witnessTitle with accredited := true }) ⟨rfl, rfl, rfl⟩ (by simp [onlyAccredited]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: an accredited institution issues the indeks and honours both. -/
theorem no_collision_accredited :
    ¬ Collide onlyAccredited issueIndeks { witness with accredited := true } := by
  intro ⟨h, _, _⟩
  exact absurd h.1.2 (by decide)

/-- Control: before the new regime is in force, čl. 135 takes the case out of čl. 40 st. 3. -/
theorem no_collision_transitional :
    ¬ Collide onlyAccredited issueIndeks { witness with newRegimeInForce := false } :=
  not_collide_of_defeated_left ⟨transitional, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0336CrossCheck
