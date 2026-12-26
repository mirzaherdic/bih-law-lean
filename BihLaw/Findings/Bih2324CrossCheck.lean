import BihLaw.Defeasible

/-!
# BIH-2324, cross-check (MH-2155)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A citizen of the Federation who lives abroad renounces citizenship, and the mission of BiH abroad posts the ruling. By the FBiH
citizenship law the citizenship of the Federation ends when the ruling is handed over (čl. 18 st. 4, čl. 25 st. 1). By the BiH
law the citizenship of BiH ends when the mission posts it (čl. 19 st. 3), and the entity's ends at the same moment (čl. 27).

**Readings**

* The conduct is the day treated as the last day of the citizenship of the Federation: both laws fix that one day.
* On renunciation the Ministry of Civil Affairs decides (BiH law čl. 31 st. 1; FBiH law čl. 33 tač. d), so one ruling ends
  both citizenships.
* 'Uruči' and 'uručenja (dostave)' mean that the person gets the ruling; 'uputi poštom' is the act of posting.
* **Open, BiH law**: čl. 24 st. 1 says of renunciation too that the citizenship ends 'danom dostavljanja rješenja'. Čl. 19 st. 3
  is on renunciation only and names posting, so it is the special rule (`posting_over_delivery`). If čl. 24 governed, the two
  laws would agree (`no_collision_if_cl24`).
* **Open, FBiH law**: čl. 2 st. 3 says itself that who loses the citizenship of BiH loses that of the Federation
  'istovremeno'. It has no words of exception ('osim ako'), and čl. 18 st. 4 is the narrower rule (`handing_over_cl2`). If čl. 2
  st. 3 is read as taking the posted rulings out of čl. 18 and 25, nothing collides (`not_genuine_if_cl2_excepts`).

**After the comparison** (the first module was opened once this one was committed): nothing changed here. Both modules prove the
conflict and both show that it falls if čl. 2 st. 3 of the FBiH law governs. That sentence can also stand beside čl. 18 st. 4 as a
second event that ends the citizenship, without either being an exception. The text leaves this open, so the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih2324CrossCheck

/-- How the ruling reaches the person. -/
inductive Service where
  /-- Handed over on this day. -/
  | handed (day : Nat)
  /-- Posted by the mission abroad on the first day, received on the second. -/
  | posted (sent received : Nat)

/-- The day the person gets the ruling. -/
def Service.receivedOn : Service → Nat
  | .handed d => d
  | .posted _ r => r

/-- The day named by BiH law čl. 19 st. 3: handing over, or posting by the mission. -/
def Service.handedOrPostedOn : Service → Nat
  | .handed d => d
  | .posted s _ => s

inductive Mode where
  | renunciation
  | release
  | deprivation
  deriving DecidableEq

/-- A citizen of the Federation, and so of BiH, whose citizenship ends by a ruling. -/
structure Case where
  mode : Mode
  age : Nat
  /-- 'živi u inozemstvu'. -/
  livesAbroad : Bool
  /-- 'ima državljanstvo druge države ili mu je zagarantirano'. -/
  foreignCitizenship : Bool
  /-- For a child: the request, consent and other conditions of st. 2. -/
  childConditions : Bool
  /-- 'kada nadležni organ utvrdi da su ispunjeni potrebni uvjeti'. -/
  established : Bool
  /-- The residence is unknown or cannot be established. -/
  residenceUnknown : Bool
  service : Service

/-- The day treated as the end of the citizenship of the Federation. -/
abbrev Day := Nat

/-- Renunciation on the conditions of st. 1 or 2, the same in FBiH law čl. 18 and BiH law čl. 19. -/
def Renounced (c : Case) : Prop :=
  c.mode = .renunciation ∧ c.livesAbroad = true ∧ c.foreignCitizenship = true ∧
    (18 ≤ c.age ∨ (c.age < 18 ∧ c.childConditions = true)) ∧ c.established = true

def fbihSrc (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 34/16"
  article := article

def stateSrc (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o državljanstvu Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
  article := article

/-- FBiH law čl. 25 st. 2: 'Ako mjesto prebivališta lica … nije poznato ili ne može biti utvrđeno', the day of publication
counts. -/
def fbihPublication : Exception Case :=
  { source := fbihSrc "čl. 25 st. 2", holds := fun c => c.residenceUnknown = true }

/-- BiH law čl. 24 st. 2, the same rule. -/
def statePublication : Exception Case :=
  { source := stateSrc "čl. 24 st. 2", holds := fun c => c.residenceUnknown = true }

/-- FBiH law čl. 18 st. 4: 'U slučajevima iz st. (1) i (2) ovog člana državljanstvo Federacije prestaje licu kada nadležni organ
utvrdi da su ispunjeni potrebni uvjeti … i stranci uruči rješenje o prestanku državljanstva Federacije.' Čl. 25 st. 1: 'prestaje
danom uručenja (dostave) rješenja … licu na koje se rješenje odnosi'. `more`: further exceptions a reading adds. -/
def endsWhenHanded (more : List (Exception Case)) : Norm Case Day where
  source := fbihSrc "čl. 18 st. 4, čl. 25 st. 1"
  scope := Renounced
  exceptions := fbihPublication :: more
  deontic := .duty fun c d => d = c.service.receivedOn

/-- BiH law čl. 19 st. 3: 'državljanstvo BiH prestaje licu kada nadležni organ utvrdi da su ispunjeni potrebni uslovi … i stranci
uruči rješenje o prestanku državljanstva BiH, ili kad joj ga nadležno diplomatsko-konzularno predstavništvo Bosne i Hercegovine u
inostranstvu uputi poštom.' Čl. 27: 'Lice koje izgubi državljanstvo BiH istovremeno gubi i državljanstvo entiteta.' -/
def endsWhenPosted : Norm Case Day where
  source := stateSrc "čl. 19 st. 3, čl. 27"
  scope := Renounced
  exceptions := [statePublication]
  deontic := .duty fun c d => d = c.service.handedOrPostedOn

/-- BiH law čl. 24 st. 1, with čl. 27: 'Državljanstvo BiH prestaje otpustom, odricanjem ili oduzimanjem, danom dostavljanja
rješenja o prestanku državljanstva BiH licu na koje se ono odnosi.' -/
def endsWhenDelivered : Norm Case Day where
  source := stateSrc "čl. 24 st. 1, čl. 27"
  scope _ := True
  exceptions := [statePublication]
  deontic := .duty fun c d => d = c.service.receivedOn

/-- FBiH law čl. 2 st. 3: 'Državljanima Federacije kojima prestane državljanstvo Bosne i Hercegovine istovremeno prestaje i
državljanstvo Federacije.' For a renunciation the day is that of BiH law čl. 19 st. 3, else the day of delivery. -/
def endsWithBiH : Norm Case Day where
  source := fbihSrc "čl. 2 st. 3"
  scope _ := True
  deontic := .duty fun c d =>
    (c.mode = .renunciation → d = c.service.handedOrPostedOn) ∧ (c.mode ≠ .renunciation → d = c.service.receivedOn)

/-- An adult abroad with another citizenship; the ruling is posted on day 10 and received on day 15. -/
def witness : Case where
  mode := .renunciation
  age := 40
  livesAbroad := true
  foreignCitizenship := true
  childConditions := false
  established := true
  residenceUnknown := false
  service := .posted 10 15

theorem witness_renounced : Renounced witness := ⟨rfl, rfl, rfl, Or.inl (by decide), rfl⟩

/-- An adult citizen of the Federation lives abroad, has another citizenship and renounces. The mission posts the ruling on day 10
and the person gets it on day 15. By the FBiH law the citizenship of the Federation ends on day 15, by the BiH law on day 10. Both
articles govern renunciation by a citizen abroad. -/
theorem conflict : GenuineConflict (endsWhenHanded []) endsWhenPosted := by
  refine ⟨witness, ⟨⟨witness_renounced, ?_⟩, ⟨witness_renounced, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp [endsWhenHanded] at he
    subst he
    simp [witness, fbihPublication]
  · intro e he
    simp [endsWhenPosted] at he
    subst he
    simp [witness, statePublication]
  · rintro d ⟨h₁, h₂⟩
    have h₁' : d = 15 := h₁
    have h₂' : d = 10 := h₂
    exact absurd (h₁'.symm.trans h₂') (by decide)

/-- A release: outside the rules on renunciation. -/
def releaseCase : Case := { witness with mode := .release }

/-- In the BiH law the rule on posting is narrower than čl. 24 st. 1 and prevails over it. -/
theorem posting_over_delivery : Settled endsWhenPosted endsWhenDelivered := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, releaseCase, trivial, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h
  exact absurd h.1 (by decide)

/-- Control: if čl. 24 st. 1 of the BiH law governed, the two laws would name the same day. -/
theorem no_collision_if_cl24 (c : Case) : ¬ Collide (endsWhenHanded []) endsWhenDelivered c :=
  fun h => h.2.2 c.service.receivedOn ⟨rfl, rfl⟩

/-- In the FBiH law the rule on renunciation is narrower than čl. 2 st. 3 and prevails over it. -/
theorem handing_over_cl2 : Settled (endsWhenHanded []) endsWithBiH := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, releaseCase, trivial, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h
  exact absurd h.1 (by decide)

/-- Čl. 2 st. 3 read as an exception: a ruling not yet received whose posting has already ended the citizenship of BiH. -/
def cl2Exception : Exception Case where
  source := fbihSrc "čl. 2 st. 3"
  holds c := c.service.handedOrPostedOn ≠ c.service.receivedOn

/-- Control: on that reading the FBiH law itself gives way to the day of the BiH law, and nothing collides. -/
theorem not_genuine_if_cl2_excepts : ¬ GenuineConflict (endsWhenHanded [cl2Exception]) endsWhenPosted := by
  rintro ⟨c, ⟨ha, _, hc⟩, _⟩
  have h : ¬ c.service.handedOrPostedOn ≠ c.service.receivedOn := ha.2 cl2Exception (by simp [endsWhenHanded])
  have h' : c.service.handedOrPostedOn = c.service.receivedOn := Decidable.not_not.mp h
  exact hc c.service.receivedOn ⟨rfl, h'.symm⟩

end BihLaw.Findings.Bih2324CrossCheck
