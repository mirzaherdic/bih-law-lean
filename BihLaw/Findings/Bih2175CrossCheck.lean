import BihLaw.Defeasible

/-!
# BIH-2175, cross-check (MH-1931)

Kanton 10, Zakon o srednjem školstvu čl. 97 st. 1, against the Federation's Krivični zakon, čl. 121 st. 1 with čl. 119 st. 2 and čl. 117 st. 2.

Written from the claim and the articles in `corpus/`, without the first formalization. After the comparison the closing words on other
offences, first written as an open term no theorem used, became the parameter `unworthy`: the conflict holds for any reading of them.

The Federation's Krivični zakon is applied to the offences laid down by the laws in the Federation (čl. 14 st. 1), cantonal
laws among them (čl. 2 st. 1). It says that a conviction can have legal consequences only within limits: čl. 117 st. 2 (none
after a fine, a court admonition, a suspended sentence or a release from punishment), čl. 119 st. 2 (a ban on acquiring rights
lasts ten years at most from the day the punishment was served, remitted or time-barred), čl. 119 st. 3 (it ends with the
erasure of the conviction). Outside those limits čl. 121 st. 1 lets the convicted person acquire all rights. Čl. 118 st. 2
tač. a and b name 'zabrana vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim
osobama' and 'zabrana sticanja određenih zvanja, poziva ili zanimanja', so a bar from the teaching profession is one of the
consequences the code limits.
-/

namespace BihLaw.Findings.Bih2175CrossCheck

/-- The group of offences, in the words of the cantonal article. -/
inductive Offence where
  /-- 'kazneno djelo protiv ustavnog ustrojstva' -/
  | constitutionalOrder
  /-- 'kazneno djelo protiv života i tijela' -/
  | lifeAndBody
  /-- 'kazneno djelo protiv spolne slobode i ćudoređa' -/
  | sexualFreedom
  /-- 'kazneno djelo protiv braka, obitelji i mladeži' -/
  | family
  /-- Any other offence. -/
  | other
  deriving DecidableEq, Repr

/-- The post in question, with the names of the cantonal law. -/
inductive Post where
  /-- 'profesor općeobrazovne ili stručno-teoretske nastave (čl. 96 st. 2)' -/
  | professor
  /-- 'stručni učitelj u praktičnoj nastavi (čl. 96 st. 2)' -/
  | vocationalTeacher
  /-- 'stručni suradnik (čl. 98 st. 3)' -/
  | associate
  | otherPost
  deriving DecidableEq, Repr

/-- What the court imposed. -/
inductive Sanction where
  /-- 'kazna zatvora' or 'kazna dugotrajnog zatvora', of so many years, not suspended. -/
  | prison (years : Nat)
  /-- 'novčana kazna' -/
  | fine
  /-- 'sudska opomena', 'uvjetna osuda', or 'oslobođen kazne' -/
  | milder
  deriving DecidableEq, Repr

/-- A person who seeks a post, with their conviction. -/
structure Situation where
  post : Post
  /-- 'pravomoćno osuđen' -/
  finallyConvicted : Bool
  offence : Offence
  /-- The offence is laid down by a law in the Federation and judged under the code in force since 1 August 2003 (čl. 14 st. 1). -/
  underFederationLaw : Bool
  sanction : Sanction
  /-- The punishment was served, remitted or time-barred ('izdržana, oproštena ili zastarjela'). -/
  punishmentOver : Bool
  /-- Full years since that day. -/
  yearsSince : Nat
  /-- The conviction was erased (čl. 125); the person then counts as not convicted (st. 7). -/
  erased : Bool
  /-- A security measure bars the person from this work (čl. 121 st. 1, 'ograničena sigurnosnom mjerom'). -/
  securityMeasure : Bool
  deriving DecidableEq, Repr

/-- What the person does. -/
inductive Conduct where
  | takesPost
  | staysOut
  deriving DecidableEq, Repr

/-- Čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska
opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' Only an unsuspended prison sentence is left. -/
def Sanction.canHaveConsequences : Sanction → Bool
  | .prison _ => true
  | _ => false

/-- The longest time the code leaves to a ban on acquiring rights: čl. 117 st. 2; čl. 119 st. 2 'traju najduže deset godina od
dana izdržane, oproštene ili zastarjele kazne'; čl. 119 st. 3 'prestaju brisanjem osude'. A law may lay down a shorter time;
the cantonal article lays down none. -/
def BarCanRun (s : Situation) : Prop :=
  s.sanction.canHaveConsequences = true ∧ s.erased = false ∧ (s.punishmentOver = true → s.yearsSince < 10)

/-! ## The norms -/

def cantonSource : Source where
  jurisdiction := .canton "10"
  rank := .law
  act := "Zakon o srednjem školstvu"
  gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08"
  article := "čl. 97 st. 1"

def codeSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := article

/-- Čl. 97 st. 1: 'Učitelji i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv ustavnog
ustrojstva, kazneno djelo protiv života i tijela, kazneno djelo protiv spolne slobode i ćudoređa, kazneno djelo protiv braka,
obitelji i mladeži, ili neko drugo kazneno djelo koje ih čini nedostojnim za obavljanje nastavničkih poslova.' 'Učitelji' is read
as the teachers of čl. 96 st. 2 (the article ends with 'nastavničkih poslova'); the witness is a professional associate, whom
the article names, so the result does not depend on that. The words on unworthiness qualify the other offences only: they add
persons to the bar and take none out. `unworthy` stands for whatever they are taken to cover. No limit of
time, no exception for a mild sanction and no assessment of the case are written. An erased conviction is left out, since the
person then counts as not convicted (Krivični zakon čl. 125 st. 7). -/
def banWith (unworthy : Situation → Prop) : Norm Situation Conduct where
  source := cantonSource
  scope s := s.post ≠ .otherPost ∧
    s.finallyConvicted = true ∧ s.erased = false ∧ (s.offence = .constitutionalOrder ∨ s.offence = .lifeAndBody ∨ s.offence = .sexualFreedom ∨ s.offence = .family ∨ (s.offence = .other ∧ unworthy s))
  deontic := .duty fun _ c => c = .staysOut

/-- The bar for the named groups of offences only. -/
def ban : Norm Situation Conduct := banWith fun _ => False

/-- Čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene osobe
uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena
sigurnosnom mjerom ili nastupanjem pravne posljedice osude.' The second exception reaches as far as the code lets a consequence
last (`BarCanRun`); both exceptions are written as such. -/
def rehabilitation : Norm Situation Conduct where
  source := codeSource "čl. 121 st. 1, čl. 119 st. 2"
  scope s := s.finallyConvicted = true ∧ s.underFederationLaw = true ∧ (∃ y, s.sanction = .prison y) ∧
    s.punishmentOver = true
  exceptions := [
    { source := codeSource "čl. 121 st. 1", holds := fun s => s.securityMeasure = true },
    { source := codeSource "čl. 119 st. 2, 3, čl. 121 st. 1", holds := BarCanRun }]
  deontic := .permission fun _ c => c = .takesPost

/-- Čl. 117 st. 2 for the milder sanctions: no legal consequence can follow, so the conviction leaves the person free to acquire
the profession (čl. 118 st. 2 tač. b names that ban as such a consequence). A security measure is no legal consequence of the
conviction, so it stays an exception. -/
def noConsequence : Norm Situation Conduct where
  source := codeSource "čl. 117 st. 2, čl. 118 st. 2"
  scope s := s.finallyConvicted = true ∧ s.underFederationLaw = true ∧ s.sanction.canHaveConsequences = false
  exceptions := [{ source := codeSource "čl. 73, 121 st. 1", holds := fun s => s.securityMeasure = true }]
  deontic := .permission fun _ c => c = .takesPost

/-! ## The conflict -/

/-- A person who wants to be a professional associate of a secondary school, convicted under the Federation's code of a serious bodily injury with a sentence of seven years of prison (čl. 172 st. 2: one to eight years), who served it twelve years ago, has no security measure and was not convicted again. Seven years are erased only after fifteen (čl. 125 st. 1 tač. f). -/
def witness : Situation where
  post := .associate
  finallyConvicted := true
  offence := .lifeAndBody
  underFederationLaw := true
  sanction := .prison 7
  punishmentOver := true
  yearsSince := 12
  erased := false
  securityMeasure := false

/-- The same person, but fined for a light bodily injury (čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'), a year after
paying; a fine is erased after three years (čl. 125 st. 1 tač. c). -/
def fined : Situation := { witness with sanction := .fine, yearsSince := 1 }

/-- Čl. 125 st. 1 tač. c to f: the years after which a prison sentence is erased by law, up to ten years of prison. -/
def erasureYears (prison : Nat) : Option Nat :=
  if prison ≤ 1 then some 3 else if prison ≤ 3 then some 5 else if prison ≤ 5 then some 10
  else if prison ≤ 10 then some 15 else none

/-- The witness is possible: seven years of prison are erased only after fifteen years, and twelve have passed. -/
theorem witness_not_yet_erased : erasureYears 7 = some 15 ∧ witness.yearsSince < 15 := by decide

theorem unsettled (u : Situation → Prop) (p : Norm Situation Conduct) (hj : p.source.jurisdiction = .fbih)
    (hy : ¬ p.yields (banWith u).source) : ¬ Settled p (banWith u) ∧ ¬ Settled (banWith u) p :=
  unsettled_of_order_ne (by rw [hj]; exact fun h => Jurisdiction.noConfusion h) hy id

/-- The conflict after prison, whatever other offences are taken to make a person unworthy. -/
theorem conflict_with_any_other_offences (u : Situation → Prop) : GenuineConflict rehabilitation (banWith u) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, ⟨7, rfl⟩, rfl⟩, ?_⟩, ⟨⟨by decide, rfl, rfl, Or.inr (Or.inl rfl)⟩, ?_⟩, .takesPost, rfl, ?_⟩, unsettled u _ rfl id⟩
  · intro e he
    simp only [rehabilitation, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [witness]
    · intro h
      exact absurd (h.2.2 rfl) (by decide)
  · intro e he; cases he
  · intro h; cases h

/-- **The conflict.** The witness falls under the cantonal ban, which has no limit of time. It also falls under
čl. 121 st. 1: the sentence is served, no security measure runs, and a consequence of the conviction could last only ten years
(čl. 119 st. 2). The code lets the person take the post; the cantonal law forbids it. The two laws are of different legal
orders, and neither has a clause that gives way to the other. -/
theorem conflict : GenuineConflict rehabilitation ban := conflict_with_any_other_offences _

/-- The same after a fine, whatever other offences are taken to make a person unworthy. -/
theorem fine_with_any_other_offences (u : Situation → Prop) : GenuineConflict noConsequence (banWith u) := by
  refine ⟨fined, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨by decide, rfl, rfl, Or.inr (Or.inl rfl)⟩, ?_⟩, .takesPost, rfl, ?_⟩, unsettled u _ rfl id⟩
  · intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [fined, witness]
  · intro e he; cases he
  · intro h; cases h

/-- The second limb of the claim: after a fine no consequence can follow at all (čl. 117 st. 2), and the cantonal ban
does not ask what the court imposed. -/
theorem conflict_after_fine : GenuineConflict noConsequence ban := fine_with_any_other_offences _

/-! ## Controls -/

/-- Control: within ten years of the end of the punishment čl. 121 st. 1 itself leaves room for the bar, and nothing
collides. The conflict is only about the missing limit of time. -/
theorem no_collision_within_ten_years (s : Situation) (hp : s.sanction.canHaveConsequences = true)
    (he : s.erased = false) (hy : s.yearsSince < 10) : ¬ Collide rehabilitation ban s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), hp, he, fun _ => hy⟩

/-- Control, the reading not taken: if the cantonal article were no legal consequence of the conviction but a condition of the
post that the code leaves alone, čl. 121 st. 1 would have it as an exception, and nothing would collide. The code's own list
(čl. 118 st. 2) speaks against that reading. -/
def rehabilitationIfOwnCondition : Norm Situation Conduct :=
  { rehabilitation with
    exceptions := { source := cantonSource, holds := ban.scope } :: rehabilitation.exceptions }

theorem no_conflict_if_own_condition : ¬ GenuineConflict rehabilitationIfOwnCondition ban := by
  intro ⟨_, hg⟩
  exact not_collide_of_defeated_left ⟨_, List.mem_cons_self .., hg.1.2.1.1⟩ hg.1

end BihLaw.Findings.Bih2175CrossCheck
