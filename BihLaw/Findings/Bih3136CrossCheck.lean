import BihLaw.Defeasible

/-!
# BIH-3136, second formalization (MH-2393): the day citizenship ends when the person's address is unknown (RS / BiH)

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Zakon o državljanstvu RS (59/14) čl. 1, 2, 18–27, 31–34, 46; Zakon o državljanstvu BiH (22/16) čl. 1, 2, 17–24, 26, 27, 31, 32.

**How the two meet.** One ruling ends both citizenships. Release ('otpust') from the citizenship of BiH is decided by the entity's
authority (state čl. 21, 22, 31 st. 2), whose ruling so is the 'rješenje o prestanku' of both laws. And neither citizenship outlives the
other: 'Lice koje izgubi državljanstvo BiH istovremeno gubi i državljanstvo entiteta' (state čl. 27; RS čl. 2). So there is one
last day, and the two laws fix it by publication in two different gazettes.

**Reading.** The publications are facts, and what is judged is the day entered as the end of citizenship. Nothing obliges
anyone to publish in both gazettes on one day; if it happens, both laws name the same day (`no_collision_if_same_day`). In every
other case they collide (`collide_of_days_differ`).
-/

namespace BihLaw.Findings.Bih3136CrossCheck

/-- How the citizenship ends (state čl. 18). -/
inductive Way where
  | release
  | renunciation
  | withdrawal
  | agreement
  deriving DecidableEq

/-- A ruling ending the citizenship of RS, and with it that of BiH. -/
structure Situation where
  way : Way
  /-- the person's residence is known and can be confirmed -/
  addressKnown : Bool
  /-- the person acquires the citizenship of the other entity -/
  acquiresOther : Bool
  /-- the ruling took effect before any publication (state čl. 32 st. 2: two months after it is sent to the Ministry; RS čl. 33 st. 1: 60 days) -/
  inForce : Bool
  /-- day of publication in "Službeni glasnik Republike Srpske", if any -/
  entityGazette : Option Nat
  /-- day of publication in "Službeni glasnik BiH", if any -/
  stateGazette : Option Nat

/-- The days on which the two citizenships are held to end (`none`: not ended). -/
structure Ends where
  entity : Option Nat
  bih : Option Nat

/-! ## Sources -/

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

/-! ## The norms -/

/-- RS čl. 27 st. 2: "Ako prebivalište takvog lica nije poznato ili ne može biti utvrđeno, državljanstvo Republike Srpske prestaje danom objavljivanja rješenja u „Službenom glasniku Republike Srpske“." Conditions: the citizenship ends by a ruling in force, and the residence is not known or
cannot be established. -/
def rs : Norm Situation Ends :=
  { source := rsSource "čl. 27 st. 2"
    enacted := 20140719
    scope := fun s => s.addressKnown = false ∧ s.inForce = true
    deontic := .duty fun s c => c.entity = s.entityGazette }

/-- State čl. 24 st. 2: "Ako mjesto prebivanja tog lica nije poznato, ili ne može biti potvrđeno, državljanstvo BiH prestaje danom
objavljivanja rješenja u \"Službenom glasniku BiH\"." 'Tog lica' is the person of st. 1, whose citizenship ends 'otpustom,
odricanjem ili oduzimanjem'. Čl. 27: who loses the citizenship of BiH 'istovremeno gubi i državljanstvo entiteta'. Conditions: one of
these three ways, a ruling in force, residence unknown, and no citizenship of the other entity acquired (then that of BiH stays). -/
def state : Norm Situation Ends :=
  { source := stateSource "čl. 24 st. 2; čl. 27"
    enacted := 19980101
    scope := fun s => s.way ≠ .agreement ∧ s.addressKnown = false ∧ s.inForce = true ∧ s.acquiresOther = false
    deontic := .duty fun s c => c.bih = s.stateGazette ∧ c.entity = c.bih }

/-! ## The conflict -/

/-- Wherever both norms govern and the days of publication differ (or only one gazette published), they collide. -/
theorem collide_of_days_differ (s : Situation) (hw : s.way ≠ .agreement) (ha : s.addressKnown = false)
    (hf : s.inForce = true) (ho : s.acquiresOther = false) (hd : s.entityGazette ≠ s.stateGazette) :
    Collide rs state s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ha, hf⟩, Norm.applies_of_no_exceptions rfl ⟨hw, ha, hf, ho⟩,
    fun _ ⟨h, h₁, h₂⟩ => hd (h.symm.trans (h₂.trans h₁))⟩

/-- Witness: a person released from citizenship on request, whose residence is no longer known. The ruling is in
"Službeni glasnik BiH" of 5 March 2024 and in "Službeni glasnik Republike Srpske" of 12 March 2024. By the state law both citizenships ended on
the 5th, by the entity law that of the entity lasted until the 12th. -/
theorem conflict : GenuineConflict rs state :=
  ⟨{ way := .release, addressKnown := false, acquiresOther := false, inForce := true
     entityGazette := some 20240312, stateGazette := some 20240305 },
    collide_of_days_differ _ (by decide) rfl rfl rfl (by decide),
    unsettled_of_order_ne (by decide) id id⟩

/-! ## Control -/

theorem no_collision_if_same_day (s : Situation) (hd : s.entityGazette = s.stateGazette) :
    ¬ Collide rs state s :=
  fun h => h.2.2 { entity := s.stateGazette, bih := s.stateGazette } ⟨hd.symm, rfl, rfl⟩

end BihLaw.Findings.Bih3136CrossCheck
