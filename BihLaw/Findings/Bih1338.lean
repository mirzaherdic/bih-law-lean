import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1338 (rejected): members of the Science Council of Kanton Sarajevo: appointed by the minister (Zakon o naučnoistraživačkoj djelatnosti čl. 12 st. 1, 6) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-998; decided as its twin BIH-0992 (Zeničko-dobojski kanton).

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Kantona Sarajevo 26/16), čl. 12:
* st. 1: 'Članove Savjeta za nauku imenuje ministar u roku od tri mjeseca od dana stupanja na snagu ovog zakona.'
* st. 2: 'Za predsjednika Savjeta za nauku imenuje se kandidat sa zvanjem doktora nauka koji posjeduje iskustvo u
  multidisciplinarnim istraživanjima i međunarodno prepoznate reference …';
* st. 5: 'Savjet se sastoji od devet članova i to: a) osam članova istaknutih naučnih radnika … b) istaknuti privrednik sa
  područja Kantona.' st. 6: 'Predsjednika Savjeta za nauku imenuje i razrješava ministar'. st. 8: a rector, a dean, their
  deputies and the director of an institute or a college cannot be members.

Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (Službene novine Federacije BiH 12/03, 34/03,
65/13), čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno mora objaviti'; st. 2: 'Krajnji rok za podnošenje prijava ne smije
biti kraći od 14 dana'. čl. 12 st. 3: the responsible official will 'osigurati da se izvrši konačno imenovanje kandidata koji je
prvi na rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment without the
law's principles and provisions.

**Why the finding is rejected.** Both can be honoured (`no_collision`). Čl. 12 says who appoints, whom and by when. It does not
say how the minister finds the persons and does not exclude a competition. The federal law leaves the appointing body as it is
(čl. 18 st. 1) and counts a minister among those who make a final appointment (čl. 2 st. 1 tač. 1.3). So the minister advertises the
seats with the conditions of čl. 12 st. 2, 5 and 8 as criteria (appointments law čl. 7 st. 2), a commission ranks the applicants,
and the minister appoints the first-ranked. The three months of st. 1 leave room for the 14 days of the advertisement; no other step
of the federal law has a minimum length. An appointment without an advertisement, the candidate's witness, breaches the federal
law but is not asked for by čl. 12.

**Questions left open, on which the rejection does not rest.** Whether the Council, 'stručno i savjetodavno tijelo Ministarstva'
(čl. 11 st. 1), is a 'regulirani organ' (appointments law čl. 2 st. 1 tač. 1.5), and whether čl. 9 st. 3 ('posebni postupak izbora')
covers čl. 12. If the federal law does not reach the Council or gives way, it asks nothing here.

Only with čl. 12 read as an appointment without a competition do the norms collide (`collide_if_competition_excluded`); no
provision says so.
-/

namespace BihLaw.Findings.Bih1338

open BihLaw

/-- A new Council, with the applicants the selection commission ranked first. Persons are numbers. -/
structure Council where
  /-- who meets čl. 12 st. 5 tač. a and st. 8 -/
  scientist : Nat → Prop
  /-- who meets čl. 12 st. 5 tač. b and st. 8 -/
  businessperson : Nat → Prop
  /-- who meets the conditions for the president in čl. 12 st. 2 -/
  canPreside : Nat → Prop
  /-- the first-ranked for the eight scientists' seats; the fields are represented by the way the seats are advertised -/
  rankedScientists : List Nat
  ranked_eight : rankedScientists.length = 8
  ranked_distinct : rankedScientists.Nodup
  ranked_scientist : ∀ p ∈ rankedScientists, scientist p
  /-- the first-ranked for the businessperson's seat -/
  rankedBusiness : Nat
  ranked_business : businessperson rankedBusiness
  /-- the first-ranked for the seat advertised as the president's, with the conditions of st. 2: one of the nine seats -/
  rankedPresident : Nat
  president_member : rankedPresident ∈ rankedBusiness :: rankedScientists
  president_qualified : canPreside rankedPresident

/-- How the Council is appointed. -/
structure Appointment where
  /-- the seats were advertised and the applicants reviewed and ranked (appointments law čl. 8–12) -/
  competition : Bool
  /-- days the advertisement was open for applications -/
  openDays : Nat
  /-- days from the entry into force of the research law to the appointment -/
  appointedAfter : Nat
  byMinister : Bool
  scientists : List Nat
  business : Nat
  president : Nat

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Kantona Sarajevo 26/16", article := "čl. 12 st. 1, 2, 5, 6, 8" }

def appointmentsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 8 st. 1, 2, 12 st. 3" }

/-- What čl. 12 st. 1, 2, 5, 6 and 8 require: the minister appoints eight different scientists and a businessperson, one of the
nine as president, within three months (89 days, the shortest three months can be). The limit binds the first Council only;
setting it for every Council makes the norm stricter. -/
def ByMinister (s : Council) (c : Appointment) : Prop :=
  c.byMinister = true ∧ c.scientists.length = 8 ∧ c.scientists.Nodup ∧ (∀ p ∈ c.scientists, s.scientist p) ∧
  s.businessperson c.business ∧ c.president ∈ c.business :: c.scientists ∧ s.canPreside c.president ∧ c.appointedAfter ≤ 89

/-- Čl. 12 (quoted above), for every Council the minister appoints. -/
def ministerAppoints : Norm Council Appointment :=
  { source := ksSource
    scope := fun _ => True
    deontic := .duty fun s c => ByMinister s c }

/-- What the appointments law requires in čl. 8 st. 1, 2 and 12 st. 3: a competition open for at least 14 days before the
appointment, and the first-ranked appointed. -/
def Competed (s : Council) (c : Appointment) : Prop :=
  c.competition = true ∧ 14 ≤ c.openDays ∧ c.openDays < c.appointedAfter ∧
  c.scientists = s.rankedScientists ∧ c.business = s.rankedBusiness ∧ c.president = s.rankedPresident

/-- Appointments law čl. 8 st. 1, 2 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above). That the Council is a regulated body
is taken as given, the official's 'opravdane razloge' for passing over the first-ranked are left out, and the advertisement is
taken to open only once the research law is in force; all three only make this norm stricter. -/
def openCompetition : Norm Council Appointment :=
  { source := appointmentsSource
    scope := fun _ => True
    deontic := .duty fun s c => Competed s c }

/-- The seats are advertised for 14 days, and on the 60th day the minister appoints the first-ranked. -/
def both (s : Council) : Appointment :=
  { competition := true
    openDays := 14
    appointedAfter := 60
    byMinister := true
    scientists := s.rankedScientists
    business := s.rankedBusiness
    president := s.rankedPresident }

/-- Whoever is ranked first, one appointment honours both laws. -/
theorem no_collision (s : Council) : ¬ Collide ministerAppoints openCompetition s := by
  rintro ⟨_, _, h⟩
  refine h (both s) ⟨⟨rfl, s.ranked_eight, s.ranked_distinct, s.ranked_scientist, s.ranked_business, s.president_member,
    s.president_qualified, ?_⟩, rfl, ?_, ?_, rfl, rfl, rfl⟩ <;> simp [both]

/-- So no situation is a genuine conflict between them: the rejection of BIH-1338. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt ministerAppoints openCompetition s :=
  fun s h => no_collision s h.1

/-- Both norms govern every Council (the theorem above is not vacuous). -/
theorem both_apply (s : Council) : ministerAppoints.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: čl. 12 has the minister appoint without a competition. -/
def withoutCompetition : Norm Council Appointment :=
  { ministerAppoints with deontic := .duty fun s c => ByMinister s c ∧ c.competition = false }

/-- What the rejection rests on: if čl. 12 excluded a competition, no appointment would honour both. -/
theorem collide_if_competition_excluded (s : Council) : Collide withoutCompetition openCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  rintro c ⟨⟨_, hn⟩, hy, _⟩
  rw [hn] at hy
  exact Bool.noConfusion hy

end BihLaw.Findings.Bih1338
