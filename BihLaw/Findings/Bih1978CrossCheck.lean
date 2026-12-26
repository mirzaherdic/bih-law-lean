import BihLaw.Defeasible

/-!
# BIH-1978, cross-check (MH-1763)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A municipality posts a person who has not passed the special exam to the post of registrar. The minister's rulebook
lets that person do a registrar's work on the strength of the posting until the exam is passed; the law on registers
lets only a person who has passed it, and whom the mayor has then authorised, do that work.
-/

namespace BihLaw.Findings.Bih1978CrossCheck

/-- A person at the post of registrar, on the day an entry is to be made. -/
structure Situation where
  /-- works in the municipal or city service competent for the registers (law čl. 7, čl. 9 st. 1; rulebook čl. 1) -/
  inRegistryService : Bool
  /-- posted to the post of registrar by a decision on the posting ('rješenje o rasporedu na radno mjesto') -/
  postedAsRegistrar : Bool
  /-- that decision authorised the person to do a registrar's work -/
  postingAuthorises : Bool
  /-- whole months since the posting -/
  monthsSincePosting : Nat
  /-- has at least secondary education, IV degree (law čl. 10 st. 1 tač. 1) -/
  secondaryEducation : Bool
  /-- has passed the special exam for registrars -/
  examPassed : Bool
  /-- the mayor has issued the special authorisation of čl. 9 st. 2 of the law -/
  mayorAuthorised : Bool
  /-- was already doing a registrar's work on the day the law entered into force (11 May 2012) -/
  inPostWhenLawEntered : Bool
  /-- whole months since the law entered into force -/
  monthsSinceLaw : Nat

/-- What the person does with the registers. -/
structure Conduct where
  /-- enters data in the registers ('upisivanje podataka u matične knjige', law čl. 9 st. 3) -/
  entersData : Bool
  /-- signs the acts a registrar signs ('potpisivanje akata', čl. 9 st. 3) -/
  signsActs : Bool

/-- A registrar's work: what the special authorisation is about (law čl. 9 st. 3). -/
def DoesRegistrarsWork (c : Conduct) : Prop := c.entersData = true ∨ c.signsActs = true

def rulebookSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara"
  gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17"
  article := article

def lawSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o matičnim knjigama"
  gazette := "Službene novine Federacije BiH 37/12, 80/14"
  article := article

/-- Čl. 16: 'Posebno ovlaštenje za obavljanje poslova vođenja matičnih knjiga kandidat stiče kada položi poseban
stručni ispit za matičara … i općinski načelnik, odnosno gradonačelnik donese rješenje u skladu sa članom 9. stav 2.
Zakona, a do tada važi ovlaštenje za obavljanje poslova matičara koje je matičar (kandidat) imao na osnovu rješenja o
rasporedu na radno mjesto.'

Who such a candidate is, čl. 2 st. 3 says: 'Poseban ispit se može polagati prije zasnivanja radnog odnosa za poslove
matičara ili nakon zasnivanja radnog odnosa i raspoređivanja i postavljenja na radno mjesto matičara, s tim što se u
ovom slučaju ispit mora položiti u roku od šest mjeseci od dana postavljenja na radno mjesto matičara.'
Čl. 16 names no time limit; the six months are taken as one here, the narrower reading. -/
def worksOnUnderPosting : Norm Situation Conduct where
  source := rulebookSource "čl. 16, čl. 2 st. 3"
  enacted := 20141018
  scope s := s.inRegistryService = true ∧ s.postedAsRegistrar = true ∧ s.postingAuthorises = true ∧
    ¬ (s.examPassed = true ∧ s.mayorAuthorised = true) ∧ s.monthsSincePosting < 6
  deontic := .permission fun _ c => DoesRegistrarsWork c

/-- Čl. 80: 'Matičari i druga službena lica … koji se na dan stupanja na snagu ovog zakona zateknu na poslovima vođenja
matičnih knjiga nastavljaju obavljati te poslove …, s tim što su dužni položiti poseban stručni ispit … u roku od dvije
godine od dana stupanja na snagu ovog zakona.' The law's only exception from the exam, for those found in the post. -/
def foundInPost : Exception Situation where
  source := lawSource "čl. 80"
  holds s := s.inPostWhenLawEntered = true ∧ s.monthsSinceLaw < 24

/-- Čl. 9 st. 1: 'Poslove neposrednog vođenja matičnih knjiga … obavljaju službena lica sa posebnim ovlaštenjem -
matičar'. St. 2: 'Posebno ovlaštenje iz stava 1. ovog člana utvrđuje se rješenjem koje donosi općinski načelnik, odnosno
gradonačelnik nakon što matičar položi poseban stručni ispit za matičara iz člana 10. stav 1. tačka 2) ovog zakona'.
Čl. 10 st. 1: 'Matičar, u smislu ovog zakona, može biti lice koje … ispunjava sljedeće posebne uvjete i to: 1) ima
najmanje srednju stručnu spremu - IV stepen, 2) ima položen posebni stručni ispit za matičara kao uvjet za dobijanje
ovlaštenja za obavljanje poslova matičara iz člana 9. stav 2. ovog zakona'.

A person in the registry service who lacks one of these does no registrar's work. -/
def onlyWithExam : Norm Situation Conduct where
  source := lawSource "čl. 9 st. 2, čl. 10 st. 1 tač. 2"
  enacted := 20120511
  scope s := s.inRegistryService = true
  exceptions := [foundInPost]
  deontic := .duty fun s c => DoesRegistrarsWork c →
    s.secondaryEducation = true ∧ s.examPassed = true ∧ s.mayorAuthorised = true

/-- Posted two months ago, in 2016, with secondary education and without the exam. -/
def newRegistrar : Situation where
  inRegistryService := true
  postedAsRegistrar := true
  postingAuthorises := true
  monthsSincePosting := 2
  secondaryEducation := true
  examPassed := false
  mayorAuthorised := false
  inPostWhenLawEntered := false
  monthsSinceLaw := 48

theorem law_applies : onlyWithExam.applies newRegistrar := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases he with
  | head => intro h; exact absurd h.1 (by decide)
  | tail _ h => cases h

/-- A person first posted as registrar in 2016 (`newRegistrar`), so not one of those čl. 80 of the law found in the post,
makes an entry two months later without the exam. Čl. 16 of the rulebook says the authorisation from the posting holds
until the exam is passed; čl. 9 and 10 of the law give the authorisation only after the exam. A bylaw against the law it
was issued under: higher rank decides which to apply and does not reconcile them. -/
theorem conflict : GenuineConflict worksOnUnderPosting onlyWithExam := by
  refine ⟨newRegistrar, ⟨?_, law_applies, ⟨true, true⟩, Or.inl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by simp [newRegistrar], by decide⟩
  · intro h
    exact absurd (h (Or.inl rfl)).2.1 (by decide)

/-- Control: those found in the post when the law entered into force are no case of the conflict for two years. -/
theorem no_conflict_found_in_post (s : Situation) (h : s.inPostWhenLawEntered = true) (h' : s.monthsSinceLaw < 24) :
    ¬ GenuineConflictAt worksOnUnderPosting onlyWithExam s :=
  not_genuine_of_defeated (Or.inr ⟨foundInPost, List.Mem.head _, h, h'⟩)

/-- Control: a person posted without the exam who leaves the entries and signatures to others breaks neither norm. -/
theorem waiting_complies (s : Situation) :
    DoesRegistrarsWork ⟨false, false⟩ → s.secondaryEducation = true ∧ s.examPassed = true ∧ s.mayorAuthorised = true := by
  intro h
  rcases h with h | h <;> cases h

end BihLaw.Findings.Bih1978CrossCheck
