import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1040 (rejected): members of the Council for Adult Education of Bosansko-podrinjski kanton Goražde: appointed by the Government on the Ministry's proposal (Zakon o obrazovanju odraslih čl. 63 st. 1–2) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-916; decided as its twin BIH-0993 (Zeničko-dobojski kanton) and the police boards (BIH-0716, BIH-0747).

Закон о образовању одраслих (Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26) čl. 63 st. 1: 'Вијеће чине
предсједник и најмање пет чланова, које именује Влада Кантона, на приједлог Министарства на период од четири године, водећи
рачуна о заступљености установа за образовање одраслих, послодаваца и синдиката.' st. 2: 'Приједлог кандидата за чланове и
предсједника Вијећа подносе руководиоци тијела државне управе, јединице локалне самоуправе, установе за образовање одраслих,
пословно – стручне организације, синдикати и удружења послодаваца који имају статус социјалног партнера.'

Appointments law (Službene novine Federacije BiH 12/03, 34/03, 65/13) čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno
mora objaviti'. čl. 12 st. 3: the responsible official will 'osigurati da se izvrši konačno imenovanje kandidata koji je prvi
na rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment without the
law's principles and provisions.

**Why the finding is rejected.** Both laws can be honoured in every case (`no_collision`). Čl. 63 says who puts candidates
forward, that the Ministry proposes and that the Government appoints. It does not say how the proposers or the Ministry find their
candidates, does not exclude a competition, and sets no time for the proposal. The federal law forbids no proposal between the
ranking and the appointment, and leaves the appointing body as it is (čl. 18 st. 1). So the seats are advertised with the
representation of čl. 63 st. 1 among the criteria (appointments law čl. 7 st. 2), the applicants are ranked, the bodies of st. 2
and then the Ministry propose the first-ranked, and the Government appoints them. That somebody else might be proposed is a
question of compliance. The collision appears only when the Ministry's proposal is taken as a fact nobody can change
(`collide_if_proposal_fixed`).

Not used, and left open as in BIH-0399, BIH-0716 and BIH-0993: whether čl. 63 st. 1–2 is a 'posebni postupak izbora' to which the
federal law gives way (its čl. 9 st. 3), and whether an advisory body (čl. 61 'стручно и савјетодавно тијело') is a 'regulirani
organ' (its čl. 2 st. 1 tač. 1.5). Either would only remove the collision in another way. A Council formed within the social and
economic council (čl. 60 st. 2, 'може') is an option of the canton and is not modelled.

Modelling choices. Situation: a new Council, with the applicants ranked first for its seats, a president and at least five
members (persons are numbers), and the group each represents. The seats are advertised by group, so each group of st. 1 has a
first-ranked applicant (`represented`). 'водећи рачуна о заступљености' is encoded strictly, as a duty that every group be
represented.
-/

namespace BihLaw.Findings.Bih1040

/-- The groups čl. 63 st. 1 names, and everybody else. -/
inductive Group where
  | institutions | employers | unions | other

/-- The groups that have to be represented. -/
def Group.named : Group → Prop
  | .other => False
  | _ => True

/-- The ranked result for a new Council. -/
structure Council where
  /-- The applicant ranked first for each seat. -/
  first : List Nat
  /-- A president and at least five members. -/
  seats : 6 ≤ first.length
  distinct : first.Nodup
  group : Nat → Group
  represented : ∀ g, g.named → ∃ p ∈ first, group p = g

/-- How the Council is appointed. -/
structure Appointment where
  /-- The seats were advertised and the applicants reviewed and ranked (appointments law čl. 8–12). -/
  competition : Bool
  /-- The candidates the bodies of čl. 63 st. 2 put forward. -/
  putForward : List Nat
  /-- The Ministry's proposal (čl. 63 st. 1). -/
  proposal : List Nat
  appointed : List Nat

def aduSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26", article := "čl. 63 st. 1" }

def appointmentsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 12 st. 3" }

/-- What čl. 63 st. 1–2 require: at least six different persons, from the Ministry's proposal, which is drawn from the candidates
put forward, with every named group represented. -/
def OnProposal (s : Council) (c : Appointment) : Prop :=
  6 ≤ c.appointed.length ∧ c.appointed.Nodup ∧ (∀ p ∈ c.proposal, p ∈ c.putForward) ∧
  (∀ p ∈ c.appointed, p ∈ c.proposal) ∧ ∀ g, g.named → ∃ p ∈ c.appointed, s.group p = g

/-- Čl. 63 st. 1–2 (quoted above), for every Council the Government appoints. -/
def ministryProposes : Norm Council Appointment :=
  { source := aduSource
    scope := fun _ => True
    deontic := .duty OnProposal }

/-- Appointments law čl. 8 st. 1 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above). The grounds for passing over the
first-ranked are left out, which only makes this norm stricter. -/
def openCompetition : Norm Council Appointment :=
  { source := appointmentsSource
    scope := fun _ => True
    deontic := .duty fun s c => c.competition = true ∧ c.appointed = s.first }

/-- Whoever is ranked first, one appointment honours both laws: the first-ranked are put forward, proposed and appointed. -/
theorem no_collision (s : Council) : ¬ Collide ministryProposes openCompetition s :=
  fun ⟨_, _, h⟩ => h ⟨true, s.first, s.first, s.first⟩
    ⟨⟨s.seats, s.distinct, fun _ hp => hp, fun _ hp => hp, s.represented⟩, rfl, rfl⟩

/-- The rejection of BIH-1040. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt ministryProposes openCompetition s :=
  fun s h => no_collision s h.1

/-- A ranked result exists: six applicants, one of each named group and three others. -/
def someCouncil : Council :=
  { first := List.range 6
    seats := by decide
    distinct := by decide
    group := fun p => if p = 0 then .institutions else if p = 1 then .employers else if p = 2 then .unions else .other
    represented := by
      intro g hg
      cases g
      · exact ⟨0, by decide, rfl⟩
      · exact ⟨1, by decide, rfl⟩
      · exact ⟨2, by decide, rfl⟩
      · exact hg.elim }

/-- Both norms govern every Council (the theorem above is not vacuous). -/
theorem both_apply (s : Council) : ministryProposes.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the Ministry's proposal is a fact that cannot change. -/
def fixedProposal (fixed : List Nat) : Norm Council Appointment :=
  { ministryProposes with deontic := .duty fun s c => OnProposal s c ∧ c.proposal = fixed }

/-- With the proposal fixed without one of the first-ranked, no appointment honours both. -/
theorem collide_if_proposal_fixed (s : Council) (fixed : List Nat) (p : Nat) (hp : p ∈ s.first) (h : p ∉ fixed) :
    Collide (fixedProposal fixed) openCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨hl, hf⟩, _, ha⟩
  apply h
  rw [← hf]
  exact hl.2.2.2.1 p (by rw [ha]; exact hp)

end BihLaw.Findings.Bih1040
