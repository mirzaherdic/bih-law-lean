import BihLaw.Defeasible

/-!
# BIH-3778: who gets a vacated seat of a municipal council: 20 % rule (Izborni zakon BiH čl. 13.6 st. 1 with čl. 13.5 st. 4) vs 10 % rule (čl. 13.5 st. 5)

Formalized in MH-2477. Text: Izborni zakon Bosne i Hercegovine, technical consolidated text of May 2024.
* čl. 13.6 st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata prestane u skladu sa članom 1.10 ovog zakona, mandat
  se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.'
* čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među kandidatima sa te liste, od kojih je svaki dobio
  najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg
  broja glasova.' The rest goes by the order of the list.
* čl. 13.5 st. 5: the same for 'Mandati za općinsko vijeće odnosno skupštinu općine koje je osvojila lista', with 'najmanje deset procenata (10%)'.

**What čl. 13.6 covers.** It stands in chapter 13, on cantonal assemblies and municipal councils, and names no body: both. It is the chapter's only rule on
vacated seats.

**Does st. 5 cover a vacated seat? Read so here, an inference.** Its words are 'mandati … koje je osvojila lista', and a vacated seat is still one the list
won. Čl. 13.1 has all seats of a municipal council given 'u skladu s odredbom člana 13.5', and čl. 4.20 sends the seat of an elected candidate who declines it
after the results are certified, 'u kantonima i općinama', to čl. 13.5 as a whole: there the 10 % rule serves for a seat that falls free later. If st. 5
governs the first allotment only, nothing collides (`no_conflict_if_first_allotment`). Nor does it if the reference to st. 4 is a slip and means the paragraph of the
body in question (`same_candidate_if_reference_follows_body`).

**Priority.** One act. The conditions cross: čl. 13.6 also covers cantonal assemblies, čl. 13.5 st. 5 also the first allotment. Neither is the special rule and
no clause orders them.
-/

namespace BihLaw.Findings.Bih3778

open BihLaw

inductive Body where
  | cantonalAssembly
  | municipalCouncil
  deriving DecidableEq, Repr

structure Candidate where
  /-- Place on the list. -/
  place : Nat
  votes : Nat
  deriving DecidableEq, Repr

/-- A seat to be given to a candidate of a list. -/
structure Seat where
  body : Body
  /-- Won by the list of a party, a coalition or independent candidates. -/
  wonByList : Bool
  /-- Its holder's mandate ended under čl. 1.10. -/
  vacated : Bool
  /-- 'ukupan broj važećih glasova koje je ta lista dobila'. -/
  listVotes : Nat
  /-- The candidates of the list without a seat. -/
  remaining : List Candidate
  deriving Repr

/-- The candidate got at least `t` % of the list's votes. -/
def Passes (t : Nat) (s : Seat) (c : Candidate) : Prop := t * s.listVotes ≤ 100 * c.votes

/-- The rule both paragraphs share, with their percentage `t`: first those who pass, by number of votes; if nobody passes, the order of the list. -/
def Next (t : Nat) (s : Seat) (c : Candidate) : Prop :=
  c ∈ s.remaining ∧
    ((Passes t s c ∧ ∀ d ∈ s.remaining, Passes t s d → d.votes ≤ c.votes) ∨
      ((∀ d ∈ s.remaining, ¬ Passes t s d) ∧ ∀ d ∈ s.remaining, c.place ≤ d.place))

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := article }

/-- čl. 13.6 st. 1 (quoted above): a list's seat whose holder's mandate ended under čl. 1.10, in either body. Compliant: the next candidate by st. 4 of čl. 13.5. -/
def vacatedSeat : Norm Seat Candidate :=
  { source := source "čl. 13.6 st. 1, čl. 13.5 st. 4"
    scope := fun s => s.wonByList = true ∧ s.vacated = true
    deontic := .duty (Next 20) }

/-- čl. 13.5 st. 5 (quoted above): a seat of a municipal council that a list won. -/
def councilSeat : Norm Seat Candidate :=
  { source := source "čl. 13.5 st. 5"
    scope := fun s => s.body = .municipalCouncil ∧ s.wonByList = true
    deontic := .duty (Next 10) }

/-- A list got 1,000 votes and one seat; its holder resigned. Left are the second on the list with 30 votes and the fifth with 150. -/
def witness : Seat :=
  { body := .municipalCouncil, wonByList := true, vacated := true, listVotes := 1000, remaining := [⟨2, 30⟩, ⟨5, 150⟩] }

theorem unsettled : ¬ Settled vacatedSeat councilSeat ∧ ¬ Settled councilSeat vacatedSeat :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with body := .cantonalAssembly }) ⟨rfl, rfl⟩ (fun h => Body.noConfusion h.1))
    (not_moreSpecific_of (t := { witness with vacated := false }) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: nobody left has 20 %, so by st. 4 the order of the list decides and the second on it gets the seat; by st. 5 the fifth, with 15 %, comes
first. The seat is a vacated one (čl. 13.6) and one of a municipal council (čl. 13.5 st. 5). -/
theorem conflict : GenuineConflict vacatedSeat councilSeat := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨h20, h10⟩
  have hc : c = ⟨2, 30⟩ ∨ c = ⟨5, 150⟩ := by simpa [witness] using h20.1
  cases hc with
  | inl h =>
    subst h
    cases h10.2 with
    | inl h => exact absurd h.1 (by simp [Passes, witness])
    | inr h => exact h.1 ⟨5, 150⟩ (by simp [witness]) (by simp [Passes, witness])
  | inr h =>
    subst h
    cases h20.2 with
    | inl h => exact absurd h.1 (by simp [Passes, witness])
    | inr h => exact absurd (h.2 ⟨2, 30⟩ (by simp [witness])) (by decide)

/-- st. 5 read as the rule of the first allotment only. -/
def councilFirstAllotment : Norm Seat Candidate :=
  { councilSeat with scope := fun s => s.body = .municipalCouncil ∧ s.wonByList = true ∧ s.vacated = false }

/-- Control: on that reading čl. 13.6 alone governs the vacated seat. -/
theorem no_conflict_if_first_allotment : ¬ GenuineConflict vacatedSeat councilFirstAllotment :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.false_ne_true (hb.1.2.2.symm.trans ha.1.2)

/-- čl. 13.6 read as sending each body to its own paragraph of čl. 13.5. -/
def vacatedByBody : Norm Seat Candidate :=
  { vacatedSeat with deontic := .duty fun s c => Next (if s.body = .municipalCouncil then 10 else 20) s c }

/-- Control: on that reading the two ask for the same candidate, so whoever honours st. 5 honours čl. 13.6. -/
theorem same_candidate_if_reference_follows_body (s : Seat) (hs : councilSeat.applies s) (c : Candidate) (h : Next 10 s c) :
    Next (if s.body = .municipalCouncil then 10 else 20) s c := by
  rw [if_pos hs.1.1]; exact h

end BihLaw.Findings.Bih3778
