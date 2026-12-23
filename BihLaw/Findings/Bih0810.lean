import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0810 (rejected): members of the ŽZH police board: appointed by the Government from the candidates the Ministry and the police body propose (ŽZH Zakon o policijskim službenicima čl. 125 st. 3) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-807; the Zapadnohercegovački counterpart of BIH-0691 (Tuzlanski), BIH-0716 (Zeničko-dobojski) and BIH-0747
(Bosansko-podrinjski), decided the same way.

Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08,
17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25; amendments applied in `corpus/`), čl. 125 st. 1: 'Policijski odbor čine dva
policijska službenika s činom višeg inspektora ili višim činom koji predstavljaju policijsko tijelo i jedan državni službenik
iz ministarstva.' st. 2: 'Najmanje jedan član policijskog odbora mora biti diplomirani pravnik'. st. 3: 'Ministarstvo predlaže
Vladi Županije dva državna službenika za kandidate u policijski odbor. Policijsko tijelo predlaže Vladi Županije četiri
policijska službenika za kandidate za policijski odbor. Vlada Županije od predloženih kandidata imenuje članove policijskog
odbora na mandat od četiri godine, sa mogućnošću drugog uzastopnog mandata.' (The term of four years is 27/23's, read in the
bill, `meta.json`; nothing here depends on it.)

Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (Službene novine Federacije BiH
12/03, 34/03, 65/13), čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno mora objaviti'. čl. 12 st. 3: after the
selection commission's ranked list the responsible official will 'osigurati da se izvrši konačno imenovanje kandidata koji
je prvi na rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment
without the law's principles and provisions. The canton's own Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji
Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 21/12, 17/20) has the same rules in its čl. 3 st. 1, 6 st. 1,
8 st. 1 and 12 st. 3, and its čl. 18 ends the application of the federal law in the canton (BIH-1570). The result is therefore
proved for either law (`Law`), whichever of them applies.

**Why the finding is rejected.** Both laws can be honoured in every case (`no_collision`). The police officers law says who
proposes, how many, and that the Government appoints from the proposed. It does not say how the Ministry and the police body
find their candidates, does not exclude a competition, and sets no time by which they must have proposed. The appointments law
does not forbid a proposal between the ranked list and the appointment; it has the first-ranked appointed 'u skladu s
postojećim zakonima' and (the federal one, čl. 18 st. 1) leaves the appointing body as it is. So the Government advertises the
seats, a commission ranks the applicants, the Ministry and the police body include the first-ranked among the two and the four
they propose, and the Government appoints them. That a body might propose somebody else is a question of compliance, not a
collision of the texts.

The candidate's witness took the proposals as made without an advertisement: that is a breach of the appointments law, not
something the police officers law requires. If the proposals are taken as fixed without the first-ranked applicant, the norms
do collide (`collide_if_proposals_fixed`), but no provision makes them a fact nobody can change.

The rejection does not use čl. 9 st. 3 of either law ('posebni postupak izbora ili sastava komisije za izbor'), whose reach
stays open as in BIH-0399: on the wider reading the appointments law would give way, on the narrower one the two are honoured
together as shown here.

Modelling choices.
* Situation: a new police board, with the applicants the selection commission ranked first for the two police seats and
  for the Ministry's seat. Persons are numbers. The appointments law is taken to apply to the board
  (čl. 2 st. 1 tač. 1.5; the reading of the candidate and BIH-0399).
* Conduct: the whole appointment: whether the seats were advertised, who was proposed and who was appointed.
* The commission ranks only applicants who meet the conditions of čl. 125 (rank, civil servant of the Ministry; not a third
  mandate in a row), which are criteria for the position under appointments law čl. 7 st. 2. That one member must be a law
  graduate (st. 2) is such a criterion for the seats together: the Government advertises one of them for a law graduate, so
  one of the first-ranked is one (`lawyer_ranked`).
-/

namespace BihLaw.Findings.Bih0810

/-- The ranked result for a new board: the two best applicants for the police seats and the best for the Ministry's. -/
structure Board where
  police1 : Nat
  police2 : Nat
  distinct : police1 ≠ police2
  ministry : Nat
  /-- Who is a law graduate ('diplomirani pravnik', ŽZH čl. 125 st. 2). -/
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

def zzhSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
    article := "čl. 125 st. 3" }

/-- The appointments law that applies in the canton: the federal one, or the canton's own (BIH-1570). -/
inductive Law where
  | federal
  | cantonal

def Law.source : Law → Source
  | .federal =>
    { jurisdiction := .fbih, rank := .law,
      act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
      gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13",
      article := "čl. 12 st. 3" }
  | .cantonal =>
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
      act := "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj",
      gazette := "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20",
      article := "čl. 12 st. 3" }

/-- What ŽZH čl. 125 st. 3 requires: four different police officers and two different civil servants proposed, two police
members and one civil servant (st. 1) appointed from among them, at least one member a law graduate (st. 2). -/
def FromProposals (s : Board) (c : Appointment) : Prop :=
  c.proposedPolice.length = 4 ∧ c.proposedPolice.Nodup ∧
  c.proposedMinistry.length = 2 ∧ c.proposedMinistry.Nodup ∧
  c.appointedPolice.length = 2 ∧ c.appointedMinistry.length = 1 ∧
  (∀ p ∈ c.appointedPolice, p ∈ c.proposedPolice) ∧
  (∀ p ∈ c.appointedMinistry, p ∈ c.proposedMinistry) ∧
  (∃ p, (p ∈ c.appointedPolice ∨ p ∈ c.appointedMinistry) ∧ s.lawyer p)

/-- ŽZH čl. 125 st. 3 (quoted above), for every board the Government appoints. -/
def zzhProposals : Norm Board Appointment :=
  { source := zzhSource
    scope := fun _ => True
    deontic := .duty fun s c => FromProposals s c }

/-- Appointments law (either one) čl. 8 st. 1 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above): a competition, and the
first-ranked appointed. The official's 'opravdani razlozi' for passing over the first-ranked are left out, which only
makes this norm stricter. -/
def openCompetition (l : Law) : Norm Board Appointment :=
  { source := l.source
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
theorem no_collision (l : Law) (s : Board) : ¬ Collide zzhProposals (openCompetition l) s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨both_from_proposals s, rfl, rfl, rfl⟩

/-- So no situation is a genuine conflict between them: the rejection of BIH-0810. -/
theorem not_genuine : ∀ l s, ¬ GenuineConflictAt zzhProposals (openCompetition l) s :=
  fun l s h => no_collision l s h.1

/-- Both norms govern every board (the theorem above is not vacuous). -/
theorem both_apply (l : Law) (s : Board) : zzhProposals.applies s ∧ (openCompetition l).applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the police body's proposals are a fact that cannot change. -/
def zzhFixedProposals (fixed : List Nat) : Norm Board Appointment :=
  { zzhProposals with deontic := .duty fun s c => FromProposals s c ∧ c.proposedPolice = fixed }

/-- What the rejection rests on: with the proposals fixed without the first-ranked officer, no appointment honours
both. -/
theorem collide_if_proposals_fixed (l : Law) (s : Board) (fixed : List Nat) (h : s.police1 ∉ fixed) :
    Collide (zzhFixedProposals fixed) (openCompetition l) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨hp, hf⟩, _, ha, _⟩
  obtain ⟨_, _, _, _, _, _, hin, _⟩ := hp
  apply h
  rw [← hf]
  exact hin s.police1 (by rw [ha]; exact List.mem_cons_self ..)

end BihLaw.Findings.Bih0810
