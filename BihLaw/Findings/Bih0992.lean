import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0992 (rejected): members of the Science Council of Zeničko-dobojski kanton: appointed by the Government on the Ministry's proposal (Zakon o naučnoistraživačkoj djelatnosti čl. 14 st. 1) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-907; decided as BIH-0716 (the police board of the same canton) and its siblings.

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Zeničko-dobojskog kantona 11/17, 16/22; the amendments applied in
`corpus/`), čl. 14 st. 1: 'Članove Vijeća za nauku imenuje Vlada Kantona na prijedlog Ministarstva.' st. 3: 'Vijeće se sastoji od
sedam članova i to: a) šest članova istaknutih naučnika s akreditovane visokoškolske ustanove ili naučnih instituta, pri čemu se
treba voditi računa o zastupljenosti temeljnih naučnih oblasti; b) jedan član predstavnik Ministarstva.' st. 7: a rector, a dean
and the director of an institute or a college cannot be members.

Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (Službene novine Federacije BiH 12/03, 34/03,
65/13), čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno mora objaviti'. čl. 12 st. 3: the responsible official will
'osigurati da se izvrši konačno imenovanje kandidata koji je prvi na rang-listi u skladu s postojećim zakonima, pravilima i
propisima'. čl. 3 st. 1, 6 st. 1: no final appointment without the law's principles and provisions.

**Why the finding is rejected.** Both can be honoured in every case (`no_collision`). Čl. 14 st. 1 says who proposes and who
appoints. It does not say how the Ministry finds the persons it proposes, does not exclude a competition, and sets no time by
which it must have proposed. The federal law does not forbid a proposal between the ranked list and the appointment and leaves the
appointing body as it is (čl. 18 st. 1). So the seats are advertised with the conditions of čl. 14 st. 3 and 7 as criteria
(appointments law čl. 7 st. 2), a commission ranks the applicants, the Ministry proposes the first-ranked, and the Government
appoints them. An appointment without an advertisement, the candidate's witness, breaches the federal law but is not asked
for by čl. 14.

**The deletion of 16/22.** Čl. 14 st. 1 of 11/17 had the members chosen 'iz reda istaknutih naučnika koji se biraju u skladu sa
Zakonom o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine'; 16/22 deleted these words. Without them the
article is silent on the competition; it does not dispense with it. The federal law applies in the cantons by its own čl. 1 st. 2.

**Questions left open, on which the rejection does not rest.** Whether the Council, an advisory body of the Ministry (čl. 13 st. 1),
is a 'regulirani organ' (appointments law čl. 2 st. 1 tač. 1.5), and whether 'posebni postupak izbora' in čl. 9 st. 3 covers a
proposal such as this one (open since BIH-0399). If the Council is not one, or the proposal is one, the federal law asks nothing
here or gives way; if it is, and the proposal is not, the two are honoured together as shown.

With the proposals fixed without a first-ranked applicant the norms collide (`collide_if_proposals_fixed`); no provision fixes them.
-/

namespace BihLaw.Findings.Bih0992

open BihLaw

/-- A new Council, with the applicants the selection commission ranked first. Persons are numbers. -/
structure Council where
  /-- who meets čl. 14 st. 3 tač. a and st. 7: a distinguished scientist of an accredited institution or an institute, no rector,
  dean or director -/
  scientist : Nat → Prop
  /-- who can represent the Ministry (čl. 14 st. 3 tač. b) and is not excluded by st. 7 -/
  ofMinistry : Nat → Prop
  /-- the first-ranked for the six scientists' seats; the fields are represented by the way the seats are advertised -/
  rankedScientists : List Nat
  ranked_six : rankedScientists.length = 6
  ranked_distinct : rankedScientists.Nodup
  ranked_scientist : ∀ p ∈ rankedScientists, scientist p
  /-- the first-ranked for the seat of the Ministry's representative -/
  rankedMinistry : Nat
  ranked_ministry : ofMinistry rankedMinistry

/-- How the Council is appointed. -/
structure Appointment where
  /-- the seats were advertised and the applicants reviewed and ranked (appointments law čl. 8–12) -/
  competition : Bool
  /-- the persons the Ministry proposed -/
  proposed : List Nat
  byGovernment : Bool
  scientists : List Nat
  ministryMember : Nat

def zdkSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article := "čl. 14 st. 1" }

def appointmentsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 12 st. 3" }

/-- What čl. 14 st. 1, 3 and 7 require: the Government appoints six different scientists and one representative of the Ministry, all
of them proposed by the Ministry. -/
def OnProposal (s : Council) (c : Appointment) : Prop :=
  c.byGovernment = true ∧ c.scientists.length = 6 ∧ c.scientists.Nodup ∧
  (∀ p ∈ c.scientists, s.scientist p ∧ p ∈ c.proposed) ∧ s.ofMinistry c.ministryMember ∧ c.ministryMember ∈ c.proposed

/-- Čl. 14 st. 1 (quoted above), for every Council the Government appoints. -/
def ministryProposes : Norm Council Appointment :=
  { source := zdkSource
    scope := fun _ => True
    deontic := .duty fun s c => OnProposal s c }

/-- Appointments law čl. 8 st. 1 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above): a competition, and the first-ranked
appointed. That the Council is a regulated body is taken as given, and the official's 'opravdani razlozi' for passing over the
first-ranked are left out; both only make this norm stricter. -/
def openCompetition : Norm Council Appointment :=
  { source := appointmentsSource
    scope := fun _ => True
    deontic := .duty fun s c => c.competition = true ∧ c.scientists = s.rankedScientists ∧ c.ministryMember = s.rankedMinistry }

/-- The seats are advertised, the Ministry proposes the first-ranked, and the Government appoints them. -/
def both (s : Council) : Appointment :=
  { competition := true
    proposed := s.rankedMinistry :: s.rankedScientists
    byGovernment := true
    scientists := s.rankedScientists
    ministryMember := s.rankedMinistry }

/-- Whoever is ranked first, one appointment honours both laws. -/
theorem no_collision (s : Council) : ¬ Collide ministryProposes openCompetition s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨⟨rfl, s.ranked_six, s.ranked_distinct,
    fun p hp => ⟨s.ranked_scientist p hp, List.mem_cons_of_mem _ hp⟩, s.ranked_ministry, List.mem_cons_self ..⟩, rfl, rfl, rfl⟩

/-- So no situation is a genuine conflict between them: the rejection of BIH-0992. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt ministryProposes openCompetition s :=
  fun s h => no_collision s h.1

/-- Both norms govern every Council (the theorem above is not vacuous). -/
theorem both_apply (s : Council) : ministryProposes.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the Ministry's proposals are a fact that cannot change. -/
def fixedProposals (fixed : List Nat) : Norm Council Appointment :=
  { ministryProposes with deontic := .duty fun s c => OnProposal s c ∧ c.proposed = fixed }

/-- What the rejection rests on: with the proposals fixed without a first-ranked scientist, no appointment honours both. -/
theorem collide_if_proposals_fixed (s : Council) (fixed : List Nat) (p : Nat) (hp : p ∈ s.rankedScientists)
    (h : p ∉ fixed) : Collide (fixedProposals fixed) openCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨⟨_, _, _, hall, _⟩, hf⟩, _, hs, _⟩
  apply h
  rw [← hf]
  exact (hall p (by rw [hs]; exact hp)).2

end BihLaw.Findings.Bih0992
