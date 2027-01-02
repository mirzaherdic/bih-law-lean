import BihLaw.Patterns.Numeric

/-!
# BIH-2972, blind cross-check (MH-3659)

Written from the claim, the corpus text and the method's rules on two fine ranges, before the first formalization or the finding's explanation was opened.

Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna (Službene novine Srednjobosanskog kantona 3/10):

* čl. 8 tač. ć: 'tko ugrožava sigurnost ili izaziva osjećaj ugroženosti druge osobe prijetnjom da će napasti na njezin život ili tijelo'. Čl. 9 tač. b: 200 to 1.000 KM.
* čl. 8 tač. nj: 'tko neovlašteno uporabi oružje kojim može ugroziti sigurnost ljudi ili imovine ili izazove osjećaj uznemirenosti ili negodovanja građana'.
  Čl. 9 tač. c: 300 to 1.500 KM.
* čl. 4 tač. c: '„Neovlaštena uporaba oružja“ je ispaljivanje hitaca iz oružja, prijetnja oružjem, rukovanje oružjem ili pokazivanje oružja na javnom mjestu'.
* čl. 2: offences against public order are acts 'na javnome mjestu'; čl. 3 says what that is, with places in view of one (st. 2). Tač. ć does not repeat the
  words; the public place is encoded for both items.

**One misdemeanour or two.** FBiH Zakon o prekršajima (63/14, 19/25) čl. 24 has a fine fixed for each of several misdemeanours. Here one act of one person, the threat
made with the weapon, is described by two items of one article that protect the same public order, so it is read as one misdemeanour with one fine. An inference;
`no_collision_if_two` is the other reading. Čl. 19 lets a fine fall below the range in mitigating circumstances.

**The criminal code.** FBiH Krivični zakon čl. 183 punishes who endangers a person's safety 'ozbiljnom prijetnjom da će napasti na život ili tijelo', and čl. 323 the danger
to life by firing. By čl. 2 st. 1 of the misdemeanour law a misdemeanour concerns values 'koje nisu zaštićene krivičnim zakonima'. An act that is such a crime is written as an
exception of both items, against the finding. Both items keep other cases: a threat that is not serious but makes the other person feel endangered.

**Priority.** One act, so no *posterior*, and no clause. The conditions cross: a threat needs no weapon, and shots in the air threaten nobody.
-/

namespace BihLaw.Findings.Bih2972CrossCheck

open BihLaw BihLaw.Patterns

/-- One natural person's act, judged in one misdemeanour procedure. -/
structure Case where
  /-- on a public place, or deemed so (čl. 2, 3) -/
  publicPlace : Bool
  /-- 'prijetnja da će napasti na život ili tijelo' of another person -/
  threatToPerson : Bool
  /-- that person's safety is endangered, or they feel endangered -/
  personEndangered : Bool
  /-- 'ispaljivanje hitaca iz oružja' -/
  fires : Bool
  /-- 'prijetnja oružjem', whatever is threatened (a person or property) -/
  threatWithWeapon : Bool
  /-- 'rukovanje oružjem' -/
  handles : Bool
  /-- 'pokazivanje oružja' -/
  shows : Bool
  /-- 'neovlašteno' -/
  unauthorised : Bool
  /-- 'kojim može ugroziti sigurnost ljudi ili imovine' -/
  canEndanger : Bool
  /-- 'izazove osjećaj uznemirenosti ili negodovanja građana' -/
  citizensUpset : Bool
  /-- the act is a crime (Krivični zakon čl. 183, 323) -/
  crime : Bool
  /-- the circumstances of čl. 19 of the misdemeanour law -/
  mitigating : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna"
    gazette := "Službene novine Srednjobosanskog kantona 3/10", article }

/-- FBiH Zakon o prekršajima čl. 2 st. 1: 'Prekršaj predstavlja kršenje propisa, javnog poretka ili drugih društvenih vrijednosti koje nisu zaštićene krivičnim zakonima'. -/
def isCrime : Exception Case :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 2 st. 1" }
    holds := fun s => s.crime = true }

/-- The least fine: that of the range, or 30 KM (čl. 22 st. 4 of the misdemeanour law) when its čl. 19 applies. -/
def lowest (s : Case) (n : Nat) : Qty .fening := if s.mitigating then km 30 else km n

/-- The fines a range lets the court impose. -/
def inRange (lo hi : Nat) (s : Case) (f : Qty .fening) : Prop := lowest s lo ≤ f ∧ f ≤ km hi

/-- Čl. 8 tač. ć, čl. 9 tač. b: a threat to attack another's life or body that endangers their safety or makes them feel endangered. The fine must lie within 200 to 1.000 KM. -/
def threatFine : Norm Case (Qty .fening) where
  source := src "čl. 8 tač. ć, čl. 9 tač. b"
  scope s := s.publicPlace = true ∧ s.threatToPerson = true ∧ s.personEndangered = true
  exceptions := [isCrime]
  deontic := .duty (inRange 200 1000)

/-- The four acts of čl. 4 tač. c. -/
def UsesWeapon (s : Case) : Prop := s.fires = true ∨ s.threatWithWeapon = true ∨ s.handles = true ∨ s.shows = true

/-- Čl. 8 tač. nj with čl. 4 tač. c, čl. 9 tač. c: unauthorised use of a weapon in a public place, with a weapon that can endanger people or property, or upsetting citizens. The
court may impose any fine of 300 to 1.500 KM. -/
def weaponFine : Norm Case (Qty .fening) where
  source := src "čl. 8 tač. nj, čl. 4 tač. c, čl. 9 tač. c"
  scope s := s.publicPlace = true ∧ s.unauthorised = true ∧ UsesWeapon s ∧ (s.canEndanger = true ∨ s.citizensUpset = true)
  exceptions := [isCrime]
  deontic := .permission (inRange 300 1500)

/-- In a quarrel in the street someone draws a pistol and says they will shoot the other, who feels endangered. The threat was found not serious enough for a crime. -/
def witness : Case where
  publicPlace := true
  threatToPerson := true
  personEndangered := true
  fires := false
  threatWithWeapon := true
  handles := true
  shows := true
  unauthorised := true
  canEndanger := true
  citizensUpset := true
  crime := false
  mitigating := false

/-- The same threat by words alone. -/
def unarmed : Case := { witness with threatWithWeapon := false, handles := false, shows := false }

/-- Shots in the air, no one threatened. -/
def shotsInAir : Case :=
  { witness with threatToPerson := false, personEndangered := false, threatWithWeapon := false, fires := true }

/-- Someone threatens with the pistol to shoot up a parked car. -/
def threatToProperty : Case := { witness with threatToPerson := false, personEndangered := false }

theorem threat_applies : threatFine.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [threatFine, List.mem_singleton] at he
  subst he
  simp [isCrime, witness]

theorem weapon_applies : weaponFine.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inr (Or.inl rfl), Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [weaponFine, List.mem_singleton] at he
  subst he
  simp [isCrime, witness]

theorem clash {s : Case} (hm : s.mitigating = false) : Deontic.Clash threatFine.deontic weaponFine.deontic s := by
  refine ⟨km 1500, ⟨?_, Nat.le_refl _⟩, fun h => absurd h.2 (by decide)⟩
  simp only [lowest, hm]
  decide

/-- The witness threatens the other's life in the street (tač. ć: at most 1.000 KM) and does it with a pistol, which čl. 4 tač. c calls unauthorised use of a weapon (tač. nj: up to
1.500 KM). A fine of 1.500 KM is allowed by one range and forbidden by the other. Neither item is narrower (`unarmed`, `shotsInAir`) and no clause orders them. -/
theorem conflict : GenuineConflict threatFine weaponFine := by
  refine ⟨witness, ⟨threat_applies, weapon_applies, clash rfl⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := unarmed) ⟨rfl, rfl, rfl⟩ (by simp [weaponFine, UsesWeapon, unarmed, witness])
  · exact not_moreSpecific_of (t := shotsInAir) ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩ (by simp [threatFine, shotsInAir])

/-- The lower ends collide too: 200 KM is allowed for the threat and too little for the weapon. -/
theorem lower_ends : inRange 200 1000 witness (km 200) ∧ ¬ inRange 300 1500 witness (km 200) := by
  unfold inRange; decide

/-! ## Controls: the other readings -/

/-- Only 'prijetnja oružjem' out of the definition, the four acts compared one by one. -/
def weaponThreatLimb : Norm Case (Qty .fening) :=
  { weaponFine with scope := fun s => weaponFine.scope s ∧ s.threatWithWeapon = true }

/-- The conflict stands on that limb alone: a weapon can also threaten property. -/
theorem conflict_threat_limb : GenuineConflict threatFine weaponThreatLimb := by
  refine ⟨witness, ⟨threat_applies, ⟨⟨weapon_applies.1, rfl⟩, weapon_applies.2⟩, clash rfl⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := unarmed) ⟨rfl, rfl, rfl⟩ (by simp [weaponThreatLimb, unarmed])
  · exact not_moreSpecific_of (t := threatToProperty) ⟨⟨rfl, rfl, Or.inr (Or.inl rfl), Or.inl rfl⟩, rfl⟩
      (by simp [threatFine, threatToProperty])

/-- The item on weapons cut down to threats against a person. -/
def armedThreatToPerson : Norm Case (Qty .fening) :=
  { weaponFine with scope := fun s => weaponFine.scope s ∧ threatFine.scope s }

/-- On that division it is the narrower rule and its heavier range prevails. Not taken: the definition says 'prijetnja oružjem', without whom or what it is aimed at. -/
theorem settled_if_cut_down : Settled armedThreatToPerson threatFine := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, unarmed, ⟨rfl, rfl, rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  simp [armedThreatToPerson, weaponFine, UsesWeapon, unarmed, witness]

/-- If the armed threat were two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Qty .fening, inRange 200 1000 witness f ∧ inRange 300 1500 witness g :=
  ⟨km 1000, km 1500, by unfold inRange; decide⟩

/-- An armed threat that is a crime is under neither item. -/
theorem no_collision_if_crime {s : Case} (h : s.crime = true) : ¬ Collide threatFine weaponFine s :=
  not_collide_of_defeated_left ⟨isCrime, List.mem_singleton.2 rfl, h⟩

/-- Čl. 19 opens only the lower ends: the upper ends collide with mitigating circumstances too. -/
theorem upper_ends_if_mitigating (s : Case) : inRange 300 1500 s (km 1500) ∧ ¬ inRange 200 1000 s (km 1500) := by
  refine ⟨⟨?_, Nat.le_refl _⟩, fun h => absurd h.2 (by decide)⟩
  simp only [lowest]
  split <;> decide

end BihLaw.Findings.Bih2972CrossCheck
