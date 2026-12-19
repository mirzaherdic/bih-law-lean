import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0283, cross-check (MH-650)

Second formalization, written without reading `BihLaw.Findings.Bih0283` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-650 and the text in
`corpus/canton-unsko-sanski/zakon-o-srednjem-obrazovanju/` (Službeni glasnik Unsko-sanskog kantona 29/25).

**The texts** (Zakon o srednjem obrazovanju, čl. 31 "Provjera ispunjenosti uvjeta za rad"):

* st. 1: "Zahtjev za donošenje rješenja o ispunjenosti uvjeta za rad osnivač podnosi Ministarstvu, nakon
  ispunjenja uvjeta iz člana 30. ovog propisa."; st. 2 the Ministry forms an expert commission; st. 4 "Rješenje
  o ispunjenosti uvjeta za početak rada škole donosi ministar."
* st. 5: "Ako se utvrdi da srednja škola u osnivanju ne ispunjava uvjete navedene u zakonu, pedagoškim
  standardima i normativima te drugim aktima, ministar će rješenjem odrediti primjeren rok za otklanjanje
  utvrđenih nedostataka i o tome obavijestiti osnivača."
* st. 6: "Smatra se da je osnivač odustao od zahtjeva ukoliko u roku od 30 dana od dana dostavljanja rješenja
  iz stava (5) ovog člana ne otkloni utvrđene nedostatke."
* st. 7: "Komisija iz stava (2) ovog člana će u roku kraćem od 15 dana razmotriti dostavljene dokaze o
  otklanjanju utvrđenih nedostataka i utvrditi da li su ispunjeni uvjeti za početak rada i dalji rad srednje
  škole u osnivanju i o tome obavijestiti ministra, koji će na osnovu dostavljenog izvještaja donijeti rješenje
  u skladu sa zakonom."

**The model.** The situation is a founder's request after a rješenje under st. 5: the rješenje (the shortcomings
it lists and the period it sets, in days from its delivery) and the day, counted from delivery, on which the
founder removed the shortcomings and delivered the evidence (`none`: never). The conduct is how the Ministry
handles the request then: the commission examines the evidence and the minister decides on it (st. 7), or the
request is treated as withdrawn (st. 6).

* *st. 5 with st. 7* (`removalInPeriod`): the period a rješenje sets is the time the founder has to remove the
  shortcomings; evidence of removal delivered within it is examined by the commission and decided by the
  minister. Conditions: the school in founding does not meet the conditions, the rješenje set a period the
  minister determined appropriate ('primjeren rok', an `OpenTerm` on the rješenje), and the founder removed the
  shortcomings within that period.
* *st. 6* (`deemedWithdrawn`): conditions: the rješenje of st. 5 was delivered and the shortcomings were not
  removed within 30 days of delivery (removed on day 31 or later, or never). Then the request is deemed
  withdrawn: the Ministry treats it as withdrawn and decides nothing on its merits.

**Readings.**

* 'u roku od 30 dana od dana dostavljanja' is met by a removal on day 30 or earlier (`d ≤ 30`).
* Nothing in st. 5 caps the 'primjeren rok' at 30 days, and st. 6 does not refer to the period of st. 5, only to
  its rješenje. A reading that caps the appropriate period at 30 days (st. 5 read in the light of st. 6) removes
  the collision: `no_collision_of_period_le_30` shows that every period of at most 30 days leaves none. The
  collision therefore rests on the minister determining that a period longer than 30 days is appropriate
  (`conflict` takes that determination as its hypothesis).
-/

namespace BihLaw.Findings.Bih0283CrossCheck

open BihLaw

/-- The minister's rješenje under čl. 31 st. 5. -/
structure Rjesenje where
  /-- the shortcomings it lists (a label: they matter only to whether the period is appropriate) -/
  shortcomings : Nat
  /-- the period it sets for removing them, in days from its delivery -/
  periodDays : Nat
  deriving Repr, DecidableEq

/-- A founder's request for the rješenje on the conditions for work, after a rješenje under st. 5. -/
structure Situation where
  /-- the school in founding was found not to meet the conditions, and the rješenje of st. 5 was delivered -/
  conditionsNotMet : Bool
  rjesenje : Rjesenje
  /-- the day after delivery on which the founder removed the shortcomings and delivered the evidence;
  `none`: not removed -/
  removedOnDay : Option Nat
  deriving Repr, DecidableEq

/-- How the Ministry handles the request. -/
inductive Conduct where
  /-- the commission examines the evidence and the minister decides (st. 7) -/
  | examineAndDecide
  /-- the request is treated as withdrawn (st. 6) -/
  | treatAsWithdrawn
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article }

/-- 'primjeren rok' (st. 5): whether the period the rješenje sets is appropriate for the shortcomings it lists. -/
def primjerenRok : OpenTerm Rjesenje :=
  { term := "primjeren rok", source := src "čl. 31 st. 5",
    decidedBy := "the minister (Ministarstvo obrazovanja USK), subject to review in an upravni spor (st. 8)"
    why := "what period is appropriate depends on the shortcomings found; the law sets no measure" }

/-- The founder removed the shortcomings within the period the rješenje set. -/
def removedWithinPeriod (s : Situation) : Prop :=
  ∃ d, s.removedOnDay = some d ∧ d ≤ s.rjesenje.periodDays

/-- The founder did not remove the shortcomings within 30 days of delivery. -/
def notRemovedWithin30 (s : Situation) : Prop :=
  s.removedOnDay = none ∨ ∃ d, s.removedOnDay = some d ∧ 30 < d

/-- čl. 31 st. 5 with st. 7: "ministar će rješenjem odrediti primjeren rok za otklanjanje utvrđenih nedostataka"
and "Komisija … će … razmotriti dostavljene dokaze o otklanjanju utvrđenih nedostataka … ministra, koji će na
osnovu dostavljenog izvještaja donijeti rješenje". Conditions: the school does not meet the conditions, the period
is appropriate, the shortcomings were removed within it. Duty: examine and decide. -/
def removalInPeriod : Norm Situation Conduct :=
  { source := src "čl. 31 st. 5, st. 7"
    scope := fun s => s.conditionsNotMet = true ∧ primjerenRok.Holds s.rjesenje ∧ removedWithinPeriod s
    deontic := .duty fun _ c => c = .examineAndDecide }

/-- čl. 31 st. 6: "Smatra se da je osnivač odustao od zahtjeva ukoliko u roku od 30 dana od dana dostavljanja
rješenja iz stava (5) ovog člana ne otkloni utvrđene nedostatke." Conditions: the rješenje of st. 5 delivered, the
shortcomings not removed within 30 days. Duty: treat the request as withdrawn. -/
def deemedWithdrawn : Norm Situation Conduct :=
  { source := src "čl. 31 st. 6"
    scope := fun s => s.conditionsNotMet = true ∧ notRemovedWithin30 s
    deontic := .duty fun _ c => c = .treatAsWithdrawn }

/-- The witness rješenje: 60 days to remove the shortcomings. -/
def rj60 : Rjesenje := { shortcomings := 0, periodDays := 60 }

/-- The founder removes them on day 45. -/
def witness : Situation := { conditionsNotMet := true, rjesenje := rj60, removedOnDay := some 45 }

theorem collide (h : primjerenRok.Holds rj60) : Collide removalInPeriod deemedWithdrawn witness := by
  refine ⟨⟨⟨rfl, h, 45, rfl, by decide⟩, fun e he => by cases he⟩,
    ⟨⟨rfl, Or.inr ⟨45, rfl, by decide⟩⟩, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- The norms' conditions cross: a removal on day 10 under the same rješenje falls under st. 5/7 only, a founder
who never removes the shortcomings under st. 6 only. -/
theorem unsettled (h : primjerenRok.Holds rj60) :
    ¬ Settled removalInPeriod deemedWithdrawn ∧ ¬ Settled deemedWithdrawn removalInPeriod :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with removedOnDay := some 10 }) ⟨rfl, h, 10, rfl, by decide⟩
      (fun ⟨_, hn⟩ => by
        rcases hn with hn | ⟨d, hd, hlt⟩
        · cases hn
        · cases hd; exact absurd hlt (by decide)))
    (not_moreSpecific_of (t := { witness with removedOnDay := none }) ⟨rfl, Or.inl rfl⟩
      (fun ⟨_, _, d, hd, _⟩ => by cases hd))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A founder told by the minister's rješenje under čl. 31 st. 5 that 60 days are an appropriate period removes
the shortcomings on day 45 and delivers the evidence. The period set has not run out, so the commission has to
examine the evidence and the minister to decide (st. 5 with st. 7); 30 days from delivery have passed, so the
request is deemed withdrawn (st. 6). One act, conditions that cross, no clause on priority: genuine, **if** the
minister determines 60 days to be an appropriate period for the shortcomings. -/
theorem conflict (h : primjerenRok.Holds rj60) : GenuineConflict removalInPeriod deemedWithdrawn :=
  ⟨witness, collide h, unsettled h⟩

/-! ## Controls -/

/-- A period of at most 30 days leaves no collision, whatever the shortcomings and the day of removal: the
conflict needs the minister to set a longer period. -/
theorem no_collision_of_period_le_30 (s : Situation) (hp : s.rjesenje.periodDays ≤ 30) :
    ¬ Collide removalInPeriod deemedWithdrawn s := by
  intro ⟨⟨⟨_, _, d, hd, hle⟩, _⟩, ⟨⟨_, hn⟩, _⟩, _⟩
  rcases hn with hn | ⟨d', hd', hlt⟩
  · rw [hd] at hn; cases hn
  · rw [hd] at hd'; cases hd'; omega

/-- A founder who removes the shortcomings within 30 days is not deemed to have withdrawn. -/
theorem no_collision_removed_by_day_30 :
    ¬ Collide removalInPeriod deemedWithdrawn { witness with removedOnDay := some 30 } := by
  intro ⟨_, ⟨⟨_, hn⟩, _⟩, _⟩
  rcases hn with hn | ⟨d, hd, hlt⟩
  · cases hn
  · cases hd; exact absurd hlt (by decide)

end BihLaw.Findings.Bih0283CrossCheck
