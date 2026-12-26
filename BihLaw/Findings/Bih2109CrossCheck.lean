import BihLaw.Defeasible

/-!
# BIH-2109, cross-check (MH-1893)

Written from the claim and the text in `corpus/` alone. Zakon o slobodi pristupa informacijama na nivou institucija Bosne i
Hercegovine (Službeni glasnik BiH 61/23): čl. 26 st. 2 tač. a says that no decision (rješenje) is made on a request for the
same information within 90 days; čl. 26 st. 6 tač. d says that a request that abuses the right, especially by frequent
requests that burden the institution, is refused by a decision.

Readings, stated:

* **The cases of čl. 26 st. 2 are the facts notified, not the institution's choice to notify** (`NoticeRead.ground`). The
  words are 'ne donosi rješenje po zahtjevu u slučaju: a) kad obavještava korisnika da je istu informaciju već dobio …'.
  St. 3 calls the points of st. 2 'razlozi koji su utvrđeni stavom (2)' and speaks of their 'postojanje', so they are
  grounds that exist or not. But st. 3 orders the notice for points b) to e) only and leaves a) out. The other reading,
  `NoticeRead.onlyIfNotified`, forbids a decision only where the institution does send the notice; then it can refuse by a
  decision without one, and nothing collides (`no_conflict_if_only_notified`).
* **The two paragraphs say nothing of each other**: no 'osim', 'izuzetno' or 'bez obzira na' in either.
-/

namespace BihLaw.Findings.Bih2109CrossCheck

open BihLaw

/-- A request before an institution of BiH that owns the information asked for (čl. 23 st. 1). -/
structure Request where
  /-- a written request with the content of čl. 23 st. 2 to 4, for information and not for an opinion or analysis (st. 6) -/
  properRequest : Bool
  /-- čl. 2 st. 1: the applicant is a party to a procedure whose information a special regulation makes available -/
  partyUnderSpecialRule : Bool
  /-- čl. 2 st. 2: information that must be kept secret -/
  secret : Bool
  /-- 'istu informaciju već dobio': this user has already received this very information -/
  sameAlreadyReceived : Bool
  /-- days since 'podnošenja prethodnog zahtjeva' -/
  daysSincePrevious : Nat
  /-- requests of the applicant (or of connected applicants) in that time -/
  requestsMade : Nat
  deriving DecidableEq

/-- How the institution ends the request. -/
inductive Ending where
  /-- a decision that refuses it ('rješenjem odbiti') -/
  | refusedByDecision
  /-- a decision that gives access (čl. 26 st. 4) -/
  | grantedByDecision
  /-- a conclusion that dismisses it ('zaključkom … odbaciti', čl. 25 st. 3, 26 st. 5) -/
  | dismissedByConclusion
  /-- no act -/
  | noAct
  deriving DecidableEq, Repr

structure Conduct where
  /-- the institution notifies the user that the same information was already received -/
  notifies : Bool
  ending : Ending
  deriving DecidableEq

/-- The conduct includes making a 'rješenje'. -/
def Conduct.decides (c : Conduct) : Prop := c.ending = .refusedByDecision ∨ c.ending = .grantedByDecision

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 61/23"
    article := article }

/-- The law governs the request (čl. 2 st. 1 and 2, čl. 23): a condition of both norms alike. -/
def Governed (s : Request) : Prop :=
  s.properRequest = true ∧ s.partyUnderSpecialRule = false ∧ s.secret = false

/-- Čl. 26 st. 6 tač. d: whether the requests are an evident abuse. The point's own chief example, frequent requests for
the same kind of information that burden the institution, is part of what the institution judges. -/
def abuse : OpenTerm Request :=
  { term := "očito zloupotrebljava pravo na pristup informacijama, a posebno kad zbog učestalih zahtjeva za njihovu \
dostavu ili istovrsnih informacija ili zahtjeva kojima se traži veliki broj informacija dolazi do opterećivanja rada i \
redovnog funkcioniranja institucija BiH"
    source := src "čl. 26 st. 6 tač. d"
    decidedBy := "the institution of BiH deciding on the request; on appeal the Žalbeno vijeće, then the Court of BiH"
    why := "the law gives no number of requests and no measure of the burden from which the abuse is evident" }

/-- What makes a case of čl. 26 st. 2 tač. a. -/
inductive NoticeRead where
  /-- the ground: the same information was received and 90 days have not passed -/
  | ground
  /-- the ground and the institution's own act of notifying -/
  | onlyIfNotified
  deriving DecidableEq, Repr

/-- Čl. 26 st. 2 tač. a: 'Institucija BiH ne donosi rješenje po zahtjevu u slučaju: a) kad obavještava korisnika da je istu
informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva'. The period has not
passed up to and including the 90th day. -/
def noDecision (r : NoticeRead) : Norm Request Conduct :=
  { source := src "čl. 26 st. 2 tač. a"
    scope := fun s => Governed s ∧ s.sameAlreadyReceived = true ∧ s.daysSincePrevious ≤ 90
    deontic := .duty fun _ c => (r = .ground ∨ c.notifies = true) → ¬ c.decides }

/-- Čl. 26 st. 6 tač. d: 'Institucija BiH će rješenjem odbiti zahtjev ako: … d) jedan ili više međusobno povezanih podnosilaca
putem jednog ili više funkcionalno povezanih zahtjeva očito zloupotrebljava pravo na pristup informacijama, a posebno kad
zbog učestalih zahtjeva za njihovu dostavu ili istovrsnih informacija … dolazi do opterećivanja rada i redovnog
funkcioniranja institucija BiH.' -/
def refuseByDecision : Norm Request Conduct :=
  { source := src "čl. 26 st. 6 tač. d"
    scope := fun s => Governed s ∧ abuse.Holds s
    deontic := .duty fun _ c => c.ending = .refusedByDecision }

/-- The twentieth request of one user for information the user has received, 30 days after the previous request. -/
def witness : Request :=
  { properRequest := true, partyUnderSpecialRule := false, secret := false
    sameAlreadyReceived := true, daysSincePrevious := 30, requestsMade := 20 }

/-- Twenty requests for ever new information, none of it received before: only st. 6 tač. d can speak. -/
def newInformation : Request := { witness with sameAlreadyReceived := false }

/-- Every request that falls under both points is a case of the collision. -/
theorem collide {s : Request} (ha : (noDecision .ground).scope s) (hb : refuseByDecision.scope s) :
    Collide (noDecision .ground) refuseByDecision s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ ⟨h, h'⟩ => h (Or.inl rfl) (Or.inl h')⟩

/-- The conditions cross: a repeated request that is no abuse falls only under st. 2 tač. a, and abuse by requests for new
information only under st. 6 tač. d. `single` is any repeated request that is not an abuse. -/
theorem unsettled {single : Request} (hs : (noDecision .ground).scope single) (hn : ¬ abuse.Holds single)
    (h : abuse.Holds newInformation) :
    ¬ Settled (noDecision .ground) refuseByDecision ∧ ¬ Settled refuseByDecision (noDecision .ground) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := single) hs (fun hb => hn hb.2))
    (not_moreSpecific_of (t := newInformation) ⟨⟨rfl, rfl, rfl⟩, h⟩ (fun ha => by cases ha.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The second request of one user for the same information, 30 days after the first. -/
def second : Request := { witness with requestsMade := 2 }

/-- **Witness** `witness`: the user has already received the information and only 30 days have passed since the previous
request, so by čl. 26 st. 2 tač. a the institution makes no decision; the requests are so frequent that, if the institution
finds them an evident abuse (open term), čl. 26 st. 6 tač. d orders it to refuse this one by a decision. The other two
hypotheses only say that the open term is neither empty of requests for new information nor met by every second request. -/
theorem conflict (h : Determined [abuse] witness) (hNew : Determined [abuse] newInformation)
    (hSecond : ¬ abuse.Holds second) :
    GenuineConflict (noDecision .ground) refuseByDecision :=
  ⟨witness, collide ⟨⟨rfl, rfl, rfl⟩, rfl, by decide⟩ ⟨⟨rfl, rfl, rfl⟩, h _ (by simp)⟩,
    unsettled (single := second) ⟨⟨rfl, rfl, rfl⟩, rfl, by decide⟩ hSecond (hNew _ (by simp))⟩

/-- Control: if st. 2 tač. a forbids a decision only where the institution chooses to notify, it can refuse by a decision
without that notice, and nothing collides. -/
theorem no_conflict_if_only_notified : ¬ GenuineConflict (noDecision .onlyIfNotified) refuseByDecision := by
  intro ⟨_, ⟨_, _, hc⟩, _⟩
  refine hc ⟨false, .refusedByDecision⟩ ⟨fun h => ?_, rfl⟩
  rcases h with h | h <;> cases h

/-- Control: once the 90 days have passed, only st. 6 tač. d is left. -/
theorem no_collision_after_90_days {s : Request} (hd : 90 < s.daysSincePrevious) (r : NoticeRead) :
    ¬ Collide (noDecision r) refuseByDecision s :=
  fun ⟨ha, _, _⟩ => absurd ha.1.2.2 (Nat.not_le.mpr hd)

end BihLaw.Findings.Bih2109CrossCheck
