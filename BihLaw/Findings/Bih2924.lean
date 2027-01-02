import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2924: an air weapon of 4,5 mm with 10,5 J or more and a projectile slower than 200 m/s, Bosansko-podrinjski kanton: category C, not to be held without a document (čl. 6, 7 st. 4) vs category D, held without approval or report (čl. 6, 32 st. 1)

Formalized in MH-2047. Закон о набављању, држању и ношењу оружја и муниције, Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23
(the amendments are applied in `corpus/`). The same wording and question as BIH-2787 (Zeničko-dobojski kanton), decided alike.

**The text.**
* čl. 6 tač. c item 6: 'ваздушно оружје чија је кинетичка енергија 10,5 Ј или већа или је брзина пројектила 200 м/с или већа и калибра већег од 4,5 мм'.
  Tač. d item 4: 'ваздушно оружје чија је кинетичка енергија мања од 10,5 Ј или је брзина пројектила мања од 200 м/с и калибра 4,5 мм и мањег'.
* čl. 7 st. 4: 'Забрањено је држање или ношење оружја категорије Ц без одговорајуће исправе о оружју.' The document is the 'потврда о пријави' (čl. 8 st. 1 tač. e,
  čl. 30 st. 3).
* čl. 30 st. 1, 2: a weapon of category C may be acquired without approval and is reported within eight days of its acquisition.
* čl. 32 st. 1: 'Физичко лице старије од 18 година, правно лице и подузетник, могу набављати и држати без одобрења и пријаве надлежној полицијској управи оружје из
  категорије Д.' Čl. 7 st. 1 tač. d says the same of the category.

**Readings (`Grouping`).** How do 'или' and 'и' group?
* `withSpeed`. Taken: 'energy, or (speed and calibre)'. Every air weapon is then in some class (`in_some_class`), as čl. 6 ('разврстава у четири категорије')
  supposes, but some are in both.
* `forBoth`: '(energy or speed) and calibre'. The calibre divides the classes and nothing collides (`no_collision_if_calibre_for_both`), but a strong rifle of 4,5 mm
  and a weak one of 5,5 mm are in neither (`in_no_class`). For it: čl. 5 tač. a item 9 treats the calibre of air weapons as a limit of its own ('могу имати већи калибар
  од наведеног').
* Mixed readings collide too (`conflict_if_only_D_divided_by_calibre`). No words of the law decide between the groupings.

**Modelling choice.** The holder is a person over 18 (or a legal person or entrepreneur), who only keeps the weapon: a limit of the situation type, the same for both norms.
-/

namespace BihLaw.Findings.Bih2924

/-- An air weapon. Energy in tenths of a joule, speed in m/s, calibre in tenths of a millimetre. -/
structure AirWeapon where
  energy : Nat
  speed : Nat
  calibre : Nat
  deriving DecidableEq, Repr

inductive Weapon where
  | air (w : AirWeapon)
  /-- Another weapon of category C (items 1 to 5, 7). -/
  | otherC
  /-- Another weapon of category D (items 1, 2, 3, 5). -/
  | otherD
  deriving DecidableEq, Repr

/-- How 'energy или speed и calibre' is grouped. -/
inductive Grouping where
  | withSpeed
  | forBoth
  deriving DecidableEq, Repr

/-- Category C item 6. -/
def AirC : Grouping → AirWeapon → Prop
  | .withSpeed, w => 105 ≤ w.energy ∨ (200 ≤ w.speed ∧ 45 < w.calibre)
  | .forBoth, w => (105 ≤ w.energy ∨ 200 ≤ w.speed) ∧ 45 < w.calibre

/-- Category D item 4. -/
def AirD : Grouping → AirWeapon → Prop
  | .withSpeed, w => w.energy < 105 ∨ (w.speed < 200 ∧ w.calibre ≤ 45)
  | .forBoth, w => (w.energy < 105 ∨ w.speed < 200) ∧ w.calibre ≤ 45

/-- An adult and a weapon acquired some days ago. -/
structure Case where
  weapon : Weapon
  daysSinceAcquired : Nat
  /-- The holder has the certificate of report (čl. 30 st. 3) for it. -/
  certificate : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | keep
  | giveUp
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article }

/-- čl. 32 st. 1 with čl. 6 tač. d (quoted above). Allowed: to hold a weapon of category D without approval and report. -/
def free (g : Grouping) : Norm Case Conduct :=
  { source := src "čl. 32 st. 1, čl. 6 tač. d"
    scope := fun s => (∃ w, s.weapon = .air w ∧ AirD g w) ∨ s.weapon = .otherD
    deontic := .permission fun _ c => c = .keep }

/-- čl. 30 st. 1 and 2: the weapon may be acquired and held without approval, and is reported within eight days. -/
def timeToReport : Exception Case :=
  { source := src "čl. 30 st. 1, 2"
    holds := fun s => s.daysSinceAcquired ≤ 8 }

/-- čl. 7 st. 4 with čl. 6 tač. c (quoted above). Compliant: whoever keeps the weapon has the certificate. -/
def ban (g : Grouping) : Norm Case Conduct :=
  { source := src "čl. 7 st. 4, čl. 6 tač. c"
    scope := fun s => (∃ w, s.weapon = .air w ∧ AirC g w) ∨ s.weapon = .otherC
    exceptions := [timeToReport]
    deontic := .duty fun s c => c = .keep → s.certificate = true }

/-- A 4,5 mm air rifle that shoots a pellet of 0,85 g at 190 m/s: 15,3 J. -/
def heavyPellet : AirWeapon := { energy := 153, speed := 190, calibre := 45 }

def witness : Case := { weapon := .air heavyPellet, daysSinceAcquired := 365, certificate := false }
def spray : Case := { witness with weapon := .otherD }
def gasPistol : Case := { witness with weapon := .otherC }

theorem spray_not_banned (g : Grouping) : ¬ (ban g).scope spray := by
  intro h
  rcases h with ⟨_, h, _⟩ | h <;> cases h

theorem gasPistol_not_free (g : Grouping) : ¬ (free g).scope gasPistol := by
  intro h
  rcases h with ⟨_, h, _⟩ | h <;> cases h

/-- Whenever an air weapon held for a year without a certificate is in both classes, on whatever grouping of each, the conflict is genuine. -/
theorem genuine_of_overlap {gD gC : Grouping} {w : AirWeapon} (hD : AirD gD w) (hC : AirC gC w) : GenuineConflict (free gD) (ban gC) := by
  refine ⟨{ witness with weapon := .air w }, ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨w, rfl, hD⟩), ⟨Or.inl ⟨w, rfl, hC⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    have : e = timeToReport := by simpa [ban] using he
    subst this
    show ¬ (365 ≤ 8)
    decide
  · exact ⟨.keep, rfl, fun h => Bool.noConfusion (h rfl)⟩
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := spray) (Or.inr rfl) (spray_not_banned gC))
      (not_moreSpecific_of (t := gasPistol) (Or.inr rfl) (gasPistol_not_free gD))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: an adult has kept for a year, unreported, a 4,5 mm air rifle that shoots a heavy pellet at 190 m/s with 15,3 J. Its energy is not under
10,5 J, so it is category C and may not be held without the certificate. Its projectile is slower than 200 m/s and its calibre is 4,5 mm, so it is category D and may be
held without a report. Each rule also covers other weapons, both stand in one act and no clause orders them. -/
theorem conflict : GenuineConflict (free .withSpeed) (ban .withSpeed) :=
  genuine_of_overlap (w := heavyPellet) (Or.inr (by decide)) (Or.inl (by decide))

/-! ## Controls -/

/-- The main objection: if the calibre belongs to both measures in both classes, no weapon is in both and nothing collides. -/
theorem no_collision_if_calibre_for_both (s : Case) : ¬ Collide (free .forBoth) (ban .forBoth) s := by
  intro ⟨⟨hD, _⟩, ⟨hC, _⟩, _⟩
  rcases hD with ⟨w, hw, hd⟩ | hb
  · rcases hC with ⟨w', hw', hc⟩ | h
    · rw [hw] at hw'
      cases hw'
      exact absurd hc.2 (Nat.not_lt.mpr hd.2)
    · rw [hw] at h; cases h
  · rcases hC with ⟨_, h, _⟩ | h <;> (rw [hb] at h; cases h)

/-- On that reading a strong 4,5 mm rifle (20 J, 250 m/s) and a weak 5,5 mm one (8 J, 130 m/s) are in neither class. -/
theorem in_no_class :
    (¬ AirC .forBoth ⟨200, 250, 45⟩ ∧ ¬ AirD .forBoth ⟨200, 250, 45⟩) ∧
      (¬ AirC .forBoth ⟨80, 130, 55⟩ ∧ ¬ AirD .forBoth ⟨80, 130, 55⟩) := by
  simp [AirC, AirD]

/-- On the reading taken every air weapon is in a class. -/
theorem in_some_class (w : AirWeapon) : AirC .withSpeed w ∨ AirD .withSpeed w := by
  simp only [AirC, AirD]
  omega

/-- The same rifle collides also if only category D is divided by the calibre. -/
theorem conflict_if_only_D_divided_by_calibre : GenuineConflict (free .forBoth) (ban .withSpeed) :=
  genuine_of_overlap (w := heavyPellet) ⟨Or.inr (by decide), by decide⟩ (Or.inl (by decide))

end BihLaw.Findings.Bih2924
