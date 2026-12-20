import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0641: monthly charge of a chilling, freezing and storage establishment that dispatches exactly 10 tonnes: 230,00 KM 'Do 10 t' vs 300,00 KM 'Od 10 do 25 t' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede i kontrolu, čl. 18 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu
na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; no official
consolidated text: the 51/11 text with the amending rulebooks applied, as `corpus/` holds it; čl. 4, 16-19 are as
51/11 printed them, none of the amending rulebooks touches them). A rulebook of the Federal Minister of
Agriculture, Water Management and Forestry, in force on the day after publication (čl. 34). Formalized in MH-720.

Čl. 18: 'Za obavljene veterinarsko-zdravstvene preglede i kontrolu u objektima za hlađenje, zamrzavanje i
uskladištenje proizvoda i sirovina životinjskog porijekla u unutrašnjem prometu, prema ukupnoj količini otpremljenih
pošiljaka, plaća se mjesečna naknada: 1. Do 10 t 230,00 KM 2. Od 10 do 25 t 300,00 KM 3. Od 25 do 50 t 350,00 KM
4. Preko 50 t 400,00 KM'.

Čl. 4 st. 1: 'Za veterinarsko-zdravstvene preglede utvrđene ovim pravilnikom, koji se obavljaju izvan radnog vremena
plaća se naknada povećana za 30%.'

Modelling choices.
* Situation: one month of one establishment: whether it is an establishment for chilling, freezing and storing
  products and raw materials of animal origin ('objekt za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina
  životinjskog porijekla'), whether the examinations concern internal trade ('u unutrašnjem prometu'), the total
  weight of the consignments dispatched in the month in kilograms ('prema ukupnoj količini otpremljenih pošiljaka'),
  and whether the examinations were carried out outside working hours (čl. 4 st. 1; čl. 2 defines 'rad izvan radnog
  vremena'). Kilograms, so the bands' ends are whole numbers (10 t = 10 000 kg).
* Conduct: the monthly charge, in fening (`Qty .fening`, 1 KM = 100 fening). Each point fixes one amount
  ('plaća se mjesečna naknada: … 230,00 KM'): the owner or user of the establishment pays it (čl. 29 st. 1) and the
  veterinary inspector or the authorised veterinarian computes it (čl. 21 st. 1, čl. 2). Outside working hours the
  amount is the point's amount increased by 30 % (čl. 4 st. 1), for both points alike; written as
  `charge · 10 = base · 13` so no rounding enters. The surcharge does not tell the points apart: 299,00 KM against
  390,00 KM still differ.
* Not modelled, because they do not change the amount the points fix: the transport costs of čl. 4 st. 2 (a separate
  item, 'pored naknada'); the 90 % reduction of čl. 21 st. 2, which names čl. 5-11 and 13, not čl. 18; where the
  money goes (čl. 20, 22).
* Endpoints (the reading the finding rests on): 'Do 10 t' includes 10 t, and 'Od 10 do 25 t' includes both 10 t and
  25 t (the ordinary meaning of 'do' and 'od'); 'Preko 50 t' is strictly above 50 t. The same list writes 'Preko'
  where it means strictly above, so 'Do 10 t' is not read as 'below 10 t'. Read 'Do 10 t' as stopping below 10 t
  where the next point begins 'Od 10' (a continuous ladder, likely the intent), the overlap disappears
  (`no_conflict_on_exclusive_reading`). The text does not say so.
* Priority: one act and one article, so *lex posterior* does not order the points; no clause of the rulebook says
  which prevails; neither band contains the other (5 t is in tač. 1 only, 20 t in tač. 2 only).
-/

namespace BihLaw.Findings.Bih0641

open BihLaw.Patterns

/-- One month of one establishment, for the monthly charge of čl. 18. -/
structure Month where
  /-- 'objekt za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla' -/
  coldStore : Bool
  /-- 'u unutrašnjem prometu' -/
  internalTrade : Bool
  /-- 'ukupna količina otpremljenih pošiljaka' in the month, in kilograms -/
  dispatchedKg : Nat
  /-- the examinations were carried out outside working hours (čl. 4 st. 1) -/
  outsideHours : Bool
  deriving Repr

/-- Conduct: the monthly charge, in fening. -/
abbrev Charge := Qty .fening

/-- The amount due: the point's amount, increased by 30 % outside working hours (čl. 4 st. 1). -/
def Due (outside : Bool) (base c : Charge) : Prop :=
  if outside = true then c.val * 10 = base.val * 13 else c.val = base.val

theorem due_ne {o : Bool} {b₁ b₂ c : Charge} (hne : b₁.val ≠ b₂.val) : ¬ (Due o b₁ c ∧ Due o b₂ c) := by
  cases o <;> simp [Due] <;> omega

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 18's lead-in, common to every point. -/
def leadIn (m : Month) : Prop := m.coldStore = true ∧ m.internalTrade = true

/-- Čl. 18 tač. 1: "… u objektima za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina životinjskog
porijekla u unutrašnjem prometu, prema ukupnoj količini otpremljenih pošiljaka, plaća se mjesečna naknada: 1. Do 10 t
230,00 KM"

Conditions encoded: a chilling, freezing and storage establishment, internal trade, at most 10 000 kg dispatched
in the month ('Do 10 t', inclusive). Compliant: 230,00 KM (increased by 30 % outside working hours, čl. 4 st. 1). -/
def point1 : Norm Month Charge :=
  { source := src "čl. 18 tač. 1"
    scope := fun m => leadIn m ∧ m.dispatchedKg ≤ 10000
    deontic := .duty fun m c => Due m.outsideHours (km 230) c }

/-- Čl. 18 tač. 2: "2. Od 10 do 25 t 300,00 KM"

Conditions encoded: the lead-in's, and from 10 000 to 25 000 kg dispatched, both included ('Od … do'). Compliant:
300,00 KM (increased by 30 % outside working hours). -/
def point2 : Norm Month Charge :=
  { source := src "čl. 18 tač. 2"
    scope := fun m => leadIn m ∧ 10000 ≤ m.dispatchedKg ∧ m.dispatchedKg ≤ 25000
    deontic := .duty fun m c => Due m.outsideHours (km 300) c }

/-- Witness: a month in which a chilling, freezing and storage establishment in internal trade dispatches
consignments of exactly 10 tonnes in all, examined in working hours. -/
def witness : Month := { coldStore := true, internalTrade := true, dispatchedKg := 10000, outsideHours := false }

/-- Wherever both points govern, they collide: no amount is both 230,00 KM and 300,00 KM, with or without the
surcharge. -/
theorem collide_of {m : Month} (h1 : point1.scope m) (h2 : point2.scope m) : Collide point1 point2 m :=
  ⟨Norm.applies_of_no_exceptions rfl h1, Norm.applies_of_no_exceptions rfl h2,
    fun _ h => due_ne (by decide) h⟩

theorem collide : Collide point1 point2 witness :=
  collide_of ⟨⟨rfl, rfl⟩, by decide⟩ ⟨⟨rfl, rfl⟩, by decide⟩

/-- The witness in words: in a month a chilling, freezing and storage establishment in internal trade dispatches
consignments weighing exactly 10 tonnes in all, examined in working hours. The total is 'Do 10 t', so tač. 1 fixes a
monthly charge of 230,00 KM; it is 'Od 10 do 25 t', so tač. 2 fixes 300,00 KM. One month carries one monthly
charge, and no amount is both. One article, neither band narrower than the other (5 t falls under tač. 1 only, 20 t
under tač. 2 only), no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with dispatchedKg := 5000 }) (t₂ := { witness with dispatchedKg := 20000 })
    ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The overlap is that one total: below 10 t only tač. 1 governs, above it only tač. 2. -/
theorem overlap_only_at_10t (m : Month) (h1 : point1.scope m) (h2 : point2.scope m) : m.dispatchedKg = 10000 := by
  have a := h1.2
  have b := h2.2.1
  omega

/-- Control: on the exclusive reading of 'Do 10 t' (below 10 000 kg) the two points never meet. -/
def point1Exclusive : Norm Month Charge :=
  { point1 with scope := fun m => leadIn m ∧ m.dispatchedKg < 10000 }

theorem no_conflict_on_exclusive_reading : ¬ GenuineConflict point1Exclusive point2 :=
  not_genuine_of_no_collide fun _ ⟨h1, h2, _⟩ => by
    have a := h1.1.2
    have b := h2.1.2.1
    omega

end BihLaw.Findings.Bih0641
