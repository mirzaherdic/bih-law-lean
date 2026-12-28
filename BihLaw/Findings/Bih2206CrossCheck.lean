import BihLaw.Defeasible

/-!
# BIH-2206, cross-check: a bar without a time limit against the limits of the FBiH criminal code

Second formalization, written from the articles in `corpus/` and the claim alone.
`Zakon o odgoju i obrazovanju u osnovnoj školi` (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24) čl. 74 st. 2 tač. g
against the FBiH Krivični zakon čl. 121 st. 1 with čl. 119 st. 2, and čl. 117 st. 2.
-/

namespace BihLaw.Findings.Bih2206CrossCheck

/-- The offence of the final conviction, by the groups the cantonal article names. -/
inductive Offence where
  /-- 'protiv ustavima utvrđenog ustroja Županije, Federacije Bosne i Hercegovine i BiH' -/
  | againstConstitutionalOrder
  /-- 'zapuštanja i zlostavljanja djeteta ili maloljetne osobe' -/
  | neglectOrAbuseOfChild
  /-- 'neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe' -/
  | physicalAbuseOfChild
  /-- Any other offence. -/
  | other
  deriving DecidableEq

/-- The sanction the judgment pronounced (FBiH Krivični zakon čl. 41, 117 st. 2). -/
inductive Sanction where
  /-- 'kazna zatvora' or 'kazna dugotrajnog zatvora', not suspended -/
  | prison
  /-- 'novčana kazna' -/
  | fine
  /-- 'sudska opomena' -/
  | admonition
  /-- 'uvjetna osuda' -/
  | suspended
  /-- 'učinitelj oslobođen kazne' -/
  | released
  deriving DecidableEq

/-- A finally convicted natural person who would now take up a post with the institution. -/
structure Situation where
  offence : Offence
  /-- The offence is prescribed by a law in the Federation, so the general part of the code
  applies (čl. 14 st. 1: 'krivičnih djela propisanih zakonima u Federaciji'). -/
  underFederationLaw : Bool
  sanction : Sanction
  /-- The prison sentence is served, remitted or time-barred ('izdržane, oproštene ili zastarjele kazne'). -/
  punishmentOver : Bool
  /-- Full years since that day. -/
  yearsSince : Nat
  /-- The conviction is erased, so the person counts as not convicted (čl. 125 st. 7). -/
  erased : Bool
  /-- A court ended the legal consequence early (čl. 120 st. 2). -/
  consequenceEndedByCourt : Bool
  /-- A security or protective measure banning work in education is in force. -/
  measureInForce : Bool
  /-- Every other condition for the post is met (qualification, health and the like). -/
  otherConditionsMet : Bool

/-- What is done about the post. -/
inductive Conduct where
  | takesPost
  | doesNotTakePost
  deriving DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
    article := "čl. 74 st. 2 tač. g" }

def codeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := article }

/-- The person counts as finally convicted of an offence the article names. -/
def ListedConviction (s : Situation) : Prop :=
  s.erased = false ∧ s.offence ≠ .other

/-- čl. 74 st. 2 tač. g: 'Da bi određena osoba mogla zasnovati radni odnos u osnovnoj školi mora ispunjavati sljedeće opće uvjete: … g) da nije pravomoćno osuđena za kazneno djelo protiv ustavima utvrđenog ustroja Županije, Federacije Bosne i Hercegovine i BiH, kazneno djelo zapuštanja i zlostavljanja djeteta ili maloljetne osobe ili neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe'

Condition: a final conviction of a listed offence. The article covers every employee of the school. Tač. f
(a confirmed indictment) is read as about pending proceedings, since otherwise tač. g would add nothing.
The article names neither the sanction nor a time after which the bar ends. An erased conviction does
not count (Krivični zakon čl. 125 st. 7). -/
def bar : Norm Situation Conduct where
  source := cantonalSource
  enacted := 20171124
  scope s := ListedConviction s
  deontic := .duty fun _ c => c = .doesNotTakePost

/-- 'osim onih koja su im ograničena sigurnosnom mjerom' (čl. 121 st. 1). -/
def limitedByMeasure : Exception Situation where
  source := codeSource "čl. 121 st. 1"
  holds s := s.measureInForce = true

/-- 'ili nastupanjem pravne posljedice osude' (čl. 121 st. 1), with its longest duration: 'Pravne posljedice
osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina od dana izdržane, oproštene
ili zastarjele kazne' (čl. 119 st. 2). Such a ban covers posts and professions (čl. 118 st. 2 tač. a, b); it ends
earlier with the erasure (čl. 119 st. 3) or by a court's decision (čl. 120 st. 2). -/
def limitedByConsequence : Exception Situation where
  source := codeSource "čl. 121 st. 1, čl. 119 st. 2, 3, čl. 120 st. 2"
  holds s := s.yearsSince < 10 ∧ s.erased = false ∧ s.consequenceEndedByCourt = false

/-- Čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora,
osuđene osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih
koja su im ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude.' The general part covers
offences prescribed by laws in the Federation (čl. 14 st. 1). The right is to acquire the post like
anybody else, so all other conditions for it must be met. -/
def rehabilitated : Norm Situation Conduct where
  source := codeSource "čl. 121 st. 1, čl. 119 st. 2"
  enacted := 20030801
  scope s := s.underFederationLaw = true ∧ s.sanction = .prison ∧ s.punishmentOver = true ∧
    s.otherConditionsMet = true
  exceptions := [limitedByMeasure, limitedByConsequence]
  deontic := .permission fun _ c => c = .takesPost

/-- Čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' The conviction then takes no right
away, so the person may take the post as before; a measure still limits it. -/
def noConsequence : Norm Situation Conduct where
  source := codeSource "čl. 117 st. 2"
  enacted := 20030801
  scope s := s.underFederationLaw = true ∧ s.sanction ≠ .prison ∧ s.otherConditionsMet = true
  exceptions := [limitedByMeasure]
  deontic := .permission fun _ c => c = .takesPost

/-- Sentenced to eight years of prison for an offence against the constitutional order of the Federation (čl. 155 st. 1 of the criminal code: prison of at least three years),
the sentence served eleven years ago. The conviction is not erased: over five years of prison that takes fifteen
years (čl. 125 st. 1 tač. f). No measure is in force. -/
def witness : Situation :=
  { offence := .againstConstitutionalOrder, underFederationLaw := true, sanction := .prison
    punishmentOver := true, yearsSince := 11, erased := false, consequenceEndedByCourt := false
    measureInForce := false, otherConditionsMet := true }

/-- A suspended sentence for the neglect of a child (čl. 219 st. 1: prison of three months to three years). The
suspended sentence is within its limits (čl. 62 st. 3, 4) and not yet erased (čl. 125 st. 1 tač. b). (Corrected in the comparison
with the first module: this witness first kept the offence of `witness`, for which no sentence can be suspended.) -/
def suspendedWitness : Situation :=
  { witness with offence := .neglectOrAbuseOfChild, sanction := .suspended, punishmentOver := false, yearsSince := 0 }

theorem rehabilitated_applies : rehabilitated.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rehabilitated, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [limitedByMeasure, witness]
  · simp [limitedByConsequence, witness]

theorem noConsequence_applies : noConsequence.applies suspendedWitness := by
  refine ⟨⟨rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [limitedByMeasure, suspendedWitness, witness]

/-- Eleven years after an eight-year sentence the criminal code lets the person acquire every right, this post
included, while the cantonal article still bars it: the conviction is listed and not erased. The two laws are of
different legal orders and neither gives way to the other. -/
theorem conflict : GenuineConflict rehabilitated bar :=
  ⟨witness, ⟨rehabilitated_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .takesPost, rfl, by intro h; cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same clash after a suspended sentence, from which no legal consequence can follow. -/
theorem conflict_after_suspended : GenuineConflict noConsequence bar :=
  ⟨suspendedWitness, ⟨noConsequence_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .takesPost, rfl, by intro h; cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in the first ten years the code itself leaves room for the bar, so nothing collides, unless a court
has ended it or the conviction is erased. -/
theorem no_collision_within_ten_years (s : Situation) (hy : s.yearsSince < 10) (he : s.erased = false)
    (hc : s.consequenceEndedByCourt = false) : ¬ Collide rehabilitated bar s :=
  not_collide_of_defeated_left ⟨limitedByConsequence, by simp [rehabilitated], hy, he, hc⟩

/-- Control: once the conviction is erased the cantonal article no longer reaches the person. -/
theorem no_collision_once_erased (s : Situation) (he : s.erased = true) :
    ¬ Collide rehabilitated bar s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.1
  rw [he] at h
  cases h

/-- The bar with the ten years of čl. 119 st. 2 read into its silence on time, for a person whose prison sentence is over. -/
def barCapped : Norm Situation Conduct :=
  { bar with scope := fun s => bar.scope s ∧ s.erased = false ∧ s.yearsSince < 10 ∧ s.consequenceEndedByCourt = false }

/-- Control (added in the comparison), the main objection: on that reading nothing collides after prison. It is not followed, since the
article bars whoever has been convicted, names no end and does not refer to the criminal code. -/
theorem no_conflict_if_capped : ¬ GenuineConflict rehabilitated barCapped := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  obtain ⟨_, he, hy, hc⟩ := hb.1
  exact ha.2 limitedByConsequence (by simp [rehabilitated]) ⟨hy, he, hc⟩

end BihLaw.Findings.Bih2206CrossCheck
