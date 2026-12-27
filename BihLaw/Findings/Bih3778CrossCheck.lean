import BihLaw.Defeasible

/-!
# BIH-3778, blind cross-check (MH-2561)

Independent second formalization, from the claim and the corpus text only. A councillor elected on a list loses the mandate (čl. 1.10). Čl. 13.6
st. 1 sends the seat to the next candidate by čl. 13.5 st. 4 (20 %); čl. 13.5 st. 5 gives the seats a list won in a council by 10 %. The law
31/16 (čl. 30) is the source of the difference: it limited st. 4 to the cantonal assembly, raised it from 5 % to 20 %, added st. 5, and left
čl. 13.6 as it was.
-/

namespace BihLaw.Findings.Bih3778CrossCheck

/-- The Izborni zakon Bosne i Hercegovine, at the article given. -/
def iz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- The bodies of chapter 13. -/
inductive Body where
  | cantonalAssembly
  /-- 'općinsko vijeće odnosno skupština općine' -/
  | municipalCouncil
  deriving DecidableEq

/-- A candidate of the list who has no seat yet. -/
structure Candidate where
  position : Nat
  votes : Nat
  deriving DecidableEq

/-- One seat to be given to a candidate of the list. -/
structure Situation where
  body : Body
  /-- the seat was won by a list (party, coalition, list of independent candidates), not by an independent candidate -/
  wonByList : Bool
  /-- the mandate of the candidate who had the seat ended under čl. 1.10; if not, the seats are given out for the first time -/
  vacated : Bool
  /-- valid votes of the list -/
  listVotes : Nat
  remaining : List Candidate

/-- The candidate got at least `p` % of the valid votes of the list. -/
def Reaches (p : Nat) (s : Situation) (c : Candidate) : Prop := p * s.listVotes ≤ 100 * c.votes

/-- The common pattern of čl. 13.5 st. 4 and 5: 'najprije među kandidatima …, od kojih je svaki dobio najmanje [p] procenata … prema redoslijedu
od najvećeg do najmanjeg broja glasova'; if the remaining candidates got less, 'prema njihovom redoslijedu na listi'. -/
def NextBy (p : Nat) (s : Situation) (c : Candidate) : Prop :=
  c ∈ s.remaining ∧
    ((∃ d ∈ s.remaining, Reaches p s d) → Reaches p s c ∧ ∀ d ∈ s.remaining, Reaches p s d → d.votes ≤ c.votes) ∧
    ((∀ d ∈ s.remaining, ¬ Reaches p s d) → ∀ d ∈ s.remaining, c.position ≤ d.position)

/-- Čl. 13.6 st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata prestane u skladu sa članom 1.10 ovog
zakona, mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.' It names no body, so it covers every seat of
chapter 13; 'u skladu sa' takes over the way of choosing of st. 4 (20 %). -/
def vacancyRule : Norm Situation Candidate where
  source := iz "čl. 13.6 st. 1, čl. 13.5 st. 4"
  scope s := s.wonByList = true ∧ s.vacated = true
  deontic := .duty (NextBy 20)

/-- Čl. 13.5 st. 5: 'Mandati za općinsko vijeće odnosno skupštinu općine koje je osvojila lista raspodjeljuju se najprije među kandidatima s te
liste, od kojih je svaki dobio najmanje deset procenata (10%) …'. It speaks of the seats the list won, with no limit to the first distribution;
čl. 13.6 st. 2 calls the filling of a vacated seat 'ponovnu raspodjelu mandata'. That it covers a vacated seat is an inference (see
`no_collision_if_first_distribution_only`). -/
def councilRule : Norm Situation Candidate where
  source := iz "čl. 13.5 st. 5"
  scope s := s.wonByList = true ∧ s.body = .municipalCouncil
  deontic := .duty (NextBy 10)

/-- A councillor resigns. The list had 1000 valid votes. Two candidates remain: the second on the list with 50 votes (5 %), the fifth with 150
(15 %). -/
def witness : Situation :=
  { body := .municipalCouncil, wonByList := true, vacated := true, listVotes := 1000, remaining := [⟨2, 50⟩, ⟨5, 150⟩] }

/-- By the 20 % rule nobody reaches the share, and the second on the list gets the seat. -/
theorem by_twenty (c : Candidate) (h : NextBy 20 witness c) : c = ⟨2, 50⟩ := by
  obtain ⟨hm, _, h2⟩ := h
  have h3 := h2 (by simp [witness, Reaches])
  simp [witness] at hm h3
  rcases hm with rfl | rfl
  · rfl
  · simp at h3

/-- By the 10 % rule the fifth gets it. -/
theorem by_ten (c : Candidate) (h : NextBy 10 witness c) : c = ⟨5, 150⟩ := by
  obtain ⟨hm, h1, _⟩ := h
  have h3 := (h1 ⟨⟨5, 150⟩, by simp [witness], by simp [witness, Reaches]⟩).1
  simp [witness] at hm
  rcases hm with rfl | rfl
  · simp [witness, Reaches] at h3
  · rfl

/-- Both answers exist: neither rule is empty in the witness. -/
theorem both_have_an_answer : NextBy 20 witness ⟨2, 50⟩ ∧ NextBy 10 witness ⟨5, 150⟩ := by
  simp [NextBy, witness, Reaches]

/-- A seat of a cantonal assembly falls vacant: only čl. 13.6 st. 1. -/
def cantonal : Situation := { witness with body := .cantonalAssembly }

/-- The seats of a council are given out after the election: only čl. 13.5 st. 5. -/
def firstTime : Situation := { witness with vacated := false }

/-- Two provisions of one act whose conditions cross, with no clause on priority. -/
theorem unsettled : ¬ Settled vacancyRule councilRule ∧ ¬ Settled councilRule vacancyRule :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := cantonal) (by simp [vacancyRule, cantonal, witness]) (by simp [councilRule, cantonal, witness]))
    (not_moreSpecific_of (t := firstTime) (by simp [councilRule, firstTime, witness]) (by simp [vacancyRule, firstTime, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The resigned councillor's seat was won by the list and is a seat of a council (čl. 13.5 st. 5), and the mandate ended under čl. 1.10
(čl. 13.6 st. 1). One rule gives it to the second on the list, the other to the fifth; the seat goes to one person. -/
theorem conflict : GenuineConflict vacancyRule councilRule := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled⟩
  · simp [vacancyRule, witness]
  · simp [councilRule, witness]
  · intro c h
    have h1 := by_twenty c h.1
    have h2 := by_ten c h.2
    rw [h1] at h2
    simp at h2

/-- Čl. 13.5 st. 5 read as a rule for the distribution after the election only. -/
def firstDistributionOnly : Norm Situation Candidate :=
  { councilRule with scope := fun s => councilRule.scope s ∧ s.vacated = false }

/-- Control: on that reading no seat falls under both rules. Čl. 13.6 st. 1 would then fill the seats of a council by a share of 20 % that
st. 4 now lays down for cantonal assemblies only. -/
theorem no_collision_if_first_distribution_only : ¬ GenuineConflict vacancyRule firstDistributionOnly := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2
  have h2 := hb.1.2
  rw [h1] at h2
  cases h2

/-- Čl. 13.6 st. 1 for the seats of a council alone. -/
def councilVacancyAlone : Norm Situation Candidate :=
  { vacancyRule with scope := fun s => vacancyRule.scope s ∧ s.body = .municipalCouncil }

/-- Control: cut down to council seats, čl. 13.6 st. 1 would be the special rule and prevail. The paragraph names no body and is one rule for
the whole chapter, so the finding does not take this reading. -/
theorem settled_if_council_vacancies_alone : Settled councilVacancyAlone councilRule :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, firstTime, by simp [councilRule, firstTime, witness],
      by simp [councilVacancyAlone, vacancyRule, firstTime, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: čl. 13.6 st. 1 read as sending council seats to st. 5 (the paragraph that took them over in 2016). -/
def corrected : Norm Situation Candidate :=
  { vacancyRule with
    deontic := .duty fun s c => (s.body = .cantonalAssembly → NextBy 20 s c) ∧ (s.body = .municipalCouncil → NextBy 10 s c) }

/-- So read, the fifth on the list gets the seat under both. -/
theorem no_collision_if_corrected : ¬ Collide corrected councilRule witness := by
  intro ⟨_, _, h⟩
  exact h ⟨5, 150⟩ ⟨⟨by simp [witness], fun _ => both_have_an_answer.2⟩, both_have_an_answer.2⟩

end BihLaw.Findings.Bih3778CrossCheck
