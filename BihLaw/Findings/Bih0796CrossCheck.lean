import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0796, cross-check (MH-1139)

Second formalization, written without reading `BihLaw.Findings.Bih0796` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1139 and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/` (Narodne novine Županije Zapadnohercegovačke 10/09).

**The texts.**

* Čl. 20 st. 1: an institution may start work "ako ispunjava kriterije i standarde i normative za visoko obrazovanje …".
* Čl. 20 st. 2: a university may start work "ako ispunjava kadrovske uvjete i ima u radnom odnosu najmanje dvije trećine
  od ukupnog broja nastavnika potrebnih za izvođenje nastave na obveznim nastavnim predmetima … osim na umjetničkim
  akademijama", a 'visoka škola' with at least one third.
* Čl. 20 st. 3: "Izuzetno za studij medicinske skupine znanosti, broj angažiranih uposlenika iz zdravstvene institucije
  … ulazi u broj nastavnika iz stavka (2)".
* Čl. 20 st. 4: "Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne isprave."
* Čl. 20 st. 5: a university with at least one third, or a 'visoka škola' with at least one quarter, of the teachers "može
  se izdati rješenje o odobrenju obavljanja djelatnosti visokog obrazovanja i dozvola za rad, uz uvjet da u razdoblju od
  pet godina zapošljava nastavnike do potrebnog broja …".
* Čl. 39 st. 2: "Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog
  programa …"
* Čl. 41 st. 1: "Javne isprave iz članka 39. ovog zakona, izdane od strane visokoškolske ustanove koja … nema dozvolu za
  rad na području Županije …, pravno su ništavne."
* Čl. 160 takes theological faculties, schools and academies out of the law.

**Readings.**

* St. 4, 'uvjete iz stavka (1), (2) i (3)': all of them are required, so failing one is enough for the ban. St. 3 is no
  condition of its own but a way to count the teachers of st. 2. On the narrower reading (the ban needs st. 1 and st. 2
  both failed) the collision remains for an institution that fails both and still has its licence, e.g. during the
  period čl. 23 st. 2 gives it to remedy the defects (`conflict_narrow_reading`).
* St. 5 lets the institution work without the teachers of st. 2; it does not say that it then fulfils st. 2, nor that
  st. 4 does not apply to it. It is therefore no exception to st. 4. Were it read as one, the claim's case would be
  gone (`no_conflict_if_st5_lifts_ban`): the finding rests on st. 5 being silent on public documents.
* Čl. 39 st. 2 binds every licensed 'visokoškolska ustanova'. Čl. 41 st. 1 confirms that the line it draws for
  these very documents is the licence, not the number of teachers: it voids only those of an institution without one.
* Specialis: the ban covers every public document, asked for or not, of an understaffed institution; the duty covers
  a request to any licensed institution. The conditions cross, and neither paragraph says that it gives way.

**The witness.** A licensed university (not an art academy) needs 90 teachers and employs 40 (a third is 30, two thirds 60);
it meets the standards of st. 1. A student asks for a public document on the part of the programme completed.
-/

namespace BihLaw.Findings.Bih0796CrossCheck

open BihLaw

inductive Kind where
  | university
  | visokaSkola
  deriving DecidableEq, Repr

/-- An institution, and a public document in question. -/
structure Situation where
  kind : Kind
  /-- teachers needed for the compulsory subjects in all cycles (čl. 20 st. 2) -/
  needed : Nat
  /-- of them, employed ('u radnom odnosu') -/
  employed : Nat
  /-- staff of a health institution engaged by contract in teaching (st. 3) -/
  healthStaff : Nat
  /-- 'studij medicinske skupine znanosti' (st. 3) -/
  medical : Bool
  /-- 'umjetnička akademija', outside the share of st. 2 -/
  artAcademy : Bool
  /-- it meets the criteria, standards and norms of st. 1 -/
  meetsStandards : Bool
  /-- it has a licence ('dozvola za rad', čl. 21, 28, 41) -/
  licensed : Bool
  /-- a student has asked for the document ('Na zahtjev studenta') -/
  requested : Bool
  /-- the document is on the completed part of the study programme -/
  onCompletedPart : Bool
  /-- a theological faculty, school or academy (čl. 160) -/
  theological : Bool
  deriving DecidableEq, Repr

/-- What the institution does with the public document. -/
inductive Conduct where
  | issues
  | doesNotIssue
  deriving DecidableEq, Repr

/-- The number of teachers counted, with the health staff of st. 3 for medical studies. -/
def counted (s : Situation) : Nat :=
  if s.medical then s.employed + s.healthStaff else s.employed

/-- St. 2 with st. 3: two thirds of the teachers at a university, one third at a 'visoka škola'; not at art academies. -/
def EnoughTeachers (s : Situation) : Prop :=
  s.artAcademy = true ∨
    match s.kind with
    | .university => 2 * s.needed ≤ 3 * counted s
    | .visokaSkola => s.needed ≤ 3 * counted s

/-- St. 5: below the share of st. 2, but at least one third (university) or one quarter ('visoka škola'). -/
def St5Case (s : Situation) : Prop :=
  ¬ EnoughTeachers s ∧
    match s.kind with
    | .university => s.needed ≤ 3 * counted s
    | .visokaSkola => s.needed ≤ 4 * counted s

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article }

/-- Čl. 160: "Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije." -/
def theologicalOut : Exception Situation where
  source := src "čl. 160"
  holds s := s.theological = true

/-- Čl. 20 st. 4: "Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne
isprave." -/
def ban : Norm Situation Conduct where
  source := src "čl. 20 st. 4"
  enacted := 20090714
  scope s := ¬ (s.meetsStandards = true ∧ EnoughTeachers s)
  exceptions := [theologicalOut]
  deontic := .duty fun _ c => c = .doesNotIssue

/-- Čl. 39 st. 2: "Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog
programa"; the institution is a licensed one (čl. 41 st. 1). -/
def issueOnRequest : Norm Situation Conduct where
  source := src "čl. 39 st. 2"
  enacted := 20090714
  scope s := s.licensed = true ∧ s.requested = true ∧ s.onCompletedPart = true
  exceptions := [theologicalOut]
  deontic := .duty fun _ c => c = .issues

def witness : Situation :=
  { kind := .university, needed := 90, employed := 40, healthStaff := 0, medical := false, artAcademy := false
    meetsStandards := true, licensed := true, requested := true, onCompletedPart := true, theological := false }

/-- The witness is an institution čl. 20 st. 5 lets the Ministry license. -/
theorem witness_st5 : St5Case witness := by
  simp [St5Case, EnoughTeachers, counted, witness]

/-- The same institution without a request: only the ban's conditions hold. -/
def noRequest : Situation := { witness with requested := false }

/-- A fully staffed institution asked for the document: only the duty's conditions hold. -/
def staffed : Situation := { witness with employed := 60 }

/-- A licensed university with 40 of the 90 teachers it needs is asked by a student for a public document on the completed
part of the programme: čl. 39 st. 2 has it issue the document, čl. 20 st. 4 forbids it. One act, crossing conditions,
no clause on priority. -/
theorem conflict : GenuineConflict ban issueOnRequest := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact ⟨by simp [ban, EnoughTeachers, counted, witness], by simp [ban, theologicalOut, witness]⟩
  · exact ⟨by simp [issueOnRequest, witness], by simp [issueOnRequest, theologicalOut, witness]⟩
  · intro c h
    have h1 : c = .doesNotIssue := h.1
    have h2 : c = .issues := h.2
    rw [h1] at h2
    cases h2
  · exact not_moreSpecific_of (t := noRequest)
      (by simp [ban, EnoughTeachers, counted, noRequest, witness]) (by simp [issueOnRequest, noRequest])
  · exact not_moreSpecific_of (t := staffed)
      (by simp [issueOnRequest, staffed, witness]) (by simp [ban, EnoughTeachers, counted, staffed, witness])

/-- The ban on the narrower reading: only an institution that fails st. 1 and st. 2 both. -/
def banNarrow : Norm Situation Conduct :=
  { ban with scope := fun s => s.meetsStandards = false ∧ ¬ EnoughTeachers s }

/-- On the narrower reading of st. 4 the collision remains, for a licensed institution that fails both conditions. -/
theorem conflict_narrow_reading : GenuineConflict banNarrow issueOnRequest := by
  refine ⟨{ witness with meetsStandards := false }, ⟨?_, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact ⟨by simp [banNarrow, EnoughTeachers, counted, witness], by simp [banNarrow, ban, theologicalOut, witness]⟩
  · exact ⟨by simp [issueOnRequest, witness], by simp [issueOnRequest, theologicalOut, witness]⟩
  · intro c h
    have h1 : c = .doesNotIssue := h.1
    have h2 : c = .issues := h.2
    rw [h1] at h2
    cases h2
  · exact not_moreSpecific_of (t := { noRequest with meetsStandards := false })
      (by simp [banNarrow, EnoughTeachers, counted, noRequest, witness]) (by simp [issueOnRequest, noRequest])
  · exact not_moreSpecific_of (t := staffed)
      (by simp [issueOnRequest, staffed, witness]) (by simp [banNarrow, staffed, witness])

/-- The reading not adopted: st. 5, once a licence is given under it, lifts the ban of st. 4. -/
def banLifted : Norm Situation Conduct :=
  { ban with exceptions := [theologicalOut,
      { source := src "čl. 20 st. 5", holds := fun s => s.licensed = true ∧ s.meetsStandards = true ∧ St5Case s }] }

/-- Control: if st. 5 were an exception to st. 4, nothing would collide at an institution licensed under it. -/
theorem no_conflict_if_st5_lifts_ban (s : Situation) (hl : s.licensed = true) (hm : s.meetsStandards = true)
    (h5 : St5Case s) : ¬ GenuineConflictAt banLifted issueOnRequest s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), hl, hm, h5⟩)

end BihLaw.Findings.Bih0796CrossCheck
