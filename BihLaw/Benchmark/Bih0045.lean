import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0045

MH-378 (Lexifina 8c), re-encoding 3 of 3: a certified permission conflict on **dates** encoded afresh
from the corpus text into the threshold grid's permission adapter, written before the existing
modules of BIH-0045 were opened.

Acts read (`corpus/state/zakon-o-radu-u-institucijama-bosne-i-hercegovine`,
`corpus/state/pravilnik-o-internom-premjestaju-i-rasporedjivanju-zaposlenika-u-institucijama-bosne-i-hercegovine`):
Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13,
93/17, 59/22, 88/23) and the Council of Ministers' Pravilnik o internom premještaju i raspoređivanju
zaposlenika u institucijama Bosne i Hercegovine (Službeni glasnik BiH 19/12, 49/13), adopted under
čl. 9 st. 2 of the law.

Zakon čl. 83 st. 4: "Zaposlenik može podnijeti tužbu pred Sudom Bosne i Hercegovine zbog povrede prava
iz radnog odnosa, kao i u slučaju da poslodavac nije riješio zahtjev u roku iz stava 2. ovog člana."

Zakon čl. 83 st. 5: "Zastarjelost nastupa u roku od jedne godine od dana dostave odluke kojom je
povrijeđeno njegovo pravo, odnosno od dana saznanja za povredu prava iz radnog odnosa."

Zakon čl. 7: "Odlukom Vijeća ministara Bosne i Hercegovine …, aktom poslodavca ili ugovorom o radu, ne
mogu se propisati manja prava i nepovoljniji uslovi rada od prava i uslova propisanih ovim zakonom."

Pravilnik čl. 13 st. 1: "Konačne odluke o premještajima i raspoređivanjima, stavljanju na raspolaganje
i prestanku radnog odnosa koje se donose primjenom odredbi ovog pravilnika mogu se osporiti
podnošenjem tužbe Sudu Bosne i Hercegovine." St. 2: "Tužba se podnosi u roku 30 dana od dana prijema
konačne odluke o premještaju, a ne može se podnijeti nakon isteka roka u trajanju jedne godine od dana
donošenja odluke koja se osporava."

Kept explicit:
* scope: an employee of čl. 1 st. 2 of the law (and čl. 2 of the Pravilnik) sues the Court of BiH over
  a final decision on an internal transfer taken under the Pravilnik, which the employee says breaches
  a right from employment (čl. 83 st. 4). Situation type restrictions, the same for every norm: the
  parties have not entrusted the dispute to arbitration (čl. 84 st. 1); neither the year from delivery
  nor the year from adoption contains a 29 February, so "jedne godine" is 365 days exactly; and for an
  employee of a public enterprise or another body of čl. 1 st. 2 tač. c of the law (Pravilnik čl. 2
  st. 1 tač. c), no other law provides otherwise ("ako drugim zakonom nije drugačije određeno"). The
  last restriction was added after the comparison with the existing modules (MH-378 note): the fresh
  encoding had taken in tač. c without its condition.
* two measures, in calendar days: days from the delivery of the final decision to the filing, and days
  from its adoption to the filing. Reading: the law's "dostava odluke kojom je povrijeđeno njegovo
  pravo" and the Pravilnik's "prijem konačne odluke" are the same day (delivery is receipt), and for a
  delivered decision the year runs from delivery ("odnosno od dana saznanja" is for a breach without
  a decision). A time limit "od dana" starts the day after, so a suit filed `d` days after delivery
  is within "30 dana" iff `d ≤ 30` and within the year iff `d ≤ 365`.
* conduct: whether the employee files the suit (`true`).
* norms: čl. 83 st. 4 as a **permission** to sue, with st. 5 (the limitation, a separate paragraph that
  carves the later cases out) as an `Exception`; the Pravilnik's čl. 13 st. 2 as two prohibitions,
  one per limb ("u roku 30 dana od dana prijema"; "ne može se podnijeti nakon isteka roka u trajanju
  jedne godine od dana donošenja"), each with its full condition.
* exceptions read article by article: in the law, čl. 83 st. 5 is the only provision that limits the
  suit of st. 4 (čl. 86, three years for claims, never binds within the year; čl. 103 st. 6 is a
  transitional rule for the contracts offered when the law entered into force); čl. 84 (arbitration)
  is a restriction of the situation type. In the Pravilnik, čl. 7 st. 4 ("Zastarjelost podnošenja
  tužbe pred Sudom Bosne i Hercegovine nastupa u roku jedne godine od dana dostave odluke") is not
  an exception to čl. 13: it repeats the law's year for the decision of čl. 7 and is not encoded (a
  collision of čl. 7 st. 4 with čl. 13 st. 2 within the Pravilnik turns on whether "konačne odluke"
  makes čl. 13 the special rule; not this finding: it is BIH-0044, rejected with a `Settled` theorem,
  as the comparison after this module was written showed).
* priority data: law against bylaw; čl. 7 of the law is the law's own statement that the bylaw may not
  lessen rights, it is not a clause by which either norm yields, so no `yields` is set.
* a **constraint between measures** the grid cannot take: a decision is delivered on or after the day
  it is adopted, so `sinceDelivery ≤ sinceAdoption`. Each grid entry is checked against it below.

Results: the grid reports the law's permission against the 30-day limb at 31 days after delivery and
against the year-from-adoption limb at 366 days after adoption. One entry's point, 31 days after
delivery and 0 days after adoption, breaks the constraint (`infeasible`): it is the grid's
representative of a cell that holds real situations (31 days after delivery and after adoption,
`genuine_typical`), so an infeasible representative does not empty its cell. The entry at 31 / 366
days is feasible and carried by `collide_of_found` to `GenuineConflictAt` (`genuine`: law against
bylaw, `unsettled_of_rank_ne`). The year-from-adoption limb collides too, where delivery comes more
than 335 days after adoption (`genuine_lateDelivery`, the entry at 0 / 366 days). After the year from
delivery the law's permission is defeated by st. 5 (`exception_limitation`). Repaired control: the
Pravilnik's čl. 13 st. 2 written as the law's year from receipt is verified clean (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0045

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- A suit over a final transfer decision (restrictions in the header). -/
structure Suit where
  /-- Calendar days from the delivery (receipt) of the final decision to the filing. -/
  sinceDelivery : Nat
  /-- Calendar days from the adoption of the decision to the filing. -/
  sinceAdoption : Nat
  deriving DecidableEq, Repr

def delivery : Measure := { name := "dana od dostave (prijema) konačne odluke do tužbe", unit := "kalendarski dan" }
def adoption : Measure := { name := "dana od donošenja odluke do tužbe", unit := "kalendarski dan" }

def suits : Reading Suit where
  measures := [delivery, adoption]
  read s i := match i with
    | 0 => s.sinceDelivery
    | 1 => s.sinceAdoption
    | _ => 0
  build x := ⟨x 0, x 1⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | n + 2, hi => simp at hi; omega

def day : String := "kalendarski dan"
def deliveryGt (k : Nat) : Condition := .atom (.cmp 0 .gt k day)
def adoptionGt (k : Nat) : Condition := .atom (.cmp 1 .gt k day)

/-- One year without 29 February, in days. -/
def year : Nat := 365

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12, 49/13", article }

abbrev O := PermOutcomes.exact Bool

/-- Zakon čl. 83 st. 5 (quoted in the header): the limitation after one year from delivery. -/
def limitation : Exception Suit :=
  { source := zakon "čl. 83 st. 5", holds := fun s => year < s.sinceDelivery }

/-- Zakon čl. 83 st. 4: the employee may sue over a breach of a right from employment, unless the
limitation of st. 5 has run. Allows: filing (`true`). -/
def lawPermission : PermissionNorm Suit Bool Bool O suits where
  norm := { source := zakon "čl. 83 st. 4", scope := fun _ => True, exceptions := [limitation],
            deontic := .permission fun _ c => c = true }
  when := .not (deliveryGt year)
  out := true
  applies_iff s := by
    simp only [Norm.applies, List.mem_singleton, forall_eq, limitation, Condition.Holds, Atom.Holds,
      Cmp.Holds, deliveryGt, suits, true_and]
  deontic_eq := rfl

/-- Pravilnik čl. 13 st. 2, first limb: the suit is filed within 30 days of receipt of the final
decision, so not later. Compliant: not filing (`false`). -/
def bylaw30 : ThresholdNorm Suit Bool Bool O.toOutcomes suits where
  norm := { source := pravilnik "čl. 13 st. 2 (30 dana)", scope := fun s => 30 < s.sinceDelivery,
            deontic := .duty fun _ c => c = false }
  when := deliveryGt 30
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Pravilnik čl. 13 st. 2, second limb: no suit after one year from the adoption of the decision.
Compliant: not filing (`false`). -/
def bylawYear : ThresholdNorm Suit Bool Bool O.toOutcomes suits where
  norm := { source := pravilnik "čl. 13 st. 2 (godina od donošenja)", scope := fun s => year < s.sinceAdoption,
            deontic := .duty fun _ c => c = false }
  when := adoptionGt year
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def norms : List (MixedThresholdNorm Suit Bool Bool O suits) :=
  [lawPermission.toMixed, bylaw30.toMixed, bylawYear.toMixed]

theorem search : checkOverlaps (mixedSchedule O suits norms) =
    .found [([0, 366], "čl. 83 st. 4", "čl. 13 st. 2 (godina od donošenja)"),
            ([0, 366], "čl. 13 st. 2 (godina od donošenja)", "čl. 83 st. 4"),
            ([31, 0], "čl. 83 st. 4", "čl. 13 st. 2 (30 dana)"),
            ([31, 0], "čl. 13 st. 2 (30 dana)", "čl. 83 st. 4"),
            ([31, 366], "čl. 83 st. 4", "čl. 13 st. 2 (30 dana)"),
            ([31, 366], "čl. 83 st. 4", "čl. 13 st. 2 (godina od donošenja)"),
            ([31, 366], "čl. 13 st. 2 (30 dana)", "čl. 83 st. 4"),
            ([31, 366], "čl. 13 st. 2 (godina od donošenja)", "čl. 83 st. 4")] := by decide

/-- The constraint between measures: delivery on or after adoption. -/
def Feasible (s : Suit) : Prop := s.sinceDelivery ≤ s.sinceAdoption

instance (s : Suit) : Decidable (Feasible s) :=
  inferInstanceAs (Decidable (s.sinceDelivery ≤ s.sinceAdoption))

/-- The third and fourth entries' point (31 days after delivery, 0 after adoption) is no situation. -/
theorem infeasible : ¬ Feasible (suits.build (Logic.vecFun [31, 0])) := by decide

/-- The feasible grid point carried to the certificate: 31 days after delivery, 366 after adoption. -/
def point : Suit := suits.build (Logic.vecFun [31, 366])

theorem point_feasible : Feasible point := by decide

/-- **The grid entry is a collision**, carried by the library. -/
theorem collide : Collide lawPermission.norm bylaw30.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))))
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled30 : ¬ Settled lawPermission.norm bylaw30.norm ∧ ¬ Settled bylaw30.norm lawPermission.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem unsettledYear :
    ¬ Settled lawPermission.norm bylawYear.norm ∧ ¬ Settled bylawYear.norm lawPermission.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid point.** -/
theorem genuine : GenuineConflictAt lawPermission.norm bylaw30.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide⟩ unsettled30.1 unsettled30.2

theorem conflict : GenuineConflict lawPermission.norm bylaw30.norm := ⟨point, genuine⟩

/-- The cell of the infeasible representative holds real situations: every suit filed 31 to 365 days
after delivery collides with the 30-day limb, whenever it was adopted. -/
theorem collide30 (s : Suit) (h₁ : 30 < s.sinceDelivery) (h₂ : s.sinceDelivery ≤ year) :
    Collide lawPermission.norm bylaw30.norm s :=
  (MixedThresholdNorm.collide_iff lawPermission.toMixed bylaw30.toMixed s).2
    ⟨fun h => absurd h₂ (Nat.not_le.2 h), h₁, rfl⟩

/-- The typical case: a decision delivered on the day of its adoption, the suit filed on day 31. -/
theorem genuine_typical : GenuineConflictAt lawPermission.norm bylaw30.norm ⟨31, 31⟩ ∧ Feasible ⟨31, 31⟩ :=
  ⟨⟨collide30 _ (by decide) (by decide), unsettled30.1, unsettled30.2⟩, by decide⟩

/-- The year-from-adoption limb: a decision delivered 366 days after its adoption and challenged on the
day of delivery (the grid entry at 0 / 366 days, which is feasible). -/
theorem genuine_lateDelivery : GenuineConflictAt lawPermission.norm bylawYear.norm ⟨0, 366⟩ ∧
    Feasible ⟨0, 366⟩ :=
  ⟨⟨(MixedThresholdNorm.collide_iff lawPermission.toMixed bylawYear.toMixed _).2
      ⟨by decide, by decide, rfl⟩, unsettledYear.1, unsettledYear.2⟩, by decide⟩

/-- After a year from delivery the law's permission is defeated by the limitation of st. 5. -/
theorem exception_limitation : ¬ GenuineConflictAt lawPermission.norm bylaw30.norm ⟨366, 366⟩ :=
  not_genuine_of_defeated (.inl ⟨limitation, List.Mem.head _, show year < 366 by decide⟩)

/-- Repaired control: čl. 13 st. 2 written as the law's year from receipt ("Tužba se podnosi u roku
jedne godine od dana prijema konačne odluke"), without the limb from adoption. -/
def bylawRepaired : ThresholdNorm Suit Bool Bool O.toOutcomes suits where
  norm := { source := pravilnik "čl. 13 st. 2 (repaired)", scope := fun s => year < s.sinceDelivery,
            deontic := .duty fun _ c => c = false }
  when := deliveryGt year
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def repairedNorms : List (MixedThresholdNorm Suit Bool Bool O suits) :=
  [lawPermission.toMixed, bylawRepaired.toMixed]

theorem repaired_check : checkOverlaps (mixedSchedule O suits repairedNorms) = .none := by decide

/-- The repaired schedule: no two of the norms collide in any situation, for any number of days. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

end BihLaw.Benchmark.Bih0045
