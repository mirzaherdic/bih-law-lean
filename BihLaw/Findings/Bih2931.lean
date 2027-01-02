import BihLaw.Defects

/-!
# BIH-2931: a fine for not reporting a purchase of ammunition 'у прописаном року' (Bosansko-podrinjski kanton čl. 74 st. 1 tač. e, čl. 76 st. 1 tač. e), though no time is prescribed

Formalized in MH-2047. Закон о набављању, држању и ношењу оружја и муниције, Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23.

**The text.**
* čl. 74 st. 1 tač. e: 'ко набави муницију за оружје за које нема издат оружни лист или у прописаном року не пријави набавку муниције (члан 24. овог Закона)'. Čl. 76 st. 1 tač. e: the same for
  'правно лице и подузетник који'. The finding is about the second half only, after 'или'.
* čl. 24 st. 1: ammunition may be acquired only for the kind of weapon one has a valid document for. St. 2: who may acquire it and what they show. No duty to report and no time.
* The act was searched for every time limit ('у року', 'најкасније') and every duty to report or notify; those for a report or notice to the police are in `actLimits`. On ammunition alone or with weapons there are the end of a
  legal person's need for it (čl. 28 st. 2), keeping by another (čl. 42 st. 4), loss or theft (čl. 43 st. 1), the owner's death (čl. 48 st. 1) and the dealer's notice of a sale (čl. 60 st. 2, five days 'од дана продаје'), which is not the buyer's and has its own item in čl. 76.

**The reading.** 'У прописаном року' is a time laid down for reporting the purchase. The item needs the purchase not reported and that time passed; there is none, so the second is never met (`defect`). The item just
before it shows what the words suppose: tač. d fines who 'у прописаном року не пријави набавку битних дијелова оружја' and cites čl. 23 st. 1, which has the duty and eight days.

**Readings not taken**, as controls:
* a bylaw may set the time (`live_if_bylaw_sets_time`). The item says '(члан 24. овог Закона)', and čl. 24 leaves nothing to a bylaw. Čl. 70 st. 1 has the police keep a record of 'пријави набавке муниције', but st. 3 leaves to
  the minister only 'садржај и начин вођења евиденција', and no item of čl. 78 is about such a report. No such bylaw is in `corpus/`.
* the dealer's five days count for the buyer (`live_if_dealers_time_counts`): čl. 60 st. 2 binds the dealer.
With a time written into čl. 24 the rule lives (`repaired_live`).
-/

namespace BihLaw.Findings.Bih2931

/-- What a report or notice to the police is about. -/
inductive Matter where
  /-- a purchase of ammunition, reported by who acquired it -/
  | ammunitionAcquired
  /-- a sale of ammunition, reported by the dealer -/
  | ammunitionSold
  | ammunitionLost
  /-- a legal person no longer needs its weapons and ammunition -/
  | noLongerNeeded
  /-- a weapon document lost or stolen -/
  | documentLost
  /-- a worn-out weapon handed in -/
  | wornOut
  /-- acquired essential parts of a weapon -/
  | partsAcquired
  /-- an acquired weapon: with an approval, of category C, an old one, or one exchanged or transferred -/
  | weaponAcquired
  | weaponSold
  /-- a weapon and ammunition given to another for keeping -/
  | givenForKeeping
  /-- the owner's death, with the hand-over of weapon and ammunition -/
  | ownersDeath
  /-- a new residence, seat or name -/
  | newAddressOrName
  /-- repairs, and the registration of a business -/
  | business
  deriving DecidableEq, Repr

/-- A time limit of the act for a report: the article, its matter, its length in hours. -/
structure Limit where
  article : String
  matter : Matter
  hours : Nat
  deriving Repr

/-- The act's time limits for a report or notice to the police. -/
def actLimits : List Limit :=
  [ { article := "čl. 23 st. 1", matter := .partsAcquired, hours := 192 },
    { article := "čl. 26 st. 1, 2", matter := .weaponAcquired, hours := 192 },
    { article := "čl. 28 st. 2", matter := .noLongerNeeded, hours := 360 },
    { article := "čl. 30 st. 2", matter := .weaponAcquired, hours := 192 },
    { article := "čl. 31 st. 6", matter := .weaponAcquired, hours := 192 },
    { article := "čl. 31 st. 6", matter := .weaponSold, hours := 192 },
    { article := "čl. 40 st. 3, 6", matter := .weaponAcquired, hours := 192 },
    { article := "čl. 42 st. 4", matter := .givenForKeeping, hours := 192 },
    { article := "čl. 43 st. 1", matter := .ammunitionLost, hours := 24 },
    { article := "čl. 43 st. 2", matter := .documentLost, hours := 24 },
    { article := "čl. 45 st. 1, 2", matter := .newAddressOrName, hours := 720 },
    { article := "čl. 47 st. 1", matter := .wornOut, hours := 720 },
    { article := "čl. 48 st. 1", matter := .ownersDeath, hours := 1440 },
    { article := "čl. 49 st. 4", matter := .weaponSold, hours := 192 },
    { article := "čl. 56 st. 2, 59 st. 3, 63 st. 4, 64 st. 3", matter := .business, hours := 192 },
    { article := "čl. 57 st. 2", matter := .business, hours := 48 },
    { article := "čl. 60 st. 1", matter := .weaponSold, hours := 120 },
    { article := "čl. 60 st. 2", matter := .ammunitionSold, hours := 120 } ]

/-- Someone who acquired ammunition: a natural person (čl. 74) or a legal person or entrepreneur (čl. 76). -/
structure Buyer where
  naturalPerson : Bool
  /-- hours from the purchase to its report; none: not reported -/
  reportedAfter : Option Nat
  /-- hours from the purchase to the day on which the conduct is judged -/
  now : Nat
  deriving Repr

/-- The purchase was not reported when `n` hours were over. -/
def Buyer.Late (b : Buyer) (n : Nat) : Prop :=
  n < b.now ∧ ∀ r, b.reportedAfter = some r → n < r

/-- čl. 74 st. 1 tač. e and čl. 76 st. 1 tač. e, second half (quoted above), given the time limits there are. Conditions: ammunition was acquired (by either kind of person, so every case of this type); a time prescribed
for reporting its purchase has passed without a report. The conduct is whether the fine is imposed. -/
def fine (limits : List Limit) : Norm Buyer Bool :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције"
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article := "čl. 74 st. 1 tač. e, čl. 76 st. 1 tač. e" }
    scope := fun b => ∃ l ∈ limits, l.matter = .ammunitionAcquired ∧ b.Late l.hours
    deontic := .duty fun _ fined => fined = true }

/-- No time of the act is laid down for reporting a purchase of ammunition, so no buyer is ever out of time. -/
theorem defect : DeadRule (fine actLimits) := by
  intro b ⟨l, hl, hm, _⟩
  have h : ∀ l ∈ actLimits, l.matter ≠ .ammunitionAcquired := by decide
  exact h l hl hm

/-! ## Controls -/

/-- A hunter who bought cartridges a year ago and never reported it. -/
def hunter : Buyer := { naturalPerson := true, reportedAfter := none, now := 8760 }

/-- With any time for the report shorter than that year the rule has a case. -/
theorem live_with_limit (l : Limit) (rest : List Limit) (hm : l.matter = .ammunitionAcquired) (h : l.hours < 8760) : ¬ DeadRule (fine (l :: rest)) :=
  not_deadRule_of_scope (s := hunter) ⟨l, List.mem_cons_self _ _, hm, h, fun _ hr => Option.noConfusion hr⟩

/-- With eight days in čl. 24, as čl. 23 has for parts, the rule has cases. -/
theorem repaired_live : ¬ DeadRule (fine ({ article := "čl. 24", matter := .ammunitionAcquired, hours := 192 } :: actLimits)) :=
  live_with_limit _ _ rfl (by decide)

/-- The reading not taken: a bylaw on the records of čl. 70 sets the time. -/
theorem live_if_bylaw_sets_time (hours : Nat) (h : hours < 8760) :
    ¬ DeadRule (fine ({ article := "a bylaw under čl. 70 st. 3", matter := .ammunitionAcquired, hours } :: actLimits)) :=
  live_with_limit _ _ rfl h

/-- The reading not taken: the dealer's five days of čl. 60 st. 2 are the buyer's time. -/
theorem live_if_dealers_time_counts : ¬ DeadRule (fine ({ article := "čl. 60 st. 2", matter := .ammunitionAcquired, hours := 120 } :: actLimits)) :=
  live_with_limit _ _ rfl (by decide)

end BihLaw.Findings.Bih2931
