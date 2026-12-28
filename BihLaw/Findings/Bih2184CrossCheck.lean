import BihLaw.Defeasible

/-!
# BIH-2184, cross-check (MH-1942)

Second formalization, written from the claim and the articles' text only.

Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona (Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25), čl. 19c st. 3:
"Lice kojem je izrečena pravosnažna presuda za krivična djela s umišljanjem ili za zloupotrebu položaja kako je to
utvrđeno Krivičnim zakonom i Zakonom o krivičnom postupku i protiv koje su ikada izrečene disciplinske kazne za teže
povrede službene dužnosti ne može biti imenovana na to mjesto."

Krivični zakon FBiH: čl. 117 st. 2 "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju
izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."; čl. 118 st. 2 tač. a
lists as such a consequence "zabrana vršenja određenih poslova ili funkcija u organima vlasti, …".

Reach of the code: čl. 14 st. 1 applies its general part "prema učiniteljima svih krivičnih djela propisanih zakonima u
Federaciji", and čl. 2 st. 1 counts the cantons' laws in the criminal legislation of the Federation.
-/

namespace BihLaw.Findings.Bih2184CrossCheck

/-- What the final judgment imposed (Krivični zakon FBiH čl. 41, 117 st. 2). -/
inductive Sanction where
  | prison
  | longTermPrison
  | fine
  | courtAdmonition
  | suspendedSentence
  | releasedFromPunishment
  deriving DecidableEq

/-- Čl. 117 st. 2: 'novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne'. -/
def Sanction.withoutConsequences : Sanction → Prop
  | .fine | .courtAdmonition | .suspendedSentence | .releasedFromPunishment => True
  | .prison | .longTermPrison => False

/-- The post to be filled. Both are functions in a body of authority (čl. 118 st. 2 tač. a). -/
inductive Post where
  | policeCommissioner
  | otherFunctionInAuthority
  deriving DecidableEq

/-- A convicted person considered for a post. -/
structure Situation where
  post : Post
  /-- The judgment is final ('pravosnažna presuda'). -/
  finalJudgment : Bool
  /-- The offence is one laid down by a law in the Federation (Krivični zakon čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  /-- The offence was committed with intent. -/
  intentional : Bool
  /-- The offence is abuse of office. -/
  abuseOfOffice : Bool
  sanction : Sanction
  /-- The conviction has been erased; the person then counts as not convicted (Krivični zakon čl. 125 st. 7). -/
  erased : Bool
  /-- A disciplinary punishment for a graver breach of duty was ever imposed. -/
  everPunishedForGraverBreach : Bool
  /-- Every other condition for the post is met (party membership, experience, rank, age, general conditions). -/
  otherConditionsMet : Bool

/-- What the appointing body does with the candidate. -/
inductive Act where
  | appoint
  | passOver
  deriving DecidableEq

def barSource : Source where
  jurisdiction := .canton "Hercegovačko-neretvanski"
  rank := .law
  act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona"
  gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25"
  article := "čl. 19c st. 3"

def codeSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := "čl. 117 st. 2, čl. 118 st. 2 tač. a"

/-- The cantonal bar. Conditions: the post is that of the police commissioner; a final judgment; for an intentional
offence *or* ('ili') for abuse of office; *and* ('i') a disciplinary punishment for a graver breach at any time. The
article names no kind of sanction and no lapse of time. An erased conviction is left out (Krivični zakon čl. 125 st. 7). -/
def bar : Norm Situation Act where
  source := barSource
  scope := fun s => s.post = .policeCommissioner ∧ s.finalJudgment = true ∧
    (s.intentional = true ∨ s.abuseOfOffice = true) ∧ s.everPunishedForGraverBreach = true ∧ s.erased = false
  deontic := .duty fun _ c => c ≠ .appoint

/-- The code's rule: after a fine, a court admonition, a suspended sentence or a release from punishment the conviction
bars nobody from a function in a body of authority. Conditions: a final conviction for an offence under a law in the
Federation, one of those four outcomes, and every other condition for the post met, since the rule removes only the
consequence of the conviction. It then allows the appointment. -/
def noConsequence : Norm Situation Act where
  source := codeSource
  scope := fun s => s.finalJudgment = true ∧ s.offenceUnderFederationLaw = true ∧
    s.sanction.withoutConsequences ∧ s.otherConditionsMet = true
  deontic := .permission fun _ c => c = .appoint

/-- A police officer with a final suspended sentence for an intentional offence under the Federation's code, not yet
erased, once punished for a graver breach of duty, who meets every other condition. -/
def witness : Situation where
  post := .policeCommissioner
  finalJudgment := true
  offenceUnderFederationLaw := true
  intentional := true
  abuseOfOffice := false
  sanction := .suspendedSentence
  erased := false
  everPunishedForGraverBreach := true
  otherConditionsMet := true

theorem collide_of {s : Situation} (ha : noConsequence.scope s) (hb : bar.scope s) : Collide noConsequence bar s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, .appoint, rfl, fun h => h rfl⟩

theorem unsettled : ¬ Settled noConsequence bar ∧ ¬ Settled bar noConsequence :=
  unsettled_of_order_ne (by simp [noConsequence, bar, codeSource, barSource]) (fun h => h) (fun h => h)

/-- **The conflict.** The witness has a suspended sentence and one old disciplinary punishment. The canton's law forbids
the appointment, and would not forbid it without the conviction (`discipline_alone_does_not_bar`); the code says that no
consequence follows from that conviction. A canton's law and a Federation law are of different legal orders and neither
has a clause that gives way to the other. -/
theorem conflict : GenuineConflict noConsequence bar :=
  ⟨witness, collide_of ⟨rfl, rfl, trivial, rfl⟩ ⟨rfl, rfl, Or.inl rfl, rfl, rfl⟩, unsettled⟩

/-- The same after a fine. -/
theorem conflict_after_fine : GenuineConflictAt noConsequence bar { witness with sanction := .fine } :=
  ⟨collide_of ⟨rfl, rfl, trivial, rfl⟩ ⟨rfl, rfl, Or.inl rfl, rfl, rfl⟩, unsettled⟩

/-! ## Controls -/

/-- The disciplinary punishment without a conviction bars nobody: the bar hangs on the conviction. -/
theorem discipline_alone_does_not_bar {s : Situation} (h : s.finalJudgment = false) : ¬ bar.applies s := by
  intro ⟨⟨_, hf, _⟩, _⟩
  rw [h] at hf
  cases hf

/-- After a prison sentence this rule of the code is silent, so nothing collides. -/
theorem no_collision_after_prison {s : Situation} (h : s.sanction = .prison) : ¬ Collide noConsequence bar s := by
  intro ⟨⟨⟨_, _, hs, _⟩, _⟩, _⟩
  rw [h] at hs
  exact hs

/-- The other reading: conviction and disciplinary record together are a condition of fitness for the post and no
'pravna posljedica osude', so the code does not speak of them. -/
def noConsequenceIfFitnessCondition : Norm Situation Act :=
  { noConsequence with exceptions := [⟨barSource, fun s => s.everPunishedForGraverBreach = true⟩] }

theorem no_collision_if_fitness_condition (s : Situation) : ¬ Collide noConsequenceIfFitnessCondition bar s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_singleton.2 rfl) hb.1.2.2.2.1

/-- The other reading of the words that refer to the criminal code ('kako je to utvrđeno …'): they bring in čl. 117
st. 2 as well, not only the offences and the judgment. -/
def barWithinCode : Norm Situation Act :=
  { bar with exceptions := [⟨codeSource, fun s => s.sanction.withoutConsequences⟩] }

theorem no_collision_if_reference_brings_in_limits (s : Situation) : ¬ Collide noConsequence barWithinCode s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1.2.2.1

end BihLaw.Findings.Bih2184CrossCheck
