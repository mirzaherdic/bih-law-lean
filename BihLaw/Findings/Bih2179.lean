import BihLaw.Findings.Bih1792

/-!
# BIH-2179: a person once sentenced to prison may not become a police officer, without a limit of time (BPK Zakon o policijskim službenicima čl. 54 st. 1 tač. g) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1601, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the three common questions, the priority question and the readings not taken). This module also holds what BIH-2188, 2191, 2195 and 2209 share: the
candidate, the age limits, the security obstacle, the shape of the bar, the two witnesses and the general theorems.

**The cantonal law.** Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 13/19
(5. 11. 2019), 7/20 and 2/21 (corrections), 11/21, in force on the eighth day after publication, 13. 11. 2019 (čl. 148).
* čl. 54 st. 1: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … b) životna dob između 18 i 27 godina života
  za početni čin policajac i između 18 i 35 godina života za početni čin mlađi inspektor, … g) da protiv nje nije pokrenut krivični postupak i da nije
  izrečena pravomoćna kazna zatvora za krivično djelo, osim za krivična djela protiv sigurnosti saobraćaja u skladu sa krivičnim zakonodavstvom, te da
  nije kažnjavana za prekršaj sa obilježjem nasilja, h) da nema sigurnosnih smetnji u skladu sa Zakonom o zaštiti tajnih podataka; …'
* čl. 62 st. 2, 3: every candidate undergoes the security check, and one with an obstacle is replaced by the next on the list.
Only the prison sentence of tač. g is claimed, not the pending proceedings or the misdemeanour.

**The security obstacle.** The state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b counts among the obstacles 'pravosnažne sudske presude od najmanje
tri mjeseca zatvorske kazne', without a limit of time. So in this canton (and in Posavina and Kanton Sarajevo) a person sentenced to three months or more is
shut out a second time, by a condition whose content the state law sets. Is that 'another condition of the post', which KZ leaves alone, or the same
conviction under another name, which KZ čl. 121 st. 1 frees from as far as a cantonal law attaches a bar to it? The texts do not say. The finding does not
rest on the answer: `conflict` makes the absence of an obstacle a condition of the federal permission, and its witness was sentenced to two months.
`conflict_long_sentence` shows the case of six years on the other reading; `no_collision_with_obstacle` that it falls on the first.

**The witnesses.** The age limits leave little room: the punishment must be over some ten years before the 36th birthday, so the candidate applies for the
rank of junior inspector.
* `shortSentence`: sentenced at 21 to two months of prison for light bodily injury (KZ čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'),
  served at 22; within the next three years a new offence, punished with a fine. The conviction is then not deleted (KZ čl. 125 st. 1: 'Pod uslovom da
  počinitelj krivičnog djela nije ponovo osuđen za novo krivično djelo', tač. c: 'ako za to vrijeme osuđenik ne počini novo krivično djelo'; no provision
  starts the period again). The fine carries no legal consequence (čl. 117 st. 2). At 33 the person applies.
* `longSentence`: six years of prison, the punishment remitted by pardon ('oproštena', čl. 119 st. 2, 123) at 23; at 34 the person applies. The
  conviction is deleted only after 15 years.
Neither was under 21 at the offence, so the special law for younger adults (KZ čl. 14 st. 2) does not come in.

A suspended sentence, in which the punishment is fixed but not carried out (KZ čl. 62 st. 1), is left out of the bar, in favour of no conflict.
-/

namespace BihLaw.Findings.Bih2179

open BihLaw Bih1792

/-! ## Shared: candidates for the police -/

/-- A person once convicted who applies to become a police officer. -/
structure Candidate where
  person : Case
  /-- Years of age. -/
  age : Nat
  /-- Applies for the first rank 'mlađi inspektor' (`true`) or 'policajac' (`false`). -/
  juniorInspector : Bool
  /-- The conviction is for an offence against the safety of traffic. -/
  trafficOffence : Bool
  deriving Repr

/-- The age limits, the same in the five laws: 18 to 27 for 'policajac', up to 35 for 'mlađi inspektor'. -/
def Candidate.AgeMet (c : Candidate) : Prop :=
  18 ≤ c.age ∧ c.age ≤ (if c.juniorInspector then 35 else 27)

/-- 'pravosnažne sudske presude od najmanje tri mjeseca zatvorske kazne' (state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b). The other obstacles
do not follow from the conviction and belong to `Case.eligible`. -/
def Candidate.ObstacleFromSentence (c : Candidate) : Prop :=
  match c.person.sanction with
  | .prison m => 3 ≤ m
  | .longTermPrison => True
  | _ => False

/-- The law makes the absence of a security obstacle a condition of its own. -/
def noObstacle (c : Candidate) : Prop := ¬ c.ObstacleFromSentence

/-- The law sets no such condition for candidates, or it is read as the same conviction under another name. -/
def noMore : Candidate → Prop := fun _ => True

/-- KZ čl. 121 st. 1 with čl. 119 st. 2 (`rehabilitationUnder`, quoted in BIH-1792), for candidates for the police. Conditions: those of the shared norm, the
other conditions of the post among them; the age limit; `others`. Exceptions: a security measure, a running legal consequence. Allowed: admitting the
person. -/
def permission (r : Reading) (others : Candidate → Prop) : Norm Candidate Decision :=
  { source := federalSource "čl. 121 st. 1"
    enacted := 20030801
    scope := fun c => (rehabilitationUnder r).scope c.person ∧ c.AgeMet ∧ others c
    exceptions := [{ source := bySecurityMeasure.source, holds := fun c => bySecurityMeasure.holds c.person },
      { source := (byConsequence r).source, holds := fun c => (byConsequence r).holds c.person }]
    deontic := .permission fun _ d => d = .accept }

/-- 'osim za krivična djela protiv sigurnosti saobraćaja'. -/
def traffic (src : Source) : Exception Candidate :=
  { source := src, holds := fun c => c.trafficOffence = true }

/-- 'da nije izrečena pravomoćna kazna zatvora za krivično djelo'. Conditions: a candidate for the police; a final sentence of prison or long-term prison; the
conviction not deleted (KZ čl. 125 st. 7). Exceptions: `exc`. Compliant: not admitting the person. -/
def prisonBar (src : Source) (inForce : Nat) (exc : List (Exception Candidate)) : Norm Candidate Decision :=
  { source := src
    enacted := inForce
    scope := fun c => c.person.post = .policeEntry ∧ c.person.sanction.IsPrison ∧ ¬ c.person.Deleted
    exceptions := exc
    deontic := .duty fun _ d => d = .shutOut }

/-- Two months of prison, served eleven years ago; a later offence, punished with a fine, stopped the deletion; now 33. -/
def shortSentence : Candidate :=
  { person :=
      { post := .policeEntry, sanction := .prison 2, monthsSince := some 132, deletionBlocked := true, deletedByCourt := false,
        consequenceEndedByCourt := false, securityMeasure := false, eligible := true },
    age := 33, juniorInspector := true, trafficOffence := false }

/-- Six years of prison, remitted by pardon eleven years ago; no later offence; now 34. -/
def longSentence : Candidate :=
  { person := afterPrison .policeEntry, age := 34, juniorInspector := true, trafficOffence := false }

/-- A candidate more than ten years after the punishment, not deleted, who meets the other conditions: the bar is in genuine conflict with čl. 121 st. 1,
whether or not it is a legal consequence. -/
theorem genuine_of_witness (isConsequence : Bool) {src : Source} {inForce : Nat} {exc : List (Exception Candidate)} {others : Candidate → Prop}
    (canton : String) (hj : src.jurisdiction = .canton canton) (c : Candidate) (t : Nat) (hpost : c.person.post = .policeEntry)
    (hprison : c.person.sanction.IsPrison) (ht : c.person.monthsSince = some t) (hten : 120 < t) (hdel : ¬ c.person.Deleted)
    (hsec : c.person.securityMeasure = false) (hel : c.person.eligible = true) (hage : c.AgeMet) (hoth : others c)
    (hexc : ∀ e ∈ exc, ¬ e.holds c) :
    GenuineConflict (permission ⟨isConsequence, true⟩ others) (prisonBar src inForce exc) := by
  refine ⟨c, ⟨⟨⟨⟨rfl, hprison, ⟨t, ht⟩, hel⟩, hage, hoth⟩, ?_⟩, ⟨⟨hpost, hprison, hdel⟩, hexc⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [permission, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h
    exact Bool.false_ne_true (hsec.symm.trans h)
  · intro h
    have := h.2.2.1 t ht
    omega

/-- The short sentence: the candidate has no security obstacle, so the conflict stands also where its absence is a condition of its own. -/
theorem genuine_short_sentence (isConsequence : Bool) {src : Source} {inForce : Nat} {exc : List (Exception Candidate)}
    (canton : String) (hj : src.jurisdiction = .canton canton) (hexc : ∀ e ∈ exc, ¬ e.holds shortSentence) :
    GenuineConflict (permission ⟨isConsequence, true⟩ noObstacle) (prisonBar src inForce exc) :=
  genuine_of_witness isConsequence canton hj shortSentence 132 rfl trivial rfl (by omega) (fun h => Bool.noConfusion h.1) rfl rfl
    (by simp [Candidate.AgeMet, shortSentence]) (by simp [noObstacle, Candidate.ObstacleFromSentence, shortSentence]) hexc

/-- The long sentence, where the security obstacle is no condition of its own. -/
theorem genuine_long_sentence (isConsequence : Bool) {src : Source} {inForce : Nat} {exc : List (Exception Candidate)}
    (canton : String) (hj : src.jurisdiction = .canton canton) (hexc : ∀ e ∈ exc, ¬ e.holds longSentence) :
    GenuineConflict (permission ⟨isConsequence, true⟩ noMore) (prisonBar src inForce exc) :=
  genuine_of_witness isConsequence canton hj longSentence 132 rfl trivial rfl (by omega) (afterPrison_not_deleted _) rfl rfl
    (by simp [Candidate.AgeMet, longSentence]) trivial hexc

/-- Where the absence of an obstacle is a condition of its own, nothing collides for a person sentenced to three months or more: KZ does not let them be
admitted. -/
theorem no_collision_with_obstacle (r : Reading) (n : Norm Candidate Decision) {c : Candidate} (h : c.ObstacleFromSentence) :
    ¬ Collide (permission r noObstacle) n c :=
  fun ⟨hp, _⟩ => hp.1.2.2 h

/-- Within ten years after prison the bar is a legal consequence KZ allows: no collision, unless a court ended it. -/
theorem no_collision_within_ten_years {src : Source} {inForce : Nat} {exc : List (Exception Candidate)} {others : Candidate → Prop} {c : Candidate}
    (ht : ∀ t, c.person.monthsSince = some t → t ≤ 120) (hcourt : c.person.consequenceEndedByCourt = false) :
    ¬ Collide (permission taken others) (prisonBar src inForce exc) c :=
  fun ⟨hp, hb, _⟩ => hp.2 { source := (byConsequence taken).source, holds := fun c => (byConsequence taken).holds c.person }
    (by simp [permission]) ⟨rfl, hp.1.1.2.1, ht, hb.1.2.2, hcourt⟩

/-! ## Bosansko-podrinjski kanton -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
    article := "čl. 54 st. 1 tač. g" }

/-- BPK čl. 54 st. 1 tač. g (quoted above). Conditions: employment as a police officer; a final prison sentence. Exception: traffic offences. -/
def cl54 : Norm Candidate Decision := prisonBar cantonalSource 20191113 [traffic cantonalSource]

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another
offence two years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. They have no security
obstacle (two months are less than three). Čl. 54 st. 1 tač. g bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago, and čl. 121
st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (permission taken noObstacle) cl54 :=
  genuine_short_sentence true "Bosansko-podrinjski" rfl (by simp [traffic, shortSentence])

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (permission ⟨false, true⟩ noObstacle) cl54 :=
  genuine_short_sentence false "Bosansko-podrinjski" rfl (by simp [traffic, shortSentence])

/-- Six years of prison, remitted eleven years ago: a conflict if the security obstacle of tač. h is the same conviction under another name. -/
theorem conflict_long_sentence : GenuineConflict (permission taken noMore) cl54 :=
  genuine_long_sentence true "Bosansko-podrinjski" rfl (by simp [traffic, longSentence])

end BihLaw.Findings.Bih2179
