import BihLaw.Defeasible

/-!
# BIH-2179, cross-check (MH-1941)

Second formalization, written from the articles before the first one was opened.

* Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21), čl. 54 st. 1 tač. g: nobody on whom a final judgment imposed prison for
  a criminal offence can enter the police, traffic offences aside, with no limit of time.
* Krivični zakon Federacije Bosne i Hercegovine, čl. 121 st. 1: after a prison sentence is served, pardoned or
  time-barred the person 'mogu sticati sva prava', except those limited by a security measure or by a legal
  consequence of the conviction; čl. 119 st. 2: consequences that forbid acquiring rights last 'najduže deset godina'.

Time is counted in months.

After the comparison (MH-1941) one thing was corrected. The cantonal law also shuts out a candidate with a security
obstacle (čl. 54 st. 1 tač. h, čl. 62 st. 2, 3), and the state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b counts
'pravosnažne sudske presude od najmanje tri mjeseca zatvorske kazne' among the obstacles. The blind version overlooked
this: its witness, sentenced to six years, was said to meet every other condition. `conflict` now rests on a sentence of
two months, a witness taken from the first module; the blind proof is `conflict_long_sentence`. The norms are unchanged.
-/

namespace BihLaw.Findings.Bih2179CrossCheck

/-- The two ranks in which a person enters the police. -/
inductive EntryRank where
  | policajac
  | mladjiInspektor
  deriving DecidableEq

/-- What the final judgment imposed. A suspended sentence only 'utvrđuje kaznu' (Krivični zakon čl. 62 st. 1), and
juvenile prison is a punishment of its own (čl. 43 st. 3), so both are kept apart from prison. -/
inductive Sanction where
  | none
  | novcana
  | uvjetna
  | maloljetnickiZatvor
  | zatvor
  | dugotrajniZatvor
  deriving DecidableEq

/-- Prison or long-term prison, the two punishments čl. 121 st. 1 names. -/
def Sanction.isPrison : Sanction → Prop
  | .zatvor => True
  | .dugotrajniZatvor => True
  | _ => False

/-- A person who seeks to enter the police of the canton in a starting rank. -/
structure Candidate where
  rank : EntryRank
  /-- Age now, in months. -/
  age : Nat
  /-- Every other condition of the police law (citizenship, schooling, health, no pending proceedings, …) is met. -/
  otherConditions : Bool
  /-- The punishment a final judgment imposed on the person. -/
  sanction : Sanction
  /-- Its length in months. -/
  sentence : Nat
  /-- Age when the offence was committed, in months. -/
  ageAtOffence : Nat
  /-- The offence is one against the safety of traffic. -/
  traffic : Bool
  /-- The offence is laid down by a law in the Federation (Krivični zakon čl. 14 st. 1). -/
  federationOffence : Bool
  /-- The punishment has been served, pardoned or has become time-barred. -/
  over : Bool
  /-- Months since that day. -/
  since : Nat
  /-- A security measure forbids the person this occupation. -/
  securityMeasure : Bool
  /-- A court has ended the legal consequence (čl. 120 st. 2). -/
  endedByCourt : Bool
  /-- The conviction has been erased (čl. 125). -/
  erased : Bool

/-- `enters`: the person is taken into the police as a candidate who meets the conditions. -/
structure Conduct where
  enters : Bool

/-- The age conditions of the police law: 18 to 27 years for policajac, up to 35 for mlađi inspektor. -/
def ageOk (s : Candidate) : Prop :=
  216 ≤ s.age ∧ match s.rank with
    | .policajac => s.age ≤ 324
    | .mladjiInspektor => s.age ≤ 420

def policeSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := "čl. 54 st. 1 tač. g" }

def codeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := article }

/-- Krivični zakon čl. 125 st. 7: 'Brisanjem osude iz kaznene evidencije … počinitelj krivičnog djela smatra se
neosuđivanim.' After erasure the bar of the police law has no conviction to rest on. -/
def erasure : Exception Candidate :=
  { source := codeSource "čl. 125 st. 7", holds := fun s => s.erased = true }

/-- 'osim za krivična djela protiv sigurnosti saobraćaja u skladu sa krivičnim zakonodavstvom' (the same item). -/
def trafficOffence : Exception Candidate :=
  { source := policeSource, holds := fun s => s.traffic = true }

/-- čl. 54 st. 1 tač. g: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … g) da protiv nje nije pokrenut krivični
postupak i da nije izrečena pravomoćna kazna zatvora za krivično djelo, osim za krivična djela protiv sigurnosti
saobraćaja u skladu sa krivičnim zakonodavstvom, te da nije kažnjavana za prekršaj sa obilježjem nasilja'.
The words set no time limit and do not mention the end of the punishment. The conditions are those of the item: a final
judgment imposed prison for a criminal offence, whatever law laid the offence down. -/
def policeBar : Norm Candidate Conduct :=
  { source := policeSource
    enacted := 20191113
    scope := fun s => s.sanction.isPrison
    exceptions := [trafficOffence, erasure]
    deontic := .duty fun _ c => c.enters = false }

/-- 'osim onih koja su im ograničena sigurnosnom mjerom' (čl. 121 st. 1). -/
def bySecurityMeasure : Exception Candidate :=
  { source := codeSource "čl. 121 st. 1", holds := fun s => s.securityMeasure = true }

/-- 'ili nastupanjem pravne posljedice osude' (čl. 121 st. 1). The bar of the police law is such a consequence:
čl. 118 st. 2 lists 'zabrana vršenja određenih poslova ili funkcija u organima vlasti' and 'zabrana sticanja određenih
zvanja, poziva ili zanimanja', and čl. 117 st. 3 lets a law lay it down. It limits the person only while it lasts:
'najduže deset godina od dana izdržane, oproštene ili zastarjele kazne' (čl. 119 st. 2), not after erasure (čl. 119
st. 3), and not after a court ended it once three years had passed (čl. 120 st. 2). -/
def byConsequence : Exception Candidate :=
  { source := codeSource "čl. 119 st. 2"
    holds := fun s => s.since ≤ 120 ∧ s.erased = false ∧ ¬ (s.endedByCourt = true ∧ 36 ≤ s.since) }

/-- Čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im
ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude.' The general part applies to offences laid down
by laws in the Federation (čl. 14 st. 1). A right is acquired under its own conditions, so the conditions of the
police law that do not concern the conviction must be met. -/
def rehabilitation : Norm Candidate Conduct :=
  { source := codeSource "čl. 121 st. 1; čl. 119 st. 2"
    enacted := 20030801
    scope := fun s => s.sanction.isPrison ∧ s.over = true ∧ s.federationOffence = true ∧
      s.otherConditions = true ∧ ageOk s
    exceptions := [bySecurityMeasure, byConsequence]
    deontic := .permission fun _ c => c.enters = true }

/-- The period after which a prison conviction is erased by force of law (čl. 125 st. 1 tač. c to f), in months; none
above ten years (st. 2: only by decision of a court). -/
def erasurePeriod (sentence : Nat) : Option Nat :=
  if sentence ≤ 12 then some 36
  else if sentence ≤ 36 then some 60
  else if sentence ≤ 60 then some 120
  else if sentence ≤ 120 then some 180
  else none

/-- An offence at 22, not one against traffic; six years of prison; the rest pardoned two years later (čl. 123 st. 1:
'djelimično oslobođenje od izvršenja kazne'); ten and a half years since that day. The person is 34 and a half and
applies for mlađi inspektor. -/
def witness : Candidate :=
  { rank := .mladjiInspektor, age := 414, otherConditions := true, sanction := .zatvor, sentence := 72
    ageAtOffence := 264, traffic := false, federationOffence := true, over := true, since := 126
    securityMeasure := false, endedByCourt := false, erased := false }

/-- The witness is possible: an adult of more than 21 at the time of the offence, two years until the pardon, ten and
a half since, and the conviction not yet due for erasure (fifteen years for a sentence of five to ten years). -/
theorem witness_possible :
    252 ≤ witness.ageAtOffence ∧ witness.ageAtOffence + 24 + witness.since = witness.age ∧
      erasurePeriod witness.sentence = some 180 ∧ witness.since < 180 := by
  decide

/-- The two norms are of different legal orders and neither gives way by a clause. -/
theorem unsettled : ¬ Settled rehabilitation policeBar ∧ ¬ Settled policeBar rehabilitation :=
  unsettled_of_order_ne (by simp [rehabilitation, policeBar, codeSource, policeSource])
    (fun h => h) (fun h => h)

theorem policeBar_applies {s : Candidate} (h : s.sanction.isPrison) (he : s.erased = false)
    (ht : s.traffic = false) : policeBar.applies s := by
  refine ⟨h, ?_⟩
  intro e hm
  simp [policeBar] at hm
  rcases hm with rfl | rfl
  · simp [trafficOffence, ht]
  · simp [erasure, he]

theorem rehabilitation_applies {s : Candidate} (h : rehabilitation.scope s) (hm : s.securityMeasure = false)
    (hc : ¬ byConsequence.holds s) : rehabilitation.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp [rehabilitation] at he
  rcases he with rfl | rfl
  · simp [bySecurityMeasure, hm]
  · exact hc

/-- More than ten years after the punishment ended, with the conviction not erased, the criminal code lets the witness
acquire every right whose other conditions the witness meets, the post in the police among them; the police law forbids
taking the witness because of the same conviction. The witness falls under both: a final prison sentence for an offence
under a law in the Federation, the punishment over, no security measure, and a legal consequence that can no longer
last. No rule decides between them. It stands only if the security obstacle, which this sentence also is, counts as the
same conviction under another name and not as another condition of the post. -/
theorem conflict_long_sentence : GenuineConflict rehabilitation policeBar := by
  refine ⟨witness, ⟨?_, ?_, ⟨true⟩, rfl, ?_⟩, unsettled⟩
  · exact rehabilitation_applies ⟨trivial, rfl, rfl, rfl, by decide, by show _ ≤ _; decide⟩ rfl
      (by simp [byConsequence, witness])
  · exact policeBar_applies trivial rfl rfl
  · simp [policeBar]

/-- The same collision for a policajac of 26: two years of prison for an offence at 21, served; three and a half years later
a court ended the consequence under čl. 120 st. 2, before the five years for erasure. This too depends on how the security obstacle
is read. -/
def courtWitness : Candidate :=
  { rank := .policajac, age := 320, otherConditions := true, sanction := .zatvor, sentence := 24
    ageAtOffence := 254, traffic := false, federationOffence := true, over := true, since := 42
    securityMeasure := false, endedByCourt := true, erased := false }

theorem conflict_after_court_decision :
    GenuineConflictAt rehabilitation policeBar courtWitness := by
  refine ⟨⟨?_, ?_, ⟨true⟩, rfl, ?_⟩, unsettled⟩
  · exact rehabilitation_applies ⟨trivial, rfl, rfl, rfl, by decide, by show _ ≤ _; decide⟩ rfl
      (by simp [byConsequence, courtWitness])
  · exact policeBar_applies trivial rfl rfl
  · simp [policeBar]

/-- A sentence that is a security obstacle under the state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b:
'pravosnažne sudske presude od najmanje tri mjeseca zatvorske kazne'. -/
def SecurityObstacle (s : Candidate) : Prop := s.sanction.isPrison ∧ 3 ≤ s.sentence

/-- An offence at 21; two months of prison, served at 22; eleven years since. The conviction is not erased, because of a new
offence within three years, punished with a fine (čl. 125 st. 1 and its tač. c), or because the gain from the offence
has not been fully confiscated (čl. 125 st. 6). The person is 33 and applies for mlađi inspektor. -/
def shortWitness : Candidate :=
  { rank := .mladjiInspektor, age := 396, otherConditions := true, sanction := .zatvor, sentence := 2
    ageAtOffence := 256, traffic := false, federationOffence := true, over := true, since := 132
    securityMeasure := false, endedByCourt := false, erased := false }

theorem shortWitness_no_obstacle : ¬ SecurityObstacle shortWitness := by
  simp [SecurityObstacle, shortWitness]

/-- More than ten years after two months of prison the criminal code lets the person acquire the post, whose other conditions,
the absence of a security obstacle among them, are met; the police law forbids taking them because of that conviction.
No rule decides between the two. -/
theorem conflict : GenuineConflict rehabilitation policeBar := by
  refine ⟨shortWitness, ⟨?_, ?_, ⟨true⟩, rfl, ?_⟩, unsettled⟩
  · exact rehabilitation_applies ⟨trivial, rfl, rfl, rfl, by decide, by show _ ≤ _; decide⟩ rfl
      (by simp [byConsequence, shortWitness])
  · exact policeBar_applies trivial rfl rfl
  · simp [policeBar]

/-! ## Controls -/

/-- Within the ten years, with no court decision and no erasure, the bar is a consequence the code allows. -/
theorem no_conflict_within_ten_years {s : Candidate} (h : s.since ≤ 120) (he : s.erased = false)
    (hc : s.endedByCourt = false) : ¬ GenuineConflictAt rehabilitation policeBar s :=
  not_genuine_of_defeated (Or.inl ⟨byConsequence, by simp [rehabilitation], h, he, by simp [hc]⟩)

/-- After erasure the person counts as never convicted and the bar falls away. -/
theorem no_conflict_after_erasure {s : Candidate} (h : s.erased = true) :
    ¬ GenuineConflictAt rehabilitation policeBar s :=
  not_genuine_of_defeated (Or.inr ⟨erasure, by simp [policeBar], h⟩)

/-- A sentence for an offence against the safety of traffic is outside the bar. -/
theorem no_conflict_for_traffic_offence {s : Candidate} (h : s.traffic = true) :
    ¬ GenuineConflictAt rehabilitation policeBar s :=
  not_genuine_of_defeated (Or.inr ⟨trafficOffence, by simp [policeBar], h⟩)

/-- The reading not taken: a clean record is a mere condition of the post, like schooling, and čl. 121 st. 1 lets the
person acquire the post only under it. -/
def rehabilitationUnderAllConditions : Norm Candidate Conduct :=
  { rehabilitation with scope := fun s => rehabilitation.scope s ∧ ¬ policeBar.applies s }

/-- On that reading nothing collides. It would leave čl. 118 st. 2 and čl. 119 st. 2 without effect: every ban on
entering an occupation because of a conviction can be worded as a condition of that occupation. -/
theorem no_conflict_if_mere_condition :
    ¬ GenuineConflict rehabilitationUnderAllConditions policeBar := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact ha.1.2 hb

end BihLaw.Findings.Bih2179CrossCheck
