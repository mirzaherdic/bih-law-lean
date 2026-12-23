import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0918 (rejected): members of the HNK police board: appointed by the Government from the candidates the Ministry and the police body propose (Zakon o policijskim službenicima Hercegovačko-neretvanske županije čl. 125 st. 3) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-877; the Hercegovačko-neretvanski counterpart of BIH-0691 (Tuzlanski), BIH-0716 (Zeničko-dobojski), BIH-0747
(Bosansko-podrinjski), BIH-0765 (Srednjobosanski), BIH-0810 (Zapadnohercegovački) and BIH-0894 (Kanton 10), decided the same way.

Zakon o policijskim službenicima Hercegovačko-neretvanske županije (Narodne novine Hercegovačko-neretvanske županije
9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25; čl. 125 as published in 9/07), čl. 125 st. 1: 'Policijski odbor čine dva
policijska službenika s činom samostalnog inspektora ili višim činom koji predstavljaju policijski organ i jedan državni
službenik iz Ministarstva.' st. 2: 'Najmanje jedan član policijskog odbora mora biti diplomirani pravnik'. st. 3:
'Ministarstvo predlaže Vladi Županije dva državna službenika za kandidate u policijski odbor. Policijski organ predlaže Vladi
Županije četiri policijska službenika za kandidate u policijski odbor. Vlada Županije od predloženih kandidata imenuje
članove policijskog odbora na mandat od dvije godine, sa mogućnošću drugog uzastopnog mandata.'

Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (Službene novine Federacije BiH
12/03, 34/03, 65/13), čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno mora objaviti'. čl. 12 st. 3: after the
selection commission's ranked list the responsible official will 'osigurati da se izvrši konačno imenovanje kandidata koji
je prvi na rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment
without the law's principles and provisions.

**Why the finding is rejected.** Both laws can be honoured in every case (`no_collision`), as in BIH-0401. The cantonal
law says who proposes, how many, and that the Government appoints from the proposed. It does not say how the Ministry and
the police body find their candidates, does not exclude a competition, and sets no time by which they must have proposed.
The federal law does not forbid a proposal between the ranked list and the appointment; it has the first-ranked appointed
'u skladu s postojećim zakonima' and leaves the appointing body as it is (čl. 18 st. 1). So the Government advertises the
seats, a commission ranks the applicants, the Ministry and the police body include the first-ranked among the two and the
four they propose, and the Government appoints them. That a body might propose somebody else is a question of compliance,
not a collision of the texts.

The candidate's witness took the proposals as already made without the first-ranked applicant. Then the norms do collide
(`collide_if_proposals_fixed`), but only because the proposals are treated as a fact nobody can change. No provision makes
them one: the Government may ask for proposals drawn from the ranked list before it appoints.

The rejection does not use appointments law čl. 9 st. 3 ('Ako je u tom zakonu ili statutu o osnivanju organa propisan
posebni postupak izbora ili sastava komisije za izbor … tada se postupa po odredbama tog zakona'). Whether 'posebni
postupak izbora' covers the choice of members, or only that of the commission, stays open, as in BIH-0399: on the wider
reading the federal law would give way, on the narrower one the two are honoured together as shown here.

Modelling choices.
* Situation: a new police board, with the applicants the selection commission ranked first for the two police seats and
  for the Ministry's seat. Persons are numbers. The federal law is taken to apply to the board
  (čl. 2 st. 1 tač. 1.5; the reading of the candidate and BIH-0399).
* Conduct: the whole appointment: whether the seats were advertised, who was proposed and who was appointed.
* The commission ranks only applicants who meet the conditions of HNK čl. 125 (rank, civil servant of the Ministry; not a
  third mandate in a row), which are criteria for the position under appointments law čl. 7 st. 2. That one member must be a law graduate
  (st. 2) is such a criterion for the seats together: the Government advertises one of them for a law graduate, so one of
  the first-ranked is one (`lawyer_ranked`).
-/

namespace BihLaw.Findings.Bih0918

/-- The ranked result for a new board: the two best applicants for the police seats and the best for the Ministry's. -/
structure Board where
  police1 : Nat
  police2 : Nat
  distinct : police1 ≠ police2
  ministry : Nat
  /-- Who is a law graduate ('diplomirani pravnik', HNK čl. 125 st. 2). -/
  lawyer : Nat → Prop
  lawyer_ranked : lawyer police1 ∨ lawyer police2 ∨ lawyer ministry

/-- How the board is appointed. -/
structure Appointment where
  /-- The vacancies were advertised and the applicants reviewed and ranked (čl. 8–12). -/
  competition : Bool
  /-- The police officers the police body proposed. -/
  proposedPolice : List Nat
  /-- The civil servants the Ministry proposed. -/
  proposedMinistry : List Nat
  appointedPolice : List Nat
  appointedMinistry : List Nat

def hnkSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25",
    article := "čl. 125 st. 3" }

def appointmentsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13",
    article := "čl. 12 st. 3" }

/-- What HNK čl. 125 st. 3 requires: four different police officers and two different civil servants proposed, two police
members and one civil servant (st. 1) appointed from among them, at least one member a law graduate (st. 2). -/
def FromProposals (s : Board) (c : Appointment) : Prop :=
  c.proposedPolice.length = 4 ∧ c.proposedPolice.Nodup ∧
  c.proposedMinistry.length = 2 ∧ c.proposedMinistry.Nodup ∧
  c.appointedPolice.length = 2 ∧ c.appointedMinistry.length = 1 ∧
  (∀ p ∈ c.appointedPolice, p ∈ c.proposedPolice) ∧
  (∀ p ∈ c.appointedMinistry, p ∈ c.proposedMinistry) ∧
  (∃ p, (p ∈ c.appointedPolice ∨ p ∈ c.appointedMinistry) ∧ s.lawyer p)

/-- HNK čl. 125 st. 3 (quoted above), for every board the Government appoints. -/
def hnkProposals : Norm Board Appointment :=
  { source := hnkSource
    scope := fun _ => True
    deontic := .duty fun s c => FromProposals s c }

/-- Appointments law čl. 8 st. 1 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above): a competition, and the
first-ranked appointed. The official's 'opravdani razlozi' for passing over the first-ranked are left out, which only
makes this norm stricter. -/
def openCompetition : Norm Board Appointment :=
  { source := appointmentsSource
    scope := fun _ => True
    deontic := .duty fun s c => c.competition = true ∧ c.appointedPolice = [s.police1, s.police2] ∧
      c.appointedMinistry = [s.ministry] }

/-- The seats are advertised, the first-ranked are among the proposed, and they are appointed. -/
def both (s : Board) : Appointment :=
  { competition := true
    proposedPolice := [s.police1, s.police2, s.police1 + s.police2 + 1, s.police1 + s.police2 + 2]
    proposedMinistry := [s.ministry, s.ministry + 1]
    appointedPolice := [s.police1, s.police2]
    appointedMinistry := [s.ministry] }

theorem both_from_proposals (s : Board) : FromProposals s (both s) := by
  have h := s.distinct
  refine ⟨rfl, ?_, rfl, ?_, rfl, rfl, ?_, ?_, ?_⟩
  · simp only [both, List.nodup_cons, List.mem_cons, List.not_mem_nil, or_false, not_or, not_false_eq_true,
      List.nodup_nil, and_true]
    omega
  · simp only [both, List.nodup_cons, List.mem_cons, List.not_mem_nil, or_false, not_false_eq_true,
      List.nodup_nil, and_true]
    omega
  · intro p hp
    simp only [both, List.mem_cons, List.not_mem_nil, or_false] at hp ⊢
    omega
  · intro p hp
    simp only [both, List.mem_cons, List.not_mem_nil, or_false] at hp ⊢
    omega
  · rcases s.lawyer_ranked with h | h | h
    · exact ⟨s.police1, Or.inl (List.mem_cons_self ..), h⟩
    · exact ⟨s.police2, Or.inl (List.mem_cons_of_mem _ (List.mem_cons_self ..)), h⟩
    · exact ⟨s.ministry, Or.inr (List.mem_cons_self ..), h⟩

/-- Whoever is ranked first, one appointment honours both laws. -/
theorem no_collision (s : Board) : ¬ Collide hnkProposals openCompetition s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨both_from_proposals s, rfl, rfl, rfl⟩

/-- So no situation is a genuine conflict between them: the rejection of BIH-0918. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt hnkProposals openCompetition s :=
  fun s h => no_collision s h.1

/-- Both norms govern every board (the theorem above is not vacuous). -/
theorem both_apply (s : Board) : hnkProposals.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the police body's proposals are a fact that cannot change. -/
def hnkFixedProposals (fixed : List Nat) : Norm Board Appointment :=
  { hnkProposals with deontic := .duty fun s c => FromProposals s c ∧ c.proposedPolice = fixed }

/-- What the rejection rests on: with the proposals fixed without the first-ranked officer, no appointment honours
both. -/
theorem collide_if_proposals_fixed (s : Board) (fixed : List Nat) (h : s.police1 ∉ fixed) :
    Collide (hnkFixedProposals fixed) openCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨hp, hf⟩, _, ha, _⟩
  obtain ⟨_, _, _, _, _, _, hin, _⟩ := hp
  apply h
  rw [← hf]
  exact hin s.police1 (by rw [ha]; exact List.mem_cons_self ..)

end BihLaw.Findings.Bih0918
