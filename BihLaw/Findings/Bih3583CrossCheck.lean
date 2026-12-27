import BihLaw.Defeasible

/-!
# BIH-3583, second formalization (MH-2538)

Written from the claim and the articles alone. Two paragraphs of the state Krivični zakon describe the same act: supplying a vehicle for
a terrorist act. Čl. 201 st. 4 punishes whoever obtains or prepares a means, or does another act that creates the conditions, for the
offence of čl. 201 st. 1, with one to ten years. Čl. 202 st. 1 punishes whoever gives, collects or otherwise secures "sredstva" with the
aim or the knowledge that they be used for one of the listed offences, čl. 201 among them, with at least three years, so three to twenty
(čl. 42 st. 1). "Sredstva" are of every kind, things as well as rights (čl. 202 st. 4), so a vehicle is one.

What carries the result:

* **One offence or two.** The person, the thing and the danger are the same, so this is read as one offence described twice, and both bands
  bound the one sentence (čl. 48 st. 1). An inference; with two offences čl. 53 st. 1 fixes a sentence for each: `no_collision_if_two`.
* **Neither is the narrower.** Čl. 201 st. 4 ends in "neku drugu radnju kojom stvori uslove", čl. 202 st. 1 in "svakog drugog krivičnog
  djela koje …": each list names a class and is compared whole. The first reaches acts that supply nothing, the second other offences.
* **Compared for terrorism alone** čl. 202 st. 1 is still not narrower: means collected for an attack that never reach anybody have
  created no conditions (`limb_not_narrower`). If every supply did create them, čl. 202 st. 1 would prevail
  (`settled_if_supply_always_creates_conditions`).
* **No clause.** Čl. 247 and 248 give way to a graver penalty laid down elsewhere; čl. 201 st. 4 has no such words.
* The first witness sentence lies above a ceiling, so mitigation (čl. 49, 50) does not touch it.
-/

namespace BihLaw.Findings.Bih3583CrossCheck

/-- What an adult natural person did before any attack was attempted (from an attempt on, čl. 26 and 31 come in). -/
structure Situation where
  /-- Gives, collects or otherwise secures means of any kind, things included (čl. 202 st. 1, 4). -/
  securesMeans : Bool
  /-- With the aim that they be used, or knowing that they will be used, for the offence. -/
  aimOrKnowledge : Bool
  /-- By obtaining or preparing a means, removing an obstacle or another act, created conditions for the offence (čl. 201 st. 4). -/
  createsConditions : Bool
  /-- Acted with intent as to that. -/
  intent : Bool
  /-- The offence is terrorism, čl. 201 st. 1. -/
  forTerrorism : Bool
  /-- The offence is another one that čl. 202 st. 1 lists or describes. -/
  forOtherListed : Bool
  deriving Repr, DecidableEq

def code (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- A sentence of prison in months. -/
abbrev Months := Nat

/-- "kaznit će se kaznom zatvora od jedne do deset godina" (čl. 201 st. 4). -/
def band201 (m : Nat) : Prop := 12 ≤ m ∧ m ≤ 120

/-- "kaznit će se kaznom zatvora od najmanje tri godine" (čl. 202 st. 1), with "ni duža od 20 godina" (čl. 42 st. 1). -/
def band202 (m : Nat) : Prop := 36 ≤ m ∧ m ≤ 240

/-- Čl. 201 st. 4: "Ko nabavi ili pripremi sredstvo ili ukloni prepreku ili preduzme neku drugu radnju kojom stvori uslove za izvršenje
krivičnog djela iz stava (1) ovog člana …". As a power of the court (`permission`) or as its limit (`duty`; čl. 48 st. 1: "u granicama
koje su zakonom propisane za to krivično djelo"). -/
def art201 (d : Deontic Situation Months) : Norm Situation Months :=
  { source := code "čl. 201 st. 4; čl. 48 st. 1", enacted := 0
    scope := fun s => s.createsConditions = true ∧ s.intent = true ∧ s.forTerrorism = true
    deontic := d }

/-- Čl. 202 st. 1: "Ko na bilo koji način, neposredno ili posredno, dâ, prikupi ili na drugi način osigura sredstva s ciljem njihove
upotrebe ili znajući da će biti upotrijebljena, u cjelini ili djelimično, za izvršenje nekog od krivičnih djela iz čl. … 201. (Terorizam)
… ili svakog drugog krivičnog djela koje može prouzrokovati smrt …". -/
def art202 (d : Deontic Situation Months) : Norm Situation Months :=
  { source := code "čl. 202 st. 1; čl. 202 st. 4; čl. 48 st. 1", enacted := 0
    scope := fun s => s.securesMeans = true ∧ s.aimOrKnowledge = true ∧ (s.forTerrorism = true ∨ s.forOtherListed = true)
    deontic := d }

/-- Someone buys a van and hands it to a person who, as the giver knows, will use it for a terrorist attack. The attack is not attempted. -/
def witness : Situation :=
  { securesMeans := true, aimOrKnowledge := true, createsConditions := true, intent := true, forTerrorism := true, forOtherListed := false }

theorem art201_applies (d) : (art201 d).applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem art202_applies (d) : (art202 d).applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

/-- Who removes an obstacle to the attack supplies nothing; who gives means for taking hostages prepares no terrorism. -/
theorem unsettled (d e) : ¬ Settled (art202 d) (art201 e) ∧ ¬ Settled (art201 e) (art202 d) := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := ⟨true, true, false, false, false, true⟩) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => by cases h.1)
  · exact not_moreSpecific_of (t := ⟨false, false, true, true, true, false⟩) ⟨rfl, rfl, rfl⟩ (fun h => by cases h.1)

/-- **BIH-3583.** For the giver of the van čl. 202 st. 1 allows a sentence of fifteen years; čl. 201 st. 4 stops at ten. -/
theorem conflict : GenuineConflict (art202 (.permission fun _ => band202)) (art201 (.duty fun _ => band201)) :=
  ⟨witness, ⟨art202_applies _, art201_applies _, 180, (by decide : 36 ≤ 180 ∧ 180 ≤ 240), (by decide : ¬ (12 ≤ 180 ∧ 180 ≤ 120))⟩, unsettled _ _⟩

/-- The other end: čl. 201 st. 4 allows two years, below the least of čl. 202 st. 1 (no mitigating circumstances). -/
theorem conflict_below : GenuineConflict (art201 (.permission fun _ => band201)) (art202 (.duty fun _ => band202)) :=
  ⟨witness, ⟨art201_applies _, art202_applies _, 24, (by decide : 12 ≤ 24 ∧ 24 ≤ 120), (by decide : ¬ (36 ≤ 24 ∧ 24 ≤ 240))⟩,
    (unsettled _ _).2, (unsettled _ _).1⟩

/-- The two bands overlap: a sentence of three to ten years honours both, so the collision lies in what each allows beyond that. -/
theorem common_sentence : band201 60 ∧ band202 60 :=
  (by decide : (12 ≤ 60 ∧ 60 ≤ 120) ∧ 36 ≤ 60 ∧ 60 ≤ 240)

/-- Control: two offences (čl. 53 st. 1: "sud će prvo utvrditi kazne za svako od tih krivičnih djela"). The conduct is then a pair of
sentences and each band bounds its own, so no permitted sentence for one offence breaks the band of the other. -/
theorem no_collision_if_two (a b : Months) (ha : band201 a) (hb : band202 b) :
    ∃ p : Months × Months, band201 p.1 ∧ band202 p.2 ∧ p = (a, b) := ⟨(a, b), ha, hb, rfl⟩

/-- Čl. 202 st. 1 taken for terrorism alone. -/
def art202Terrorism (d : Deontic Situation Months) : Norm Situation Months :=
  { art202 d with scope := fun s => s.securesMeans = true ∧ s.aimOrKnowledge = true ∧ s.forTerrorism = true }

/-- Money collected for an attack and seized before anybody receives it has created no conditions for it. -/
theorem limb_not_narrower (d e) : ¬ MoreSpecific (art202Terrorism d) (art201 e) :=
  not_moreSpecific_of (t := ⟨true, true, false, false, true, false⟩) ⟨rfl, rfl, rfl⟩ (fun h => by cases h.1)

/-- The same limb if every supply of means for terrorism were an intentional creation of conditions. -/
def art202WithinPreparation (d : Deontic Situation Months) : Norm Situation Months :=
  { art202 d with scope := fun s => (s.securesMeans = true ∧ s.aimOrKnowledge = true ∧ s.forTerrorism = true) ∧
      s.createsConditions = true ∧ s.intent = true }

/-- Control: on that reading čl. 202 st. 1 is the special rule and prevails. -/
theorem settled_if_supply_always_creates_conditions (d e) : Settled (art202WithinPreparation d) (art201 e) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ⟨⟨false, false, true, true, true, false⟩, ⟨rfl, rfl, rfl⟩, ?_⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact fun t h => ⟨h.2.1, h.2.2, h.1.2.2⟩
  · exact fun h => by cases h.1.1

end BihLaw.Findings.Bih3583CrossCheck
