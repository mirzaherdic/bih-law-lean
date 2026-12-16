import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0098

MH-396 (Lexifina 8g), re-encoding 3 of 3: a certified permission conflict on **a time limit and a
suspensive effect** that turn on the category of the act, encoded afresh from the corpus text into the
threshold grid's permission adapter, written before the existing modules of BIH-0098 were opened.

Acts read (`corpus/fbih/zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine`,
`corpus/fbih/odluka-o-superviziji-banaka-i-postupcima-agencije-za-bankarstvo-federacije-bosne-i-hercegovine`):
Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH 75/17,
published 4. 10. 2017, in force on the eighth day, čl. 54), every article; the Agency's Odluka o superviziji
banaka i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH
90/17, 94/21, 35/25; 90/17 published 22. 11. 2017, in force on the eighth day, čl. 26), every article; and
Zakon o bankama (27/17, 22/25, 59/26) čl. 6 and čl. 166, which the Odluka implements.

Zakon čl. 12 st. 2: "Protiv akata iz stava (1) ovog člana može se izjaviti žalba u roku 15 dana od dana
dostavljanja akta stranci." St. 3: "Izuzetno, protiv akta Agencije o oduzimanju dozvole, imenovanju
savjetnika, privremenog/eksternog upravnika, posebnog upravnika i likvidatora i razrješenja članova uprave
i nadzornog odbora, te primjene instrumenta restrukturiranja može se izjaviti žalba u roku osam dana od dana
dostavljanja akta stranci." St. 4: "Žalba na akt Agencije ima odloženo dejstvo, osim u slučajevima iz stava
(3) ovog člana kao i u svim drugim slučajevima gdje bi odlaganje izvršenja rješenja moglo imati posljedice
na finansijsku stabilnost u kojim žalba ne odlaže izvršenje rješenja."

Zakon čl. 52: "Postupci koji su započeti, a nisu završeni do dana stupanja na snagu ovog zakona završit će
se po odredbama zakona koji je važio do stupanja na snagu ovog zakona."

Odluka čl. 21 st. 2: "Protiv rješenja iz stava (1) ovog člana Banka može izjaviti žalbu Drugostepenoj
komisiji Agencije u roku od 15 dana od dana dostavljanja rješenja." St. 3: "Izuzetno od stava (2) ovog
člana, protiv rješenja Agencije o oduzimanju dozvole, imenovanju savjetnika, eksternog upravnika, posebnog
upravnika i likvidatora, te primjene instrumenta restrukturiranja, Banka može izjaviti žalbu u roku od 8
dana od dana dostavljanja rješenja." St. 5: "Žalba na rješenje Agencije ima odloženo dejstvo, izuzev u
slučajevima iz stava (3) ovog člana, u kojim žalba ne odlaže izvršenje rješenja."

Odluka čl. 25 st. 2: "Svi postupci nadzora koji su započeti prije stupanja na snagu ove odluke, dovršit će
se prema odredbama Odluke o superviziji banaka i postupcima Agencije … (… broj: 3/03), osim ukoliko nisu u
suprotnosti sa Zakonom."

Kept explicit:
* scope: the Agency, in a supervision procedure, takes a decision ("rješenje", Odluka čl. 21 st. 1; "akt",
  Zakon čl. 12 st. 1) against a bank with its seat in the Federation (Odluka čl. 1 st. 5), and the bank
  appeals to the second-instance commission (Zakon čl. 13). Reading: a decision of Odluka čl. 19 st. 5 (ZoB
  čl. 166 st. 1) that withdraws the consent of members of the management or supervisory board and requires
  their dismissal is the law's "akt Agencije o … razrješenja članova uprave i nadzornog odbora"; the law's
  "privremenog/eksternog upravnika" and the Odluka's "eksternog upravnika" name the same office. Situation
  type restrictions, the same for every norm: the appellant is the bank (the Odluka's "Banka"; the law's
  "stranci" includes it); the last day of each time limit is a working day, so the subsidiary rule of
  administrative procedure on a time limit ending on a day off (Zakon čl. 16) does not arise; for the
  second schedule, the appeal was filed within eight days of delivery (timely under every norm of the
  first) and is pending.
* measures: calendar days from the delivery of the decision to the filing of the appeal (a time limit "od
  dana dostavljanja" starts the day after: within "osam dana" iff `d ≤ 8`, within "15 dana" iff `d ≤ 15`);
  whether the decision is one of the categories **both** acts name (licence revoked, adviser, temporary or
  external manager, special manager or liquidator appointed, restructuring tool applied; 0/1); whether it
  dismisses members of the management or supervisory board (0/1); whether the procedure began before the
  law entered into force (0/1, čl. 52); whether it began before the Odluka entered into force (0/1, čl. 25
  st. 2).
* two conducts, so two schedules on one reading: whether the bank files the appeal on that day
  (`appealNorms`), and whether the decision is executed before the appeal is decided (`effectNorms`).
* norms of the first schedule: each act's st. 2 and st. 3 as a **permission** to appeal within its time
  ("može se izjaviti žalba u roku …"), and, read *a contrario*, a prohibition of a later appeal (a late
  appeal is out of time; citations "(a contrario)"). Each st. 3 is an `Exception` of its st. 2 ("Izuzetno").
* norms of the second schedule: Zakon čl. 12 st. 4 as a **permission** to execute in the cases of st. 3 ("u
  kojim žalba ne odlaže izvršenje rješenja"); Odluka čl. 21 st. 5 as a duty not to execute pending the
  appeal ("ima odloženo dejstvo") outside the cases of its st. 3, and a permission to execute in them. The
  "izuzev"/"osim" clauses are in the same sentence and stay in `scope`.
* left outside the grid: the law's suspensive duty for the other acts (the first words of čl. 12 st. 4)
  carries the alternative "u svim drugim slučajevima gdje bi odlaganje izvršenja rješenja moglo imati
  posljedice na finansijsku stabilnost", an open term (the grid answers `unsupported` for it). It only
  widens the law's permission; leaving it out removes no case from the collision here, which needs the
  st. 3 case alone. Whether the Odluka's st. 5 collides with it for acts outside st. 3 is not searched.
* exceptions read article by article: Zakon čl. 52 for every norm of the law; Odluka čl. 25 st. 2 for every
  norm of the Odluka (the procedure finishes under the replaced decision 3/03). Zakon čl. 16 (administrative
  procedure applies "ako ovim zakonom i drugim propisima nije drugačije određeno") is subsidiary, and ZoB
  čl. 6 st. 2 (the appeal "u skladu sa propisom kojim se reguliše rad Agencije i provedbenim propisima
  Agencije") points to both acts and orders neither; no `yields` is set.
* priority data: law against bylaw; the Odluka's own norms are one act.
* a **constraint between measures**: the law entered into force (12. 10. 2017) before the Odluka (30. 11.
  2017), so a procedure begun before the law began before the Odluka (`beforeLaw ≤ beforeOdluka`).

Results: the first schedule finds Odluka čl. 21 st. 2 against Zakon čl. 12 st. 3 (a contrario) at 9 days
after delivery of a dismissal decision (both orders, one point), the second Zakon čl. 12 st. 4 against
Odluka čl. 21 st. 5 for the same category (both orders, one point). Both points respect the constraint and
are carried by `collide_of_found` to `GenuineConflictAt` (law against bylaw, `unsettled_of_rank_ne`):
`genuine_deadline` (and every day from 9 to 15, `collide_deadline`), `genuine_effect`. A procedure begun
before the law or the Odluka defeats the norms (`exception_beforeOdluka`). Repaired control: the Odluka's
st. 3, and so st. 5, naming the dismissal too is verified clean in both schedules (`repaired_appeal`,
`repaired_effect`).
-/

namespace BihLaw.Benchmark.Bih0098

open BihLaw.Threshold
open BihLaw.Search (Stance)

/-- An appeal of a bank against a decision of the Agency (restrictions in the header). Yes/no fields are
0 (no) or 1 and more (yes). -/
structure Appeal where
  /-- Calendar days from the delivery of the decision to the filing of the appeal. -/
  days : Nat
  /-- The decision is of a category both acts name in their st. 3. -/
  listed : Nat
  /-- The decision dismisses members of the management or supervisory board. -/
  dismissal : Nat
  /-- The procedure began before Zakon o Agenciji 75/17 entered into force (čl. 52). -/
  beforeLaw : Nat
  /-- The procedure began before the Odluka 90/17 entered into force (čl. 25 st. 2). -/
  beforeOdluka : Nat
  deriving DecidableEq, Repr

def flag : String := "da/ne (0/1)"
def day : String := "kalendarski dan"

def appeals : Reading Appeal where
  measures := [{ name := "dana od dostavljanja akta do žalbe", unit := day },
               { name := "akt iz st. 3 oba propisa (dozvola, savjetnik, upravnik, likvidator, restrukturiranje)",
                 unit := flag },
               { name := "akt o razrješenju članova uprave i nadzornog odbora", unit := flag },
               { name := "postupak započet prije stupanja na snagu Zakona (čl. 52)", unit := flag },
               { name := "postupak započet prije stupanja na snagu Odluke (čl. 25 st. 2)", unit := flag }]
  read s i := match i with
    | 0 => s.days
    | 1 => s.listed
    | 2 => s.dismissal
    | 3 => s.beforeLaw
    | 4 => s.beforeOdluka
    | _ => 0
  build x := ⟨x 0, x 1, x 2, x 3, x 4⟩
  read_build x i hi := by
    match i, hi with
    | 0, _ => rfl
    | 1, _ => rfl
    | 2, _ => rfl
    | 3, _ => rfl
    | 4, _ => rfl
    | n + 5, hi => simp at hi; omega

def yes (i : Nat) : Condition := .atom (.cmp i .ge 1 flag)
def daysLe (k : Nat) : Condition := .atom (.cmp 0 .le k day)
def daysGt (k : Nat) : Condition := .atom (.cmp 0 .gt k day)
/-- The cases of the law's st. 3: a category both acts name, or a dismissal. -/
def lawCase : Condition := .or (yes 1) (yes 2)

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o superviziji banaka i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 90/17, 94/21, 35/25", article }

abbrev O := PermOutcomes.exact Bool

/-- Zakon čl. 52 (quoted in the header). -/
def beforeLaw : Exception Appeal := { source := zakon "čl. 52", holds := fun s => 1 ≤ s.beforeLaw }
/-- Odluka čl. 25 st. 2 (quoted in the header). -/
def beforeOdluka : Exception Appeal := { source := odluka "čl. 25 st. 2", holds := fun s => 1 ≤ s.beforeOdluka }
/-- Zakon čl. 12 st. 3 as the exception of st. 2 ("Izuzetno"). -/
def lawSt3 : Exception Appeal :=
  { source := zakon "čl. 12 st. 3", holds := fun s => 1 ≤ s.listed ∨ 1 ≤ s.dismissal }
/-- Odluka čl. 21 st. 3 as the exception of st. 2 ("Izuzetno od stava (2)"). -/
def odlukaSt3 : Exception Appeal := { source := odluka "čl. 21 st. 3", holds := fun s => 1 ≤ s.listed }

/-- A norm of either act on the grid: its own conditions `c` (= `p`), its exceptions as a condition `e`
(= `q`), its stance and outcome. -/
def mk (src : Source) (st : Stance) (out : Bool) (p : Appeal → Prop) (excs : List (Exception Appeal))
    (c e : Condition) (hp : ∀ s, p s ↔ c.Holds (appeals.read s))
    (he : ∀ s, (∀ x ∈ excs, ¬ x.holds s) ↔ ¬ e.Holds (appeals.read s)) :
    MixedThresholdNorm Appeal Bool Bool O appeals where
  norm := { source := src, scope := p, exceptions := excs, deontic := st.deontic fun _ c => c = out }
  when := .and c (.not e)
  stance := st
  out := out
  applies_iff s := by
    show (p s ∧ ∀ x ∈ excs, ¬ x.holds s) ↔ (c.Holds (appeals.read s) ∧ ¬ e.Holds (appeals.read s))
    rw [hp, he]
  deontic_eq := rfl

theorem exc_law (s : Appeal) : (∀ x ∈ [lawSt3, beforeLaw], ¬ x.holds s) ↔
    ¬ (Condition.or lawCase (yes 3)).Holds (appeals.read s) := by
  simp only [List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq,
    lawSt3, beforeLaw, lawCase, yes, Condition.Holds, Atom.Holds, Cmp.Holds, appeals, not_or]

theorem exc_lawOnly (s : Appeal) : (∀ x ∈ [beforeLaw], ¬ x.holds s) ↔ ¬ (yes 3).Holds (appeals.read s) := by
  simp only [List.mem_singleton, forall_eq, beforeLaw, yes, Condition.Holds, Atom.Holds, Cmp.Holds, appeals]

theorem exc_odluka (s : Appeal) : (∀ x ∈ [odlukaSt3, beforeOdluka], ¬ x.holds s) ↔
    ¬ (Condition.or (yes 1) (yes 4)).Holds (appeals.read s) := by
  simp only [List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq,
    odlukaSt3, beforeOdluka, yes, Condition.Holds, Atom.Holds, Cmp.Holds, appeals, not_or]

theorem exc_odlukaOnly (s : Appeal) : (∀ x ∈ [beforeOdluka], ¬ x.holds s) ↔
    ¬ (yes 4).Holds (appeals.read s) := by
  simp only [List.mem_singleton, forall_eq, beforeOdluka, yes, Condition.Holds, Atom.Holds, Cmp.Holds, appeals]

/-! ### First schedule: the time to appeal. Conduct: the bank files its appeal on that day (`true`). -/

/-- Zakon čl. 12 st. 2: may appeal within 15 days. -/
def lawSt2 := mk (zakon "čl. 12 st. 2") .permission true (fun s => s.days ≤ 15) [lawSt3, beforeLaw]
  (daysLe 15) (.or lawCase (yes 3)) (fun _ => Iff.rfl) exc_law
/-- Zakon čl. 12 st. 2 (a contrario): no appeal after 15 days. -/
def lawSt2Late := mk (zakon "čl. 12 st. 2 (a contrario)") .duty false (fun s => 15 < s.days)
  [lawSt3, beforeLaw] (daysGt 15) (.or lawCase (yes 3)) (fun _ => Iff.rfl) exc_law
/-- Zakon čl. 12 st. 3: in its cases, may appeal within eight days. -/
def lawSt3Perm := mk (zakon "čl. 12 st. 3") .permission true
  (fun s => s.days ≤ 8 ∧ (1 ≤ s.listed ∨ 1 ≤ s.dismissal)) [beforeLaw]
  (.and (daysLe 8) lawCase) (yes 3) (fun _ => Iff.rfl) exc_lawOnly
/-- Zakon čl. 12 st. 3 (a contrario): in its cases, no appeal after eight days. -/
def lawSt3Late := mk (zakon "čl. 12 st. 3 (a contrario)") .duty false
  (fun s => 8 < s.days ∧ (1 ≤ s.listed ∨ 1 ≤ s.dismissal)) [beforeLaw]
  (.and (daysGt 8) lawCase) (yes 3) (fun _ => Iff.rfl) exc_lawOnly
/-- Odluka čl. 21 st. 2: the bank may appeal within 15 days. -/
def odlukaSt2 := mk (odluka "čl. 21 st. 2") .permission true (fun s => s.days ≤ 15)
  [odlukaSt3, beforeOdluka] (daysLe 15) (.or (yes 1) (yes 4)) (fun _ => Iff.rfl) exc_odluka
/-- Odluka čl. 21 st. 2 (a contrario): no appeal after 15 days. -/
def odlukaSt2Late := mk (odluka "čl. 21 st. 2 (a contrario)") .duty false (fun s => 15 < s.days)
  [odlukaSt3, beforeOdluka] (daysGt 15) (.or (yes 1) (yes 4)) (fun _ => Iff.rfl) exc_odluka
/-- Odluka čl. 21 st. 3: in its cases (no dismissal among them), may appeal within 8 days. -/
def odlukaSt3Perm := mk (odluka "čl. 21 st. 3") .permission true (fun s => s.days ≤ 8 ∧ 1 ≤ s.listed)
  [beforeOdluka] (.and (daysLe 8) (yes 1)) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly
/-- Odluka čl. 21 st. 3 (a contrario): in its cases, no appeal after 8 days. -/
def odlukaSt3Late := mk (odluka "čl. 21 st. 3 (a contrario)") .duty false (fun s => 8 < s.days ∧ 1 ≤ s.listed)
  [beforeOdluka] (.and (daysGt 8) (yes 1)) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly

def appealNorms : List (MixedThresholdNorm Appeal Bool Bool O appeals) :=
  [lawSt2, lawSt2Late, lawSt3Perm, lawSt3Late, odlukaSt2, odlukaSt2Late, odlukaSt3Perm, odlukaSt3Late]

theorem search_appeal : checkOverlaps (mixedSchedule O appeals appealNorms) =
    .found [([9, 0, 1, 0, 0], "čl. 12 st. 3 (a contrario)", "čl. 21 st. 2"),
            ([9, 0, 1, 0, 0], "čl. 21 st. 2", "čl. 12 st. 3 (a contrario)")] := by decide

/-! ### Second schedule: the suspensive effect. Conduct: the decision is executed before the appeal is
decided (`true`). -/

/-- Zakon čl. 12 st. 4: in the cases of st. 3 the appeal does not stay execution. Allows: executing. -/
def lawSt4 := mk (zakon "čl. 12 st. 4") .permission true (fun s => 1 ≤ s.listed ∨ 1 ≤ s.dismissal)
  [beforeLaw] lawCase (yes 3) (fun _ => Iff.rfl) exc_lawOnly
/-- Odluka čl. 21 st. 5: the appeal stays execution, "izuzev u slučajevima iz stava (3)". Compliant: not
executing. -/
def odlukaSt5 := mk (odluka "čl. 21 st. 5") .duty false (fun s => ¬ 1 ≤ s.listed) [beforeOdluka]
  (.not (yes 1)) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly
/-- Odluka čl. 21 st. 5, its second limb: in the cases of st. 3 the appeal does not stay execution. -/
def odlukaSt5Exec := mk (odluka "čl. 21 st. 5 (izuzev)") .permission true (fun s => 1 ≤ s.listed)
  [beforeOdluka] (yes 1) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly

def effectNorms : List (MixedThresholdNorm Appeal Bool Bool O appeals) := [lawSt4, odlukaSt5, odlukaSt5Exec]

theorem search_effect : checkOverlaps (mixedSchedule O appeals effectNorms) =
    .found [([0, 0, 1, 0, 0], "čl. 12 st. 4", "čl. 21 st. 5"),
            ([0, 0, 1, 0, 0], "čl. 21 st. 5", "čl. 12 st. 4")] := by decide

/-! ### Certificates -/

/-- The constraint between measures: a procedure begun before the law began before the Odluka. -/
def Feasible (s : Appeal) : Prop := (1 ≤ s.beforeLaw → 1 ≤ s.beforeOdluka)

instance (s : Appeal) : Decidable (Feasible s) := by unfold Feasible; exact inferInstance

def pointDeadline : Appeal := appeals.build (Logic.vecFun [9, 0, 1, 0, 0])
def pointEffect : Appeal := appeals.build (Logic.vecFun [0, 0, 1, 0, 0])

theorem points_feasible : Feasible pointDeadline ∧ Feasible pointEffect := by decide

/-- **The first schedule's entry is a collision**, carried by the library. -/
theorem collide_deadline_point : Collide lawSt3Late.norm odlukaSt2.norm pointDeadline := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search_appeal (List.Mem.head _)
  simp only [appealNorms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hb with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- **The second schedule's entry is a collision**, carried by the library. -/
theorem collide_effect_point : Collide lawSt4.norm odlukaSt5.norm pointEffect := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ := MixedThresholdNorm.collide_of_found search_effect (List.Mem.head _)
  simp only [effectNorms, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- Law against bylaw, neither yielding: never settled (`unsettled_of_rank_ne`). -/
theorem unsettled_deadline : ¬ Settled lawSt3Late.norm odlukaSt2.norm ∧ ¬ Settled odlukaSt2.norm lawSt3Late.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem unsettled_effect : ¬ Settled lawSt4.norm odlukaSt5.norm ∧ ¬ Settled odlukaSt5.norm lawSt4.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine at the grid points.** -/
theorem genuine_deadline : GenuineConflictAt lawSt3Late.norm odlukaSt2.norm pointDeadline :=
  BihLaw.Search.Candidate.genuine ⟨pointDeadline, collide_deadline_point⟩ unsettled_deadline.1
    unsettled_deadline.2

theorem genuine_effect : GenuineConflictAt lawSt4.norm odlukaSt5.norm pointEffect :=
  BihLaw.Search.Candidate.genuine ⟨pointEffect, collide_effect_point⟩ unsettled_effect.1 unsettled_effect.2

theorem conflict_deadline : GenuineConflict lawSt3Late.norm odlukaSt2.norm := ⟨pointDeadline, genuine_deadline⟩
theorem conflict_effect : GenuineConflict lawSt4.norm odlukaSt5.norm := ⟨pointEffect, genuine_effect⟩

/-- The whole cell: an appeal against a dismissal filed on any day from the 9th to the 15th after delivery,
in a procedure begun after both acts entered into force. -/
theorem collide_deadline (s : Appeal) (h₁ : 8 < s.days) (h₂ : s.days ≤ 15) (hl : s.listed = 0)
    (hd : 1 ≤ s.dismissal) (hb₁ : s.beforeLaw = 0) (hb₂ : s.beforeOdluka = 0) :
    Collide lawSt3Late.norm odlukaSt2.norm s := by
  refine (MixedThresholdNorm.collide_iff lawSt3Late odlukaSt2 s).2 ⟨?_, ?_, rfl⟩ <;>
    simp only [lawSt3Late, odlukaSt2, mk, Condition.Holds, daysGt, daysLe, lawCase, yes, Atom.Holds,
      Cmp.Holds, appeals] <;> omega

/-- A procedure begun before the Odluka entered into force: čl. 25 st. 2 defeats the Odluka's norm. -/
theorem exception_beforeOdluka : ¬ GenuineConflictAt lawSt3Late.norm odlukaSt2.norm ⟨9, 0, 1, 0, 1⟩ :=
  not_genuine_of_defeated (.inr ⟨beforeOdluka, List.Mem.tail _ (List.Mem.head _), show 1 ≤ 1 by decide⟩)

/-! ### Repaired control: the Odluka's st. 3 names the dismissal too (as the law's st. 3 does), and so
st. 5 follows it. -/

def odlukaSt3R : Exception Appeal :=
  { source := odluka "čl. 21 st. 3 (repaired)", holds := fun s => 1 ≤ s.listed ∨ 1 ≤ s.dismissal }

theorem exc_odlukaR (s : Appeal) : (∀ x ∈ [odlukaSt3R, beforeOdluka], ¬ x.holds s) ↔
    ¬ (Condition.or lawCase (yes 4)).Holds (appeals.read s) := by
  simp only [List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq,
    odlukaSt3R, beforeOdluka, lawCase, yes, Condition.Holds, Atom.Holds, Cmp.Holds, appeals, not_or]

def odlukaSt2R := mk (odluka "čl. 21 st. 2 (repaired)") .permission true (fun s => s.days ≤ 15)
  [odlukaSt3R, beforeOdluka] (daysLe 15) (.or lawCase (yes 4)) (fun _ => Iff.rfl) exc_odlukaR
def odlukaSt2LateR := mk (odluka "čl. 21 st. 2 (a contrario, repaired)") .duty false (fun s => 15 < s.days)
  [odlukaSt3R, beforeOdluka] (daysGt 15) (.or lawCase (yes 4)) (fun _ => Iff.rfl) exc_odlukaR
def odlukaSt3PermR := mk (odluka "čl. 21 st. 3 (repaired)") .permission true
  (fun s => s.days ≤ 8 ∧ (1 ≤ s.listed ∨ 1 ≤ s.dismissal)) [beforeOdluka]
  (.and (daysLe 8) lawCase) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly
def odlukaSt3LateR := mk (odluka "čl. 21 st. 3 (a contrario, repaired)") .duty false
  (fun s => 8 < s.days ∧ (1 ≤ s.listed ∨ 1 ≤ s.dismissal)) [beforeOdluka]
  (.and (daysGt 8) lawCase) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly
def odlukaSt5R := mk (odluka "čl. 21 st. 5 (repaired)") .duty false
  (fun s => ¬ (1 ≤ s.listed ∨ 1 ≤ s.dismissal)) [beforeOdluka]
  (.not lawCase) (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly
def odlukaSt5ExecR := mk (odluka "čl. 21 st. 5 (izuzev, repaired)") .permission true
  (fun s => 1 ≤ s.listed ∨ 1 ≤ s.dismissal) [beforeOdluka] lawCase (yes 4) (fun _ => Iff.rfl) exc_odlukaOnly

def repairedAppealNorms : List (MixedThresholdNorm Appeal Bool Bool O appeals) :=
  [lawSt2, lawSt2Late, lawSt3Perm, lawSt3Late, odlukaSt2R, odlukaSt2LateR, odlukaSt3PermR, odlukaSt3LateR]

def repairedEffectNorms : List (MixedThresholdNorm Appeal Bool Bool O appeals) :=
  [lawSt4, odlukaSt5R, odlukaSt5ExecR]

theorem repaired_appeal_check : checkOverlaps (mixedSchedule O appeals repairedAppealNorms) = .none := by
  decide

theorem repaired_effect_check : checkOverlaps (mixedSchedule O appeals repairedEffectNorms) = .none := by
  decide

/-- The repaired schedules: no two of the norms collide in any situation, for any values. -/
theorem repaired_appeal : ∀ a ∈ repairedAppealNorms, ∀ b ∈ repairedAppealNorms, ∀ s,
    ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_appeal_check

theorem repaired_effect : ∀ a ∈ repairedEffectNorms, ∀ b ∈ repairedEffectNorms, ∀ s,
    ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision repaired_effect_check

end BihLaw.Benchmark.Bih0098
