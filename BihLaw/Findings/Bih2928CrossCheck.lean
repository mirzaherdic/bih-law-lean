import BihLaw.Defeasible

/-!
# BIH-2928, cross-check (MH-2762)

Second formalization, written from the claim and the articles in `corpus/` before the first one was opened.

* Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Kantona Sarajevo 18/26) čl. 76 st. 1
  tač. o: a minor liable for the misdemeanour who acquires, holds and carries a category D weapon contrary to čl. 35
  is fined 500 to 1.000 KM.
* Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 41 st. 1: only educational measures may be
  imposed on a minor who was 14 and not yet 16 at the time of the misdemeanour.
-/

namespace BihLaw.Findings.Bih2928CrossCheck

/-- The weapons of category D (cantonal law čl. 6 st. 1 tač. e, al. 1 to 6). -/
inductive WeaponD where
  /-- al. 1: 'električni paralizatori snage ispod 10.000 volti' -/
  | stunDevice
  /-- al. 2: 'sprejevi za omamljivanje' -/
  | spray
  /-- al. 3: 'hladno oružje' -/
  | coldWeapon
  /-- al. 4: 'oružje sa tetivom', below 450 newtons -/
  | bow
  /-- al. 5: 'airsoft i paintball naprave' -/
  | airsoft
  /-- al. 6: 'startni pištolj i revolver odnosno oružje za uzbunjivanje i signalizaciju' -/
  | signalWeapon
  deriving DecidableEq

/-- The case of one natural person brought before a misdemeanour court of the Federation. -/
structure Case where
  /-- Completed years of age when the misdemeanour was committed. -/
  age : Nat
  /-- The act was done in Kanton Sarajevo while the law 18/26 was in force. -/
  inCantonUnderLaw : Bool
  weapon : WeaponD
  /-- 'nabavi, drži i nosi': the three acts. -/
  acquires : Bool
  holds : Bool
  carries : Bool
  /-- Member of a sports shooting organisation (čl. 7 st. 4). -/
  sportShooter : Bool
  /-- One of the persons of čl. 3, who act under special regulations (armed forces, police, state bodies). -/
  exemptService : Bool
  /-- 'u opravdanim slučajevima dozvoljeno je prenošenje hladnog oružja' (čl. 7 st. 6). -/
  justifiedTransport : Bool
  /-- The act was unlawful and culpable: neither unlawfulness nor guilt is excluded (Zakon o prekršajima čl. 2 st. 2
  and 3). -/
  culpable : Bool
  /-- The grounds of Zakon o prekršajima čl. 19 for a fine below the lowest amount. -/
  mitigation : Bool
  /-- The grounds of its čl. 25 or 27 for a conditional sentence or a reprimand in place of the fine. -/
  leniency : Bool
  /-- The offender removed the unlawful state or made good the damage before the hearing (its čl. 20). -/
  madeGood : Bool

/-- What the court decides on the offender. -/
inductive Decision where
  /-- One or more of the educational measures of čl. 43 and nothing else. -/
  | educational
  /-- A fine of so many KM, whatever is imposed beside it. -/
  | fine (km : Nat)
  /-- A conditional sentence or a reprimand (čl. 25, 27). -/
  | conditionalOrReprimand
  /-- Only a protective measure (čl. 28). -/
  | protectiveOnly
  /-- Nothing is imposed. -/
  | nothing

/-- Cantonal law čl. 35: only the persons of čl. 7 st. 4 may acquire, hold and carry category D weapons. Čl. 7 st. 4:
'samo lica starija od 18 godina, osim članova sportskih streljačkih organizacija za oružje iz člana 6. stav (1) tačka
e) al. 4) i 5) …, a izuzetno sprejeve za omamljivanje mogu … lica starija od 16 godina'. -/
def allowedByArt7 (c : Case) : Prop :=
  18 ≤ c.age ∨ (c.sportShooter = true ∧ (c.weapon = .bow ∨ c.weapon = .airsoft)) ∨
    (c.weapon = .spray ∧ 16 ≤ c.age)

/-- 'Prekršajno odgovorno': liable for a misdemeanour. Zakon o prekršajima čl. 2 st. 2 and 3 (an unlawful, culpable
act) and čl. 40 st. 2 (no proceedings against a minor who was not yet 14). The kind of sanction is no part of
liability: čl. 21 st. 1 and čl. 41 say what may be imposed on a person already liable, and čl. 41 st. 1 itself speaks
of a minor who committed the misdemeanour. This is an inference; `no_collision_if_liable_means_finable` has the other
reading. -/
def liable (c : Case) : Prop := 14 ≤ c.age ∧ c.culpable = true

def cantonSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
    gazette := "Službene novine Kantona Sarajevo 18/26"
    article := "čl. 76 st. 1 tač. o" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article := "čl. 41 st. 1" }

/-- The conditions of tač. o, first group of persons. -/
def cantonScope (c : Case) : Prop :=
  c.inCantonUnderLaw = true ∧ c.age < 18 ∧ liable c ∧
    c.acquires = true ∧ c.holds = true ∧ c.carries = true ∧ ¬ allowedByArt7 c

/-- Čl. 3: 'Odredbe ovog zakona ne odnose se na pripadnike Oružanih snaga …'. -/
def exceptArt3 : Exception Case :=
  { source := { cantonSource with article := "čl. 3" }, holds := fun c => c.exemptService = true }

/-- Čl. 7 st. 6: 'Izuzetno, u opravdanim slučajevima dozvoljeno je prenošenje hladnog oružja.' -/
def exceptTransport : Exception Case :=
  { source := { cantonSource with article := "čl. 7 st. 6" }
    holds := fun c => c.weapon = .coldWeapon ∧ c.justifiedTransport = true }

/-- Zakon o prekršajima čl. 20: the court may end the proceedings where the only penalty laid down is a fine up to
1.000 KM and the offender made things good in time. Then no fine has to follow. -/
def exceptMadeGood : Exception Case :=
  { source := { fbihSource with article := "čl. 20" }, holds := fun c => c.madeGood = true }

/-- Čl. 76 st. 1 tač. o: 'Novčanom kaznom od 500,00 do 1.000,00 KM kaznit će se za prekršaj fizičko lice: … o)
prekršajno odgovorno maloljetno lice koje nabavi, drži i nosi oružje kategorije D suprotno odredbama člana 35. ovog
zakona'. The duty is met by a fine in the range; the ways below it that the federal law has for offenders in general
(čl. 19: not under the 30 KM of čl. 22 st. 4; čl. 25 and 27) are let in too, although čl. 40 st. 1 does not list them
for minors, so that the conflict does not depend on leaving them out. In force on 15 May 2026 (čl. 92). -/
def cantonFine : Norm Case Decision :=
  { source := cantonSource
    enacted := 20260515
    scope := cantonScope
    exceptions := [exceptArt3, exceptTransport, exceptMadeGood]
    deontic := .duty fun c d =>
      (∃ km, d = .fine km ∧ km ≤ 1000 ∧ (500 ≤ km ∨ (c.mitigation = true ∧ 30 ≤ km))) ∨
        (c.leniency = true ∧ d = .conditionalOrReprimand) }

/-- Čl. 41 st. 1: 'Maloljetniku koji je u vrijeme izvršenja prekršaja navršio 14 a nije navršio 16 godina života
(mlađi maloljetnik) mogu se izreći samo odgojne mjere.' It covers every misdemeanour tried in the Federation, those
of cantonal laws included (čl. 12 st. 1, 15 st. 1, 40 st. 1), so the scope asks nothing about the weapon or the
canton; the offender must have committed a misdemeanour (`culpable`). 'Samo' closes the list: nothing else may be
imposed. It does not order a measure, so imposing nothing honours it.

Čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj
zakon' (`overrides`, the laws of the Federation and of its cantons). It names the norm to apply; across two legal
orders the framework does not treat it as settling (method, "Čl. 113 of the FBiH misdemeanour law"). In force on
14 August 2014. -/
def onlyEducational : Norm Case Decision :=
  { source := fbihSource
    enacted := 20140814
    scope := fun c => 14 ≤ c.age ∧ c.age < 16 ∧ c.culpable = true
    overrides := fun src => src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun _ d => d = .educational ∨ d = .nothing }

/-- A fifteen-year-old, member of no organisation, culpably acquires, holds and carries an electric stun device under
10.000 volts in Sarajevo. No ground for a milder sanction and nothing made good. -/
def witness : Case :=
  { age := 15, inCantonUnderLaw := true, weapon := .stunDevice, acquires := true, holds := true, carries := true
    sportShooter := false, exemptService := false, justifiedTransport := false, culpable := true
    mitigation := false, leniency := false, madeGood := false }

/-- Where both norms govern, no decision honours both, with or without grounds for a milder sanction. -/
theorem clash_everywhere (c : Case) : Deontic.Clash cantonFine.deontic onlyEducational.deontic c := by
  intro d h
  obtain ⟨h₁, h₂⟩ := h
  rcases h₁ with ⟨km, rfl, _⟩ | ⟨_, rfl⟩ <;> rcases h₂ with h | h <;> cases h

theorem canton_applies_witness : cantonFine.applies witness := by
  refine ⟨⟨rfl, by decide, ⟨by decide, rfl⟩, rfl, rfl, rfl, ?_⟩, ?_⟩
  · intro h
    rcases h with h | ⟨h, _⟩ | ⟨h, _⟩
    · exact absurd h (by decide)
    · cases h
    · cases h
  · intro e he
    simp only [cantonFine, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · intro h; cases h
    · intro h; cases h.1
    · intro h; cases h

theorem fbih_applies_witness : onlyEducational.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩

/-- **Witness**: a fifteen-year-old in Sarajevo buys, keeps and carries a stun device of category D. Čl. 7 st. 4 and 35
of the cantonal law leave these weapons to persons over 18, and the offender is liable (over 14, culpable), so čl. 76
st. 1 tač. o orders a fine of 500 to 1.000 KM. At 15 the offender is a 'mlađi maloljetnik', on whom čl. 41 st. 1 of the
federal law lets the court impose educational measures only. The laws belong to two legal orders and neither gives way
in its own text, so the pair is not settled; čl. 113 st. 2 says that the federal law is applied. -/
theorem conflict : GenuineConflict cantonFine onlyEducational := by
  refine ⟨witness, ⟨canton_applies_witness, fbih_applies_witness, clash_everywhere witness⟩, ?_⟩
  exact unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- The other reading of 'prekršajno odgovorno': a minor who may be fined, that is of 16 or more (čl. 41 st. 2). -/
def cantonFineIfFinable : Norm Case Decision :=
  { cantonFine with scope := fun c => cantonScope c ∧ 16 ≤ c.age }

/-- On that reading no case falls under both norms. -/
theorem no_collision_if_liable_means_finable : ¬ GenuineConflict cantonFineIfFinable onlyEducational := by
  intro ⟨c, ⟨h₁, h₂, _⟩, _⟩
  exact absurd h₁.1.2 (Nat.not_le_of_lt h₂.1.2.1)

/-- At 16 and 17 nothing collides: čl. 41 st. 2 lets the court impose the sanctions of čl. 21 st. 1, a fine too. -/
theorem no_collision_from_16 (c : Case) (h : 16 ≤ c.age) : ¬ Collide cantonFine onlyEducational c :=
  fun hc => absurd h (Nat.not_le_of_lt hc.2.1.1.2.1)

/-- Under 14 nothing collides: the minor is not liable (čl. 40 st. 2). -/
theorem no_collision_under_14 (c : Case) (h : c.age < 14) : ¬ Collide cantonFine onlyEducational c :=
  fun hc => absurd hc.1.1.2.2.1.1 (Nat.not_le_of_lt h)

/-- A member of a sports shooting organisation with a bow of category D breaks no rule of čl. 35. -/
theorem no_collision_sport_bow (c : Case) (hs : c.sportShooter = true) (hw : c.weapon = .bow) :
    ¬ Collide cantonFine onlyEducational c :=
  fun hc => hc.1.1.2.2.2.2.2.2 (Or.inr (Or.inl ⟨hs, Or.inl hw⟩))

/-! ## Added after the comparison -/

/-- The first module's witness, a fifteen-year-old with a flick knife, is a case of both norms here too when the
transport was not justified (čl. 7 st. 6, which the first module leaves out). -/
theorem conflict_cold_weapon :
    GenuineConflictAt cantonFine onlyEducational { witness with weapon := .coldWeapon } := by
  refine ⟨⟨⟨⟨rfl, by decide, ⟨by decide, rfl⟩, rfl, rfl, rfl, ?_⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩, clash_everywhere _⟩, ?_⟩
  · intro h
    rcases h with h | ⟨h, _⟩ | ⟨h, _⟩
    · exact absurd h (by decide)
    · cases h
    · cases h
  · intro e he
    simp only [cantonFine, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · intro h; cases h
    · intro h; cases h.2
    · intro h; cases h
  · exact unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih2928CrossCheck
