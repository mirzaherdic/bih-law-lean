import BihLaw.Defeasible

/-!
# BIH-3354 (rejected): a participant with a firearm at a public gathering in Kanton Sarajevo, 100–300 KM (Zakon o javnom okupljanju čl. 19 st. 8, čl. 38 tač. a) vs 1.000–2.000 KM (weapons law čl. 38 st. 1, čl. 77 st. 1 tač. i)

Formalized in MH-2368 from Službene novine Kantona Sarajevo 32/09, 11/11 and 18/26.

Modelling choices.
* **One rule stated twice**, by two laws of one Assembly: the ranges do collide for a participant with a firearm (`collide`).
* **The conditions cross.** The law on gatherings bans 'oružje', a class, without naming kinds. The weapons law bans at gatherings only
  'vatrenog i vazdušnog oružja' (čl. 38 st. 1) and 'hladno oružje' (st. 2, modelled with it: the crossing does not depend on it). Its own definitions keep gas weapons (čl. 5 st. 1 'gasno odnosno plinsko oružje') apart from these, so a gas pistol at a gathering falls under
  the law on gatherings alone; a firearm at a gathering outside that law, or in a school, falls under the weapons law alone. Neither rule is
  narrower, and the later weapons law prevails (`settled`). A class is compared whole (`docs/method/conflicts.md`, "Two fine ranges for one act").
* **The reading not taken**: compared for firearms, air and cold weapons alone, the rule on gatherings is narrower and earlier, and the conflict is genuine
  (`genuine_if_kinds_divided`).
* **Mitigation** (FBiH Zakon o prekršajima čl. 19) lifts both floors: `mitigated`.
* **'Samo ovim Zakonom'.** Čl. 5 st. 1 of the law on gatherings says that only that law may lay down restrictions of the freedom of public gathering. It
  speaks to lawmakers, does not say which law applies when two differ, and cannot bind a later law of the same Assembly, so it is not read as a
  clause of priority. `genuine_if_clause` shows what the other reading gives.
-/

namespace BihLaw.Findings.Bih3354

open BihLaw

/-- Where the person is. -/
inductive Place where
  /-- At a public gathering in the sense of the law on gatherings. -/
  | gathering
  /-- At another public, religious or sports gathering. -/
  | otherGathering
  /-- In a school or another place the weapons law lists beside the gatherings. -/
  | listedPlace
  /-- On the way to the public gathering (čl. 19 st. 8, čl. 38 tač. a). -/
  | near
  deriving DecidableEq, Repr

/-- Kinds of weapon the weapons law tells apart. -/
inductive Kind where
  | firearm
  | air
  | cold
  /-- A gas pistol or the like. -/
  | gas
  deriving DecidableEq, Repr

/-- A natural person who carries a weapon. -/
structure Case where
  place : Place
  /-- Takes part in the gathering. -/
  participant : Bool
  kind : Kind
  /-- A person whom the weapons law exempts (čl. 3). -/
  service : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

def gatheringSrc : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article := "čl. 19 st. 8, čl. 38 tač. a" }

def weaponsSrc : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
    gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 38 st. 1 i 2, čl. 77 st. 1 tač. i" }

/-- Čl. 38: 'Novčanom kaznom od 100 KM do 300 KM će se kazniti za prekršaj fizičko lice ako: a) kao učesnik javnog skupa, kao i lice koje se kreće
prema mjestu održavanja javnog skupa, nosi oružje, … (član 19. stav (8))'. The participant and the person on the way are different facts; the rule
compared is the first. In force 1. 12. 2009 (32/09 of 23. 11. 2009); 11/11 did not touch čl. 19 and 38. -/
def gathering : Norm Case Nat :=
  { source := gatheringSrc
    enacted := 20091201
    scope := fun s => s.place = .gathering ∧ s.participant = true
    deontic := .duty fun s c => (s.mitigated = true ∨ 100 ≤ c) ∧ c ≤ 300 }

/-- Čl. 77 st. 1: 'Novčanom kaznom od 1.000,00 do 2.000,00 KM kaznit će se za prekršaj fizičko lice koje: … i) postupi suprotno odredbama člana 38.
ovog zakona'. Čl. 38 st. 1: 'Zabranjeno je nošenje vatrenog i vazdušnog oružja na vjerskim, sportskim i drugim javnim okupljanjima, …'; st. 2:
'Zabranjeno je nositi hladno oružje na mjestima iz stava (1) ovog člana, kao i na drugim javnim mjestima.' The other public places of st. 2 are
another fact and left out. Exception: those who carry weapons under special rules (čl. 3). In force 15. 5. 2026 (18/26 of 7. 5. 2026). -/
def weapons : Norm Case Nat :=
  { source := weaponsSrc
    enacted := 20260515
    scope := fun s => s.place ≠ .near ∧ s.kind ≠ .gas
    exceptions :=
      [{ source := { weaponsSrc with article := "čl. 3" }, holds := fun s => s.service = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 2000 }

/-- A participant with a pistol, no mitigating circumstances. -/
def participant : Case :=
  { place := .gathering, participant := true, kind := .firearm, service := false, mitigated := false }

/-- The collision exists: no fine is at least 1000 KM and at most 300 KM. -/
theorem collide : Collide gathering weapons participant := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨by decide, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [weapons, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion
  · intro c ⟨⟨_, h1⟩, h2, _⟩
    rcases h2 with h2 | h2
    · exact Bool.noConfusion h2
    · omega

/-- The conditions cross: a gas pistol at the gathering is outside the weapons ban, a pistol in a school outside the law on gatherings. -/
theorem conditions_cross : ¬ MoreSpecific gathering weapons ∧ ¬ MoreSpecific weapons gathering :=
  ⟨not_moreSpecific_of (t := { participant with kind := .gas }) ⟨rfl, rfl⟩ (fun h => h.2 rfl),
    not_moreSpecific_of (t := { participant with place := .listedPlace }) ⟨by decide, by decide⟩ (fun h => Place.noConfusion h.1)⟩

/-- *Lex posterior*: the later weapons law fines the participant. -/
theorem settled : Settled weapons gathering := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict gathering weapons :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The rule on gatherings for the kinds the weapons law names only. -/
def gatheringSameKinds : Norm Case Nat :=
  { gathering with scope := fun s => gathering.scope s ∧ s.kind ≠ .gas }

/-- Control, the reading not taken: with the class divided by kinds, the special rule is the earlier and the general one the later. -/
theorem genuine_if_kinds_divided : GenuineConflict gatheringSameKinds weapons := by
  refine ⟨participant, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide⟩, collide.2.1, collide.2.2⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun s h => ⟨?_, h.2⟩, { participant with place := .listedPlace }, ⟨by decide, by decide⟩, fun h => Place.noConfusion h.1.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  have hp : s.place = .gathering := h.1.1
  rw [hp]
  decide

/-- The rule on gatherings if čl. 5 st. 1 of its law ('Samo ovim Zakonom mogu se propisati ograničenja slobode javnog okupljanja') were a clause
that it applies against other laws. -/
def gatheringWithClause : Norm Case Nat :=
  { gathering with overrides := fun src => src.act = weaponsSrc.act }

/-- Control: with such a clause the two rules of order point opposite ways and the conflict is genuine. -/
theorem genuine_if_clause : GenuineConflict gatheringWithClause weapons := by
  refine ⟨participant, ⟨collide.1, collide.2.1, collide.2.2⟩, fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- One act breaches one rule: one fine, bounded by both ranges. If the two were separate misdemeanours, čl. 24 of the FBiH Zakon o
prekršajima has a fine fixed for each, and each range bounds its own: `Fines` has one amount for each law. -/
structure Fines where
  gathering : Nat
  weapons : Nat

def gatheringTwo : Norm Case Fines :=
  { source := gathering.source, enacted := gathering.enacted, scope := gathering.scope
    deontic := .duty fun s f => (s.mitigated = true ∨ 100 ≤ f.gathering) ∧ f.gathering ≤ 300 }

def weaponsTwo : Norm Case Fines :=
  { source := weapons.source, enacted := weapons.enacted, scope := weapons.scope, exceptions := weapons.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 1000 ≤ f.weapons) ∧ f.weapons ≤ 2000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide weaponsTwo gatheringTwo s :=
  fun h => h.2.2 ⟨300, 2000⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih3354
