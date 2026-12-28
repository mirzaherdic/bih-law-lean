import BihLaw.Defeasible

/-!
# BIH-2212, cross-check (MH-1938)

Second formalization, written from the articles alone: Zakon o srednjoj školi (Službene novine Zeničko-dobojskog kantona 9/17) čl. 141 st. 12 tač. b and čl. 161 st. 2
against čl. 117 st. 2, čl. 119 st. 2 and čl. 121 st. 1 of the Krivični zakon Federacije Bosne i Hercegovine.

The cantonal law keeps a convicted person out of the office with no end in time and whatever the sanction was. The
criminal code gives a person who has served the sentence every right that no security measure or legal consequence of
the conviction limits, ends such a consequence after ten years at most, and lets none follow a fine or a suspended
sentence. Čl. 118 st. 2 tač. a counts a ban on performing 'određenih poslova ili funkcija u organima vlasti, trgovačkim
društvima ili u drugim pravnim osobama' among those consequences; a school is a legal person.
-/

namespace BihLaw.Findings.Bih2212CrossCheck

/-! ## Situations -/

/-- What the court imposed (KZ FBiH čl. 117 st. 2, čl. 121 st. 1, čl. 125 st. 1). -/
inductive Sanction where
  /-- 'kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora'. -/
  | longTermPrison
  /-- 'novčana kazna'. -/
  | fine
  /-- 'sudska opomena'. -/
  | admonition
  /-- 'uvjetna osuda'. -/
  | suspended
  /-- 'oslobođen kazne'. -/
  | released
  deriving DecidableEq

/-- The post the person seeks. -/
inductive Post where
  /-- 'direktor'. -/
  | head
  /-- 'vršilac dužnosti direktora'. -/
  | actingHead
  /-- 'odgajatelj, odnosno zaposlenik u domu' (čl. 161 st. 2). -/
  | staff
  /-- Any other post. -/
  | other
  deriving DecidableEq

/-- A person who seeks a post, with the person's criminal record. -/
structure Case where
  post : Post
  /-- 'potvrđena optužnica' for an offence of the kind the cantonal law names. -/
  confirmedIndictment : Bool
  /-- 'izrečena pravosnažna presuda' (a conviction). -/
  finalJudgment : Bool
  /-- 'izrečena … mjera'. -/
  measureImposed : Bool
  /-- The longest prison term, in months, the KZ FBiH allows for the offence (0: not an offence of that code). -/
  maxPrisonFbih : Nat
  /-- The same under the KZ BiH (0: not an offence of that code). -/
  maxPrisonBih : Nat
  /-- The conviction is for an offence laid down by a law in the Federation, to which alone the general part of the
  KZ FBiH applies (čl. 14 st. 1). -/
  underLawInFederation : Bool
  sanction : Sanction
  /-- 'izdržane, oproštene ili zastarjele kazne'. -/
  punishmentEnded : Bool
  /-- Full years since then; for a suspended sentence since the end of probation, for a release from punishment since
  the judgment became final (čl. 125 st. 1 tač. a, b). -/
  years : Nat
  /-- A security measure in force bars the person from the post (čl. 76, čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- A new offence, which stops erasure (čl. 125 st. 1). -/
  newOffence : Bool
  /-- A sexual offence against or trafficking of a child, never erased (čl. 125 st. 4). -/
  neverErased : Bool
  /-- The court erased a sentence of over ten years (čl. 125 st. 2). -/
  courtErased : Bool
  /-- The person meets every condition for the post that has nothing to do with the record. -/
  meetsOtherConditions : Bool

/-- What can happen: the person takes the post or stays out of it. -/
inductive Conduct where
  | takesPost
  | staysOut
  deriving DecidableEq

/-- KZ FBiH čl. 125 st. 1: years after which a conviction is erased by force of law. None for an admonition (the
paragraph does not name it), for over ten years of prison (the court decides, st. 2) or long-term prison (st. 4). -/
def erasurePeriod : Sanction → Option Nat
  | .prison m => if m ≤ 12 then some 3 else if m ≤ 36 then some 5 else if m ≤ 60 then some 10
      else if m ≤ 120 then some 15 else none
  | .longTermPrison => none
  | .fine => some 3
  | .admonition => none
  | .suspended => some 1
  | .released => some 1

/-- The conviction is erased (KZ FBiH čl. 125 st. 1, 2, 4, 5, 6). -/
def Erased (s : Case) : Prop :=
  s.newOffence = false ∧ s.neverErased = false ∧ s.securityMeasure = false ∧ s.confirmedIndictment = false ∧
    s.underLawInFederation = true ∧
    ((∃ n, erasurePeriod s.sanction = some n ∧ n ≤ s.years) ∨
      ((∃ m, s.sanction = .prison m ∧ 120 < m) ∧ s.courtErased = true ∧ 20 ≤ s.years))

/-- Prison or long-term prison, the two sentences čl. 121 st. 1 names. -/
def Sanction.isPrison : Sanction → Bool
  | .prison _ | .longTermPrison => true
  | _ => false

/-- The offence is one the cantonal law names. The article joins the two codes with 'i' ('odredbama … Krivičnog zakona Federacije
Bosne i Hercegovine i Bosne i Hercegovine'): it lists the codes to look in, so an offence of either
counts. The witness is an offence of both, so the narrower reading gives the same (`listed_in_both_codes`). -/
def ListedOffence (s : Case) : Prop := 3 ≤ s.maxPrisonFbih ∨ 3 ≤ s.maxPrisonBih

/-! ## Norms -/

def kzSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := article

def cantonSource (article : String) : Source where
  jurisdiction := .canton "Zeničko-dobojski"
  rank := .law
  act := "Zakon o srednjoj školi"
  gazette := "Službene novine Zeničko-dobojskog kantona 9/17"
  article := article

/-- KZ FBiH čl. 125 st. 7: 'Brisanjem osude iz kaznene evidencije … počinitelj krivičnog djela smatra se
neosuđivanim', and čl. 119 st. 3: 'Pravne posljedice osude prestaju brisanjem osude.' Written elsewhere than the
cantonal bar, so an exception of it. -/
def erasure : Exception Case where
  source := kzSource "čl. 125 st. 7"
  holds := Erased

/-- Čl. 141 st. 12 tač. b: 'Za direktora srednje škole i vršioca dužnosti direktora srednje škole ne može se
imenovati: … osoba protiv koje je potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više
krivičnih djela za koja se odredbama važećeg Krivičnog zakona Federacije Bosne i Hercegovine i Bosne i Hercegovine može
izreći kazna zatvora u trajanju od tri mjeseca i više'.

Conditions: the post, and any one of the three grounds for a listed offence. Neither the sanction imposed nor the time
since the punishment is a condition. The article has no exception; erasure comes from the criminal code. -/
def bar : Norm Case Conduct where
  source := cantonSource "čl. 141 st. 12 tač. b"
  enacted := 20170815
  scope := fun s => (s.post = .head ∨ s.post = .actingHead) ∧ ListedOffence s ∧
    (s.confirmedIndictment = true ∨ s.finalJudgment = true ∨ s.measureImposed = true)
  exceptions := [erasure]
  deontic := .duty fun _ c => c = .staysOut

/-- Čl. 121 st. 1: 'osim onih koja su im ograničena sigurnosnom mjerom'. -/
def bySecurityMeasure : Exception Case where
  source := kzSource "čl. 121 st. 1"
  holds := fun s => s.securityMeasure = true

/-- Čl. 121 st. 1: 'ili nastupanjem pravne posljedice osude', together with čl. 119 st. 2: 'Pravne posljedice osude
koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina od dana izdržane, oproštene ili zastarjele
kazne'. The cantonal bar is read as such a consequence, so it limits the right during those ten years. -/
def byRunningConsequence : Exception Case where
  source := kzSource "čl. 119 st. 2"
  holds := fun s => s.years < 10

/-- KZ FBiH čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora,
osuđene osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih …'.

Conditions: a final conviction for an offence under a law in the Federation (čl. 14 st. 1), a prison sentence, served,
pardoned or time-barred. No confirmed indictment and the other conditions for the post met: the right is to acquire the
post as others do, and the article lifts only what follows from the conviction. -/
def rehabilitation : Norm Case Conduct where
  source := kzSource "čl. 121 st. 1"
  enacted := 20030801
  scope := fun s => s.finalJudgment = true ∧ s.underLawInFederation = true ∧ s.sanction.isPrison = true ∧
    s.punishmentEnded = true ∧ s.confirmedIndictment = false ∧ s.meetsOtherConditions = true
  exceptions := [bySecurityMeasure, byRunningConsequence]
  deontic := .permission fun _ c => c = .takesPost

/-- KZ FBiH čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena
novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' From the day of the judgment the
person may acquire the post despite the conviction. A security measure keeps its effect (čl. 62 st. 6). -/
def noConsequence : Norm Case Conduct where
  source := kzSource "čl. 117 st. 2"
  enacted := 20030801
  scope := fun s => s.finalJudgment = true ∧ s.underLawInFederation = true ∧ s.sanction.isPrison = false ∧
    s.confirmedIndictment = false ∧ s.meetsOtherConditions = true
  exceptions := [bySecurityMeasure]
  deontic := .permission fun _ c => c = .takesPost

/-! ## The conflict -/

/-- Six years of prison, served twelve years ago, for an offence both codes punish with up to ten years. -/
def servedLongAgo (p : Post) : Case where
  post := p
  confirmedIndictment := false
  finalJudgment := true
  measureImposed := false
  maxPrisonFbih := 120
  maxPrisonBih := 120
  underLawInFederation := true
  sanction := .prison 72
  punishmentEnded := true
  years := 12
  securityMeasure := false
  newOffence := false
  neverErased := false
  courtErased := false
  meetsOtherConditions := true

/-- Theft (KZ FBiH čl. 286 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine'), punished by a fine paid less than a
year ago. (Corrected after the comparison: the blind version kept the ten-year offence of `servedLongAgo`, for which a
mere fine is hardly possible.) -/
def fined (p : Post) : Case :=
  { servedLongAgo p with maxPrisonFbih := 36, maxPrisonBih := 0, sanction := .fine, years := 0 }

/-- A sentence of six years is erased only after fifteen, so the conviction still stands after twelve. -/
theorem served_not_erased (p : Post) : ¬ Erased (servedLongAgo p) := by
  simp [Erased, servedLongAgo, erasurePeriod]

theorem fined_not_erased (p : Post) : ¬ Erased (fined p) := by
  simp [Erased, fined, servedLongAgo, erasurePeriod]

/-- The two norms are of different legal orders and neither has a clause on priority: nothing settles them. -/
theorem unsettled : ¬ Settled bar rehabilitation ∧ ¬ Settled rehabilitation bar :=
  unsettled_of_order_ne (by simp [bar, rehabilitation, cantonSource, kzSource]) (fun h => h) (fun h => h)

theorem unsettled_fined : ¬ Settled bar noConsequence ∧ ¬ Settled noConsequence bar :=
  unsettled_of_order_ne (by simp [bar, noConsequence, cantonSource, kzSource]) (fun h => h) (fun h => h)

/-- **Every post the bar names.** Twelve years after a six-year sentence was served no consequence of the conviction
can run any more and čl. 121 st. 1 lets the person take the post; the cantonal law still keeps the person out. -/
theorem conflict_at (p : Post) (hp : p = .head ∨ p = .actingHead) :
    GenuineConflictAt bar rehabilitation (servedLongAgo p) := by
  refine ⟨⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨?_, ?_⟩, .takesPost, rfl, ?_⟩, unsettled⟩
  · exact hp
  · simp [ListedOffence, servedLongAgo]
  · simp [servedLongAgo]
  · intro e he
    simp only [bar, List.mem_singleton] at he
    subst he
    exact served_not_erased p
  · simp [rehabilitation, servedLongAgo, Sanction.isPrison]
  · simp [rehabilitation, bySecurityMeasure, byRunningConsequence, servedLongAgo]
  · intro h
    cases h

/-- **The conflict.** Witness: a candidate for head of a secondary school in Zeničko-dobojski kanton who served six years of prison and has been free for twelve, with no new offence
and no security measure. The conviction is not erased (fifteen years, čl. 125 st. 1 tač. f), so the person falls under
čl. 141 st. 12 tač. b; the ten years of čl. 119 st. 2 are over, so the person falls under čl. 121 st. 1 as well. -/
theorem conflict : GenuineConflict bar rehabilitation :=
  ⟨_, conflict_at .head (by simp)⟩

/-- **The second limb of the claim.** A person only fined for theft is barred at once, although no
consequence of the conviction can follow a fine. -/
theorem conflict_fined : GenuineConflict bar noConsequence := by
  refine ⟨fined .head, ⟨⟨⟨?_, ?_, ?_⟩, ?_⟩, ⟨?_, ?_⟩, .takesPost, rfl, ?_⟩, unsettled_fined⟩
  · simp [fined, servedLongAgo]
  · simp [ListedOffence, fined, servedLongAgo]
  · simp [fined, servedLongAgo]
  · intro e he
    simp only [bar, List.mem_singleton] at he
    subst he
    exact fined_not_erased _
  · simp [noConsequence, fined, servedLongAgo, Sanction.isPrison]
  · simp [noConsequence, bySecurityMeasure, fined, servedLongAgo]
  · intro h
    cases h

/-! ## The bar for employees of a pupils' home -/

/-- The words of čl. 161 st. 2 that only the body named can apply to a conviction. -/
def unfit : OpenTerm Case where
  term := "krivično djelo koje, s obzirom na prirodu krivičnog djela, takvu osobu čini nepodobnom za rad s djecom"
  source := cantonSource "čl. 161 st. 2"
  decidedBy := "the pupils' home as employer"
  why := "the paragraph lists no offences; whether the list and the proviso on rehabilitation of čl. 120 st. 1 guide it is not said"

/-- Čl. 161 st. 2: 'Osobi kojoj je izrečena pravosnažna presuda za krivično djelo koje, s obzirom na prirodu krivičnog
djela, takvu osobu čini nepodobnom za rad s djecom neće biti dozvoljen rad u svojstvu odgajatelja, odnosno zaposlenika u
domu.'

Conditions: the post, a final conviction, and the open term. Čl. 120 st. 1 calls workers
of a school unfit unless rehabilitated; if the home applies that proviso here, the open term does not hold. -/
def staffBar : Norm Case Conduct where
  source := cantonSource "čl. 161 st. 2"
  enacted := 20170815
  scope := fun s => (s.post = .staff) ∧ s.finalJudgment = true ∧ unfit.Holds s
  exceptions := [erasure]
  deontic := .duty fun _ c => c = .staysOut

/-- **The conflict for employees of a pupils' home**, if the body finds that the offence makes the person unfit to work with children: the
same person, twelve years after the sentence was served. -/
theorem conflict_staff (h : Determined [unfit] (servedLongAgo .staff)) :
    GenuineConflict staffBar rehabilitation := by
  refine ⟨servedLongAgo .staff, ⟨⟨⟨?_, rfl, ?_⟩, ?_⟩, ⟨?_, ?_⟩, .takesPost, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [staffBar, rehabilitation, cantonSource, kzSource]) (fun h => h) (fun h => h)⟩
  · simp [servedLongAgo]
  · exact h unfit (by simp)
  · intro e he
    simp only [staffBar, List.mem_singleton] at he
    subst he
    exact served_not_erased _
  · simp [rehabilitation, servedLongAgo, Sanction.isPrison]
  · simp [rehabilitation, bySecurityMeasure, byRunningConsequence, servedLongAgo]
  · intro h
    cases h

/-! ## Controls -/

/-- During the ten years of čl. 119 st. 2 the bar and čl. 121 st. 1 do not collide. -/
theorem no_collision_within_ten_years (s : Case) (h : s.years < 10) : ¬ Collide bar rehabilitation s :=
  not_collide_of_defeated_right ⟨byRunningConsequence, by simp [rehabilitation], h⟩

/-- Once the conviction is erased nothing collides either. -/
theorem no_collision_once_erased (s : Case) (h : Erased s) : ¬ Collide bar rehabilitation s :=
  not_collide_of_defeated_left ⟨erasure, by simp [bar], h⟩

/-- **The reading not taken.** If a clean record were only a condition for the post and no consequence of the
conviction, čl. 121 st. 1 would give no right to a post whose conditions the person does not meet, and nothing would
collide. Against it: čl. 118 st. 2 tač. a and b list bans on functions and posts among the consequences, and čl. 117 to
119 would bind no law that words its ban as a condition. -/
def rehabilitationUnderConditions : Norm Case Conduct :=
  { rehabilitation with exceptions := ⟨cantonSource "čl. 141 st. 12 tač. b", bar.scope⟩ :: rehabilitation.exceptions }

theorem no_conflict_if_only_a_condition : ¬ GenuineConflict bar rehabilitationUnderConditions :=
  fun ⟨_, h⟩ => not_genuine_of_defeated
    (Or.inr ⟨_, List.mem_cons_self _ _, h.1.1.1⟩) h

/-- The witness also falls under the bar if 'i' asks for an offence that both codes punish with three months or more. -/
theorem listed_in_both_codes (p : Post) :
    3 ≤ (servedLongAgo p).maxPrisonFbih ∧ 3 ≤ (servedLongAgo p).maxPrisonBih := by
  simp [servedLongAgo]

/-- čl. 120 of the same law calls a worker sentenced to prison for listed offences unfit 'osim ako je nastupila
rehabilitacija po posebnom zakonu'. 'Rehabilitacija' is the heading of čl. 121 of the criminal code. If that proviso were carried over to the head of the
school, nothing would collide. The article on the head repeats the ban without it, so this is the reading not taken. -/
def barWithRehabilitation : Norm Case Conduct :=
  { bar with exceptions := ⟨cantonSource "čl. 120 st. 1", rehabilitation.applies⟩ :: bar.exceptions }

theorem no_conflict_if_proviso_reaches_head : ¬ GenuineConflict barWithRehabilitation rehabilitation :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, h.1.2.1⟩) h

end BihLaw.Findings.Bih2212CrossCheck
