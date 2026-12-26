import BihLaw.Defeasible

/-!
# BIH-3005, second formalization (MH-2374)

Written from the claim and the articles alone. Ustav Kantona Sarajevo čl. 4b st. 3 guarantees seats of the Gradsko vijeće
to each constituent people and to the Others whatever the election results; Izborni zakon BiH čl. 13.10 st. 2 allots the
seats to the lists in proportion to the votes and to the candidates in the order of their list.
-/

namespace BihLaw.Findings.Bih3005CrossCheck

/-- "Bošnjacima, Hrvatima i Srbima, kao konstitutivnim narodima, … a pripadnicima Ostalih". -/
inductive Group where
  | bosniak
  | croat
  | serb
  | others
  deriving Repr, DecidableEq

inductive City where
  | sarajevo
  | mostar
  | another
  deriving Repr, DecidableEq

/-- A candidate list with its votes and its candidates in the order of the list. -/
structure CandidateList where
  votes : Nat
  candidates : List Group
  deriving Repr, DecidableEq

/-- The vote in one municipal council (Izborni zakon čl. 13.10 st. 1), which elects its equal share of the city council
(Ustav Kantona Sarajevo čl. 4b st. 1: "jednakog broja vijećnika iz svake općine"). -/
structure Ballot where
  seats : Nat
  lists : List CandidateList
  deriving Repr, DecidableEq

structure Situation where
  city : City
  /-- The city is made up of municipalities, whose councils elect the city council. -/
  madeOfMunicipalities : Bool
  ballots : List Ballot
  deriving Repr, DecidableEq

/-- Who is seated: for each ballot and each of its lists, the persons seated from that list. -/
abbrev Conduct := List (List (List Group))

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := "čl. 4b st. 3" }

def izSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := article }

/-- The seats of the whole council. -/
def size (s : Situation) : Nat := (s.ballots.map Ballot.seats).sum

/-- The seats held by members of `g`. -/
def held (g : Group) (c : Conduct) : Nat := c.flatten.flatten.count g

def totalVotes (b : Ballot) : Nat := (b.lists.map CandidateList.votes).sum

/-- Čl. 9.5 st. 3: a list takes part only with "više od 3% od ukupnog broja važećih glasačkih listića". -/
def Eligible (b : Ballot) (l : CandidateList) : Prop := 3 * totalVotes b < 100 * l.votes

/-- List `i` holds a seat that list `j` had no better claim to. By čl. 9.5 st. 1 and 2 the votes are divided by 1, 3, 5, …
and the seats go to the greatest quotients: the last quotient that won `i` a seat, `votes i / (2 * si - 1)`, is not below
the next one of `j`, `votes j / (2 * sj + 1)` (multiplied out). A list without candidates left is passed over (čl. 13.5
st. 2), and equal quotients are settled by lot (st. 3), so either result is then lawful. -/
def NoBetterClaim (b : Ballot) (i j : CandidateList × List Group) : Prop :=
  i.2.length = 0 ∨ ¬ Eligible b j.1 ∨ j.2.length = j.1.candidates.length ∨
    j.1.votes * (2 * i.2.length - 1) ≤ i.1.votes * (2 * j.2.length + 1)

/-- One ballot is allotted as čl. 13.10 st. 2 says: all seats are filled, by the quotients, and within each list
"prema redoslijedu na listi kandidata". -/
def Proportional (b : Ballot) (r : List (List Group)) : Prop :=
  r.length = b.lists.length ∧ (r.map List.length).sum = b.seats ∧
    (∀ p ∈ b.lists.zip r, p.2 = p.1.candidates.take p.2.length ∧ (¬ Eligible b p.1 → p.2.length = 0)) ∧
    ∀ p ∈ b.lists.zip r, ∀ q ∈ b.lists.zip r, NoBetterClaim b p q

/-- Ustav Kantona Sarajevo čl. 4b st. 3: "Bošnjacima, Hrvatima i Srbima, kao konstitutivnim narodima, pojedinačno se
garantuje minimum od 20% mjesta u Gradskom vijeću, a pripadnicima Ostalih najmanje dva mjesta, bez obzira na izborne
rezultate." Gradsko vijeće is that of the Grad Sarajevo (čl. 4a st. 1). The words "u skladu sa zakonom" stand in st. 2, on
what the city's statute regulates (number, election procedure, term); st. 3 holds whatever the results, so it does not
yield to the election law. -/
def guarantee : Norm Situation Conduct :=
  { source := ksSource
    scope := fun s => s.city = .sarajevo
    deontic := .duty fun s c =>
      size s ≤ 5 * held .bosniak c ∧ size s ≤ 5 * held .croat c ∧ size s ≤ 5 * held .serb c ∧ 2 ≤ held .others c }

/-- Izborni zakon čl. 19.1: "Izuzetno od odredaba poglavlja 13. ovog zakona, principi utvrđeni ovim poglavljem primjenjuju
se na izbore u Gradu Mostaru." The law has no such rule for Sarajevo. -/
def mostar : Exception Situation :=
  { source := izSource "čl. 19.1", holds := fun s => s.city = .mostar }

/-- Izborni zakon BiH čl. 13.10 st. 2: "Mandati za gradsko vijeće, odnosno skupštinu grada dodjeljuju se kandidatskim listama
po sistemu proporcionalne zastupljenosti političkih stranaka, koalicija, listi nezavisnih kandidata ili grupa članova, kao
što je utvrđeno u članu 13.5 ovog zakona. Raspodjela mandata među kandidatima sa iste liste vrši se prema redoslijedu na
listi kandidata za ove izbore." It governs a city whose council the municipal councils elect (st. 1: "koje sačinjavaju taj
grad"). Čl. 13.5 st. 1 sends to čl. 9.5. The law binds elections "na svim nivoima vlasti u Bosni i Hercegovini" (čl. 1.1).
Seats for national minorities (čl. 13.14) are filled from a separate list and are not among these; the guarantee of čl. 4b
st. 3 for Croats and Serbs is none of theirs. -/
def allotment : Norm Situation Conduct :=
  { source := izSource "čl. 13.10 st. 2"
    scope := fun s => s.madeOfMunicipalities = true
    exceptions := [mostar]
    deontic := .duty fun s c =>
      c.length = s.ballots.length ∧ ∀ p ∈ s.ballots.zip c, Proportional p.1 p.2 }

/-- A municipal council of 25 members elects five city councillors from two lists, with 20 and 5 votes. The quotients
20, 6.67, 5 (second list), 4, 2.86 win: four seats and one. The only Croat stands fifth on the first list. -/
def ballot : Ballot :=
  { seats := 5
    lists := [⟨20, [.bosniak, .serb, .bosniak, .others, .croat]⟩, ⟨5, [.bosniak, .croat, .serb, .others, .bosniak]⟩] }

/-- The four municipalities of the Grad Sarajevo with the same result in each: a council of 20. -/
def witness : Situation :=
  { city := .sarajevo, madeOfMunicipalities := true, ballots := [ballot, ballot, ballot, ballot] }

/-- The election law leaves one result on that ballot. -/
theorem result {r : List (List Group)} (h : Proportional ballot r) :
    r = [[.bosniak, .serb, .bosniak, .others], [.bosniak]] := by
  obtain ⟨hl, hs, ho, hq⟩ := h
  match r, hl with
  | [x, y], _ =>
    have hx := (ho (⟨20, [.bosniak, .serb, .bosniak, .others, .croat]⟩, x) (by simp [ballot])).1
    have hy := (ho (⟨5, [.bosniak, .croat, .serb, .others, .bosniak]⟩, y) (by simp [ballot])).1
    have h1 := hq (⟨20, [.bosniak, .serb, .bosniak, .others, .croat]⟩, x) (by simp [ballot])
      (⟨5, [.bosniak, .croat, .serb, .others, .bosniak]⟩, y) (by simp [ballot])
    have h2 := hq (⟨5, [.bosniak, .croat, .serb, .others, .bosniak]⟩, y) (by simp [ballot])
      (⟨20, [.bosniak, .serb, .bosniak, .others, .croat]⟩, x) (by simp [ballot])
    simp [NoBetterClaim, Eligible, totalVotes, ballot, -List.length_eq_zero] at h1 h2 hs
    have ex : x.length = 4 := by omega
    have ey : y.length = 1 := by omega
    rw [ex] at hx
    rw [ey] at hy
    simp at hx hy
    rw [hx, hy]

theorem genuineAt : GenuineConflictAt guarantee allotment witness := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [guarantee, allotment, ksSource, izSource]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [allotment, List.mem_singleton] at he
    subst he
    simp [mostar, witness]
  · intro c ⟨hg, hl, ha⟩
    match c, hl with
    | [r1, r2, r3, r4], _ =>
      have e1 := result (ha (ballot, r1) (by simp [witness]))
      have e2 := result (ha (ballot, r2) (by simp [witness]))
      have e3 := result (ha (ballot, r3) (by simp [witness]))
      have e4 := result (ha (ballot, r4) (by simp [witness]))
      subst e1 e2 e3 e4
      exact absurd hg.2.1 (by decide)

/-- **BIH-3005.** The witness is the Gradsko vijeće of Sarajevo with 20 seats, five from each of the four municipalities.
By votes and list order no Croat gets a seat; čl. 4b st. 3 guarantees the Croats four "bez obzira na izborne rezultate".
Whoever allots the seats breaks one of the two. The norms belong to two legal orders and neither gives way. -/
theorem conflict : GenuineConflict guarantee allotment := ⟨witness, genuineAt⟩

/-- Control: with other lists the same votes can satisfy both, so the collision depends on the results. Each council
gives four seats to a list with one member of each group first, and one to a list headed by a Bosniak. -/
def goodBallot : Ballot :=
  { seats := 5
    lists := [⟨20, [.bosniak, .serb, .croat, .others, .croat]⟩, ⟨5, [.bosniak, .croat, .serb, .others, .bosniak]⟩] }

def goodSituation : Situation :=
  { city := .sarajevo, madeOfMunicipalities := true, ballots := [goodBallot, goodBallot, goodBallot, goodBallot] }

theorem compatible_with_other_lists : ¬ Collide guarantee allotment goodSituation := by
  intro ⟨_, _, h⟩
  let r : List (List Group) := [[.bosniak, .serb, .croat, .others], [.bosniak]]
  have hr : Proportional goodBallot r := by
    simp [Proportional, goodBallot, r, NoBetterClaim, Eligible, totalVotes]
  refine h [r, r, r, r] ⟨by simp only [r]; decide, rfl, ?_⟩
  intro p hp
  simp [goodSituation] at hp
  subst hp
  exact hr

end BihLaw.Findings.Bih3005CrossCheck
