import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0747 (rejected): members of the BPK police board: appointed by the Government from the candidates the minister and the police commissioner propose (BPK Zakon o policijskim službenicima čl. 138 st. 5) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-770; the Bosansko-podrinjski counterpart of BIH-0691 (Tuzlanski) and BIH-0716 (Zeničko-dobojski),
decided the same way.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21), čl. 138 st. 1: 'Policijski odbor imenuje Vlada Kantona.' st. 3
(11/21): 'Полицијски одбор чине два полицијска службеника из Управе полиције који морају имати најмање чин самосталног
инспектора и један државни службеник из Министарства, који није члан политичке странке и који има најмање позицију
стручни савјетник'. st. 4: 'Jedan član policijskog odbora mora biti diplomirani pravnik или бакалауреат права, koji je
ujedno i predsjedavajući policijskog odbora.' st. 5 (11/21): 'Министар предлаже кандидата за именовање члана Полицијског
одбора из Министарства, а полицијски комесар кандидате за именовање чланова Полицијског одбора из Управе полиције, које
Влади Кантона доставља министар. Влада Кантона именује чланове Полицијског одбора на мандат од четири године са
могућношћу другог узастопног мандата'.

Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (Službene novine Federacije BiH
12/03, 34/03, 65/13), čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno mora objaviti'. čl. 12 st. 3: after the
selection commission's ranked list the responsible official will 'osigurati da se izvrši konačno imenovanje kandidata koji
je prvi na rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment
without the law's principles and provisions.

**Why the finding is rejected.** Both laws can be honoured in every case (`no_collision`), as in BIH-0691 and BIH-0716.
The cantonal law says who proposes for which seat, who forwards the proposals and that the Government appoints. It does
not say how the minister and the commissioner find their candidates, does not exclude a competition, and sets no time by
which they must have proposed. The federal law does not forbid a proposal between the ranked list and the appointment; it
has the first-ranked appointed 'u skladu s postojećim zakonima' and leaves the appointing body as it is (čl. 18 st. 1). So
the Government advertises the seats, a commission ranks the applicants, the minister and the commissioner propose the
first-ranked, and the Government appoints them. That one of them might propose somebody else is a question of compliance,
not a collision of the texts.

The candidate's witness took the proposals as already made without the first-ranked applicant. Then the norms do collide
(`collide_if_proposals_fixed`), but only because the proposals are treated as a fact nobody can change. No provision makes
them one.

The rejection does not use appointments law čl. 9 st. 3 ('posebni postupak izbora ili sastava komisije za izbor'), whose
reach stays open as in BIH-0399: on the wider reading the federal law would give way, on the narrower one the two are
honoured together as shown here.

Modelling choices.
* Situation: a new police board, with the applicants the selection commission ranked first for the two police seats and
  for the Ministry's seat. Persons are numbers. The federal law is taken to apply to the board (čl. 2 st. 1 tač. 1.5; the
  reading of the candidate and BIH-0399).
* Conduct: the whole appointment: whether the seats were advertised, who was proposed and who was appointed.
* St. 5 does not say in words that the Government appoints only from the proposed. It is read so here, which makes the
  cantonal norm stricter; honouring the strict reading honours the looser one.
* St. 5 gives the minister one candidate ('кандидата') and names no number for the commissioner ('кандидате'): one is
  proposed for the Ministry's seat, and different persons, enough for the two seats, for the police ones.
* The commission ranks only applicants who meet the conditions of čl. 138 st. 3 and 5 (rank or position, body, no party
  membership, not a third mandate in a row), which are criteria for the position under appointments law čl. 7 st. 2. That
  one member must be a law graduate (st. 4) is such a criterion for the seats together: the Government advertises one of
  them for a law graduate, so one of the first-ranked is one (`lawyer_ranked`).
-/

namespace BihLaw.Findings.Bih0747

/-- The ranked result for a new board: the two best applicants for the police seats and the best for the Ministry's. -/
structure Board where
  police1 : Nat
  police2 : Nat
  distinct : police1 ≠ police2
  ministry : Nat
  /-- Who is a law graduate ('diplomirani pravnik или бакалауреат права', čl. 138 st. 4). -/
  lawyer : Nat → Prop
  lawyer_ranked : lawyer police1 ∨ lawyer police2 ∨ lawyer ministry

/-- How the board is appointed. -/
structure Appointment where
  /-- The vacancies were advertised and the applicants reviewed and ranked (čl. 8–12). -/
  competition : Bool
  /-- The police officers the commissioner proposed. -/
  proposedPolice : List Nat
  /-- The civil servant the minister proposed (a list of one). -/
  proposedMinistry : List Nat
  appointedPolice : List Nat
  appointedMinistry : List Nat

def bpkSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
    article := "čl. 138 st. 5" }

def appointmentsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13",
    article := "čl. 12 st. 3" }

/-- What čl. 138 st. 5 requires, with st. 3 and 4: at least two different police officers and one civil servant proposed,
two police members and one civil servant appointed from among them, at least one member a law graduate. -/
def FromProposals (s : Board) (c : Appointment) : Prop :=
  2 ≤ c.proposedPolice.length ∧ c.proposedPolice.Nodup ∧
  c.proposedMinistry.length = 1 ∧
  c.appointedPolice.length = 2 ∧ c.appointedPolice.Nodup ∧ c.appointedMinistry.length = 1 ∧
  (∀ p ∈ c.appointedPolice, p ∈ c.proposedPolice) ∧
  (∀ p ∈ c.appointedMinistry, p ∈ c.proposedMinistry) ∧
  (∃ p, (p ∈ c.appointedPolice ∨ p ∈ c.appointedMinistry) ∧ s.lawyer p)

/-- Čl. 138 st. 5 (quoted above), for every board the Government appoints. -/
def bpkProposals : Norm Board Appointment :=
  { source := bpkSource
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

/-- The seats are advertised, the first-ranked are proposed, and they are appointed. -/
def both (s : Board) : Appointment :=
  { competition := true
    proposedPolice := [s.police1, s.police2]
    proposedMinistry := [s.ministry]
    appointedPolice := [s.police1, s.police2]
    appointedMinistry := [s.ministry] }

theorem both_from_proposals (s : Board) : FromProposals s (both s) := by
  have nd : [s.police1, s.police2].Nodup := by
    simp only [List.nodup_cons, List.mem_cons, List.not_mem_nil, or_false, not_false_eq_true, List.nodup_nil, and_true]
    exact s.distinct
  refine ⟨Nat.le_refl 2, nd, rfl, rfl, nd, rfl, fun _ h => h, fun _ h => h, ?_⟩
  rcases s.lawyer_ranked with h | h | h
  · exact ⟨s.police1, Or.inl (List.mem_cons_self ..), h⟩
  · exact ⟨s.police2, Or.inl (List.mem_cons_of_mem _ (List.mem_cons_self ..)), h⟩
  · exact ⟨s.ministry, Or.inr (List.mem_cons_self ..), h⟩

/-- Whoever is ranked first, one appointment honours both laws. -/
theorem no_collision (s : Board) : ¬ Collide bpkProposals openCompetition s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨both_from_proposals s, rfl, rfl, rfl⟩

/-- So no situation is a genuine conflict between them: the rejection of BIH-0747. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt bpkProposals openCompetition s :=
  fun s h => no_collision s h.1

/-- Both norms govern every board (the theorem above is not vacuous). -/
theorem both_apply (s : Board) : bpkProposals.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the commissioner's proposals are a fact that cannot change. -/
def bpkFixedProposals (fixed : List Nat) : Norm Board Appointment :=
  { bpkProposals with deontic := .duty fun s c => FromProposals s c ∧ c.proposedPolice = fixed }

/-- What the rejection rests on: with the proposals fixed without the first-ranked officer, no appointment honours
both. -/
theorem collide_if_proposals_fixed (s : Board) (fixed : List Nat) (h : s.police1 ∉ fixed) :
    Collide (bpkFixedProposals fixed) openCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨hp, hf⟩, _, ha, _⟩
  obtain ⟨_, _, _, _, _, _, hin, _⟩ := hp
  apply h
  rw [← hf]
  exact hin s.police1 (by rw [ha]; exact List.mem_cons_self ..)

end BihLaw.Findings.Bih0747
