import BihLaw.Defeasible

/-!
# BIH-1823, second formalization (MH-1692): the majority for decrees with the force of law in the Hercegovačko-neretvanski kanton

Written without sight of the first module. Texts read in `corpus/`: Ustav Hercegovačko-neretvanskog kantona (2/98, 3/98,
4/00, 7/04, Amendments XIII–XVIII of 2021) čl. 1, 4, 9, 21–53, 85–90; Ustav Federacije Bosne i Hercegovine čl. V.1–V.10,
IV.B.9, IV.C.10, IV.C.12, IX.11b, IX.11d; Zakon o Vladi Hercegovačko-neretvanskog kantona (3/07, 5/09) čl. 1–18.

* **Canton's Constitution**, čl. 52 st. 1: "Vlada je ovlaštena donositi uredbe sa zakonskom snagom u vanrednim okolnostima
  kad Skupština nije u stanju djelovati." St. 4: "Uredbe iz stava 1. ovog člana Vlada donosi dvotrećinskom većinom
  uključujući većinu glasova članova Vlade iz reda hrvatskoga naroda i većinu glasova članova Vlade iz reda bošnjačkoga
  naroda i većinu glasova članova Vlade iz reda srpskog naroda."
* **Federation's Constitution**, čl. V.9 f): "sve odluke vlade donose se prostom većinom glasova prisutnih koji glasaju."
* **Canton's law**, Zakon o Vladi čl. 12 st. 3: "Sve odluke Vlade donose se prostom većinom glasova prisutnih koji
  glasaju."; čl. 16 st. 2: "Vlada donosi uredbe sa zakonskom snagom u skladu sa Ustavom Kantona."

**What the two rules say.** Each tells when a proposal put to the vote is adopted. The situation is the vote taken, and the
conduct is what is done with the proposal: it is treated as adopted or not. A Government that always reaches the higher
majority meets both rules, but that does not reconcile them: the Federation's rule makes a simple majority enough, the
canton's makes it not enough (`no_collision_with_all_majorities` and `no_collision_without_simple_majority` are the votes
where they agree).

**'Sve odluke' covers decrees.** The provision has no exception and speaks of how the Government decides, whatever the act is
called. The canton's list of acts (Zakon o Vladi čl. 16 st. 1) uses 'odluke' also for one kind of act, beside decrees; read
so narrowly, čl. V.9 f) would leave the majority for every decree and ruling open. `no_collision_if_decrees_excluded` shows
that reading. The power itself is one 'utvrđen[a] … kantonalnim ustavom' (čl. V.9 e)); čl. V.9 has no other majority for it.

**The judgment U-48/17** (56/18) found an earlier wording of čl. 52 st. 4 contrary to Amendments XXVII–XXIX, on the equality
of the peoples. The wording here is the later one, of 2021, with the Serb members. Its operative part names no simple majority.

**Changed after the comparison** (MH-1692; the blind version is the commit before). It encoded 'kad Skupština nije u stanju
djelovati' as a `Bool` the witness set to true and only 'vanrednim okolnostima' as an open term. The whole phrase is now the
open term, as in the first module, since the inability to act needs a determination too. Nothing else changed.
-/

namespace BihLaw.Findings.Bih1823CrossCheck

/-- The members of the Government from one people, and how they voted. -/
structure Group where
  members : Nat
  votedFor : Nat
  votedAgainst : Nat

/-- A proposal voted on by a canton's Government. -/
structure Vote where
  /-- the canton is the Hercegovačko-neretvanski kanton -/
  hnk : Bool
  /-- the proposal is a decree with the force of law (čl. 52 st. 1) -/
  decreeWithForceOfLaw : Bool
  croats : Group
  bosniaks : Group
  serbs : Group
  others : Group

def Vote.members (s : Vote) : Nat := s.croats.members + s.bosniaks.members + s.serbs.members + s.others.members
def Vote.inFavour (s : Vote) : Nat := s.croats.votedFor + s.bosniaks.votedFor + s.serbs.votedFor + s.others.votedFor
def Vote.against (s : Vote) : Nat :=
  s.croats.votedAgainst + s.bosniaks.votedAgainst + s.serbs.votedAgainst + s.others.votedAgainst

/-- What is done with the proposal after the vote. -/
inductive Outcome where
  | adopted
  | notAdopted
  deriving DecidableEq

/-- 'Prosta većina glasova prisutnih koji glasaju': more votes for than against. -/
def SimpleMajority (s : Vote) : Prop := s.against < s.inFavour

/-- More than half of a people's members of the Government. -/
def Group.Majority (g : Group) : Prop := g.members < 2 * g.votedFor

/-- Čl. 52 st. 4. The text does not say whether two thirds are counted of all members or of those voting; all members is
used, and in the witnesses all vote, so both counts are the same. -/
def QualifiedMajority (s : Vote) : Prop :=
  2 * s.members ≤ 3 * s.inFavour ∧ s.croats.Majority ∧ s.bosniaks.Majority ∧ s.serbs.Majority

/-- The rule 'the proposal is adopted if and only if `m`'. -/
def adoptedIff (m : Vote → Prop) : Deontic Vote Outcome := .duty fun s c => c = .adopted ↔ m s

def cantonConstitution (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution
    act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o Vladi Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 3/07, 5/09"
    article := article }

/-- Čl. 52 st. 1, the ground of the power. -/
def extraordinary : OpenTerm Vote :=
  { term := "u vanrednim okolnostima kad Skupština nije u stanju djelovati"
    source := cantonConstitution "čl. 52 st. 1"
    decidedBy := "the Government of the canton when it adopts the decree; in a dispute, the Constitutional Court of the Federation (čl. IV.C.10 st. 2 d) of its Constitution)"
    why := "the canton's Constitution does not say which circumstances are extraordinary or when the Assembly is unable to act" }

/-- Čl. 52 st. 4 with st. 1 (quoted above). Conditions: the Government of this canton; a decree with the force of law;
extraordinary circumstances in which the Assembly is unable to act (open term). -/
def qualifiedMajorityForDecrees : Norm Vote Outcome :=
  { source := cantonConstitution "čl. 52 st. 4"
    scope := fun s => s.hnk = true ∧ s.decreeWithForceOfLaw = true ∧ extraordinary.Holds s
    deontic := adoptedIff QualifiedMajority }

/-- Čl. V.9 f): "sve odluke vlade donose se prostom većinom glasova prisutnih koji glasaju." Condition: a decision of a
canton's government; every `Vote` is one. No exception. Priority: čl. V.4, "Ustavi kantona moraju biti u skladu sa ovim
ustavom." -/
def simpleMajorityForAll : Norm Vote Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution
        act := "Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
        article := "čl. V.9 tač. f" }
    scope := fun _ => True
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := adoptedIff SimpleMajority }

/-- Wherever both apply, a proposal with a simple majority and without the canton's majorities is a genuine conflict. -/
theorem conflict_of_vote (s : Vote) (ha : qualifiedMajorityForDecrees.scope s)
    (hs : SimpleMajority s) (hq : ¬ QualifiedMajority s) :
    GenuineConflictAt qualifiedMajorityForDecrees simpleMajorityForAll s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl trivial,
    fun _ hc => hq (hc.1.1 (hc.2.2 hs))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Assembly cannot act in extraordinary circumstances. The Government, a president and eleven ministers (Zakon o Vladi
čl. 6 st. 1), votes on a decree with the force of law. All twelve vote: 7 for, 5 against. -/
def witness : Vote :=
  { hnk := true, decreeWithForceOfLaw := true
    croats := ⟨5, 3, 2⟩, bosniaks := ⟨5, 3, 2⟩, serbs := ⟨1, 1, 0⟩, others := ⟨1, 0, 1⟩ }

/-- **Čl. 52 st. 4 of the canton's Constitution against čl. V.9 f) of the Federation's.** In the witness 7 of 12 are a simple
majority, so the decree is adopted for the Federation's Constitution; two thirds are 8, so it is not for the canton's. The
hypothesis is that the circumstances are extraordinary and the Assembly is unable to act. -/
theorem conflict (h : extraordinary.Holds witness) : GenuineConflict qualifiedMajorityForDecrees simpleMajorityForAll :=
  ⟨witness, conflict_of_vote witness ⟨rfl, rfl, h⟩
    (by unfold SimpleMajority; decide) (fun hq => absurd hq.1 (by decide))⟩

/-- The same Government; ten vote for the decree and the two Serb members against. -/
def serbMembersAgainst : Vote :=
  { witness with croats := ⟨5, 5, 0⟩, bosniaks := ⟨5, 5, 0⟩, serbs := ⟨2, 0, 2⟩, others := ⟨0, 0, 0⟩ }

/-- The majorities within each people collide with the simple majority by themselves: two thirds are reached here. -/
theorem conflict_by_people (h : extraordinary.Holds serbMembersAgainst) :
    2 * serbMembersAgainst.members ≤ 3 * serbMembersAgainst.inFavour ∧
      GenuineConflict qualifiedMajorityForDecrees simpleMajorityForAll :=
  ⟨by decide, serbMembersAgainst, conflict_of_vote _ ⟨rfl, rfl, h⟩
    (by unfold SimpleMajority; decide) (fun hq => absurd hq.2.2.2 (by unfold Group.Majority; decide))⟩

/-! ## The canton's law -/

/-- Zakon o Vladi čl. 16 st. 2: "Vlada donosi uredbe sa zakonskom snagom u skladu sa Ustavom Kantona." It sends the adoption
of these decrees to the canton's Constitution, so it takes them out of čl. 12 st. 3. -/
def decreesFollowConstitution : Exception Vote :=
  { source := cantonLaw "čl. 16 st. 2"
    holds := fun s => s.decreeWithForceOfLaw = true }

/-- Zakon o Vladi čl. 12 st. 3 (quoted above), with čl. 16 st. 2 as its exception. -/
def lawSimpleMajority : Norm Vote Outcome :=
  { source := cantonLaw "čl. 12 st. 3"
    scope := fun s => s.hnk = true
    exceptions := [decreesFollowConstitution]
    deontic := adoptedIff SimpleMajority }

/-- Čl. 12 st. 3 of the law read with čl. 16 st. 2 does not collide with the canton's Constitution in any vote. The finding
rests on the Federation's Constitution. -/
theorem law_no_conflict : ¬ GenuineConflict qualifiedMajorityForDecrees lawSimpleMajority := by
  intro ⟨s, hc, _⟩
  exact hc.2.1.2 decreesFollowConstitution (.head _) hc.1.1.2.1

/-- The other reading, on which čl. 16 st. 2 is only about when and on what decrees may be adopted: then the law collides
with the canton's Constitution too (a law against its constitution). -/
theorem law_conflict_if_no_exception (h : extraordinary.Holds witness) :
    GenuineConflict qualifiedMajorityForDecrees { lawSimpleMajority with exceptions := [] } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ hc => absurd (hc.1.1 (hc.2.2 (by unfold SimpleMajority; decide))).1 (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A vote with the canton's majorities and a simple majority is adopted under both. -/
theorem no_collision_with_all_majorities (s : Vote) (hq : QualifiedMajority s) (hs : SimpleMajority s) :
    ¬ Collide qualifiedMajorityForDecrees simpleMajorityForAll s :=
  fun h => h.2.2 .adopted ⟨⟨fun _ => hq, fun _ => rfl⟩, ⟨fun _ => hs, fun _ => rfl⟩⟩

/-- A vote with neither is adopted under none. -/
theorem no_collision_without_simple_majority (s : Vote) (hq : ¬ QualifiedMajority s) (hs : ¬ SimpleMajority s) :
    ¬ Collide qualifiedMajorityForDecrees simpleMajorityForAll s :=
  fun h => h.2.2 .notAdopted ⟨⟨fun e => (by cases e), fun e => absurd e hq⟩, ⟨fun e => (by cases e), fun e => absurd e hs⟩⟩

/-- The reading not adopted: 'odluke' in čl. V.9 f) as a kind of act that leaves out decrees with the force of law. -/
theorem no_collision_if_decrees_excluded (s : Vote) :
    ¬ Collide qualifiedMajorityForDecrees
      { simpleMajorityForAll with scope := fun s => s.decreeWithForceOfLaw = false } s := by
  intro h
  have h1 : s.decreeWithForceOfLaw = true := h.1.1.2.1
  have h2 : s.decreeWithForceOfLaw = false := h.2.1.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih1823CrossCheck
