import BihLaw.Defeasible

/-!
# BIH-2176, cross-check (MH-1931)

Kanton 10, Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji čl. 39 st. 1 and 2, against the Federation's Krivični
zakon, čl. 121 st. 1 with čl. 119 st. 2 and čl. 117 st. 2.

Written from the claim and the articles in `corpus/`, without the first formalization.

The Federation's Krivični zakon is applied to the offences laid down by the laws in the Federation (čl. 14 st. 1), cantonal
laws among them (čl. 2 st. 1). It says that a conviction can have legal consequences only within limits: čl. 117 st. 2 (none
after a fine, a court admonition, a suspended sentence or a release from punishment), čl. 119 st. 2 (a ban on acquiring rights
lasts ten years at most from the day the punishment was served, remitted or time-barred), čl. 119 st. 3 (it ends with the
erasure of the conviction). Outside those limits čl. 121 st. 1 lets the convicted person acquire all rights. Čl. 118 st. 2
tač. a and b name 'zabrana vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim
osobama' and 'zabrana sticanja određenih zvanja, poziva ili zanimanja', so a bar from the teaching profession is one of the
consequences the code limits.
-/

namespace BihLaw.Findings.Bih2176CrossCheck

/-- The group of offences, in the words of the cantonal article. -/
inductive Offence where
  /-- 'kazneno djelo protiv dostojanstva ličnosti i morala' -/
  | dignityAndMorals
  /-- 'kazneno djelo protiv braka, obitelji i mladeži' -/
  | family
  /-- 'kazneno djelo protiv života i tijela' -/
  | lifeAndBody
  /-- 'kazneno djelo protiv Ustavom utvrđenog ustroja Županije, FBiH i BiH' -/
  | constitutionalOrder
  /-- Any other offence. -/
  | other
  deriving DecidableEq, Repr

/-- The post in question, with the names of the cantonal law. -/
inductive Post where
  /-- 'odgojitelj' -/
  | educator
  /-- 'stručni suradnik' -/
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

/-! ## Open term -/

def unworthy : OpenTerm Situation where
  term := "Nedostojnost za obavljanje predškolskog odgoja"
  source := { jurisdiction := .canton "10", rank := .law,
              act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
              gazette := "Narodne novine Hercegbosanske županije 8/09",
              article := "čl. 39 st. 2" }
  decidedBy := "Upravno vijeće predškolske ustanove"
  why := "the board assesses unworthiness in each single case; the article gives no test"

/-! ## The norms -/

def cantonSource : Source where
  jurisdiction := .canton "10"
  rank := .law
  act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji"
  gazette := "Narodne novine Hercegbosanske županije 8/09"
  article := "čl. 39 st. 1, 2"

def codeSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := article

/-- Čl. 39 st. 1: 'Odgojitelji i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv
dostojanstva ličnosti i morala, kazneno djelo protiv braka, obitelji i mladeži, kazneno djelo protiv života i tijela te za
kazneno djelo protiv Ustavom utvrđenog ustroja Županije, FBiH i BiH, kao ni osobe kojima je izrečena sigurnosna, ili zaštitna
mjera zabrane obavljanja djelatnosti odgoja i obrazovanja.' St. 2: 'Nedostojnost za obavljanje predškolskog odgoja iz stavka (1)
ovog članka u svakom pojedinačnom slučaju cijeni Upravno vijeće predškolske ustanove.' The board's assessment is read as a
condition of the bar (`unworthy`), the reading more favourable to the person. No limit of time is written, and nothing tells the
board to stop at ten years or to leave out the milder sanctions. An erased conviction is left out (Krivični zakon čl. 125 st. 7). -/
def ban : Norm Situation Conduct where
  source := cantonSource
  scope s := (s.post = .educator ∨ s.post = .associate) ∧
    ((s.finallyConvicted = true ∧ s.erased = false ∧ (s.offence = .dignityAndMorals ∨ s.offence = .family ∨ s.offence = .lifeAndBody ∨ s.offence = .constitutionalOrder)) ∨ s.securityMeasure = true) ∧
    unworthy.Holds s
  deontic := .duty fun _ c => c = .staysOut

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

/-- A person who wants to be a preschool teacher, convicted under the Federation's code of a serious bodily injury with a sentence of seven years of prison (čl. 172 st. 2: one to eight years), who served it twelve years ago, has no security measure and was not convicted again. Seven years are erased only after fifteen (čl. 125 st. 1 tač. f). -/
def witness : Situation where
  post := .educator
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

theorem unsettled (p : Norm Situation Conduct) (hj : p.source.jurisdiction = .fbih) (hy : ¬ p.yields ban.source) :
    ¬ Settled p ban ∧ ¬ Settled ban p :=
  unsettled_of_order_ne (by rw [hj]; decide) hy id

/-- **The conflict.** The witness falls under the cantonal ban, which has no limit of time and under which the board found the person unworthy (`h`). It also falls under
čl. 121 st. 1: the sentence is served, no security measure runs, and a consequence of the conviction could last only ten years
(čl. 119 st. 2). The code lets the person take the post; the cantonal law forbids it. The two laws are of different legal
orders, and neither has a clause that gives way to the other. -/
theorem conflict (h : Determined [unworthy] witness) : GenuineConflict rehabilitation ban := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, ⟨7, rfl⟩, rfl⟩, ?_⟩, ⟨⟨Or.inl rfl, Or.inl ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩, .takesPost, rfl, ?_⟩, unsettled _ rfl id⟩
  · intro e he
    simp only [rehabilitation, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [witness]
    · intro h
      exact absurd (h.2.2 rfl) (by decide)
  · intro e he; cases he
  · intro h; cases h

/-- The second limb of the claim: after a fine no consequence can follow at all (čl. 117 st. 2), and the cantonal ban
does not ask what the court imposed. -/
theorem conflict_after_fine (h : Determined [unworthy] fined) : GenuineConflict noConsequence ban := by
  refine ⟨fined, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨Or.inl rfl, Or.inl ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩, .takesPost, rfl, ?_⟩, unsettled _ rfl id⟩
  · intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [fined, witness]
  · intro e he; cases he
  · intro h; cases h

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

/-- Control: where the board does not find the person unworthy, the ban does not apply and nothing collides. -/
theorem no_collision_if_not_unworthy (s : Situation) (h : ¬ unworthy.Holds s) : ¬ Collide rehabilitation ban s :=
  fun hc => h hc.2.1.1.2.2

end BihLaw.Findings.Bih2176CrossCheck
