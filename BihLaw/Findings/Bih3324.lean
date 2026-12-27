import BihLaw.Defeasible

/-!
# BIH-3324: participant with a weapon at a peaceful assembly in Tuzlanski kanton: 150 to 450 KM (Zakon o javnom okupljanju čl. 41 a) vs 1.000 to 1.500 KM (Zakon o oružju i municiji čl. 74 st. 1 j)

Formalized in MH-2379. Both laws are the canton's; both texts are the project's, with the amendments applied in `corpus/`.

* **Assembly law** ("ZJO"), Službene novine Tuzlanskog kantona 1/12, 11/15, in force 25. 2. 2012 (čl. 45). Čl. 22 st. 1: 'Učesnicima mirnog okupljanja, kao i osobama koje se
  kreću prema mjestu održavanja mirnog okupljanja, zabranjeno je nositi oružje ili predmete pogodne za nanošenje tjelesnih povreda, te alkoholno piće.' Čl. 41:
  'Novčanom kaznom od 150 KM do 450 KM kaznit će se za prekršaj fizička osoba, ako: a) kao učesnik mirnog okupljanja, kao i osoba koje se kreće prema mjestu
  održavanja mirnog okupljanja, nosi oružje ili predmete pogodne za nanošenje tjelesnih povreda ili alkoholna pića (članak 22. stavak (1))'. 11/15 changed neither.
* **Weapons law** ("ZOM"), Službene novine Tuzlanskog kantona 3/25, 10/26, in force 19. 3. 2025 (čl. 91). Čl. 36 st. 5: 'Zabranjeno je nošenje oružja na javnim, vjerskim i
  sportskim okupljanjima, osim u svrhu sportskog streljačkog natjecanja, te u odgojno-obrazovnim ustanovama …'. Čl. 74 st. 1: 'Novčanom kaznom od 1.000,00 KM
  do 1.500,00 KM kaznit će se fizička osoba za prekršaj, ako: … j) nosi oružje na javnim, vjerskim i sportskim okupljanjima u školama i školskim dvorištima, …
  (članak 36. stavak (5))'. 10/26 changed neither.

**A peaceful assembly is a 'javno okupljanje'.** The canton's own law on public gatherings says so (ZJO čl. 2).

**One misdemeanour, described twice** (`docs/method/conflicts.md`, "Two fine ranges for one act"). Two laws of one Assembly forbid the same person to carry the same thing at
the same gathering. FBiH Zakon o prekršajima (63/14, 19/25) čl. 24 has nothing to join, and both ranges bound the one fine. If they were two misdemeanours nothing
would collide (`no_collision_if_two`).

**The printed words of tač. j.** No comma stands after 'okupljanjima', which could tie the gatherings to schools. The item cites čl. 36 st. 5, where the
gatherings and the schools are two groups ('… natjecanja, te u odgojno-obrazovnim ustanovama'), and the item goes on to list the places of that paragraph. So it is
read as a list. On the other reading the weapons law reaches only gatherings in schools, the conditions cross, and the later law prevails there
(`settled_if_only_in_schools`).

**Priority.** *Lex specialis*: participants and persons on the way, and weapons, other objects and alcohol, are different facts joined by 'kao i' and 'ili' and are
compared one by one. The participant with a weapon at a peaceful assembly is always a person with a weapon at a public gathering, not conversely: ZJO is the
narrower. *Lex posterior*: ZOM is later. ZOM čl. 90 ends only the earlier weapons law, and neither law has a clause on the other. The rules point opposite ways.
Compared whole, čl. 41 a) reaches cases ZOM does not (a bottle, a person still on the way), and the later law would prevail (`settled_if_compared_whole`).

Modelling choices.
* Conduct: the fine in KM for the one act. The ranges are read as in BIH-0096: a permission to fine within one, a duty to stay within the other.
* Mitigation (Zakon o prekršajima čl. 19) lowers a floor and never lifts a ceiling; the collision is a fine above the ceiling of ZJO.
* The shooting competition and weapons of the army, the police and other state bodies (čl. 4 st. 3) are exceptions of ZOM. The witness has a licence, so tač. i) does not apply; a weapon carried without one is another act.
-/

namespace BihLaw.Findings.Bih3324

open BihLaw

inductive Kind where
  | peacefulAssembly
  | publicEvent
  | otherForm
  deriving DecidableEq, Repr

inductive Carried where
  | weapon
  | harmfulObject
  | alcohol
  deriving DecidableEq, Repr

/-- A natural person who carries something at a public gathering, or on the way to one. -/
structure Carrying where
  kind : Kind
  /-- At the gathering, as a participant or otherwise; false: still on the way to it. -/
  atGathering : Bool
  /-- A participant of the gathering. -/
  participant : Bool
  carried : Carried
  /-- The gathering is held in a school or a school yard. -/
  inSchool : Bool
  /-- The weapon is carried for a sports shooting competition. -/
  shootingCompetition : Bool
  /-- The weapon is for the needs of the army, the police or another state body (ZOM čl. 4 st. 3). -/
  officialWeapon : Bool
  deriving DecidableEq, Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def zjo (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

def zom (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

/-- ZJO čl. 41 tač. a (quoted above), the participant with a weapon. Compliant: a fine from 150 to 450 KM. -/
def assemblyRange : Norm Carrying FineKM :=
  { source := zjo "čl. 41 tač. a"
    enacted := 20120225
    scope := fun s => s.kind = .peacefulAssembly ∧ s.atGathering = true ∧ s.participant = true ∧ s.carried = .weapon
    deontic := .duty fun _ c => 150 ≤ c ∧ c ≤ 450 }

/-- ZOM čl. 36 st. 5: 'osim u svrhu sportskog streljačkog natjecanja'. -/
def competition : Exception Carrying := { source := zom "čl. 36 st. 5", holds := fun s => s.shootingCompetition = true }

/-- ZOM čl. 4 st. 3: 'Odredbe ovog zakona ne odnose se na oružje i municiju za potrebe Oružanih snaga Bosne i Hercegovine, policijskih organa, … kada nabavljaju, drže
i nose oružje i municiju po posebnim propisima.' Added in the cross-check (MH-2498). -/
def official : Exception Carrying := { source := zom "čl. 4 st. 3", holds := fun s => s.officialWeapon = true }

/-- ZOM čl. 74 st. 1 tač. j with čl. 36 st. 5 (quoted above): a person who carries a weapon at a public gathering of any kind. Allowed: a fine from 1.000 to
1.500 KM. -/
def weaponsRange : Norm Carrying FineKM :=
  { source := zom "čl. 74 st. 1 tač. j"
    enacted := 20250319
    scope := fun s => s.atGathering = true ∧ s.carried = .weapon
    exceptions := [competition, official]
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 1500 }

/-- A man with a valid licence carries his pistol at a protest on the square in Tuzla and threatens nobody. -/
def witness : Carrying := ⟨.peacefulAssembly, true, true, .weapon, false, false, false⟩

theorem weapons_applies (s : Carrying) (h1 : s.atGathering = true) (h2 : s.carried = .weapon) (h3 : s.shootingCompetition = false)
    (h4 : s.officialWeapon = false) : weaponsRange.applies s := by
  refine ⟨⟨h1, h2⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.false_ne_true (h3.symm.trans h)
  | tail _ h => cases h with
    | head => exact fun h => Bool.false_ne_true (h4.symm.trans h)
    | tail _ h => cases h

theorem collide : Collide assemblyRange weaponsRange witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, weapons_applies _ rfl rfl rfl rfl,
    1200, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Every participant with a weapon at a peaceful assembly carries it at a public gathering; the spectator with a weapon at a match shows the converse fails. -/
theorem specialis_assembly : PrevailsBy .specialis assemblyRange weaponsRange :=
  ⟨rfl, rfl, fun _ h => ⟨h.2.1, h.2.2.2⟩,
    ⟨.publicEvent, true, true, .weapon, false, false, false⟩, ⟨rfl, rfl⟩, fun h => Kind.noConfusion h.1⟩

theorem posterior_weapons : PrevailsBy .posterior weaponsRange assemblyRange := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a man carries his licensed pistol at a protest on the square. The assembly law bounds his fine at 450 KM; the weapons law lets the
court fine him 1.200 KM for the same act, and nothing under 1.000. The earlier law is the special one, the later law the general one: no rule decides. -/
theorem conflict : GenuineConflict assemblyRange weaponsRange :=
  ⟨witness, collide, unsettled_specialis_posterior specialis_assembly posterior_weapons⟩

/-- No fine at all is within both ranges. -/
theorem ranges_disjoint (c : Nat) : ¬ ((150 ≤ c ∧ c ≤ 450) ∧ (1000 ≤ c ∧ c ≤ 1500)) := by omega

/-! ## Readings not taken -/

/-- ZJO čl. 41 tač. a compared whole: participants and persons on the way; weapons, harmful objects and alcohol. -/
def assemblyWhole : Norm Carrying FineKM :=
  { assemblyRange with scope := fun s => s.kind = .peacefulAssembly ∧ (s.participant = true ∨ s.atGathering = false) }

/-- The later norm of the same order and rank prevails where the earlier one is not strictly narrower. -/
theorem later_settles {a b : Norm Carrying FineKM} (hp : PrevailsBy .posterior a b) (hs : ¬ MoreSpecific b a) (hya : ∀ x, ¬ a.yields x)
    (hob : ∀ x, ¬ b.overrides x) (hout : ∀ x, ¬ b.outranks x) (hj : b.source.jurisdiction ≠ .state) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hp⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact hs h.2.2
  | posterior => exact Nat.lt_asymm hp.2.2.2.2 h.2.2.2.2
  | express =>
    cases h with
    | inl h => exact hya _ h
    | inr h => exact hob _ h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 hp.2.1.symm
    · exact hj h.1
    · exact hout _ h

/-- Compared whole, čl. 41 tač. a is not narrower, and the later weapons law prevails. -/
theorem settled_if_compared_whole : Settled weaponsRange assemblyWhole :=
  later_settles ⟨rfl, rfl, by decide, by decide, by decide⟩
    (not_moreSpecific_of (t := ⟨.peacefulAssembly, true, true, .alcohol, false, false, false⟩) ⟨rfl, Or.inl rfl⟩ (fun h => Carried.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun h => Jurisdiction.noConfusion h)

/-- ZOM tač. j read without the comma: only gatherings in schools and school yards. -/
def weaponsInSchools : Norm Carrying FineKM :=
  { weaponsRange with scope := fun s => s.atGathering = true ∧ s.carried = .weapon ∧ s.inSchool = true }

/-- On that reading the conditions cross and the later weapons law prevails where both govern. -/
theorem settled_if_only_in_schools : Settled weaponsInSchools assemblyRange :=
  later_settles ⟨rfl, rfl, by decide, by decide, by decide⟩
    (not_moreSpecific_of (t := witness) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun h => Jurisdiction.noConfusion h)

inductive Offence where
  | assembly
  | weapons
  deriving DecidableEq, Repr

/-- A fine fixed for one of two misdemeanours (Zakon o prekršajima čl. 24 st. 1). -/
structure Fixing where
  offence : Offence
  amount : FineKM

def assemblyIfTwo : Norm Carrying Fixing :=
  { source := assemblyRange.source, scope := assemblyRange.scope
    deontic := .duty fun _ f => f.offence = .assembly → 150 ≤ f.amount ∧ f.amount ≤ 450 }

def weaponsIfTwo : Norm Carrying Fixing :=
  { source := weaponsRange.source, scope := weaponsRange.scope, exceptions := weaponsRange.exceptions
    deontic := .permission fun _ f => f.offence = .weapons ∧ 1000 ≤ f.amount ∧ f.amount ≤ 1500 }

/-- Were they two misdemeanours, each range would bound its own fine. -/
theorem no_collision_if_two (s : Carrying) : ¬ Collide assemblyIfTwo weaponsIfTwo s :=
  fun ⟨_, _, _, h, hn⟩ => hn fun h' => Offence.noConfusion (h'.symm.trans h.1)

end BihLaw.Findings.Bih3324
