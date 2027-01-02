import BihLaw.Defeasible

/-!
# BIH-2840 (rejected): a legal person that settles a new species of game contrary to the rules, 5.000–10.000 KM (FBiH Zakon o lovstvu čl. 26, čl. 83 st. 1 tač. 4) vs 10.000–70.000 KM (FBiH Zakon o zaštiti prirode čl. 77, čl. 232 st. 1)

Formalized in MH-2008 from Službene novine Federacije BiH 4/06, 8/10, 81/14 and 66/13, 10/25 (amendments applied in corpus/).

Modelling choices.
* **The ranges meet at one amount**, 10.000 KM, so two duties do not collide. As in BIH-0274 the collision is between what one law allows and the other forbids:
  čl. 232 lets the court fine 30.000 KM, čl. 83 forbids more than 10.000 KM (`collide`).
* **The conditions cross.** Čl. 83 tač. 4 fines settling new game 'suprotno odredbama člana 26', and čl. 26 asks for two things: the management plans **and** the nature law.
  A foreign species with the permit of čl. 77 st. 4 but against the plans falls under the hunting law alone; a foreign species outside a hunting ground, or one
  that is no game, under the nature law alone. 'Suprotno odredbama' is a class of breaches, compared whole (`docs/method/conflicts.md`, "Two fine ranges for one act").
  The law on hunting is the earlier one and the fine of čl. 232 is from 10/25, so *lex posterior* decides. This is an inference, no clause.
* **Dates.** The amounts of čl. 83 are from 8/10 čl. 2 (issue of 24. 2. 2010, in force the day after); 81/14 čl. 12 and 37 (in force 11. 10. 2014) reworded čl. 26 and the item, and either date is before 2025; the amounts of čl. 232 are from 10/25 čl. 75 (issue of 12. 2. 2025, in force on the
  eighth day, 20. 2. 2025).
* **Mitigation** (FBiH Zakon o prekršajima 63/14, 19/25, čl. 19) lifts the lowest amounts: `mitigated`.
* **The readings not taken.** If the breach of the nature law is taken out of čl. 26 and compared alone, the hunting law is special and earlier and the conflict genuine
  (`genuine_if_breaches_divided`). But čl. 26 itself sends that question to the nature law; if it does so with its sanction, nothing
  collides there (`no_collision_if_referred`). Nor does anything if they are two misdemeanours (`no_collision_if_two`).
-/

namespace BihLaw.Findings.Bih2840

open BihLaw

/-- A legal person brings a wild animal species into nature. -/
structure Case where
  /-- 'Divljač' (hunting law čl. 13, for a new species by the minister's decision under st. 2). -/
  game : Bool
  /-- Into a hunting ground where the species is new. -/
  newInHuntingGround : Bool
  /-- As the management plans of the hunting ground provide. -/
  planned : Bool
  /-- 'Strana' for the Federation (nature law čl. 8, 77 st. 1). -/
  foreign : Bool
  /-- With the permit of the Federal ministry (nature law čl. 77 st. 3 and 4). -/
  permit : Bool
  /-- Bred in controlled conditions that prevent release into nature (nature law čl. 77 st. 7). -/
  controlled : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

/-- The introduction breaks čl. 77 of the nature law. -/
def Case.breaks77 (s : Case) : Prop := s.foreign = true ∧ s.permit = false ∧ s.controlled = false

def huntingSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu"
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article := "čl. 26 st. 1, čl. 83 st. 1 tač. 4" }

def natureSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article := "čl. 77, čl. 232 st. 1" }

/-- Čl. 83 st. 1: 'Novčanom kaznom u iznosu od 5.000 KM do 10.000 KM kaznit će se za prekršaj pravno lice ako: … 4. vrši naseljavanje novih vrsta divljači
suprotno odredbama člana 26;'. Čl. 26: 'Unošenje u lovište nove vrste divljači … provodi se u skladu sa planovima gazdovanja lovištem i Zakonom o
zaštiti prirode'.

Conditions encoded: game, new in the hunting ground, and against the plans or čl. 77. Other rules of the nature law a settlement may break (a permit
in a protected area, čl. 159) are left out; they would only widen this rule. -/
def hunting : Norm Case Nat :=
  { source := huntingSrc
    enacted := 20100225
    scope := fun s => s.game = true ∧ s.newInHuntingGround = true ∧ (s.planned = false ∨ s.breaks77)
    deontic := .duty fun s c => (s.mitigated = true ∨ 5000 ≤ c) ∧ c ≤ 10000 }

/-- Čl. 232 st. 1: '…, a pravno lice od 10000 KM do 70000 KM, ako: … uvodi (introdukcija) divlju vrstu-svojtu u prirodu na području Federacije BiH, …
suprotno odredbama Zakona i provedbenog propisa (čl. 77.);'. Čl. 77 st. 1: 'Zabranjena je introdukcija (unošenje) stranih vrsta/podvrsta u prirodu …'.

Conditions encoded: a foreign species, no permit, not controlled breeding. The range is what the court may impose. -/
def nature : Norm Case Nat :=
  { source := natureSrc
    enacted := 20250220
    scope := Case.breaks77
    deontic := .permission fun s c => (s.mitigated = true ∨ 10000 ≤ c) ∧ c ≤ 70000 }

/-- A hunting association releases a foreign game species into its open hunting ground, with no permit and nothing in its plans; nothing mitigates. -/
def association : Case :=
  { game := true, newInHuntingGround := true, planned := false, foreign := true, permit := false, controlled := false, mitigated := false }

/-- The collision exists: čl. 232 allows 30.000 KM, čl. 83 no more than 10.000 KM. -/
theorem clash : Deontic.Clash hunting.deontic nature.deontic association :=
  ⟨30000, ⟨Or.inr (by decide), by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem collide : Collide hunting nature association :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash⟩

/-- The conditions cross: with the permit but against the plans only the hunting law is broken; outside a hunting ground only the nature law. -/
theorem conditions_cross : ¬ MoreSpecific hunting nature ∧ ¬ MoreSpecific nature hunting :=
  ⟨not_moreSpecific_of (t := { association with permit := true }) ⟨rfl, rfl, Or.inl rfl⟩ fun h => Bool.noConfusion h.2.1,
    not_moreSpecific_of (t := { association with newInHuntingGround := false }) ⟨rfl, rfl, rfl⟩ fun h => Bool.noConfusion h.2.1⟩

/-- *Lex posterior*: the later fine of the nature law applies. -/
theorem settled : Settled nature hunting := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 p.2.2
  | posterior => exact absurd p.2.2.2.2 (by decide)
  | superior =>
    rcases p.1 with ⟨_, p⟩ | ⟨p, _⟩ | p
    · exact absurd p (by decide)
    · exact absurd p (by decide)
    · exact p
  | express =>
    rcases p with p | p
    · exact p
    · exact p.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict hunting nature :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The rule of the hunting law for the breach of čl. 77 alone. -/
def huntingBreach77 : Norm Case Nat :=
  { hunting with scope := fun s => s.game = true ∧ s.newInHuntingGround = true ∧ s.breaks77 }

/-- Control, the reading not taken: with the breaches of čl. 26 divided, the hunting law is special and earlier, and the conflict is genuine. -/
theorem genuine_if_breaches_divided : GenuineConflict huntingBreach77 nature :=
  ⟨association, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, collide.2.1, clash⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2.2, { association with newInHuntingGround := false }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Čl. 26 read as leaving the breach of čl. 77, with its sanction, to the nature law. -/
def huntingReferred : Norm Case Nat :=
  { hunting with exceptions := [{ source := { huntingSrc with article := "čl. 26 st. 1" }, holds := Case.breaks77 }] }

/-- Control: on that reading nothing collides, however the breaches are compared. -/
theorem no_collision_if_referred (s : Case) : ¬ Collide huntingReferred nature s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- If the breaches were two misdemeanours, čl. 24 of the FBiH Zakon o prekršajima has a fine fixed for each, and each range bounds its own. -/
inductive Offence where
  | hunting
  | nature
  deriving DecidableEq, Repr

structure Fixing where
  offence : Offence
  amount : Nat

def huntingTwo : Norm Case Fixing :=
  { source := hunting.source, enacted := hunting.enacted, scope := hunting.scope
    deontic := .duty fun s f => f.offence = .hunting → (s.mitigated = true ∨ 5000 ≤ f.amount) ∧ f.amount ≤ 10000 }

def natureTwo : Norm Case Fixing :=
  { source := nature.source, enacted := nature.enacted, scope := nature.scope
    deontic := .permission fun s f => f.offence = .nature ∧ (s.mitigated = true ∨ 10000 ≤ f.amount) ∧ f.amount ≤ 70000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide huntingTwo natureTwo s :=
  fun ⟨_, _, _, ⟨h, _⟩, hn⟩ => hn fun h' => Offence.noConfusion (h'.symm.trans h)

end BihLaw.Findings.Bih2840
