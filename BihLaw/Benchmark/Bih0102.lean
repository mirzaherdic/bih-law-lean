import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0102

MH-397 (Lexifina 8h), re-encoding 1 of 3: a certified permission conflict on **appointing an acting
member of a bank's management board without the Agency's prior consent**, encoded afresh from the corpus
text into the threshold grid's permission adapter, written before the existing modules of BIH-0102 were
opened.

Acts read (`corpus/fbih/zakon-o-bankama`,
`corpus/fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti`):
Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26), čl. 63–69, 166 and the transitional
and final provisions čl. 248–254; the Banking Agency's Odluka o uslovima i postupku za izdavanje i odbijanje
izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih
saglasnosti (Službene novine Federacije BiH 90/17, published 22. 11. 2017, in force 30. 11. 2017, čl. 11),
every article (adopted under ZoB čl. 48, 51, 63–66 and 248).

ZoB čl. 65 st. 1: "Za predsjednika uprave banke može biti imenovano samo lice koje je dobilo prethodnu
saglasnost Agencije za obavlјanje funkcije predsjednika uprave banke." St. 12: "U slučaju da je predsjednik
uprave razriješen ili iz drugog razloga spriječen da obavlja funkciju predsjednika uprave u trajanju dužem od
mjesec dana, nadzorni odbor banke može, bez prethodne saglasnosti Agencije, imenovati novog predsjednika
uprave kao vršioca dužnosti najduže na period od 90 dana od dana imenovanja, pri čemu mora ispunjavati uslove
za imenovanje članova uprave propisane ovim zakonom."

ZoB čl. 66 st. 1: "Članom uprave banke može biti imenovano samo lice koje je dobilo prethodnu saglasnost
Agencije za obavlјanje funkcije člana uprave." St. 2: "Na izdavanje prethodne saglasnosti za obavlјanje
funkcije člana uprave na odgovarajući način primjenjuju se odredbe člana 65. ovog zakona."

Odluka čl. 7 st. 17: the law's čl. 65 st. 12 repeated for the chair ("… najduže na period od 90 dana od dana
imenovanja …"). Odluka čl. 8 st. 6: "U slučaju promjena članova uprave u toku trajanja mandata predsjednika
uprave banke, banka podnosi Agenciji zahtjev za davanje prethodne saglasnosti za novog kandidata za člana
uprave … Ako banka, prilikom razrješenja postojećeg člana uprave nema prijedlog za novog kandidata, dužna je
dostaviti Agenciji odluku kojom se reguliše privremeno preuzimanje poslova člana uprave koji se razrješava.
Banka je dužna, u ovom slučaju, imenovati vršioca dužnosti člana uprave bez saglasnosti Agencije, a Agenciji
dostaviti zahtjev za davanje prethodne saglasnosti za novog kandidata za člana uprave u roku od 45 dana prije
isteka mandata vršioca dužnosti."

Kept explicit:
* scope: an FBiH bank's supervisory board appoints a person as acting chair or acting member of the
  management board (vršilac dužnosti). An acting member is a "član uprave" of čl. 66 st. 1: the law itself
  needs an express "bez prethodne saglasnosti" to let an acting chair be appointed without consent (čl. 65
  st. 12). Situation type restrictions, the same for every norm: the appointee meets the conditions for
  members of the management board (ZoB čl. 64, Odluka čl. 7 st. 3–5; čl. 65 st. 12 requires it); the
  appointment does not follow the Agency's revocation of a consent (ZoB čl. 69 st. 7, čl. 166, Odluka čl. 10
  st. 4, which require an acting appointment without saying whether it needs consent: a reading left open);
  the appointment is made after the Odluka entered into force (30. 11. 2017), so no consent procedure begun
  under the old law (ZoB čl. 252) and no replaced Uputstvo 37/15 (Odluka, the second čl. 10) arise.
* measures: chair (1) or member (0) (a category); the term of the acting appointment, in days from the day of
  appointment ("najduže na period od 90 dana": allowed iff `d ≤ 90`); whether the predecessor was dismissed or
  is prevented for more than a month (0/1, the case of čl. 65 st. 12); whether a member is dismissed during
  the chair's mandate and the bank has no proposal for a new candidate (0/1, the case of Odluka čl. 8 st. 6).
* conduct: whether the board appoints the person without the Agency's prior consent (`true`).
* norms: ZoB čl. 65 st. 1 and čl. 66 st. 1 as prohibitions of appointing without consent ("samo lice koje je
  dobilo prethodnu saglasnost"); čl. 65 st. 12 as a permission and an `Exception` of čl. 65 st. 1; Odluka
  čl. 7 st. 17 as the same permission; Odluka čl. 8 st. 6 as a **permission** to appoint an acting member
  without consent. Its words are a duty ("dužna je … imenovati"); the permission is the weaker reading, and a
  duty to appoint without consent clashes with the prohibition all the same (two duties, no conduct honours
  both).
* two readings of ZoB čl. 66 st. 2, two lists: on the main reading (`norms`) st. 2 applies čl. 65 "na
  izdavanje prethodne saglasnosti", the procedure of issuing a consent, and so not st. 12, which is about
  appointing without one; čl. 66 st. 1 then has no exception. On the broad reading (`normsBroad`) st. 2
  applies st. 12 to members too: a permission to appoint an acting member without consent for up to 90 days
  when the predecessor was dismissed or is prevented, and an `Exception` of čl. 66 st. 1.
* exceptions read article by article: in the law only čl. 65 st. 12 carves cases out of čl. 65 st. 1 (and,
  on the broad reading, čl. 66 st. 1); čl. 64 st. 6 and čl. 63 st. 6 let the Agency regulate conditions and
  the procedure of consent, not appointments without it, so no `yields` is set; čl. 248–254 have no clause on
  appointments. In the Odluka nothing limits čl. 8 st. 6 (čl. 3 st. 3 requires a consent request on every
  change, a different conduct).
* priority data: law against bylaw.
* a **constraint between measures**: the Odluka's case is a dismissal, so it is a case of čl. 65 st. 12 too
  (`noCandidate ≥ 1 → vacancy ≥ 1`, `Feasible`).

Results: on the main reading the grid finds ZoB čl. 66 st. 1 against Odluka čl. 8 st. 6 for an acting
member at four grid points (terms of 0 and 91 days, with and without a dismissal; both orders, 8 entries),
two of them infeasible (the Odluka's case without a dismissal); `genuine` at the feasible point of 0 days,
the representative of every term up to 90 days, and `collide_member` for every term. On the broad reading
three points remain, one feasible: a term of 91 days (`genuine_broad`; `collide_member_broad` for every term
over 90 days; `genuine_sixMonths`, an acting member appointed for 182 days). Both entries are carried by
`collide_of_found` to `GenuineConflictAt` (law against bylaw, `unsettled_of_rank_ne`). Repaired controls: on
the main reading the last sentence of Odluka čl. 8 st. 6 deleted (the remaining members take over the duties,
as its second sentence provides; `repaired`); on the broad reading the acting member's term capped at 90 days
(`repaired_broad`). Both are verified clean.
-/

namespace BihLaw.Benchmark.Bih0102

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- An acting appointment to an FBiH bank's management board (restrictions in the header). Yes/no fields
are 0 (no) or 1 and more (yes). -/
structure Appointment where
  /-- 1 or more: the acting chair; 0: an acting member. -/
  chair : Nat
  /-- The term of the acting appointment, in days from the day of appointment. -/
  days : Nat
  /-- The predecessor was dismissed or is prevented for more than a month (čl. 65 st. 12). -/
  vacancy : Nat
  /-- A member is dismissed during the chair's mandate and the bank has no new candidate (Odluka čl. 8
  st. 6). -/
  noCandidate : Nat
  deriving DecidableEq, Repr

def flag : String := "da/ne (0/1)"
def day : String := "dan"

def appointments : Reading Appointment where
  measures := [{ name := "predsjednik uprave (1) ili član uprave (0)", unit := flag },
               { name := "trajanje imenovanja vršioca dužnosti od dana imenovanja", unit := day },
               { name := "prethodnik razriješen ili spriječen duže od mjesec dana (čl. 65 st. 12)", unit := flag },
               { name := "razrješenje člana uprave bez prijedloga novog kandidata (Odluka čl. 8 st. 6)",
                 unit := flag }]
  read s i := match i with
    | 0 => s.chair
    | 1 => s.days
    | 2 => s.vacancy
    | 3 => s.noCandidate
    | _ => 0
  build x := ⟨x 0, x 1, x 2, x 3⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | 3, _ => rfl
    | n + 4, hi => simp at hi; omega

def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flag)
def within90 : Condition := .atom (.cmp 1 .le 90 day)
/-- The case of čl. 65 st. 12 for the chair: dismissed or prevented predecessor, at most 90 days. -/
def st12 : Condition := .and (yes 2) within90

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti",
    gazette := "Službene novine Federacije BiH 90/17", article }

abbrev O := PermOutcomes.exact Bool

/-- A norm of either act on the grid: its own conditions `c` (= `p`), its exceptions as a condition `e`
(= `q`), its stance and outcome. -/
def mk (src : Source) (st : Stance) (out : Bool) (p : Appointment → Prop) (excs : List (Exception Appointment))
    (c e : Condition) (hp : ∀ s, p s ↔ c.Holds (appointments.read s))
    (he : ∀ s, (∀ x ∈ excs, ¬ x.holds s) ↔ ¬ e.Holds (appointments.read s)) :
    MixedThresholdNorm Appointment Bool Bool O appointments where
  norm := { source := src, scope := p, exceptions := excs, deontic := st.deontic fun _ c => c = out }
  when := .and c (.not e)
  stance := st
  out := out
  applies_iff s := by
    show (p s ∧ ∀ x ∈ excs, ¬ x.holds s) ↔ (c.Holds (appointments.read s) ∧ ¬ e.Holds (appointments.read s))
    rw [hp, he]
  deontic_eq := rfl

/-- No exceptions: the exception condition never holds. -/
theorem exc_none (s : Appointment) : (∀ x ∈ ([] : List (Exception Appointment)), ¬ x.holds s) ↔
    ¬ (Condition.not .always).Holds (appointments.read s) := by
  simp only [List.not_mem_nil, false_implies, implies_true, Condition.Holds]
  exact ⟨fun _ h => h trivial, fun _ => trivial⟩

/-- ZoB čl. 65 st. 12 as the exception of čl. 65 st. 1. -/
def chairActing : Exception Appointment :=
  { source := zob "čl. 65 st. 12", holds := fun s => 1 ≤ s.vacancy ∧ s.days ≤ 90 }

theorem exc_chair (s : Appointment) : (∀ x ∈ [chairActing], ¬ x.holds s) ↔
    ¬ st12.Holds (appointments.read s) := by
  simp only [List.mem_singleton, forall_eq, chairActing, st12, yes, within90, Condition.Holds, Atom.Holds,
    Cmp.Holds, appointments]

/-- ZoB čl. 65 st. 1: no chair without consent, unless st. 12. Compliant: not appointing without consent. -/
def lawChair := mk (zob "čl. 65 st. 1") .duty false (fun s => 1 ≤ s.chair) [chairActing] (yes 0) st12
  (fun _ => Iff.rfl) exc_chair
/-- ZoB čl. 65 st. 12: an acting chair without consent for up to 90 days. -/
def lawActingChair := mk (zob "čl. 65 st. 12") .permission true
  (fun s => 1 ≤ s.chair ∧ (1 ≤ s.vacancy ∧ s.days ≤ 90)) [] (.and (yes 0) st12) (.not .always)
  (fun _ => Iff.rfl) exc_none
/-- ZoB čl. 66 st. 1 (main reading): no member without consent. -/
def lawMember := mk (zob "čl. 66 st. 1") .duty false (fun s => ¬ 1 ≤ s.chair) [] (.not (yes 0)) (.not .always)
  (fun _ => Iff.rfl) exc_none
/-- Odluka čl. 7 st. 17: the law's čl. 65 st. 12 repeated. -/
def odlukaActingChair := mk (odluka "čl. 7 st. 17") .permission true
  (fun s => 1 ≤ s.chair ∧ (1 ≤ s.vacancy ∧ s.days ≤ 90)) [] (.and (yes 0) st12) (.not .always)
  (fun _ => Iff.rfl) exc_none
/-- Odluka čl. 8 st. 6: an acting member without consent, no limit on the term. Allows: appointing without
consent. -/
def odlukaActingMember := mk (odluka "čl. 8 st. 6") .permission true
  (fun s => ¬ 1 ≤ s.chair ∧ 1 ≤ s.noCandidate) [] (.and (.not (yes 0)) (yes 3)) (.not .always)
  (fun _ => Iff.rfl) exc_none

def norms : List (MixedThresholdNorm Appointment Bool Bool O appointments) :=
  [lawChair, lawActingChair, lawMember, odlukaActingChair, odlukaActingMember]

theorem search : checkOverlaps (mixedSchedule O appointments norms) =
    .found [([0, 0, 0, 1], "čl. 66 st. 1", "čl. 8 st. 6"),
            ([0, 0, 0, 1], "čl. 8 st. 6", "čl. 66 st. 1"),
            ([0, 0, 1, 1], "čl. 66 st. 1", "čl. 8 st. 6"),
            ([0, 0, 1, 1], "čl. 8 st. 6", "čl. 66 st. 1"),
            ([0, 91, 0, 1], "čl. 66 st. 1", "čl. 8 st. 6"),
            ([0, 91, 0, 1], "čl. 8 st. 6", "čl. 66 st. 1"),
            ([0, 91, 1, 1], "čl. 66 st. 1", "čl. 8 st. 6"),
            ([0, 91, 1, 1], "čl. 8 st. 6", "čl. 66 st. 1")] := by decide

/-! ### The broad reading of čl. 66 st. 2: čl. 65 st. 12 applies to members too. -/

/-- ZoB čl. 66 st. 2 with čl. 65 st. 12 (broad reading), as the exception of čl. 66 st. 1. -/
def memberActing : Exception Appointment :=
  { source := zob "čl. 66 st. 2 (čl. 65 st. 12)", holds := fun s => 1 ≤ s.vacancy ∧ s.days ≤ 90 }

theorem exc_member (s : Appointment) : (∀ x ∈ [memberActing], ¬ x.holds s) ↔
    ¬ st12.Holds (appointments.read s) := by
  simp only [List.mem_singleton, forall_eq, memberActing, st12, yes, within90, Condition.Holds, Atom.Holds,
    Cmp.Holds, appointments]

/-- ZoB čl. 66 st. 1 (broad reading): no member without consent, unless čl. 65 st. 12 applied to members. -/
def lawMemberBroad := mk (zob "čl. 66 st. 1 (broad)") .duty false (fun s => ¬ 1 ≤ s.chair) [memberActing]
  (.not (yes 0)) st12 (fun _ => Iff.rfl) exc_member
/-- ZoB čl. 66 st. 2 with čl. 65 st. 12 (broad reading): an acting member without consent for up to 90
days. -/
def lawActingMember := mk (zob "čl. 66 st. 2 (čl. 65 st. 12)") .permission true
  (fun s => ¬ 1 ≤ s.chair ∧ (1 ≤ s.vacancy ∧ s.days ≤ 90)) [] (.and (.not (yes 0)) st12) (.not .always)
  (fun _ => Iff.rfl) exc_none

def normsBroad : List (MixedThresholdNorm Appointment Bool Bool O appointments) :=
  [lawChair, lawActingChair, lawMemberBroad, lawActingMember, odlukaActingChair, odlukaActingMember]

theorem search_broad : checkOverlaps (mixedSchedule O appointments normsBroad) =
    .found [([0, 0, 0, 1], "čl. 66 st. 1 (broad)", "čl. 8 st. 6"),
            ([0, 0, 0, 1], "čl. 8 st. 6", "čl. 66 st. 1 (broad)"),
            ([0, 91, 0, 1], "čl. 66 st. 1 (broad)", "čl. 8 st. 6"),
            ([0, 91, 0, 1], "čl. 8 st. 6", "čl. 66 st. 1 (broad)"),
            ([0, 91, 1, 1], "čl. 66 st. 1 (broad)", "čl. 8 st. 6"),
            ([0, 91, 1, 1], "čl. 8 st. 6", "čl. 66 st. 1 (broad)")] := by decide

/-! ### Certificates -/

/-- The constraint between measures: the Odluka's case is a dismissal, so a case of čl. 65 st. 12. -/
def Feasible (s : Appointment) : Prop := 1 ≤ s.noCandidate → 1 ≤ s.vacancy

instance (s : Appointment) : Decidable (Feasible s) := by unfold Feasible; exact inferInstance

/-- The feasible grid points: an acting member after a dismissal with no new candidate, appointed for a
term of 0 days (the representative of every term up to 90 days) and of 91 days. -/
def point : Appointment := appointments.build (Logic.vecFun [0, 0, 1, 1])
def pointBroad : Appointment := appointments.build (Logic.vecFun [0, 91, 1, 1])

/-- The other entries break the constraint (the Odluka's case without a dismissal). -/
theorem points_feasible : Feasible point ∧ Feasible pointBroad ∧
    ¬ Feasible (appointments.build (Logic.vecFun [0, 0, 0, 1])) ∧
    ¬ Feasible (appointments.build (Logic.vecFun [0, 91, 0, 1])) := by decide

/-- **The main reading's feasible entry is a collision**, carried by the library. -/
theorem collide_point : Collide lawMember.norm odlukaActingMember.norm point := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
  simp only [norms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- **The broad reading's feasible entry is a collision**, carried by the library. -/
theorem collide_pointBroad : Collide lawMemberBroad.norm odlukaActingMember.norm pointBroad := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search_broad
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))))
  simp only [normsBroad, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled : ¬ Settled lawMember.norm odlukaActingMember.norm ∧
    ¬ Settled odlukaActingMember.norm lawMember.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem unsettled_broad : ¬ Settled lawMemberBroad.norm odlukaActingMember.norm ∧
    ¬ Settled odlukaActingMember.norm lawMemberBroad.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid points.** -/
theorem genuine : GenuineConflictAt lawMember.norm odlukaActingMember.norm point :=
  BihLaw.Search.Candidate.genuine ⟨point, collide_point⟩ unsettled.1 unsettled.2

theorem genuine_broad : GenuineConflictAt lawMemberBroad.norm odlukaActingMember.norm pointBroad :=
  BihLaw.Search.Candidate.genuine ⟨pointBroad, collide_pointBroad⟩ unsettled_broad.1 unsettled_broad.2

theorem conflict : GenuineConflict lawMember.norm odlukaActingMember.norm := ⟨point, genuine⟩
theorem conflict_broad : GenuineConflict lawMemberBroad.norm odlukaActingMember.norm := ⟨pointBroad, genuine_broad⟩

/-- The whole cell on the main reading: an acting member appointed for any term in the Odluka's case. -/
theorem collide_member (s : Appointment) (hc : s.chair = 0) (hn : 1 ≤ s.noCandidate) :
    Collide lawMember.norm odlukaActingMember.norm s := by
  refine (MixedThresholdNorm.collide_iff lawMember odlukaActingMember s).2 ⟨?_, ?_, rfl⟩ <;>
    simp only [lawMember, odlukaActingMember, mk, Condition.Holds, yes, Atom.Holds, Cmp.Holds,
      appointments, hc, not_true_eq_false, not_false_eq_true, and_true, true_and] <;> omega

/-- On the broad reading: every term over 90 days. -/
theorem collide_member_broad (s : Appointment) (hc : s.chair = 0) (hn : 1 ≤ s.noCandidate) (hd : 90 < s.days) :
    Collide lawMemberBroad.norm odlukaActingMember.norm s := by
  refine (MixedThresholdNorm.collide_iff lawMemberBroad odlukaActingMember s).2 ⟨?_, ?_, rfl⟩ <;>
    simp only [lawMemberBroad, odlukaActingMember, mk, Condition.Holds, st12, within90, yes, Atom.Holds,
      Cmp.Holds, appointments, hc, not_true_eq_false, not_false_eq_true, and_true, true_and] <;> omega

/-- A typical case: an acting member appointed for six months (182 days) after a dismissal. -/
def sixMonths : Appointment := ⟨0, 182, 1, 1⟩

theorem genuine_sixMonths : GenuineConflictAt lawMemberBroad.norm odlukaActingMember.norm sixMonths :=
  BihLaw.Search.Candidate.genuine ⟨sixMonths, collide_member_broad sixMonths rfl (by decide) (by decide)⟩
    unsettled_broad.1 unsettled_broad.2

/-! ### Repaired controls -/

/-- Main reading: the last sentence of Odluka čl. 8 st. 6 deleted (the remaining members take over the
duties, as its second sentence provides). -/
def repairedNorms : List (MixedThresholdNorm Appointment Bool Bool O appointments) :=
  [lawChair, lawActingChair, lawMember, odlukaActingChair]

theorem repaired_check : checkOverlaps (mixedSchedule O appointments repairedNorms) = .none := by decide

theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_check

/-- Broad reading: Odluka čl. 8 st. 6 with the acting member's term capped at 90 days (its case is a
dismissal, so the dismissal is written out). -/
def odlukaActingMember90 := mk (odluka "čl. 8 st. 6 (repaired)") .permission true
  (fun s => ¬ 1 ≤ s.chair ∧ (1 ≤ s.noCandidate ∧ (1 ≤ s.vacancy ∧ s.days ≤ 90))) []
  (.and (.not (yes 0)) (.and (yes 3) st12)) (.not .always) (fun _ => Iff.rfl) exc_none

def repairedNormsBroad : List (MixedThresholdNorm Appointment Bool Bool O appointments) :=
  [lawChair, lawActingChair, lawMemberBroad, lawActingMember, odlukaActingChair, odlukaActingMember90]

theorem repaired_broad_check : checkOverlaps (mixedSchedule O appointments repairedNormsBroad) = .none := by
  decide

theorem repaired_broad : ∀ a ∈ repairedNormsBroad, ∀ b ∈ repairedNormsBroad, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_broad_check

end BihLaw.Benchmark.Bih0102
