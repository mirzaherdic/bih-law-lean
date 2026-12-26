import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3005: seats of the council of the City of Sarajevo: at least 20 % for each constituent people and two for the Others whatever the election results (Ustav KS čl. 4b st. 3) vs allotted to the lists by proportional representation (Izborni zakon BiH čl. 13.10 st. 2)

Formalized in MH-2087.

Ustav Kantona Sarajevo:
* čl. 4a st. 1: 'općine Centar, Novi Grad, Novo Sarajevo i Stari Grad čine Grad Sarajevo'.
* čl. 4b st. 1: the council 'se sastoji od jednakog broja vijećnika iz svake općine, s tim da ne može imati manje od 15 niti više od 31 vijećnika'.
* čl. 4b st. 2: 'Broj vijećnika, izborna procedura i dužina trajanja mandata gradskih vijećnika se utvrđuje Statutom Grada, u skladu sa zakonom.'
* čl. 4b st. 3 (Amendment LI, 31/17): 'Bošnjacima, Hrvatima i Srbima, kao konstitutivnim narodima, pojedinačno se garantuje minimum od 20% mjesta u
  Gradskom vijeću, a pripadnicima Ostalih najmanje dva mjesta, bez obzira na izborne rezultate.'

Izborni zakon Bosne i Hercegovine:
* čl. 13.10 st. 1: 'Članove gradskog vijeća, odnosno skupštine grada biraju općinska vijeća, odnosno skupštine općina koje sačinjavaju taj grad.'
* čl. 13.10 st. 2: 'Mandati za gradsko vijeće, odnosno skupštinu grada dodjeljuju se kandidatskim listama po sistemu proporcionalne zastupljenosti
  …, kao što je utvrđeno u članu 13.5 ovog zakona. Raspodjela mandata među kandidatima sa iste liste vrši se prema redoslijedu na listi kandidata
  za ove izbore.'
* čl. 13.5 st. 1 sends to čl. 9.5: votes divided 'sa 1, 3, 5, 7, 9, 11, i tako redom' (st. 1), seats 'po redu, počev od najvećeg količnika' (st. 2),
  a list needs more than 3 % of the valid ballots (st. 3).

Modelling choices.
* Situation: the votes of the four municipal councils, two lists in each, every list an order of candidates with the group each declares; each
  council fills the same number of seats. Conduct: who is elected from each municipality.
* **Two lists** in each council and lists long enough for the seats they win: a choice of witness, put into the situations of the law's norm.
* **The regular seats only.** Čl. 13.14 allots first the seats of the national minorities, which the City's statute sets. They are a part of the
  Others, no constituent people; the witness has none and fails the quota of the Croats, so they do not touch it.
* **'U skladu sa zakonom' (čl. 4b st. 2)** speaks of the number of councillors, the procedure and the term; st. 3 has no such words and says 'bez
  obzira na izborne rezultate'. If st. 3 too were subject to the election law, the pair would be settled for it (`settled_if_subject_to_law`).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). No exception for the City of Sarajevo stands in chapter 13 (chapter 19 is Mostar's).
-/

namespace BihLaw.Findings.Bih3005

/-- The group a candidate declares. -/
inductive Group where
  | bosniak
  | croat
  | serb
  | other
  deriving Repr, DecidableEq

/-- The vote in one municipal council: votes for each of two lists, and their candidates in order. -/
structure Ballot where
  votesA : Nat
  votesB : Nat
  listA : List Group
  listB : List Group
  deriving Repr, DecidableEq

/-- The election of the City's council: the ballots of the four municipalities (čl. 4a st. 1) and the seats each fills. -/
structure Election where
  centar : Ballot
  noviGrad : Ballot
  novoSarajevo : Ballot
  stariGrad : Ballot
  seatsEach : Nat
  deriving Repr, DecidableEq

/-- The councillors elected from each municipality. -/
structure Council where
  centar : List Group
  noviGrad : List Group
  novoSarajevo : List Group
  stariGrad : List Group
  deriving Repr, DecidableEq

/-- All councillors of the City. -/
def Council.all (c : Council) : List Group :=
  c.centar ++ (c.noviGrad ++ (c.novoSarajevo ++ c.stariGrad))

/-- How many councillors belong to a group. -/
def Council.of (c : Council) (g : Group) : Nat :=
  (c.all.filter (fun x => decide (x = g))).length

/-- Čl. 9.5 st. 3: more than 3 % of the valid ballots. -/
def OverThreshold (v total : Nat) : Prop := 3 * total < 100 * v

/-- Čl. 9.5 st. 1, 2 for two lists: each seat given has a quotient at least as large as the other list's next one (the `k`-th quotient of `v`
votes is `v / (2k − 1)`, cross-multiplied; ties go by lot). -/
def ByQuotients (va vb a b : Nat) : Prop :=
  (0 < a → vb * (2 * a - 1) ≤ va * (2 * b + 1)) ∧ (0 < b → va * (2 * b - 1) ≤ vb * (2 * a + 1))

/-- The councillors `e` are those the law gives on ballot `v` for `n` seats: the seats by the quotients, the persons by the order of the list. -/
def ElectedBy (v : Ballot) (n : Nat) (e : List Group) : Prop :=
  ∃ a b, a + b = n ∧ ByQuotients v.votesA v.votesB a b ∧ e = v.listA.take a ++ v.listB.take b

/-- Both lists pass the threshold and have a candidate for every seat. -/
def Regular (v : Ballot) (n : Nat) : Prop :=
  OverThreshold v.votesA (v.votesA + v.votesB) ∧ OverThreshold v.votesB (v.votesA + v.votesB) ∧
    n ≤ v.listA.length ∧ n ≤ v.listB.length

/-- Ustav KS čl. 4b st. 3 with st. 1 (quoted above). Condition encoded: the council has 15 to 31 members, the same number from each of the four
municipalities. Compliant: a fifth of the seats for each constituent people, two for the Others. -/
def quotas : Norm Election Council :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
        article := "čl. 4b st. 3" }
    scope := fun s => 15 ≤ 4 * s.seatsEach ∧ 4 * s.seatsEach ≤ 31
    deontic := .duty fun s c =>
      4 * s.seatsEach ≤ 5 * c.of .bosniak ∧ 4 * s.seatsEach ≤ 5 * c.of .croat ∧ 4 * s.seatsEach ≤ 5 * c.of .serb ∧ 2 ≤ c.of .other }

/-- Izborni zakon čl. 13.10 st. 2 with st. 1, 13.5 st. 1 and 9.5 (quoted above). Condition encoded: in each municipal council both lists are over
the threshold and long enough. Compliant: from each municipality those the quotients and the order of the lists give. -/
def proportional : Norm Election Council :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
        article := "čl. 13.10 st. 2" }
    scope := fun s => Regular s.centar s.seatsEach ∧ Regular s.noviGrad s.seatsEach ∧ Regular s.novoSarajevo s.seatsEach ∧
      Regular s.stariGrad s.seatsEach
    deontic := .duty fun s c => ElectedBy s.centar s.seatsEach c.centar ∧ ElectedBy s.noviGrad s.seatsEach c.noviGrad ∧
      ElectedBy s.novoSarajevo s.seatsEach c.novoSarajevo ∧ ElectedBy s.stariGrad s.seatsEach c.stariGrad }

/-- 20 votes for list A and 10 for list B; the Croat candidates stand fourth on A and second on B. -/
def croatsLow : Ballot :=
  { votesA := 20, votesB := 10, listA := [.bosniak, .serb, .other, .croat], listB := [.bosniak, .croat, .serb, .other] }

/-- Witness: four councils vote so, and each fills four of the 16 seats. -/
def sixteen : Election :=
  { centar := croatsLow, noviGrad := croatsLow, novoSarajevo := croatsLow, stariGrad := croatsLow, seatsEach := 4 }

theorem croatsLow_regular : Regular croatsLow 4 := by
  unfold Regular OverThreshold croatsLow; decide

/-- In each council the quotients give list A three seats and list B one, so no Croat is elected. -/
theorem croatsLow_elects {e : List Group} (h : ElectedBy croatsLow 4 e) : e = [.bosniak, .serb, .other, .bosniak] := by
  obtain ⟨a, b, hs, ⟨h1, h2⟩, he⟩ := h
  have h1 : 0 < a → 10 * (2 * a - 1) ≤ 20 * (2 * b + 1) := h1
  have h2 : 0 < b → 20 * (2 * b - 1) ≤ 10 * (2 * a + 1) := h2
  have ha : a = 3 := by omega
  have hb : b = 1 := by omega
  subst ha; subst hb
  exact he

/-- The law fills all 16 seats without a Croat; čl. 4b st. 3 guarantees Croats a fifth of them. -/
theorem conflict : GenuineConflict quotas proportional := by
  refine ⟨sixteen, ⟨Norm.applies_of_no_exceptions rfl (by show 15 ≤ 4 * 4 ∧ 4 * 4 ≤ 31; decide),
    Norm.applies_of_no_exceptions rfl ⟨croatsLow_regular, croatsLow_regular, croatsLow_regular, croatsLow_regular⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨_, hq, _, _⟩, h1, h2, h3, h4⟩
  obtain ⟨c1, c2, c3, c4⟩ := c
  have e1 : c1 = _ := croatsLow_elects h1
  have e2 : c2 = _ := croatsLow_elects h2
  have e3 : c3 = _ := croatsLow_elects h3
  have e4 : c4 = _ := croatsLow_elects h4
  subst e1; subst e2; subst e3; subst e4
  exact absurd hq (by decide)

/-- The same votes with a list A of three peoples and a list B led by one of the Others. -/
def balanced : Ballot :=
  { votesA := 20, votesB := 10, listA := [.bosniak, .croat, .serb, .other], listB := [.other, .bosniak, .croat, .serb] }

/-- Control: where the lists happen to give the quotas, one council honours both. -/
theorem no_collision_if_lists_balanced :
    ¬ Collide quotas proportional
      { centar := balanced, noviGrad := balanced, novoSarajevo := balanced, stariGrad := balanced, seatsEach := 4 } := by
  intro ⟨_, _, h⟩
  have hb : ElectedBy balanced 4 [.bosniak, .croat, .serb, .other] :=
    ⟨3, 1, rfl, by unfold ByQuotients balanced; decide, rfl⟩
  exact h ⟨[.bosniak, .croat, .serb, .other], [.bosniak, .croat, .serb, .other], [.bosniak, .croat, .serb, .other],
    [.bosniak, .croat, .serb, .other]⟩ ⟨⟨by decide, by decide, by decide, by decide⟩, hb, hb, hb, hb⟩

/-- Čl. 4b st. 3 read as subject to the law like st. 2. -/
def quotasWithinLaw : Norm Election Council :=
  { quotas with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" }

/-- Control: on that reading the pair is settled for the election law. -/
theorem settled_if_subject_to_law : Settled proportional quotasWithinLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior => exact hp.2 rfl

end BihLaw.Findings.Bih3005
