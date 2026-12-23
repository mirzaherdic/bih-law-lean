import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0990 (rejected): the first governing board of a public research institute in Zeničko-dobojski kanton: the founding commission holds the competition and elects the members (čl. 22 st. 3 tač. d) and the Government appoints them (čl. 27 st. 2)

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Zeničko-dobojskog kantona 11/17, 16/22; the amendments applied in
`corpus/`). Formalized in MH-907.

* Čl. 22 st. 3: "Nakon što Skupština Kantona ili Ministarstvo donese odluku kojom se daje saglasnost za osnivanje
  naučnoistraživačkog instituta kao ustanove, osnivač imenuje komisiju matičara … koja obavlja sljedeće poslove: … d) objavljuje
  konkurs i vrši izbor članova upravnog odbora naučnoistraživačkog instituta kao ustanove".
* Čl. 27 st. 2: "Upravni odbor naučnoistraživačkog instituta kao javne ustanove imenuje Vlada Kantona a čine ga tri člana iz
  reda osnivača koji se biraju u skladu sa Zakonom o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i
  Hercegovine … i dva člana, koje predlaže naučno vijeće, iz reda istraživača zaposlenih u institutu."

**Čl. 22 is not the special rule** (`neither_narrower`, `unsettled`). It covers the first board only, but of private institutes
too ("ili Ministarstvo", st. 1); čl. 27 st. 2 covers public institutes only, but every board of theirs. The conditions cross, and
no clause orders them. The first board of a public institute falls under both (`both_apply`).

**Why the finding is rejected.** Both can be honoured (`no_collision`), because "izbor" and "imenovanje" are two steps and the act
gives each to one body.
* The act itself keeps them apart for the director: the scientific council "bira" after a competition and passes the
  proposal to the governing board "na konačno imenovanje" (čl. 29 st. 2). In čl. 27 st. 2 the Government "imenuje" members who "se
  biraju" under the appointments law.
* The FBiH appointments law (Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine, Službene novine
  Federacije BiH 12/03, 34/03, 65/13), to which čl. 27 st. 2 refers, is built the same way: the final appointment is "konačni čin
  potvrđivanja imenovanja … nakon što je ispoštovan postupak izbora" (čl. 2 st. 1 tač. 1.3), a commission reviews and ranks the
  applicants, and the law on which the body is founded may prescribe its own "postupak izbora ili sastava komisije za izbor" (čl. 9
  st. 3). BIH-0269 was decided on the same words.
So the commission advertises the seats and elects the best applicants; the scientific council proposes the two researchers elected;
the Government appoints the five.

**The scientific council and the employed researchers.** They exist once the commission has adopted the statute and elected staff to
titles (čl. 22 st. 3 tač. a, b) and the institute is founded (st. 4). No provision has the Government appoint, or the council
propose, before that, or bars the commission from electing persons who will be employed. That the council might propose
others than those elected is a question of how the two act, not of the texts, as for the proposals in BIH-0716;
with its proposal taken as fixed the norms collide (`collide_if_proposal_fixed`). They also collide if "vrši izbor" made the
commission the body that appoints (`collide_if_election_appoints`); the act's own use of the words is against that.
-/

namespace BihLaw.Findings.Bih0990

open BihLaw

/-- Who appoints. -/
inductive Body where
  | government
  | commission
  deriving DecidableEq

/-- A research institute founded as an institution, a board of which is chosen. Persons are numbers. -/
structure Founding where
  /-- a public institution; otherwise a private one -/
  isPublic : Bool
  /-- the board chosen by the founding commission before the act on founding; otherwise a later board -/
  firstBoard : Bool
  /-- the persons of the founder's ranks who can be members -/
  founderRank : Nat → Prop
  /-- the researchers employed in the institute when the Government appoints -/
  employed : Nat → Prop
  /-- the three best applicants for the founder's seats, and that they are of the founder's ranks -/
  ranked : List Nat
  ranked_three : ranked.length = 3
  ranked_founder : ∀ p ∈ ranked, founderRank p
  /-- two applicants among the researchers -/
  researchers : List Nat
  researchers_two : researchers.length = 2
  researchers_employed : ∀ p ∈ researchers, employed p

/-- The whole choice of a board. -/
structure Choice where
  /-- the commission announced a competition -/
  commissionCompetition : Bool
  /-- the persons the commission elected -/
  elected : List Nat
  /-- the founder's members were chosen by the procedure of the appointments law -/
  openProcedure : Bool
  councilProposed : List Nat
  appointedBy : Body
  founderSeats : List Nat
  researcherSeats : List Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article }

/-- What čl. 22 st. 3 tač. d requires: a competition, and a board made of the persons the commission elected. -/
def Elected (c : Choice) : Prop :=
  c.commissionCompetition = true ∧ c.founderSeats ++ c.researcherSeats = c.elected

/-- What čl. 27 st. 2 requires: the Government appoints, three of the founder's ranks and first-ranked under the appointments law
(čl. 12 st. 3), two researchers employed in the institute and proposed by the scientific council. -/
def Appointed (s : Founding) (c : Choice) : Prop :=
  c.appointedBy = .government ∧ c.openProcedure = true ∧ c.founderSeats = s.ranked ∧ c.founderSeats.length = 3 ∧
  (∀ p ∈ c.founderSeats, s.founderRank p) ∧ c.researcherSeats.length = 2 ∧
  (∀ p ∈ c.researcherSeats, s.employed p ∧ p ∈ c.councilProposed)

/-- Čl. 22 st. 3 tač. d (quoted above). Condition: the first board of an institute founded as an institution, public or private,
after the consent. -/
def commissionElects : Norm Founding Choice :=
  { source := src "čl. 22 st. 3 tač. d"
    scope := fun s => s.firstBoard = true
    deontic := .duty fun _ c => Elected c }

/-- Čl. 27 st. 2 (quoted above). Condition: a board of a public institute, the first or a later one. -/
def governmentAppoints : Norm Founding Choice :=
  { source := src "čl. 27 st. 2"
    scope := fun s => s.isPublic = true
    deontic := .duty fun s c => Appointed s c }

/-- The commission elects the first-ranked and the two researchers, the council proposes the latter, the Government appoints. -/
def both (s : Founding) : Choice :=
  { commissionCompetition := true
    elected := s.ranked ++ s.researchers
    openProcedure := true
    councilProposed := s.researchers
    appointedBy := .government
    founderSeats := s.ranked
    researcherSeats := s.researchers }

/-- In every case one choice honours both provisions. -/
theorem no_collision (s : Founding) : ¬ Collide commissionElects governmentAppoints s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨⟨rfl, rfl⟩, rfl, rfl, rfl, s.ranked_three, s.ranked_founder, s.researchers_two,
    fun p hp => ⟨s.researchers_employed p hp, hp⟩⟩

/-- So no situation is a genuine conflict between them: the rejection of BIH-0990. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt commissionElects governmentAppoints s :=
  fun s h => no_collision s h.1

/-- A case with the given kind of institute and board. -/
def sample (isPublic firstBoard : Bool) : Founding :=
  { isPublic, firstBoard
    founderRank := fun p => p < 10
    employed := fun p => 10 ≤ p
    ranked := [0, 1, 2]
    ranked_three := rfl
    ranked_founder := by simp
    researchers := [10, 11]
    researchers_two := rfl
    researchers_employed := by simp }

/-- The first board of a public institute falls under both provisions (the rejection is not vacuous). -/
theorem both_apply : commissionElects.applies (sample true true) ∧ governmentAppoints.applies (sample true true) :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- Neither provision has the narrower conditions: a private institute's first board is under čl. 22 only, a public institute's
later board under čl. 27 st. 2 only. -/
theorem neither_narrower :
    ¬ MoreSpecific commissionElects governmentAppoints ∧ ¬ MoreSpecific governmentAppoints commissionElects :=
  ⟨not_moreSpecific_of (t := sample false true) rfl (by intro h; cases h),
   not_moreSpecific_of (t := sample true false) rfl (by intro h; cases h)⟩

/-- So čl. 22 is not a special rule that would displace čl. 27 st. 2, nor the reverse. -/
theorem unsettled :
    ¬ Settled commissionElects governmentAppoints ∧ ¬ Settled governmentAppoints commissionElects :=
  unsettled_within_act_of_incomparable rfl neither_narrower.1 neither_narrower.2 (fun _ h => h) (fun _ h => h)
    (fun _ h => h) (fun _ h => h)

/-- A reading not taken: the commission's election is itself the appointment. -/
def commissionAppoints : Norm Founding Choice :=
  { commissionElects with deontic := .duty fun _ c => Elected c ∧ c.appointedBy = .commission }

/-- On it the two collide for the first board of every public institute. -/
theorem collide_if_election_appoints (s : Founding) (hp : s.isPublic = true) (hf : s.firstBoard = true) :
    Collide commissionAppoints governmentAppoints s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro c ⟨⟨_, h1⟩, h2, _⟩
  rw [h1] at h2
  cases h2

/-- The council's proposal taken as a fact that cannot change, with the commission's election fixed too. -/
def fixedElection (elected proposed : List Nat) : Norm Founding Choice :=
  { commissionElects with
    deontic := .duty fun _ c => Elected c ∧ c.elected = elected ∧ c.councilProposed = proposed }

/-- What the rejection rests on: if the council's proposal is fixed and none of the elected is in it, no choice honours both. -/
theorem collide_if_proposal_fixed (s : Founding) (elected proposed : List Nat) (hp : s.isPublic = true)
    (hf : s.firstBoard = true) (h : ∀ p ∈ elected, p ∉ proposed) :
    Collide (fixedElection elected proposed) governmentAppoints s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro c ⟨⟨⟨_, hseats⟩, he, hprop⟩, _, _, _, _, _, hlen, hr⟩
  cases hl : c.researcherSeats with
  | nil => rw [hl] at hlen; cases hlen
  | cons p t =>
    have hin : p ∈ c.researcherSeats := by rw [hl]; exact List.mem_cons_self ..
    refine h p ?_ (hprop ▸ (hr p hin).2)
    rw [← he, ← hseats]
    exact List.mem_append_right _ hin

end BihLaw.Findings.Bih0990
