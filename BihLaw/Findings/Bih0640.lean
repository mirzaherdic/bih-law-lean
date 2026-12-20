import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0640: charge per kg of a raw-hide, fur and wool establishment with a monthly intake of exactly 10 tonnes: 0,005 KM 'do 10 t' vs 0,003 KM 'od 10 do 50 t' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede i kontrolu, čl. 16 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu
na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; no official
consolidated text: the 51/11 text with the amending rulebooks applied, as `corpus/` holds it; čl. 4 and 16 are as
51/11 printed them, none of the amending rulebooks touches them). A rulebook of the Federal Minister of
Agriculture, Water Management and Forestry, in force on the day after publication (čl. 34). Formalized in MH-720.

Čl. 16: 'Za veterinarsko-zdravstveni pregled i kontrolu objekata za sakupljanje, konzerviranje, skladištenje i promet
sirovom kožom, krznom, vunom i dlakom životinja plaća se naknada u visini: 1. objekti za sakupljanje,konzerviranje,
skladištenje i promet sirovih koža, krzna i vune mjesečnog ulaska do 10 t po kg primljene sirovine 0,005 KM
2. … mjesečnog ulaska od 10 do 50 t po kg primljene sirovine 0,003 KM 3. … mjesečnog ulaska od 50 - 100 t po kg
primljene sirovine 0,002 KM 4. … mjesečnog ulaska od 100 t po kg primljene sirovine 0,0015 KM'.

Čl. 4 st. 1: 'Za veterinarsko-zdravstvene preglede utvrđene ovim pravilnikom, koji se obavljaju izvan radnog vremena
plaća se naknada povećana za 30%.'

Modelling choices.
* Situation: one month of one establishment: whether it is an establishment for collecting, preserving, storing and
  trading raw hides, fur and wool (the words every point repeats; the lead-in adds 'dlakom životinja'), its intake
  of raw material in the month in kilograms ('mjesečnog ulaska … t'), and whether the examinations were carried out
  outside working hours (čl. 4 st. 1). Kilograms, so the bands' ends are whole numbers (10 t = 10 000 kg).
* Conduct: the rate charged per kg of raw material received ('po kg primljene sirovine'), in ten-thousandths of a
  KM (0,005 KM is 50, 0,003 KM is 30; 0,0015 KM, the smallest figure of the list, is 15), a whole number for every
  figure of the list; `Qty .fening` cannot hold half a fening. The charge for the month is that rate times the
  kilograms received, so two rates for one month are two charges (at 10 000 kg, 50,00 KM against 30,00 KM). The
  owner or user of the establishment pays it (čl. 29 st. 1); the veterinary inspector or the authorised
  veterinarian computes it (čl. 21 st. 1, čl. 2). Outside working hours the charge is increased by 30 % (čl. 4
  st. 1), for both points alike; written as `rate · 10 = base · 13` so no rounding enters (65 against 39).
* Not modelled, because they do not change the rate the points fix: the transport costs of čl. 4 st. 2 (a separate
  item, 'pored naknada'); the 90 % reduction of čl. 21 st. 2, which names čl. 5-11 and 13, not čl. 16; where the
  money goes (čl. 20, 22).
* Endpoints (the reading the finding rests on): 'do 10 t' includes 10 t, and 'od 10 do 50 t' includes both 10 t and
  50 t (the ordinary meaning of 'do' and 'od'). Read 'do 10 t' as stopping below 10 t where the next point begins
  'od 10' (a continuous ladder, likely the intent), the overlap disappears (`no_conflict_on_exclusive_reading`). The
  text does not say so: the list writes no 'manje od', 'iznad' or 'preko' to separate its bands, and its points 3
  and 4 ('od 50 - 100 t', 'od 100 t') share 100 t the same way. The ends at 50 and 100 t are not part of this
  finding.
* Priority: one act and one article, so *lex posterior* does not order the points; no clause of the rulebook says
  which prevails; neither band contains the other (5 t is in tač. 1 only, 20 t in tač. 2 only).
-/

namespace BihLaw.Findings.Bih0640

open BihLaw.Patterns

/-- One month of one establishment, for the charge of čl. 16. -/
structure Month where
  /-- 'objekti za sakupljanje, konzerviranje, skladištenje i promet sirovih koža, krzna i vune' -/
  hideEstablishment : Bool
  /-- 'mjesečni ulazak' of raw material, in kilograms -/
  intakeKg : Nat
  /-- the examinations were carried out outside working hours (čl. 4 st. 1) -/
  outsideHours : Bool
  deriving Repr

/-- Conduct: the rate charged per kg of raw material received, in ten-thousandths of a KM. -/
abbrev Rate := Nat

/-- The rate due: the point's rate, increased by 30 % outside working hours (čl. 4 st. 1). -/
def Due (outside : Bool) (base r : Nat) : Prop :=
  if outside = true then r * 10 = base * 13 else r = base

theorem due_ne {o : Bool} {b₁ b₂ r : Nat} (hne : b₁ ≠ b₂) : ¬ (Due o b₁ r ∧ Due o b₂ r) := by
  cases o <;> simp [Due] <;> omega

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- Čl. 16 tač. 1: "1. objekti za sakupljanje,konzerviranje, skladištenje i promet sirovih koža, krzna i vune
mjesečnog ulaska do 10 t po kg primljene sirovine 0,005 KM"

Conditions encoded: a raw-hide, fur and wool establishment, a monthly intake of at most 10 000 kg ('do 10 t',
inclusive). Compliant: 0,005 KM per kg received (increased by 30 % outside working hours, čl. 4 st. 1). -/
def point1 : Norm Month Rate :=
  { source := src "čl. 16 tač. 1"
    scope := fun m => m.hideEstablishment = true ∧ m.intakeKg ≤ 10000
    deontic := .duty fun m r => Due m.outsideHours 50 r }

/-- Čl. 16 tač. 2: "2. objekti za sakupljanje,konzerviranje, skladištenje i promet sirovih koža, krzna i vune
mjesečnog ulaska od 10 do 50 t po kg primljene sirovine 0,003 KM"

Conditions encoded: a raw-hide, fur and wool establishment, a monthly intake from 10 000 to 50 000 kg, both
included ('od … do'). Compliant: 0,003 KM per kg received (increased by 30 % outside working hours). -/
def point2 : Norm Month Rate :=
  { source := src "čl. 16 tač. 2"
    scope := fun m => m.hideEstablishment = true ∧ 10000 ≤ m.intakeKg ∧ m.intakeKg ≤ 50000
    deontic := .duty fun m r => Due m.outsideHours 30 r }

/-- Witness: a month in which a raw-hide, fur and wool establishment receives exactly 10 tonnes of raw material,
examined in working hours. -/
def witness : Month := { hideEstablishment := true, intakeKg := 10000, outsideHours := false }

/-- Wherever both points govern, they collide: no rate is both 0,005 and 0,003 KM per kg, with or without the
surcharge. -/
theorem collide_of {m : Month} (h1 : point1.scope m) (h2 : point2.scope m) : Collide point1 point2 m :=
  ⟨Norm.applies_of_no_exceptions rfl h1, Norm.applies_of_no_exceptions rfl h2,
    fun _ h => due_ne (by decide) h⟩

theorem collide : Collide point1 point2 witness :=
  collide_of ⟨rfl, by decide⟩ ⟨rfl, by decide⟩

/-- The witness in words: in a month an establishment collecting, preserving, storing and trading raw hides, fur and
wool receives exactly 10 tonnes of raw material, examined in working hours. Its monthly intake is 'do 10 t', so
tač. 1 charges 0,005 KM per kg (50,00 KM for the month); it is 'od 10 do 50 t', so tač. 2 charges 0,003 KM per kg
(30,00 KM). One month's intake carries one charge, and no rate is both. One article, neither band narrower than the
other (5 t falls under tač. 1 only, 20 t under tač. 2 only), no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with intakeKg := 5000 }) (t₂ := { witness with intakeKg := 20000 })
    ⟨rfl, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The overlap is that one intake: below 10 t only tač. 1 governs, above it only tač. 2. -/
theorem overlap_only_at_10t (m : Month) (h1 : point1.scope m) (h2 : point2.scope m) : m.intakeKg = 10000 := by
  have a := h1.2
  have b := h2.2.1
  omega

/-- Control: on the exclusive reading of 'do 10 t' (below 10 000 kg) the two points never meet. -/
def point1Exclusive : Norm Month Rate :=
  { point1 with scope := fun m => m.hideEstablishment = true ∧ m.intakeKg < 10000 }

theorem no_conflict_on_exclusive_reading : ¬ GenuineConflict point1Exclusive point2 :=
  not_genuine_of_no_collide fun _ ⟨h1, h2, _⟩ => by
    have a := h1.1.2
    have b := h2.1.2.1
    omega

end BihLaw.Findings.Bih0640
