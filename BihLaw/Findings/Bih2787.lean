import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2787: an air weapon of 4,5 mm with 10,5 J or more and a projectile slower than 200 m/s, Zeničko-dobojski kanton: category D, free of approval and report (čl. 6b st. 1 tač. d) vs category C, not to be held without a certificate of report (čl. 6a, čl. 6b st. 4)

Formalized in MH-1988. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst,
1/14, 13/18 (the amendments are applied in `corpus/`; both classes of air weapons were written by 13/18 čl. 2 and 3).

**The text.**
* čl. 6a, category C item 5: 'vazdušno oružje čija je kinetička energija 10,5J ili veća ili je brzina projektila 200m/s ili veća i kalibra većeg od
  4,5mm'. Category D item 1, and in the same words čl. 6b st. 1 tač. d item 2: 'vazdušno oružje čija je kinetička energija manja od 10,5J ili je brzina
  projektila manja od 200m/s i kalibra 4.5 mm i manjeg'.
* čl. 6b st. 1 tač. d: 'Dozvoljeno oružje za koje nije potrebno odobrenje niti prijava nadležnoj policijskoj stanici'.
* čl. 6b st. 4: 'Zabranjeno je držanje ili nošenje oružja kategorije C, električnih paralizatora i sprejeva za omamljivanje iz kategorije D bez
  odgovarajuće potvrde o prijavi oružja.'
* čl. 6b st. 5: categories C and D only for persons older than 18. čl. 16 st. 1, 2: who acquires a category C weapon reports it within eight days.

**Readings (`Grouping`).** How do 'ili' and 'i' group?
* `withSpeed`. Taken: 'energy, or (speed and calibre)'. Every air weapon is then in some class, as čl. 6a ('razvrstava u četiri kategorije') supposes, but
  some are in both.
* `forBoth`: '(energy or speed) and calibre'. The calibre then divides the classes and nothing collides (`no_collision_if_calibre_for_both`). But a strong
  rifle of 4,5 mm and a weak one of 5,5 mm are in neither (`in_no_class`). For it: čl. 6 st. 1 tač. oo speaks of the calibre as a limit of its own.
* Mixed readings collide too (`conflict_if_only_D_divided_by_calibre`). No words of the law decide between the groupings.

**Modelling choices.** The holder is an adult and keeps the weapon at home, so čl. 6b st. 5 and čl. 27 are met: limits of the situation type, the same for
both norms. The eight days of čl. 16 st. 2 are an exception of the ban.
-/

namespace BihLaw.Findings.Bih2787

/-- An air weapon. Energy in tenths of a joule, speed in m/s, calibre in tenths of a millimetre. -/
structure AirWeapon where
  energy : Nat
  speed : Nat
  calibre : Nat
  deriving DecidableEq, Repr

inductive Weapon where
  | air (w : AirWeapon)
  /-- Another weapon of category C (items 1 to 4, 6). -/
  | otherC
  | stunGunOrSpray
  /-- The other weapons of čl. 6b st. 1 tač. d: items 1 and 3. -/
  | bladeOrLightBow
  deriving DecidableEq, Repr

/-- How 'energy ili speed i calibre' is grouped. -/
inductive Grouping where
  | withSpeed
  | forBoth
  deriving DecidableEq, Repr

/-- Category C item 5. -/
def AirC : Grouping → AirWeapon → Prop
  | .withSpeed, w => 105 ≤ w.energy ∨ (200 ≤ w.speed ∧ 45 < w.calibre)
  | .forBoth, w => (105 ≤ w.energy ∨ 200 ≤ w.speed) ∧ 45 < w.calibre

/-- Category D item 1, čl. 6b st. 1 tač. d item 2. -/
def AirD : Grouping → AirWeapon → Prop
  | .withSpeed, w => w.energy < 105 ∨ (w.speed < 200 ∧ w.calibre ≤ 45)
  | .forBoth, w => (w.energy < 105 ∨ w.speed < 200) ∧ w.calibre ≤ 45

/-- An adult and a weapon acquired some days ago. -/
structure Case where
  weapon : Weapon
  daysSinceAcquired : Nat
  /-- The holder has a certificate of report (čl. 16 st. 5) for it. -/
  certificate : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | keep
  | giveUp
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article }

/-- čl. 6b st. 1 tač. d (quoted above): a permitted weapon, for which neither approval nor report is needed. Allowed: to keep it, with or without a
certificate. -/
def free (g : Grouping) : Norm Case Conduct :=
  { source := src "čl. 6b st. 1 tač. d"
    scope := fun s => (∃ w, s.weapon = .air w ∧ AirD g w) ∨ s.weapon = .bladeOrLightBow
    deontic := .permission fun _ c => c = .keep }

/-- čl. 16 st. 1 and 2: the weapon may be acquired and held without approval, and is reported within eight days. -/
def timeToReport : Exception Case :=
  { source := src "čl. 16 st. 1, 2"
    holds := fun s => s.daysSinceAcquired ≤ 8 }

/-- čl. 6b st. 4 (quoted above), with čl. 6a category C. Compliant: whoever keeps the weapon has the certificate. -/
def ban (g : Grouping) : Norm Case Conduct :=
  { source := src "čl. 6b st. 4, čl. 6a"
    scope := fun s => (∃ w, s.weapon = .air w ∧ AirC g w) ∨ s.weapon = .otherC ∨ s.weapon = .stunGunOrSpray
    exceptions := [timeToReport]
    deontic := .duty fun s c => c = .keep → s.certificate = true }

/-- A 4,5 mm air rifle that shoots a pellet of 0,85 g at 190 m/s: 15,3 J. -/
def heavyPellet : AirWeapon := { energy := 153, speed := 190, calibre := 45 }

def witness : Case := { weapon := .air heavyPellet, daysSinceAcquired := 365, certificate := false }
def blade : Case := { witness with weapon := .bladeOrLightBow }
def gasPistol : Case := { witness with weapon := .otherC }

theorem blade_not_banned (g : Grouping) : ¬ (ban g).scope blade := by
  intro h
  rcases h with ⟨_, h, _⟩ | h | h <;> cases h

theorem gasPistol_not_free (g : Grouping) : ¬ (free g).scope gasPistol := by
  intro h
  rcases h with ⟨_, h, _⟩ | h <;> cases h

/-- Whenever the weapon of an air gun owner without a certificate is in both classes, on whatever grouping of each, the conflict is genuine. -/
theorem genuine_of_overlap {gD gC : Grouping} {w : AirWeapon} (hD : AirD gD w) (hC : AirC gC w) : GenuineConflict (free gD) (ban gC) := by
  refine ⟨{ witness with weapon := .air w }, ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨w, rfl, hD⟩), ⟨Or.inl ⟨w, rfl, hC⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    have : e = timeToReport := by simpa [ban] using he
    subst this
    show ¬ (365 ≤ 8)
    decide
  · exact ⟨.keep, rfl, fun h => Bool.noConfusion (h rfl)⟩
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := blade) (Or.inr rfl) (blade_not_banned gC))
      (not_moreSpecific_of (t := gasPistol) (Or.inr (Or.inl rfl)) (gasPistol_not_free gD))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: an adult has kept for a year, unreported, a 4,5 mm air rifle that shoots a heavy pellet at 190 m/s with 15,3 J. Its energy is not
under 10,5 J, so it is category C and may not be held without a certificate. Its projectile is slower than 200 m/s and its calibre is 4,5 mm, so it is
category D, for which no report is needed. Each rule also covers other weapons, both stand in one act and no clause orders them. -/
theorem conflict : GenuineConflict (free .withSpeed) (ban .withSpeed) :=
  genuine_of_overlap (w := heavyPellet) (Or.inr (by decide)) (Or.inl (by decide))

/-! ## Controls -/

/-- The main objection: if the calibre belongs to both measures in both classes, no weapon is in both and nothing collides. -/
theorem no_collision_if_calibre_for_both (s : Case) : ¬ Collide (free .forBoth) (ban .forBoth) s := by
  intro ⟨⟨hD, _⟩, ⟨hC, _⟩, _⟩
  rcases hD with ⟨w, hw, hd⟩ | hb
  · rcases hC with ⟨w', hw', hc⟩ | h | h
    · rw [hw] at hw'
      cases hw'
      exact absurd hc.2 (Nat.not_lt.mpr hd.2)
    · rw [hw] at h; cases h
    · rw [hw] at h; cases h
  · rcases hC with ⟨_, h, _⟩ | h | h <;> (rw [hb] at h; cases h)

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

end BihLaw.Findings.Bih2787
