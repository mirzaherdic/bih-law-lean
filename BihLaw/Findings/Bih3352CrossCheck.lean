import BihLaw.Patterns.Numeric

/-!
# BIH-3352, blind cross-check (MH-3659)

Written from the claim, the corpus text and the method's rule on a weapon at a gathering, before the first formalization or the finding's explanation was opened. The
cross-check of the sister finding BIH-3351 (the law on peaceful assembly of the same gazette) was read for the model.

* Zakon o javnim priredbama (Kanton 10, 5/24) čl. 15 st. 1: 'Sudionicima javne priredbe, kao i osobama koje se kreću prema mjestu održavanja javne priredbe, zabranjeno je nositi
  oružje, pirotehnička sredstva i predmete pogodne za nanošenje ozljeda.'
* Čl. 20: 'Novčanom kaznom od 300,00 KM do 1.500,00 KM kaznit će se za prekršaj fizička osoba ako: … b) kao sudionik javne priredbe postupi suprotno odredbama članka 15. ovog
  Zakona.' Only participants are fined, not persons on the way there; a steward who carries a weapon has a fine of their own (čl. 19 tač. c).
* Čl. 4 st. 1, čl. 5 st. 1: a public event is 'okupljanje osoba radi ostvarivanja prihoda …' on a public place open to an undetermined number of people. It is therefore a public gathering
  ('javno okupljanje', the word čl. 18 tač. b of the same law uses for it).
* Zakon o oružju i streljivu (7/26) čl. 75 st. 1 tač. p with čl. 34 st. 6: 'Novčanom kaznom od 1000,00 KM do 1.500,00 KM kaznit će se fizička osoba …, ako: … nosi oružje na javnim,
  vjerskim i športskim okupljanjima, te u … ustanovama, …'. 'Oružje' is every weapon (čl. 3 ff). Exceptions: 'osim u svrhu športskog streljačkog natjecanja' (čl. 34 st. 6); officials
  under special rules (čl. 5); foreigners without the residence of čl. 4 st. 2, read against the finding as left out.
* Čl. 3 z describes 'nošenje' as carrying on the papers for the weapon; čl. 34 st. 1 and čl. 75 st. 1 o use the word without them. The witness has the papers.

**One misdemeanour.** One assembly made both laws, and both forbid the same person to carry the same weapon at the same gathering: one breach described twice, with one fine. An
inference; `no_collision_if_two` is the other reading (FBiH Zakon o prekršajima čl. 24).

**Priority.** The events law is in force since 17. 7. 2024 (5/24 of 9. 7. 2024, čl. 22), the weapons law since 19. 5. 2026 (7/26 of 11. 5. 2026, čl. 93). Neither has a clause on the
other; čl. 92 ends only the older weapons law. The ban on weapons at public events is strictly narrower and earlier, the weapons law's rule general and later.
-/

namespace BihLaw.Findings.Bih3352CrossCheck

open BihLaw BihLaw.Patterns

inductive Place where
  /-- 'javna priredba' (events law čl. 4, 5) -/
  | publicEvent
  /-- another public, religious or sports gathering -/
  | otherGathering
  /-- an institution, public enterprise, restaurant or marked place of čl. 34 st. 6 -/
  | listedPremises
  | elsewhere
  deriving DecidableEq, Repr

inductive Role where
  | participant
  /-- steward (čl. 12, 19), on the way there, or no part in the event -/
  | other
  deriving DecidableEq, Repr

inductive Thing where
  | firearm
  /-- 'oružje koje nije vatreno' -/
  | otherWeapon
  /-- 'pirotehnička sredstva' -/
  | pyrotechnics
  /-- 'predmeti pogodni za nanošenje ozljeda' that are no weapons -/
  | harmfulObject
  deriving DecidableEq, Repr

def Thing.Weapon (t : Thing) : Prop := t = .firearm ∨ t = .otherWeapon

/-- A natural person carries a thing in Kanton 10 and is fined for it. -/
structure Case where
  role : Role
  place : Place
  thing : Thing
  /-- has the papers for the weapon -/
  papers : Bool
  /-- 'u svrhu športskog streljačkog natjecanja' -/
  shootingContest : Bool
  /-- one of čl. 5, carrying under special rules -/
  official : Bool
  /-- a foreigner without the residence of čl. 4 st. 2 -/
  shortStayForeigner : Bool
  /-- the circumstances of čl. 19 of the misdemeanour law -/
  mitigating : Bool
  deriving DecidableEq, Repr

def eventsLaw : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnim priredbama"
    gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 15 st. 1, čl. 20 tač. b" }

def weaponsLaw (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 7/26", article }

/-- The least fine: that of the range, or 30 KM (čl. 22 st. 4 of the misdemeanour law) when its čl. 19 applies. -/
def lowest (s : Case) (n : Nat) : Qty .fening := if s.mitigating then km 30 else km n

def inRange (lo hi : Nat) (s : Case) (f : Qty .fening) : Prop := lowest s lo ≤ f ∧ f ≤ km hi

/-- Čl. 20 tač. b with čl. 15 st. 1, for the weapon: the court may fine a participant in a public event who carries a weapon any amount of 300 to 1.500 KM. -/
def eventFine : Norm Case (Qty .fening) where
  source := eventsLaw
  enacted := 20240717
  scope s := s.place = .publicEvent ∧ s.role = .participant ∧ s.thing.Weapon
  deontic := .permission (inRange 300 1500)

/-- Čl. 34 st. 6: 'osim u svrhu športskog streljačkog natjecanja'. -/
def contest : Exception Case := { source := weaponsLaw "čl. 34 st. 6", holds := fun s => s.shootingContest = true }

/-- Čl. 5: the law does not apply to soldiers, police and others 'kada drže i nose oružje i streljivo prema posebnim propisima'. -/
def officials : Exception Case := { source := weaponsLaw "čl. 5", holds := fun s => s.official = true }

/-- Čl. 4 st. 2: the law applies also to foreigners 'sa stalnim boravkom ili privremenim boravkom dužim od jedne godine'. -/
def foreigners : Exception Case := { source := weaponsLaw "čl. 4 st. 2", holds := fun s => s.shortStayForeigner = true }

/-- Čl. 75 st. 1 tač. p with čl. 34 st. 6: who carries a weapon at a public, religious or sports gathering or in a listed place must be fined 1.000 to 1.500 KM. -/
def weaponFine : Norm Case (Qty .fening) where
  source := weaponsLaw "čl. 75 st. 1 tač. p, čl. 34 st. 6"
  enacted := 20260519
  scope s := s.place ≠ .elsewhere ∧ s.thing.Weapon
  exceptions := [contest, officials, foreigners]
  deontic := .duty (inRange 1000 1500)

/-- A concert with tickets, summer 2026; a visitor with a weapons card carries a pistol. Nothing mitigates. -/
def witness : Case := ⟨.participant, .publicEvent, .firearm, true, false, false, false, false⟩

/-- The same person at a religious gathering: under the weapons law alone. -/
def atPilgrimage : Case := { witness with place := .otherGathering, role := .other }

theorem special : PrevailsBy .specialis eventFine weaponFine := by
  refine ⟨rfl, rfl, fun s h => ⟨?_, h.2.2⟩, atPilgrimage, ⟨by decide, Or.inl rfl⟩, fun h => absurd h.1 (by decide)⟩
  rw [h.1]
  decide

theorem later : PrevailsBy .posterior weaponFine eventFine :=
  ⟨rfl, rfl, by simp [weaponFine, eventFine, weaponsLaw, eventsLaw], by decide, by decide⟩

theorem event_applies : eventFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

theorem weapon_applies : weaponFine.applies witness := by
  refine ⟨⟨by decide, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [weaponFine, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [contest, officials, foreigners, witness]

theorem clash : Deontic.Clash eventFine.deontic weaponFine.deontic witness := by
  refine ⟨km 300, ?_, ?_⟩ <;> unfold inRange <;> decide

/-- The witness is a participant in a public event, which is a public gathering, and carries a weapon. Čl. 20 lets the court fine 300 KM; čl. 75 asks for at least 1.000 KM. The events
law is the special and earlier law, the weapons law the general and later one: the rules point opposite ways. -/
theorem conflict : GenuineConflict eventFine weaponFine :=
  ⟨witness, ⟨event_applies, weapon_applies, clash⟩, unsettled_specialis_posterior special later⟩

/-! ## Controls: the other readings -/

/-- Were the carrying two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Qty .fening, inRange 300 1500 witness f ∧ inRange 1000 1500 witness g :=
  ⟨km 300, km 1000, by unfold inRange; decide⟩

/-- With mitigating circumstances the court may go below both ranges, and every fine of the events law is open under the weapons law. -/
theorem no_collision_if_mitigating {s : Case} (h : s.mitigating = true) : ¬ Collide eventFine weaponFine s := by
  intro ⟨_, _, c, hc, hn⟩
  apply hn
  simp only [inRange, lowest, h, if_true] at hc ⊢
  exact hc

/-- Where the conditions cross, the later law prevails. -/
theorem settled_of_crossing {a b : Norm Case (Qty .fening)} (hs : ¬ MoreSpecific b a) (hp : PrevailsBy .posterior a b)
    (hrank : a.source.rank = .law) (hrank' : b.source.rank = .law) (hj : b.source.jurisdiction = .canton "10")
    (hout : ¬ b.outranks a.source) (hy : ¬ a.yields b.source) (ho : ¬ b.overrides a.source) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hp⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hs h.2.2
  | posterior => exact Nat.lt_asymm h.2.2.2.2 hp.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · rw [hrank, hrank'] at h; exact absurd h (by decide)
    · rw [hj] at h; cases h
    · exact hout h
  | express =>
    rcases h with h | ⟨h, _⟩
    · exact hy h
    · exact ho h

/-- Čl. 15 st. 1 compared whole, with pyrotechnics and other objects. -/
def eventFineWhole : Norm Case (Qty .fening) :=
  { eventFine with scope := fun s => s.place = .publicEvent ∧ s.role = .participant }

/-- Then the conditions cross and the later weapons law prevails. Not taken: a weapon, a firework and another object are different facts, joined only in one list. -/
theorem settled_if_whole : Settled weaponFine eventFineWhole := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  rcases (h.1 { witness with thing := .pyrotechnics } ⟨rfl, rfl⟩).2 with h | h <;> cases h

/-- Only carrying with the papers is 'nošenje' (čl. 3 z taken literally). -/
def weaponFineWithPapers : Norm Case (Qty .fening) :=
  { weaponFine with scope := fun s => weaponFine.scope s ∧ s.papers = true }

/-- Then a participant without papers is under the events law alone and the later law prevails. Not taken: čl. 34 st. 1 and čl. 75 st. 1 o speak of carrying without papers. -/
theorem settled_if_only_with_papers : Settled weaponFineWithPapers eventFine := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  exact absurd (h.1 { witness with papers := false } ⟨rfl, rfl, Or.inl rfl⟩).2 (by decide)

/-- The shooting contest written as a condition of the weapons law's rule instead of an exception. -/
def weaponFineNoContest : Norm Case (Qty .fening) :=
  { weaponFine with scope := fun s => weaponFine.scope s ∧ s.shootingContest = false }

/-- Then a contest held as a public event is under the events law alone and the weapons law prevails. The article writes it as an exception ('osim'). -/
theorem settled_if_contest_is_condition : Settled weaponFineNoContest eventFine := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  exact absurd (h.1 { witness with shootingContest := true } ⟨rfl, rfl, Or.inl rfl⟩).2 (by decide)

/-- If the ban at events does not reach the competitors of a shooting contest either, the events law is again the narrower one and the conflict stands. -/
theorem conflict_if_contest_outside_both :
    GenuineConflict { eventFine with scope := fun s => eventFine.scope s ∧ s.shootingContest = false } weaponFineNoContest := by
  refine ⟨witness, ⟨⟨⟨event_applies.1, rfl⟩, event_applies.2⟩, ⟨⟨weapon_applies.1, rfl⟩, weapon_applies.2⟩, clash⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun s h => ⟨special.2.2.1 s h.1, h.2⟩, atPilgrimage, ⟨⟨by decide, Or.inl rfl⟩, rfl⟩,
      fun h => absurd h.1.1 (by decide)⟩ later⟩

/-- The residence of čl. 4 st. 2 written as a condition. -/
def weaponFineResidents : Norm Case (Qty .fening) :=
  { weaponFine with scope := fun s => weaponFine.scope s ∧ s.shortStayForeigner = false }

/-- Then a visiting foreigner is under the events law alone and the weapons law prevails. Čl. 75 fines every 'fizička osoba', so the residence is an exception at most. -/
theorem settled_if_residence_is_condition : Settled weaponFineResidents eventFine := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  exact absurd (h.1 { witness with shortStayForeigner := true } ⟨rfl, rfl, Or.inl rfl⟩).2 (by decide)

end BihLaw.Findings.Bih3352CrossCheck
