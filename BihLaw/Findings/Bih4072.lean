import BihLaw.Defeasible

/-!
# BIH-4072: a visitor in the part of a strict nature reserve under degree Ia: visits are allowed (RS Zakon o zaštiti prirode čl. 49 st. 3) vs every activity but research, controlled education and emergencies is excluded (čl. 59 st. 3)

Formalized in MH-3547. RS Zakon o zaštiti prirode (Službeni glasnik Republike Srpske 49/24), one act of one date.

* Čl. 49 st. 3: 'У строгом резервату допуштена је посјета, обављање истраживања и праћења стања природе.'
* Čl. 59 st. 3: 'Режим заштите Iа степена искључује све облике коришћења простора и активности, осим научних истраживања, контролисане едукације и
  интервентних активности у акцидентним ситуацијама, које се обављају уз стручно мишљење Завода.' St. 2: the regime covers a *part* of a protected area.
* Limits of visits, written as exceptions: čl. 50 st. 4 (a visit for education needs the manager's permit), čl. 77 st. 1 (no visit that endangers the
  natural values or the carrying out of the protection measures), čl. 77 st. 3 (the manager's ban).

**What a visit is.** Čl. 102 st. 5: a visitor is who comes to a protected area to get to know its values, 'одмора, рекреације или коришћења других
услуга'; st. 4 counts the visitor among those who *use* the area. So a visit needs no purpose of research or education, and it is a use of the space.

**Priority.** A strict reserve can have parts under other degrees (čl. 59 st. 1), and degree Ia can be set in a national park: the conditions cross
(`conflict`). Other readings, none decided by words:
* visits are allowed only within the regime of the zone, since čl. 77 st. 2 opens protected areas 'у складу са овим законом' and st. 1 protects the
  'спровођење мјера заштите' (`apart_if_bound_by_zone`). Against it: a strict reserve is by definition unaltered nature (čl. 49 st. 1), the nature of
  degrees Ia and Ib (čl. 59 st. 2, 4), and Ib allows no visit either (st. 5), so čl. 49 st. 3 would be left almost without a case;
* the visit of čl. 49 st. 3 is an exception of the regime in strict reserves (`apart_if_visit_is_exception`);
* 'posjeta' means a visit for research or controlled education (`apart_if_visit_for_listed_purposes`); čl. 102 st. 5 speaks against it.
-/

namespace BihLaw.Findings.Bih4072

inductive Purpose where
  /-- to see the area, rest, recreation (čl. 102 st. 5) -/
  | recreation
  | research
  | controlledEducation
  /-- 'интервентних активности у акцидентним ситуацијама' -/
  | emergency
  deriving DecidableEq, Repr

/-- A person who wants to enter a place in a protected area. -/
structure Entry where
  strictReserve : Bool
  /-- the place is in the part under protection of degree Ia -/
  zoneIa : Bool
  purpose : Purpose
  /-- the Institute's expert opinion (čl. 59 st. 3) -/
  opinion : Bool
  /-- the manager's permit for a visit for education (čl. 50 st. 4) -/
  permit : Bool
  /-- the way of visiting endangers the natural values or the protection measures (čl. 77 st. 1) -/
  endangers : Bool
  /-- the manager has banned visits (čl. 77 st. 3) -/
  managerBan : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о заштити природе"
    gazette := "Službeni glasnik Republike Srpske 49/24", article }

def limits : List (Exception Entry) :=
  [{ source := src "čl. 50 st. 4", holds := fun e => e.purpose = .controlledEducation ∧ e.permit = false },
   { source := src "čl. 77 st. 1", holds := fun e => e.endangers = true },
   { source := src "čl. 77 st. 3", holds := fun e => e.managerBan = true }]

/-- Čl. 49 st. 3 (quoted above). Condition: a strict nature reserve, any part of it. Allowed: to enter as a visitor. The conduct is whether the person enters. -/
def visitAllowed : Norm Entry Bool :=
  { source := src "čl. 49 st. 3"
    scope := fun e => e.strictReserve = true
    exceptions := limits
    deontic := .permission fun _ enters => enters = true }

/-- What čl. 59 st. 3 leaves open: three purposes, with the Institute's opinion. -/
def Listed (e : Entry) : Prop :=
  (e.purpose = .research ∨ e.purpose = .controlledEducation ∨ e.purpose = .emergency) ∧ e.opinion = true

/-- Čl. 59 st. 3 (quoted above). Condition: the part under degree Ia, of any protected area. Compliant: entering only for a listed purpose. -/
def regimeIa : Norm Entry Bool :=
  { source := src "čl. 59 st. 3"
    scope := fun e => e.zoneIa = true
    deontic := .duty fun e enters => enters = true → Listed e }

def witness : Entry :=
  { strictReserve := true, zoneIa := true, purpose := .recreation, opinion := false, permit := false, endangers := false, managerBan := false }

theorem witness_not_listed : ¬ Listed witness := by
  rintro ⟨h | h | h, _⟩ <;> cases h

theorem witness_within_limits : ∀ x ∈ limits, ¬ x.holds witness := by
  intro x hx h
  cases hx with
  | head => exact Purpose.noConfusion h.1
  | tail _ hx => cases hx with
    | head => exact Bool.noConfusion h
    | tail _ hx => cases hx with
      | head => exact Bool.noConfusion h
      | tail _ hx => cases hx

/-- The witness in words: a walker goes quietly, for recreation, into the part of a strict nature reserve that is under degree Ia; the manager has not
banned visits. Čl. 49 st. 3 allows the visit, čl. 59 st. 3 excludes it. -/
theorem conflict : GenuineConflict visitAllowed regimeIa :=
  ⟨witness,
    ⟨⟨rfl, witness_within_limits⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => witness_not_listed (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with zoneIa := false }) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { witness with strictReserve := false }) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the other readings -/

/-- Visits only within the regime of the zone. -/
theorem apart_if_bound_by_zone (e : Entry) :
    ¬ Collide
      { visitAllowed with
        exceptions := { source := src "čl. 77 st. 1, 2", holds := fun e => e.zoneIa = true ∧ ¬ Listed e } :: limits }
      regimeIa e :=
  fun ⟨hv, hr, _, _, hn⟩ =>
    hv.2 _ (List.Mem.head _) ⟨hr.1, fun hl => hn fun _ => hl⟩

/-- The visit in a strict reserve as an exception of the regime. -/
theorem apart_if_visit_is_exception (e : Entry) :
    ¬ Collide visitAllowed
      { regimeIa with exceptions := [{ source := src "čl. 49 st. 3", holds := fun e => e.strictReserve = true }] } e :=
  fun ⟨hv, hr, _⟩ => hr.2 _ (List.Mem.head _) hv.1

/-- 'Posjeta' only for a listed purpose, with the Institute's opinion. -/
theorem apart_if_visit_for_listed_purposes (e : Entry) :
    ¬ Collide { visitAllowed with deontic := .permission fun e enters => enters = true ∧ Listed e } regimeIa e :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun _ => hp.2

end BihLaw.Findings.Bih4072
