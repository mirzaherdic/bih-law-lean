import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0046

MH-396 (Lexifina 8g), re-encoding 1 of 3: a certified permission conflict on **two day counts in
different units** encoded afresh from the corpus text into the threshold grid's permission adapter,
written before the existing modules of BIH-0046 were opened.

Acts read (`corpus/state/zakon-o-radu-u-institucijama-bosne-i-hercegovine`,
`corpus/state/pravilnik-o-internom-premjestaju-i-rasporedjivanju-zaposlenika-u-institucijama-bosne-i-hercegovine`):
Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13,
93/17, 59/22, 88/23), every article, and the Council of Ministers' Pravilnik o internom premještaju i
raspoređivanju zaposlenika u institucijama Bosne i Hercegovine (Službeni glasnik BiH 19/12, 49/13), every
article, adopted under čl. 9 st. 2 of the law.

Zakon čl. 81 st. 1 tač. a: "Poslodavac i zaposlenik mogu ponuditi izmjenu ugovora o radu: a) radi
raspoređivanja na drugo radno mjesto zbog potreba procesa rada i organizacije rada;"

Zakon čl. 81 st. 2: "Ponuda iz stava 1. ovog člana dostavlja se u pisanoj formi i sadrži razlog za
ponudu, rok u kojem druga strana treba da se izjasni o ponudi i pravne posljedice koje mogu nastati
odbijanjem ponude. Ponuđena strana dužna je izjasniti se o ponudi za zaključivanje izmijenjenog ugovora o
radu, koji ne može biti kraći od osam radnih dana od dana učinjene ponude. Smatra se da je ponuđena strana
odbila ponudu ako se ne izjasni u navedenom roku."

Pravilnik čl. 8 st. 1: "Na osnovu odluke o internom premještaju i raspoređivanju poslodavac zaposleniku
nudi izmijenjeni ugovor o radu, u skladu s ponudom u pisanoj formi koja sadrži razloge za ponudu, rok u
kojem zaposlenik treba da se izjasni o ponudi i pravne posljedice koje mogu nastati odbijanjem ponude."
St. 2: "U roku osam dana od dana sačinjene ponude iz stava (1) ovog člana zaposlenik se dužan izjasniti."

Kept explicit:
* scope: the employer, on a decision on internal transfer to another post with the same employer taken
  ex officio for the needs of work (Pravilnik čl. 1 tač. a, čl. 4, čl. 5 st. 1, čl. 7 st. 1), offers the
  employee an amended contract (Pravilnik čl. 8 st. 1). Reading: that offer is an offer of čl. 81 st. 1
  tač. a of the law ("radi raspoređivanja na drugo radno mjesto zbog potreba procesa rada"), so both
  articles govern the time the employee has to answer it. Situation type restrictions, the same for every
  norm: the employee is one of law čl. 1 st. 2 tač. a or b (Pravilnik čl. 2 st. 1 tač. a, b), or of tač. c
  where no other law provides otherwise ("ako drugim zakonom nije drugačije određeno"), and not a civil
  servant (law čl. 1 st. 3; the Pravilnik's čl. 2 does not name them); the transfer procedure began after
  the Pravilnik entered into force, so its transitional čl. 14 (earlier rules for begun procedures, "ukoliko
  je to povoljnije za zaposlenika", a comparison of two regimes the grid cannot take) does not arise; the
  eighth calendar day after the offer was drawn up is a working day, so no rule moving the end of a time
  limit off a day off arises.
* two measures, each in its own unit, counted on the day the employee's answer is considered: working
  days from the day the offer was made ("od dana učinjene ponude", the law), and calendar days from the
  day it was drawn up ("od dana sačinjene ponude", the Pravilnik). A time limit "od dana" starts the day
  after: a day `w` working days after the offer was made is within "osam radnih dana" iff `w ≤ 8`, a day
  `d` calendar days after it was drawn up within "osam dana" iff `d ≤ 8`.
* conduct: whether the employee is still undeclared at the end of that day (`true`: has not answered yet).
* norms: law čl. 81 st. 2 sentence 2 as a **permission** to answer later than any earlier day up to the
  eighth working day: the time to answer "ne može biti kraći od osam radnih dana", so the employee may
  still be undeclared on any day within it. Only the law's floor is encoded; a longer time stated in the
  offer would widen the permission, which is not needed. The Pravilnik's čl. 8 st. 2 as a duty: after the
  eighth day from the offer drawn up, the employee must have declared.
* other provisions on the same conduct, read and left outside the search: the law's own duty in the same
  sentence ("dužna je izjasniti se") binds only after the time stated in the offer, which the law makes at
  least eight working days, so it never applies where the permission does, and it fixes the same conduct
  as the Pravilnik's duty (both: declared); its time is a second measure compared with the first
  (`measures`, unsupported), so it is not in the list. Sentence 3 ("Smatra se da je ponuđena strana odbila
  ponudu") and Pravilnik čl. 8 st. 3 (termination if the employee does not sign) are consequences of not
  answering, not norms on when to answer.
* exceptions read article by article: none in either act limits čl. 81 st. 2 or čl. 8 st. 2 (law čl. 81
  st. 3 applies the dismissal provisions to an offer made with a notice, which concerns the notice period;
  čl. 103 st. 2 and 4 are the transitional offers of 2004 with their own 30 days; the Pravilnik's čl. 14 is
  the restriction above).
* priority data: law against bylaw; neither yields. Law čl. 7 (no lesser rights by "odlukom Vijeća
  ministara … aktom poslodavca") and čl. 9 st. 2 (transfers "u skladu s odredbama ovog zakona i odredbama
  Pravilnika") are no clause by which either norm yields, so no `yields` is set.
* a **constraint between measures** the grid cannot take: an offer is made on or after the day it is drawn
  up, and every working day is a calendar day, so `workingDays ≤ calendarDays`. Each grid entry is checked
  against it below; the typical case is checked on a weekly calendar (`workingDaysFrom`).

Results: the grid reports the law's permission against the Pravilnik's duty at 0 working days after the
offer was made and 9 calendar days after it was drawn up (both orders). The point respects the constraint
(an offer delivered nine days after it was drawn up) and is carried by `collide_of_found` to
`GenuineConflictAt` (`genuine`: law against bylaw, `unsettled_of_rank_ne`). The typical case, an offer
drawn up and delivered on a Monday and still unanswered on the Wednesday of the next week, is 7 working
days on a five-day week and 8 on a six-day week, both within the law's time (`genuine_typical5`,
`genuine_typical6`). Repaired control: the Pravilnik's čl. 8 st. 2 as eight working days from the offer
made is verified clean (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0046

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- The day on which the employee's answer to the offer is considered (restrictions in the header). -/
structure Moment where
  /-- Working days from the day the offer was made to this day. -/
  workingDays : Nat
  /-- Calendar days from the day the offer was drawn up to this day. -/
  calendarDays : Nat
  deriving DecidableEq, Repr

def made : Measure := { name := "radnih dana od dana učinjene ponude", unit := "radni dan" }
def drawnUp : Measure := { name := "dana od dana sačinjene ponude", unit := "kalendarski dan" }

def moments : Reading Moment where
  measures := [made, drawnUp]
  read s i := match i with
    | 0 => s.workingDays
    | 1 => s.calendarDays
    | _ => 0
  build x := ⟨x 0, x 1⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | n + 2, hi => simp at hi; omega

def madeLe (k : Nat) : Condition := .atom (.cmp 0 .le k "radni dan")
def madeGt (k : Nat) : Condition := .atom (.cmp 0 .gt k "radni dan")
def drawnUpGt (k : Nat) : Condition := .atom (.cmp 1 .gt k "kalendarski dan")

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12, 49/13", article }

abbrev O := PermOutcomes.exact Bool

/-- Zakon čl. 81 st. 2 (quoted in the header): the time to answer "ne može biti kraći od osam radnih dana
od dana učinjene ponude", so up to the eighth working day the employee may still be undeclared.
Allows: undeclared (`true`). -/
def lawPermission : PermissionNorm Moment Bool Bool O moments where
  norm := { source := zakon "čl. 81 st. 2", scope := fun s => s.workingDays ≤ 8,
            deontic := .permission fun _ c => c = true }
  when := madeLe 8
  out := true
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Pravilnik čl. 8 st. 2: "U roku osam dana od dana sačinjene ponude … zaposlenik se dužan izjasniti",
so after the eighth day the employee must have declared. Compliant: declared (`false`). -/
def bylawDuty : ThresholdNorm Moment Bool Bool O.toOutcomes moments where
  norm := { source := pravilnik "čl. 8 st. 2", scope := fun s => 8 < s.calendarDays,
            deontic := .duty fun _ c => c = false }
  when := drawnUpGt 8
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def norms : List (MixedThresholdNorm Moment Bool Bool O moments) :=
  [lawPermission.toMixed, bylawDuty.toMixed]

theorem search : checkOverlaps (mixedSchedule O moments norms) =
    .found [([0, 9], "čl. 81 st. 2", "čl. 8 st. 2"),
            ([0, 9], "čl. 8 st. 2", "čl. 81 st. 2")] := by decide

/-- The constraint between measures: the offer is made on or after the day it is drawn up, and every
working day is a calendar day. -/
def Feasible (s : Moment) : Prop := s.workingDays ≤ s.calendarDays

instance (s : Moment) : Decidable (Feasible s) :=
  inferInstanceAs (Decidable (s.workingDays ≤ s.calendarDays))

/-- The grid point carried to the certificate: 0 working days after the offer was made, 9 calendar days
after it was drawn up (an offer delivered nine days after it was drawn up). -/
def point : Moment := moments.build (Logic.vecFun [0, 9])

theorem point_feasible : Feasible point := by decide

/-- **The grid entry is a collision**, carried by the library. -/
theorem collide : Collide lawPermission.norm bylawDuty.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search (List.Mem.head _)
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled : ¬ Settled lawPermission.norm bylawDuty.norm ∧ ¬ Settled bylawDuty.norm lawPermission.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid point.** -/
theorem genuine : GenuineConflictAt lawPermission.norm bylawDuty.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled.1 unsettled.2

theorem conflict : GenuineConflict lawPermission.norm bylawDuty.norm := ⟨point, genuine⟩

/-- The whole cell: every day after the eighth from the offer drawn up that is within eight working days
of the offer made. -/
theorem collide_cell (s : Moment) (h₁ : s.workingDays ≤ 8) (h₂ : 8 < s.calendarDays) :
    Collide lawPermission.norm bylawDuty.norm s :=
  (MixedThresholdNorm.collide_iff lawPermission.toMixed bylawDuty.toMixed s).2 ⟨h₁, h₂, rfl⟩

/-- Working days among the `days` calendar days after a day of the week `start` (0 = Monday), on a week of
`perWeek` working days starting on Monday, no public holiday in between. -/
def workingDaysFrom (start perWeek days : Nat) : Nat :=
  ((List.range days).filter fun i => decide ((start + i + 1) % 7 < perWeek)).length

/-- The typical case on a five-day week: an offer drawn up and delivered on a Monday, still unanswered on
the Wednesday of the next week (9 calendar days, 7 working days). -/
theorem genuine_typical5 : workingDaysFrom 0 5 9 = 7 ∧
    GenuineConflictAt lawPermission.norm bylawDuty.norm ⟨7, 9⟩ ∧ Feasible ⟨7, 9⟩ :=
  ⟨by decide, ⟨collide_cell _ (by decide) (by decide), unsettled.1, unsettled.2⟩, by decide⟩

/-- The same on a six-day week (8 working days, still within the law's time). -/
theorem genuine_typical6 : workingDaysFrom 0 6 9 = 8 ∧
    GenuineConflictAt lawPermission.norm bylawDuty.norm ⟨8, 9⟩ ∧ Feasible ⟨8, 9⟩ :=
  ⟨by decide, ⟨collide_cell _ (by decide) (by decide), unsettled.1, unsettled.2⟩, by decide⟩

/-- On a five-day week the cell runs to the Thursday of the next week (10 calendar days, 8 working days). -/
theorem genuine_thursday : workingDaysFrom 0 5 10 = 8 ∧
    GenuineConflictAt lawPermission.norm bylawDuty.norm ⟨8, 10⟩ :=
  ⟨by decide, ⟨collide_cell _ (by decide) (by decide), unsettled.1, unsettled.2⟩⟩

/-- Repaired control: čl. 8 st. 2 written as the law's time ("U roku osam radnih dana od dana učinjene
ponude"). -/
def bylawRepaired : ThresholdNorm Moment Bool Bool O.toOutcomes moments where
  norm := { source := pravilnik "čl. 8 st. 2 (repaired)", scope := fun s => 8 < s.workingDays,
            deontic := .duty fun _ c => c = false }
  when := madeGt 8
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Moment Bool Bool O moments) :=
  [lawPermission.toMixed, bylawRepaired.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O moments repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation, for any number of days. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0046
