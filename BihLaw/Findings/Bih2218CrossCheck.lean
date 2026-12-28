import BihLaw.Defeasible

/-!
# BIH-2218, cross-check (MH-1942)

Second formalization, written from the claim and the articles' text only.

Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke (Službene novine
Federacije BiH 90/17), a decision of the Banking Agency's board:
* čl. 14 st. 1 tač. c: "Agencija će odbiti zahtjev za izdavanje dozvole za rad banke ako: … postoji nedostatak povjerenja
  u nekog od osnivača";
* čl. 14 st. 3 tač. c: "Smatra se da postoji nedostatak povjerenja u nekog od osnivača ako: … je osuđivan za krivična
  djela iz oblasti poreza i carina, finansija, tržišta kapitala, pranja novca i finansiranja terorističkih aktivnosti."
  The exception of st. 5 is for candidates for the supervisory board and the management only.

Krivični zakon FBiH: čl. 117 st. 3 "Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po sili zakona
kojim su propisane."; čl. 117 st. 2 (none after a fine, court admonition, suspended sentence or release from punishment);
čl. 119 st. 2 (ten years at most); čl. 118 st. 2 tač. c "zabrana sticanja dozvola ili odobrenja koja se izdaju odlukom
organa vlasti …"; čl. 121 st. 1.

The bank law (Zakon o bankama, Službene novine Federacije BiH 27/17, 22/25, 59/26) lays down no such bar for a small
founder: čl. 13 st. 1 has no ground on convictions, čl. 13 st. 2 lets the Agency set out the conditions in detail, and
čl. 34 st. 1 tač. b speaks of whoever acquires a qualifying holding (čl. 2 tač. i: 10 % or more, or a significant
influence). So the situation asks which holding the founder takes.
-/

namespace BihLaw.Findings.Bih2218CrossCheck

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

/-- A bank's founders ask the Agency for a licence; one of them has a record. -/
structure Situation where
  /-- The founder was finally convicted ('osuđivan'). -/
  finalConviction : Bool
  /-- An offence in the field of taxes and customs, finance, the capital market, money laundering or terrorist financing. -/
  listedOffence : Bool
  /-- The offence is one laid down by a law in the Federation (Krivični zakon čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction
  /-- The punishment has been served, remitted or is time-barred. -/
  punishmentEnded : Bool
  /-- Full years since then (0 when it has not ended). -/
  yearsSinceEnd : Nat
  /-- The conviction has been erased (Krivični zakon čl. 125 st. 7). -/
  erased : Bool
  /-- A security measure still limits the founder's rights (čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- The founder's share of the capital or votes, in per cent. -/
  holdingPercent : Nat
  /-- The founder's holding gives a significant influence on the management of the bank. -/
  significantInfluence : Bool
  /-- No other ground of refusal exists (čl. 14 st. 1 tač. a to i, the conviction aside). -/
  otherConditionsMet : Bool

/-- What the Agency does with the request. -/
inductive Act where
  | issue
  | refuse
  deriving DecidableEq

/-- Zakon o bankama čl. 2 tač. i. -/
def Qualifying (s : Situation) : Prop := 10 ≤ s.holdingPercent ∨ s.significantInfluence = true

/-- The ban on acquiring the licence cannot follow from this conviction: no law lays it down for the founder (čl. 117
st. 3; a law speaks of convictions only for a qualifying holding), or it never arose (čl. 117 st. 2), or its longest time
has run out (čl. 119 st. 2). -/
def NoConsequence (s : Situation) : Prop :=
  ¬ Qualifying s ∨ s.sanction.withoutConsequences ∨ (s.punishmentEnded = true ∧ 10 < s.yearsSinceEnd)

def decisionSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke"
  gazette := "Službene novine Federacije BiH 90/17"
  article := "čl. 14 st. 3 tač. c, čl. 14 st. 1 tač. c"

def codeSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := "čl. 117 st. 2 i 3, čl. 118 st. 2 tač. c, čl. 119 st. 2, čl. 121 st. 1"

/-- The Agency must refuse when a founder was convicted of a listed offence, whatever the holding, the sanction and the
time since. -/
def refusal : Norm Situation Act where
  source := decisionSource
  enacted := 20171130
  scope := fun s => s.finalConviction = true ∧ s.listedOffence = true ∧ s.erased = false
  deontic := .duty fun _ c => c = .refuse

/-- The code lets the founder take part in a licence like anyone else when the conviction carries no such consequence, no
security measure stands in the way and nothing else speaks against the request. -/
def code : Norm Situation Act where
  source := codeSource
  enacted := 20030801
  scope := fun s => s.finalConviction = true ∧ s.offenceUnderFederationLaw = true ∧ NoConsequence s ∧
    s.securityMeasure = false ∧ s.otherConditionsMet = true
  deontic := .permission fun _ c => c = .issue

/-- A founder with 5 % and no influence, given a suspended sentence for tax evasion under the Federation's code that is not
yet erased. -/
def witness : Situation where
  finalConviction := true
  listedOffence := true
  offenceUnderFederationLaw := true
  sanction := .suspendedSentence
  punishmentEnded := false
  yearsSinceEnd := 0
  erased := false
  securityMeasure := false
  holdingPercent := 5
  significantInfluence := false
  otherConditionsMet := true

theorem small_holding {s : Situation} (hp : s.holdingPercent = 5) (hi : s.significantInfluence = false) :
    ¬ Qualifying s := by
  intro h
  rcases h with h | h
  · omega
  · rw [hi] at h; cases h

theorem collide_of {s : Situation} (ha : code.scope s) (hb : refusal.scope s) : Collide code refusal s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, .issue, rfl, by
    intro h; cases h⟩

theorem unsettled : ¬ Settled code refusal ∧ ¬ Settled refusal code :=
  unsettled_of_rank_ne (by simp [code, refusal, codeSource, decisionSource]) (fun h => h) (fun h => h)

/-- **The conflict.** All that speaks against the request is the 5 % founder's suspended sentence. The decision has the
Agency refuse; the code says that this conviction has no legal consequence, and that only a law could have given it one.
The decision is a bylaw and the code a law: its later date and narrower subject do not settle the pair. -/
theorem conflict : GenuineConflict code refusal :=
  ⟨witness, collide_of ⟨rfl, rfl, Or.inl (small_holding rfl rfl), rfl, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- Čl. 117 st. 3 alone: a prison sentence served last year. -/
theorem conflict_by_form_alone :
    GenuineConflictAt code refusal { witness with sanction := .prison, punishmentEnded := true, yearsSinceEnd := 1 } :=
  ⟨collide_of ⟨rfl, rfl, Or.inl (small_holding rfl rfl), rfl, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- Čl. 117 st. 2 alone: it does not matter whether a law lays the bar down. -/
theorem conflict_by_sanction_alone : GenuineConflictAt code refusal { witness with holdingPercent := 15 } :=
  ⟨collide_of ⟨rfl, rfl, Or.inr (Or.inl trivial), rfl, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- Čl. 119 st. 2 alone: more than five years of prison, ended twelve years ago (erased only after fifteen, čl. 125 st. 1
tač. f). -/
theorem conflict_by_time_alone :
    GenuineConflictAt code refusal
      { witness with holdingPercent := 15, sanction := .prison, punishmentEnded := true, yearsSinceEnd := 12 } :=
  ⟨collide_of ⟨rfl, rfl, Or.inr (Or.inr ⟨rfl, by decide⟩), rfl, rfl⟩ ⟨rfl, rfl, rfl⟩, unsettled⟩

/-- The law is the norm to apply. -/
theorem code_prevails : Prevails code refusal witness :=
  have hc : code.applies witness :=
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (small_holding rfl rfl), rfl, rfl⟩
  have hr : refusal.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  have habove : code.source.rank.Above refusal.source.rank := Nat.zero_lt_one
  (superior_beats_posterior (a := code) (b := refusal) rfl habove (fun h => h) (fun h => h) hc hr).2

/-! ## Controls -/

/-- The other reading: trust in the founders is a condition of the bank's licence and not a ban on the founder's acquiring
a right, so the code does not speak of it. -/
def codeIfLicenceCondition : Norm Situation Act :=
  { code with exceptions := [⟨decisionSource, fun s => s.listedOffence = true⟩] }

theorem no_collision_if_licence_condition (s : Situation) : ¬ Collide codeIfLicenceCondition refusal s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_singleton.2 rfl) hb.1.2.1

/-- With a qualifying holding, after a prison sentence and within ten years, nothing collides. -/
theorem no_collision_qualifying_recent_prison {s : Situation} (hq : Qualifying s) (hp : s.sanction = .prison)
    (hy : s.yearsSinceEnd ≤ 10) : ¬ Collide code refusal s := by
  intro ⟨⟨⟨_, _, h, _⟩, _⟩, _⟩
  rcases h with h | h | h
  · exact h hq
  · rw [hp] at h; exact h
  · exact Nat.not_lt.2 hy h.2

end BihLaw.Findings.Bih2218CrossCheck
