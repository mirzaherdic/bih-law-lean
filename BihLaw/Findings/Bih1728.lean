import BihLaw.Defeasible

/-!
# BIH-1728 (rejected): an incomplete application for a travel document: refused (state Zakon o putnim ispravama čl. 21 st. 1 tač. 1), and first sent back for correction (state Zakon o upravnom postupku čl. 60 st. 1)

* Zakon o putnim ispravama Bosne i Hercegovine (ZPI; Službeni glasnik BiH 4/97 … 60/13) čl. 21 st. 1 tač. 1: 'Zahtjev za izdavanje putne
  isprave odbiće se podnosiocu zahtjeva u slijedećim slučajevima: 1. ako podnosilac ne dostavi ispravno popunjen zahtjev sa priloženim
  dokumentima propisanim članom 19. Ovog zakona;'
* Zakon o upravnom postupku (ZUP; Službeni glasnik BiH 29/02 … 53/16) čl. 60 st. 1: 'Ako podnesak sadrži koji formalni nedostatak … ili je
  podnesak nerazumljiv ili nepotpun, ne može se samo zbog toga odbaciti. Organ … dužan je učiniti one radnje koje će osigurati da se
  nedostaci otklone i odredit će podnosiocu rok u kome je dužan to učiniti.' St. 2: 'Ako podnosilac ne otkloni nedostatke u određenom roku,
  pa se usljed toga ne može po podnesku postupati, smatrat će se da podnesak nije ni podnesen.'
* ZUP čl. 3: 'U upravnim oblastima za koje je zakonom propisan poseban postupak, postupa se po odredbama tog zakona, s tim da se po
  odredbama ovog zakona postupa u svim pitanjima koja nisu uređena posebnim zakonom.'

Formalized in MH-1269.

**No collision.** ZPI čl. 21 says what happens when the applicant does not supply the documents, not that the body must refuse before asking for
them. It says nothing of correction, and what a special law leaves open the ZUP governs (čl. 3). A body that sets the term and refuses
when the documents still do not come honours both (`no_collision`, `not_genuine`).

**The other readings give no finding either.**
* If čl. 21 meant refusal at once, it would itself regulate the incomplete application, and ZUP čl. 3 leaves such a question to the special law
  (`not_genuine_if_at_once`).
* After the term has passed, ZUP čl. 60 st. 2 treats the application as not filed and ZPI čl. 21 refuses it. That question, the
  outcome, is regulated by the special law, so čl. 3 takes it out of st. 2 (`not_genuine_outcome`). ZUP čl. 128 st. 3 agrees: when the party does
  not supply proof, the body decides 'prema materijalnom propisu'.

A situation is an application before a body of BiH (ZUP čl. 1 st. 1): the state ZUP does not bind the bodies of the entities.
-/

namespace BihLaw.Findings.Bih1728

open BihLaw

/-- A submission before a body of BiH. -/
structure Submission where
  /-- an application for a travel document -/
  forTravelDocument : Bool
  /-- not properly filled in, or without the prescribed documents -/
  incomplete : Bool
  deriving Repr

/-- The first thing the body does with an incomplete submission. -/
inductive First where
  | setTerm
  | refuseAtOnce
  | dismissAtOnce
  deriving DecidableEq, Repr

/-- What it does if the defect is not removed within the term. -/
inductive Then where
  | refuse
  | treatAsNotFiled
  deriving DecidableEq, Repr

structure Handling where
  first : First
  ifNotCorrected : Then
  deriving DecidableEq, Repr

def zpiSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article := "čl. 21 st. 1 tač. 1" }

def zupSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- ZPI čl. 21 st. 1 tač. 1 (quoted above). Conditions encoded: an application for a travel document, incomplete. Compliant: it is refused
if the applicant does not supply what is missing, at once or after a term. -/
def refusal : Norm Submission Handling :=
  { source := zpiSrc
    scope := fun s => s.forTravelDocument = true ∧ s.incomplete = true
    deontic := .duty fun _ h => h.first = .refuseAtOnce ∨ (h.first = .setTerm ∧ h.ifNotCorrected = .refuse) }

/-- ZUP čl. 60 st. 1 (quoted above). Condition encoded: an incomplete submission. Compliant: the body sets a term for correction. -/
def correction : Norm Submission Handling :=
  { source := zupSrc "čl. 60 st. 1"
    scope := fun s => s.incomplete = true
    deontic := .duty fun _ h => h.first = .setTerm }

/-- Setting the term, and refusing when it passes in vain, honours both. -/
theorem no_collision (s : Submission) : ¬ Collide refusal correction s :=
  fun ⟨_, _, h⟩ => h ⟨.setTerm, .refuse⟩ ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩

/-- **BIH-1728 is no conflict.** -/
theorem not_genuine : ¬ GenuineConflict refusal correction :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- ZUP čl. 3 (quoted above), for a question the travel documents law regulates. -/
def specialProcedure : Exception Submission :=
  { source := zupSrc "čl. 3", holds := fun s => s.forTravelDocument = true }

/-- ZPI čl. 21 under the reading **not** taken: the application is refused at once. -/
def refusalAtOnce : Norm Submission Handling :=
  { refusal with deontic := .duty fun _ h => h.first = .refuseAtOnce }

/-- ZUP čl. 60 st. 1 where the special law regulates what is done with an incomplete application. -/
def correctionUnlessSpecial : Norm Submission Handling :=
  { correction with exceptions := [specialProcedure] }

/-- On that reading ZUP čl. 3 leaves the question to the travel documents law. -/
theorem not_genuine_if_at_once : ¬ GenuineConflict refusalAtOnce correctionUnlessSpecial :=
  fun ⟨_, h⟩ => not_genuine_of_defeated
    (Or.inr ⟨specialProcedure, List.mem_singleton.2 rfl, h.1.1.1.1⟩) h

/-- ZUP čl. 60 st. 2 (quoted above): not corrected within the term, the submission counts as not filed; ZUP čl. 3 as exception, since the
travel documents law has its own rule on the outcome. -/
def countsAsNotFiled : Norm Submission Handling :=
  { source := zupSrc "čl. 60 st. 2"
    scope := fun s => s.incomplete = true
    exceptions := [specialProcedure]
    deontic := .duty fun _ h => h.first = .setTerm ∧ h.ifNotCorrected = .treatAsNotFiled }

theorem not_genuine_outcome : ¬ GenuineConflict refusal countsAsNotFiled :=
  fun ⟨_, h⟩ => not_genuine_of_defeated
    (Or.inr ⟨specialProcedure, List.mem_singleton.2 rfl, h.1.1.1.1⟩) h

end BihLaw.Findings.Bih1728
