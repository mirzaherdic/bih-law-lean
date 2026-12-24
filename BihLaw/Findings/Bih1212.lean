import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1212 (rejected): the document after a publicly valid non-formal programme in Kanton Sarajevo: a public document (Zakon o obrazovanju odraslih čl. 12 st. 3, čl. 55 st. 2, čl. 56 st. 2) vs a certificate without that status (čl. 56 st. 4)

Formalized in MH-962. Zakon o obrazovanju odraslih, Službene novine Kantona Sarajevo 40/15, 40/20.

* Čl. 12 st. 2: 'Odrasli mogu stjecati znanja, vještine i kompetencije po donesenom, odnosno odobrenom programu obrazovanja ili dijelu tog
  programa, u skladu sa ovim zakonom.' St. 3: 'Obrazovanje stečeno u smislu stava (2) ovog člana, nakon provjere od strane ovlaštene
  ustanove je javno važeće obrazovanje i dokazuje se javnom ispravom.'
* Čl. 56 st. 4: 'Polaznicima programa neformalnog obrazovanja, nakon završetka programa i provjere znanja, vještina i sposobnosti,
  organizator obrazovanja o tome izdaje uvjerenje/potvrdu/certifikat/drugu ispravu, koja nema status javne isprave.'
* Čl. 56 st. 6: knowledge from non-formal education, 'koje su provjerene i potvrđene kroz proces validacije', is recognised 'izdavanjem javne
  isprave o stečenim kompetencijama, odnosno stečenim kvalifikacijama'.
* Čl. 55 st. 2: 'Polazniku koji uspješno završi Program obrazovanja izdaju se javna isprava u skladu sa ovim zakonom.'
* Čl. 56 st. 2: 'Nakon završetka formalnih programa obrazovanja odraslih: … polaznicima se izdaju javne isprave …'

**Why the finding is rejected.**
1. Čl. 12 st. 3 and čl. 56 st. 4 speak of two documents. St. 4 is the organiser's certificate of the completed course and its check ('o
   tome'). Čl. 12 st. 3 is the proof of education an authorised institution has checked, and čl. 56 st. 6 says how non-formal learning gets
   there: validation, then a public document. Čl. 40 st. 2 has the same second step for training at an employer. Čl. 12 st. 3 does not say
   that the organiser issues the document or that it is the course certificate. A participant can hold both, also where the organiser is
   itself the authorised institution, so nobody is under rules that cannot both be met (`no_collision`).
2. Čl. 55 st. 2 covers every programme that is successfully completed and sends to the rest of the law for the document. For non-formal
   programmes čl. 56 st. 4 is the narrower rule of the same act (`settled`).
3. Čl. 56 st. 2 names only formal programmes (`apart_from_formal`). That it lists 'osposobljavanje' and 'usavršavanje', which čl. 10 st. 3
   and čl. 37 count as non-formal, is loose drafting on which programmes are formal, not a second rule for a non-formal one.

The candidate took one document to be meant everywhere; then čl. 12 st. 3 and čl. 56 st. 4 do collide (`collide_if_one_document`).
-/

namespace BihLaw.Findings.Bih1212

/-- A participant who has completed a programme of adult education. -/
structure Participant where
  /-- A programme of formal education (čl. 9), not non-formal (čl. 10). -/
  formal : Bool
  /-- The programme was adopted or approved under the law (čl. 12 st. 2). -/
  approvedProgramme : Bool
  /-- The organiser checked the knowledge at the end and the participant passed. -/
  passed : Bool
  /-- An authorised institution, the organiser or another, has checked what was learned (čl. 12 st. 3). -/
  authorisedCheck : Bool

inductive Status where
  | publicDocument
  | notPublic
  deriving DecidableEq, Repr

/-- The documents the participant is given. -/
structure Papers where
  /-- The organiser's certificate of the completed course and its check. -/
  courseCertificate : Option Status
  /-- The proof of the education after the authorised institution's check. -/
  proofOfEducation : Option Status

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article := article }

/-- Čl. 12 st. 3 with st. 2 (quoted above). -/
def publicProof : Norm Participant Papers :=
  { source := law "čl. 12 st. 3"
    scope := fun s => s.approvedProgramme = true ∧ s.authorisedCheck = true
    deontic := .duty fun _ c => c.proofOfEducation = some .publicDocument }

/-- Čl. 56 st. 4 (quoted above). -/
def plainCertificate : Norm Participant Papers :=
  { source := law "čl. 56 st. 4"
    scope := fun s => s.formal = false ∧ s.passed = true
    deontic := .duty fun _ c => c.courseCertificate = some .notPublic }

/-- Čl. 55 st. 2 (quoted above), read of the document on the completed course. -/
def anyProgramme : Norm Participant Papers :=
  { source := law "čl. 55 st. 2"
    scope := fun s => s.passed = true
    deontic := .duty fun _ c => c.courseCertificate = some .publicDocument }

/-- Čl. 56 st. 2 (quoted above). -/
def formalProgramme : Norm Participant Papers :=
  { source := law "čl. 56 st. 2"
    scope := fun s => s.formal = true
    deontic := .duty fun _ c => c.courseCertificate = some .publicDocument }

/-- The course certificate without public status and the public document after the authorised check honour both paragraphs. -/
theorem no_collision (s : Participant) : ¬ Collide publicProof plainCertificate s :=
  fun ⟨_, _, h⟩ => h ⟨some .notPublic, some .publicDocument⟩ ⟨rfl, rfl⟩

/-- The rejection of BIH-1212 for the pair of its title. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt publicProof plainCertificate s :=
  fun s h => no_collision s h.1

/-- A participant of an approved non-formal welding course who passed the check, the training centre being authorised. -/
def welder : Participant := { formal := false, approvedProgramme := true, passed := true, authorisedCheck := true }

/-- Both paragraphs govern the welder (the theorem above is not vacuous). -/
theorem both_apply : publicProof.applies welder ∧ plainCertificate.applies welder :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩

/-- Čl. 56 st. 4 is the special rule against čl. 55 st. 2. -/
theorem settled : Settled plainCertificate anyProgramme :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { welder with formal := true }, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 56 st. 2 and st. 4 have no case in common. -/
theorem apart_from_formal (s : Participant) : ¬ Collide formalProgramme plainCertificate s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.1.symm.trans ha.1)

/-- The candidate's reading, not taken: the proof of čl. 12 st. 3 is the organiser's course certificate itself. -/
def publicProofSameDocument : Norm Participant Papers :=
  { publicProof with
    deontic := .duty fun _ c => c.proofOfEducation = some .publicDocument ∧ c.courseCertificate = c.proofOfEducation }

theorem collide_if_one_document : Collide publicProofSameDocument plainCertificate welder :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨⟨h1, h2⟩, h3⟩ => Status.noConfusion (Option.some.inj ((h2.trans h1).symm.trans h3))⟩

end BihLaw.Findings.Bih1212
