import BihLaw.Defeasible

/-!
# BIH-2181: blind cross-check (MH-1932)

Hercegovačko-neretvanski kanton, Zakon o srednjoškolskom odgoju i obrazovanju, čl. 94 st. 1, against the Federation's Criminal Code, čl. 121 st. 1 with
čl. 119 st. 2, čl. 118 st. 2 tač. b and čl. 117 st. 2: a convicted person as teacher, professional associate, educator or manager in a secondary school or pupils' home in Hercegovačko-neretvanski kanton.
Written from the articles in `corpus/` and the claim alone.
-/

namespace BihLaw.Findings.Bih2181CrossCheck

/-- The posts the act distinguishes. -/
inductive Post where
  | teacher
  | associate
  | educator
  | manager
  | otherEmployee
  deriving DecidableEq

/-- What the court imposed: the two penalties čl. 121 st. 1 of the Criminal Code names, the four outcomes čl. 117 st. 2 names, and
juvenile prison, which neither names. -/
inductive Penalty where
  | prison
  | longTermPrison
  | juvenilePrison
  | fine
  | courtAdmonition
  | suspended
  | releasedFromPenalty
  deriving DecidableEq

/-- A person with a conviction who seeks a post. -/
structure Situation where
  post : Post
  /-- The post is in a secondary school or a pupils' home ('u srednjoj školi i đačkom domu'). -/
  inInstitution : Bool
  /-- The person meets every other condition for the post (education, health, citizenship, no pending proceedings, …). -/
  otherwiseQualified : Bool
  /-- 'pravosnažno osuđen': the judgment is final. -/
  finallyConvicted : Bool
  /-- The offence is one 'propisan zakonima u Federaciji' (Criminal Code čl. 14 st. 1): the general part governs it. -/
  offenceUnderFederationLaw : Bool
  /-- The offender was an adult of 21 or more, so that no special law on children and younger adults applies (čl. 14 st. 2). -/
  adultOffender : Bool
  /-- A sexual offence against, or trafficking of, a child: such a conviction is never erased (čl. 125 st. 4), and a law of the
  Federation on a register of such offenders exists (13/24, named in a cantonal law) that the corpus does not hold. -/
  offenceAgainstChild : Bool
  penalty : Penalty
  /-- The penalty was served, remitted or became time-barred ('izdržane, oproštene ili zastarjele kazne'). -/
  penaltyEnded : Bool
  /-- Full months since that day. -/
  monthsSinceEnd : Nat
  /-- The conviction was erased (čl. 125). -/
  erased : Bool
  /-- A security measure banning the profession is in force (čl. 71 tač. c, čl. 76). -/
  professionBanned : Bool
  /-- The legal consequence was ended early by the court, an amnesty or a pardon (čl. 120 st. 2, 122 st. 1, 123 st. 1). -/
  consequenceLifted : Bool

/-- What the person does about the post. -/
inductive Conduct where
  | takeUpPost
  | stayOut
  deriving DecidableEq

def cantonSource : Source where
  jurisdiction := .canton "Hercegovačko-neretvanski"
  rank := .law
  act := "Zakon o srednjoškolskom odgoju i obrazovanju"
  gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06"
  article := "čl. 94 st. 1"

def codeSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := article

/-- The open condition of the bar. -/
def unfit : OpenTerm Situation where
  term := "kazneno djelo koje ih čini nedostojnim za obavljanje odgojno-obrazovne djelatnosti"
  source := cantonSource
  decidedBy := "stručni organ odgojno-obrazovne ustanove (the expert body of the institution), under its general act (čl. 94 st. 2)"
  why := "The act lists no offences and gives no measure; whether an offence has this effect is judged case by case."

/-- Hercegovačko-neretvanski kanton, čl. 94 st. 1: 'Nastavnici, stručni saradnici, odgajatelji i rukovodeći radnici u srednjoj školi i đačkom domu ne mogu biti lica koja su
pravosnažno osuđena za kazneno djelo koje ih čini nedostojnim za obavljanje odgojno-obrazovne djelatnosti.' St. 2: 'Nedostojnost
za obavljanje odgojno-obrazovne djelatnosti u skladu sa općim aktom ocjenjuje stručni organ odgojno-obrazovne ustanove.'

Conditions: a final conviction; the open term (the offence makes the person unworthy), which the expert body of the institution
assesses; a post as teacher, professional associate, educator or manager in a secondary school or pupils' home. Other staff is not
named. No time limit and no kind of penalty is named.

Exception: a person whose conviction is erased 'smatra se neosuđivanim' (Criminal Code čl. 125 st. 7), so is not convicted. -/
def bar : Norm Situation Conduct where
  source := cantonSource
  scope := fun s => s.finallyConvicted = true ∧ s.inInstitution = true ∧
    (s.post = .teacher ∨ s.post = .associate ∨ s.post = .educator ∨ s.post = .manager) ∧ unfit.Holds s
  exceptions := [{ source := codeSource "čl. 125 st. 7", holds := fun s => s.erased = true }]
  deontic := .duty fun _ c => c = .stayOut

/-- A security measure still limits the person (čl. 121 st. 1: 'osim onih koja su im ograničena sigurnosnom mjerom'). -/
def measureInForce : Exception Situation where
  source := codeSource "čl. 121 st. 1"
  holds := fun s => s.professionBanned = true

/-- A legal consequence may still limit the person (čl. 121 st. 1: '… ili nastupanjem pravne posljedice osude'). A ban on acquiring
'određenih zvanja, poziva ili zanimanja' is such a consequence (čl. 118 st. 2 tač. b) and lasts 'najduže deset godina od dana
izdržane, oproštene ili zastarjele kazne' (čl. 119 st. 2); it ends earlier with the erasure (čl. 119 st. 3), or by a decision
of the court, an amnesty or a pardon. -/
def consequenceInForce : Exception Situation where
  source := codeSource "čl. 119 st. 2"
  holds := fun s => s.monthsSinceEnd ≤ 120 ∧ s.erased = false ∧ s.consequenceLifted = false

/-- Criminal Code čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena
sigurnosnom mjerom ili nastupanjem pravne posljedice osude.'

Conditions: a final conviction to prison or long-term prison under a law in the Federation (čl. 14 st. 1), of an adult; the
penalty ended; the person qualifies as anyone else must. Offences against children are left out, as the law on them is not read. -/
def rehabilitation : Norm Situation Conduct where
  source := codeSource "čl. 121 st. 1"
  enacted := 20030801
  scope := fun s => s.finallyConvicted = true ∧ s.offenceUnderFederationLaw = true ∧ s.adultOffender = true ∧
    s.offenceAgainstChild = false ∧ (s.penalty = .prison ∨ s.penalty = .longTermPrison) ∧ s.penaltyEnded = true ∧
    s.otherwiseQualified = true
  exceptions := [measureInForce, consequenceInForce]
  deontic := .permission fun _ c => c = .takeUpPost

/-- Criminal Code čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' Read as leaving the person free to take up the
post: the ban on acquiring a profession (čl. 118 st. 2 tač. b) cannot arise. A security measure is no legal consequence and stays. -/
def noConsequence : Norm Situation Conduct where
  source := codeSource "čl. 117 st. 2"
  enacted := 20030801
  scope := fun s => s.finallyConvicted = true ∧ s.offenceUnderFederationLaw = true ∧ s.adultOffender = true ∧
    s.offenceAgainstChild = false ∧ (s.penalty = .fine ∨ s.penalty = .courtAdmonition ∨ s.penalty = .suspended ∨
      s.penalty = .releasedFromPenalty) ∧ s.otherwiseQualified = true
  exceptions := [measureInForce]
  deontic := .permission fun _ c => c = .takeUpPost

/-- Six years of prison, served eleven years ago (132 months): over ten years, so no ban on acquiring the profession can still
run, and under the fifteen years after which such a conviction is erased (čl. 125 st. 1 tač. f). -/
def witness : Situation where
  post := .teacher
  inInstitution := true
  otherwiseQualified := true
  finallyConvicted := true
  offenceUnderFederationLaw := true
  adultOffender := true
  offenceAgainstChild := false
  penalty := .prison
  penaltyEnded := true
  monthsSinceEnd := 132
  erased := false
  professionBanned := false
  consequenceLifted := false

/-- The same person fined, one year after paying (erased only after three years, čl. 125 st. 1 tač. c). -/
def fined : Situation := { witness with penalty := .fine, monthsSinceEnd := 12 }

theorem bar_applies {s : Situation} (hs : s = witness ∨ s = fined) (h : unfit.Holds s) : bar.applies s := by
  rcases hs with rfl | rfl <;>
    exact ⟨⟨rfl, rfl, by simp [witness, fined], h⟩, by simp [bar, witness, fined]⟩

/-- **The conflict.** The witness finished a prison sentence of six years eleven years ago; the conviction is not erased and no
security measure runs. Čl. 121 st. 1 lets them acquire every right, the profession included, since a legal consequence lasts ten
years at most. The canton's act still bars them, if its body finds the offence to be of the kind it names. The two are laws of
different legal orders and neither gives way to the other, so no rule settles it. -/
theorem conflict (h : unfit.Holds witness) : GenuineConflict rehabilitation bar := by
  refine ⟨witness, ⟨?_, bar_applies (Or.inl rfl) h, .takeUpPost, rfl, ?_⟩, ?_⟩
  · refine ⟨by simp [rehabilitation, witness], ?_⟩
    simp [rehabilitation, measureInForce, consequenceInForce, witness]
  · intro hc; cases hc
  · exact unsettled_of_order_ne (by simp [rehabilitation, bar, codeSource, cantonSource]) (fun hy => hy) (fun hy => hy)

/-- The second half of the claim: after a fine no legal consequence arises at all, yet the canton's act bars the person. -/
theorem conflict_after_fine (h : unfit.Holds fined) : GenuineConflict noConsequence bar := by
  refine ⟨fined, ⟨?_, bar_applies (Or.inr rfl) h, .takeUpPost, rfl, ?_⟩, ?_⟩
  · refine ⟨by simp [noConsequence, fined, witness], ?_⟩
    simp [noConsequence, measureInForce, fined, witness]
  · intro hc; cases hc
  · exact unsettled_of_order_ne (by simp [noConsequence, bar, codeSource, cantonSource]) (fun hy => hy) (fun hy => hy)

/-- Control: within ten years of the end of a prison sentence nothing collides, unless the consequence was lifted. -/
theorem no_collision_within_ten_years {s : Situation} (hm : s.monthsSinceEnd ≤ 120) (hl : s.consequenceLifted = false) :
    ¬ Collide rehabilitation bar s := by
  intro ⟨⟨_, ha⟩, ⟨_, hb⟩, _⟩
  have he : s.erased = false := by
    have := hb _ (List.mem_singleton.2 rfl)
    simpa using this
  exact ha consequenceInForce (by simp [rehabilitation]) ⟨hm, he, hl⟩

/-- Control: once the conviction is erased nothing collides. -/
theorem no_collision_after_erasure {s : Situation} (he : s.erased = true) : ¬ Collide rehabilitation bar s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, he⟩

/-- The reading not taken: the bar is only a condition of the post, not a limit on a right that follows from a conviction, so čl. 121
st. 1 does not reach it. -/
def rehabilitationBesideConditions : Norm Situation Conduct :=
  { rehabilitation with exceptions := [measureInForce, consequenceInForce, { source := cantonSource, holds := bar.scope }] }

/-- Control: on that reading nothing collides. It is not taken: čl. 118 st. 2 tač. b names a ban on acquiring a profession as a legal
consequence of a conviction, whatever the law that lays it down calls it, and the bar turns on the conviction alone. -/
theorem no_conflict_if_only_a_condition : ¬ GenuineConflict rehabilitationBesideConditions bar := by
  intro ⟨s, ⟨⟨_, ha⟩, ⟨hs, _⟩, _⟩, _⟩
  exact ha { source := cantonSource, holds := bar.scope } (by simp [rehabilitationBesideConditions]) hs

end BihLaw.Findings.Bih2181CrossCheck
