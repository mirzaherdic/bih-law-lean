import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1577 (rejected): the federal attorney and the deputies: appointed by the Premier on the proposal of the minister of justice (Zakon o Federalnom pravobranilaštvu čl. 21, 23) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Rejected in MH-1086; decided as BIH-0992 and its siblings.

Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu (Službene novine Federacije BiH 2/95, 12/98, 18/00, 61/06; "ZFP"):
* čl. 21: 'Federalnog pravobranioca i njegovog zamjenika imenuje i smjenjuje Premijer uz saglasnost zamjenika Premijera i uz potvrdu
  Parlamenta Federacije Bosne i Hercegovine'.
* čl. 22: the conditions (citizenship, law degree, bar examination, ten years' experience, reputation).
* čl. 23: 'Prijedlog za imenovanje federalnog pravobranioca i njegovog zamjenika podnosi ministar pravde.'

Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (12/03, 34/03, 65/13; "ZIM"): čl. 8 st. 1: 'oglas za
upražnjenu poziciju se obavezno mora objaviti'. čl. 12 st. 3: 'osigurati da se izvrši konačno imenovanje kandidata koji je prvi na
rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment without the law's principles
and provisions. čl. 18 st. 1: the law is read 'zajedno sa i kao dopuna postojećim zakonima' and 'se njime ne mijenja lice ili organ … koji je
ovlašten za konačno imenovanje'.

**Why the finding is rejected.** Both can be honoured in every case (`no_collision`). ZFP čl. 21 and 23 say who proposes, who consents and who
appoints. They do not say how the minister finds the person proposed and do not exclude a competition. The ZIM requires the competition, does
not forbid a proposal between the ranked list and the appointment, and adds itself to the existing laws without changing who appoints. So the
post is advertised with the conditions of ZFP čl. 22 as criteria (ZIM čl. 7 st. 2), the minister proposes the first-ranked, and the Premier
appoints with the consent and the confirmation. An appointment without an advertisement, the candidate's witness, breaches the ZIM but is not
asked for by the ZFP. If the consent or the confirmation is refused there is no final appointment and neither law is breached.

**Questions left open, on which the rejection does not rest.** Whether the attorney's office is a 'regulirani organ' (ZIM čl. 2 st. 1 tač. 1.5)
and whether the proposal is a 'posebni postupak izbora' (čl. 9 st. 3). If the ZIM does not reach the office or gives way, nothing collides
either.

With the proposal fixed on somebody else the norms collide (`collide_if_proposal_fixed`); no provision fixes it.
-/

namespace BihLaw.Findings.Bih1577

/-- A vacant post of the federal attorney or a deputy, with the applicant the selection commission ranked first. Persons are numbers. -/
structure Vacancy where
  /-- Who meets the conditions of ZFP čl. 22. -/
  qualified : Nat → Prop
  firstRanked : Nat
  /-- The advertisement carries the conditions of ZFP čl. 22 (ZIM čl. 7 st. 2, 10 st. 3). -/
  ranked_qualified : qualified firstRanked

/-- How the final appointment is made. -/
structure Appointment where
  /-- The post was advertised and the applicants reviewed and ranked (ZIM čl. 8 to 12). -/
  competition : Bool
  /-- Whom the minister of justice proposed. -/
  proposed : Nat
  byPremier : Bool
  deputiesConsent : Bool
  parliamentConfirms : Bool
  appointed : Nat

/-- ZFP čl. 21 to 23 (quoted above), for every final appointment to the post. -/
def onProposal : Norm Vacancy Appointment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu",
        gazette := "Službene novine Federacije BiH 2/95, 12/98, 18/00, 61/06", article := "čl. 23" }
    enacted := 19950219
    scope := fun _ => True
    deontic := .duty fun s c => c.byPremier = true ∧ c.deputiesConsent = true ∧ c.parliamentConfirms = true ∧
      s.qualified c.appointed ∧ c.appointed = c.proposed }

/-- ZIM čl. 8 st. 1 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above): a competition, and the first-ranked appointed. That the
attorney's office is a regulated body is taken as given, and the 'opravdani razlozi' for passing over the first-ranked are left out; both only
make this norm stricter. -/
def openCompetition : Norm Vacancy Appointment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 6 st. 1" }
    enacted := 20030226
    scope := fun _ => True
    deontic := .duty fun s c => c.competition = true ∧ c.appointed = s.firstRanked }

/-- The post is advertised, the minister proposes the first-ranked, and the Premier appoints with the consent and the confirmation. -/
def both (s : Vacancy) : Appointment :=
  { competition := true, proposed := s.firstRanked, byPremier := true, deputiesConsent := true, parliamentConfirms := true,
    appointed := s.firstRanked }

/-- Whoever is ranked first, one appointment honours both laws. -/
theorem no_collision (s : Vacancy) : ¬ Collide onProposal openCompetition s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨⟨rfl, rfl, rfl, s.ranked_qualified, rfl⟩, rfl, rfl⟩

/-- The rejection of BIH-1577. -/
theorem not_genuine : ¬ GenuineConflict onProposal openCompetition :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- Both norms govern every vacancy (the theorem above is not vacuous). -/
theorem both_apply (s : Vacancy) : onProposal.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the minister's proposal is a fact that cannot change. -/
def fixedProposal (p : Nat) : Norm Vacancy Appointment :=
  { onProposal with deontic := .duty fun s c => s.qualified c.appointed ∧ c.appointed = c.proposed ∧ c.proposed = p }

/-- What the rejection rests on: with the proposal fixed on somebody other than the first-ranked, no appointment honours both. -/
theorem collide_if_proposal_fixed (s : Vacancy) (p : Nat) (h : p ≠ s.firstRanked) : Collide (fixedProposal p) openCompetition s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨⟨_, h₁, h₂⟩, _, h₃⟩ => h (h₂.symm.trans (h₁.symm.trans h₃))⟩

end BihLaw.Findings.Bih1577
