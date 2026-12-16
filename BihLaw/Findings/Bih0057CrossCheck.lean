import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0057, cross-check (MH-278)

Second formalization, written without reading `BihLaw.Findings.Bih0057` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-radu/articles.jsonl`.

Zakon o radu of Republika Srpska (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka
Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26; amendments
applied by hand, see the corpus meta: 66/18 had changed the base of st. 2 to "prosječne mjesečne
plate nakon oporezivanja", 119/21 čl. 15 put back "neto prosječne mjesečne plate"), čl. 194
("5. Otpremnina"):

* st. 1: "Radniku koji je zaključio ugovor o radu na neodređeno vrijeme, a kojem radni odnos
  prestaje otkazom ugovora o radu od strane poslodavca, nakon najmanje dvije godine neprekidnog
  rada kod poslodavca, poslodavac je dužan da isplati otpremninu, osim ako mu radni odnos prestaje
  otkazom ugovora o radu u slučajevima iz člana 179. stav 1. t. 2) i 5) i st. 2. i 3. istog člana
  ovog zakona."
* st. 2: "Visina otpremnine iz stava 1. ovog člana utvrđuje se opštim aktom i ugovorom o radu i
  zavisi od dužine rada radnika kod poslodavca, a iznosi najmanje u visini jedne trećine neto
  prosječne mjesečne plate radnika isplaćene u posljednja tri mjeseca prije prestanka ugovora o
  radu, za svaku navršenu godinu rada kod poslodavca."
* st. 3: "Otpremnina iz stava 2. ovog člana ne može biti veća od šest prosječnih mjesečnih plata
  isplaćenih radniku u posljednja tri mjeseca prije prestanka ugovora o radu."
* st. 4: "Izuzetno od stava 2. ovog člana, poslodavac i radnik se mogu sporazumjeti da se radniku
  obezbijedi neki drugi vid naknade umjesto otpremnine." (an `Exception` to st. 2)

Read with čl. 121 st. 1 and 3: "Plata … sastoji se od osnovne plate i uvećanja plate …, poreza na
dohodak i doprinosa" and "Plata iz stava 1. ovog člana umanjena za porez na dohodak i doprinose je
neto plata radnika". The act calls the gross pay "plata" and the net pay "neto plata". Also čl. 1,
2 and 5 (scope; radnik, poslodavac), čl. 179 (the grounds of dismissal) and čl. 118 (a double
severance for an injured worker, "bez obzira na vrijeme", not modelled).

**The collision.** A worker on an indefinite contract, dismissed by the employer for economic
reasons (čl. 179 st. 1 t. 3, not an excluded ground), after 40 completed years with that employer,
all uninterrupted, with no agreement on another form of compensation. St. 2 requires a severance
of at least 40 × ⅓ = 13⅓ average net monthly pays; st. 3 forbids more than 6 average monthly pays.
With an average net pay of 1,000 KM and an average gross pay of 1,600 KM, the floor is 13,333.33 KM
and the ceiling 9,600 KM: no amount honours both (`conflict`). Both paragraphs are of one act,
speak of the same severance ("Otpremnina iz stava 2") with the same conditions, and neither has a
priority clause, so no rule settles it.

**Readings.**

* The base of st. 3. Read as the act defines its words (čl. 121), "šest prosječnih mjesečnih
  plata" is six **gross** average pays while st. 2 counts **net** pays. Then the two collide
  exactly when years × net > 18 × gross (`collide_iff`): not after 18 years for everyone, as the
  claim says, but after 18 × gross/net years. The tax and contribution rates that fix gross/net are
  in other laws, not in `corpus/` and not read; the witness's ratio of 1.6 is an assumption. A
  40-year worker escapes the collision only if gross pay exceeds net pay by more than 122%
  (gross > 40/18 × net). If st. 3 is read with the same net base as st. 2 (`netCap`), they collide
  for every worker with at least 19 completed years (`collide_net_iff`), the claim's "after 18
  years".
* Years: st. 2 counts "svaku navršenu godinu rada kod poslodavca" (completed years with this
  employer, not necessarily uninterrupted); st. 1 needs at least two uninterrupted. The witness has
  40 uninterrupted years, which meets both.
* Amounts are in fenings (1 KM = 100 fenings); "jedne trećine … za svaku navršenu godinu" is
  compared exactly: 3 × amount ≥ years × net.
-/

namespace BihLaw.Findings.Bih0057CrossCheck

open BihLaw

/-- A termination of employment.

* `indefiniteContract`: ugovor o radu na neodređeno vrijeme (st. 1).
* `dismissedByEmployer`: the employment ends by the employer's otkaz (st. 1).
* `excludedGround`: the otkaz is on a ground of čl. 179 st. 1 t. 2) or 5), st. 2 or st. 3 (st. 1,
  "osim ako").
* `uninterruptedYears`: years of uninterrupted work with the employer (st. 1, "najmanje dvije
  godine").
* `completedYears`: completed years of work with the employer (st. 2).
* `avgNetPay`: the worker's average net monthly pay paid in the last three months before the
  contract ended, in fenings (st. 2; čl. 121 st. 3).
* `avgPay`: the average monthly pay (plata, gross, čl. 121 st. 1) paid to the worker in the same
  three months, in fenings (st. 3).
* `otherCompensationAgreed`: employer and worker agreed on another form of compensation instead of
  severance (st. 4). -/
structure Termination where
  indefiniteContract : Bool
  dismissedByEmployer : Bool
  excludedGround : Bool
  uninterruptedYears : Nat
  completedYears : Nat
  avgNetPay : Nat
  avgPay : Nat
  otherCompensationAgreed : Bool
  deriving Repr, DecidableEq

/-! The conduct is the severance paid, in fenings (`Nat`). -/

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- The conditions of st. 1, which st. 2 ("Visina otpremnine iz stava 1") and st. 3 ("Otpremnina iz
stava 2") take over. -/
def severanceDue (t : Termination) : Prop :=
  t.indefiniteContract = true ∧ t.dismissedByEmployer = true ∧ t.excludedGround = false ∧
    2 ≤ t.uninterruptedYears

/-- St. 4: "Izuzetno od stava 2. ovog člana, poslodavac i radnik se mogu sporazumjeti da se radniku
obezbijedi neki drugi vid naknade umjesto otpremnine." -/
def otherCompensation : Exception Termination :=
  { source := src "čl. 194 st. 4", holds := fun t => t.otherCompensationAgreed = true }

/-- St. 1-2. Conditions: those of st. 1 (`severanceDue`), unless st. 4's agreement was made.
Duty: the severance "iznosi najmanje u visini jedne trećine neto prosječne mjesečne plate radnika
isplaćene u posljednja tri mjeseca prije prestanka ugovora o radu, za svaku navršenu godinu rada
kod poslodavca". -/
def floor : Norm Termination Nat :=
  { source := src "čl. 194 st. 1-2",
    scope := severanceDue,
    exceptions := [otherCompensation],
    deontic := .duty fun t a => t.completedYears * t.avgNetPay ≤ 3 * a }

/-- St. 3. Conditions: the severance of st. 2 (so those of st. 1). Duty: it "ne može biti veća od
šest prosječnih mjesečnih plata isplaćenih radniku u posljednja tri mjeseca", plata read as gross
pay (čl. 121 st. 1). St. 4 is an exception to st. 2 only; where it applies there is no severance to
cap, and the floor norm is defeated anyway. -/
def cap : Norm Termination Nat :=
  { source := src "čl. 194 st. 3",
    scope := severanceDue,
    deontic := .duty fun t a => a ≤ 6 * t.avgPay }

/-- St. 3 read with the net base of st. 2. -/
def netCap : Norm Termination Nat :=
  { cap with deontic := .duty fun t a => a ≤ 6 * t.avgNetPay }

/-- The witness: 40 completed, uninterrupted years; dismissed for economic reasons on an
indefinite contract; average net pay 1,000 KM, average gross pay 1,600 KM; no agreement under
st. 4. Floor 13,333.33 KM, ceiling 9,600 KM. -/
def witness : Termination :=
  { indefiniteContract := true, dismissedByEmployer := true, excludedGround := false,
    uninterruptedYears := 40, completedYears := 40, avgNetPay := 100000, avgPay := 160000,
    otherCompensationAgreed := false }

theorem floor_applies (t : Termination) (h : severanceDue t) (hn : t.otherCompensationAgreed = false) :
    floor.applies t :=
  ⟨h, fun e he => by
    simp [floor] at he
    subst he
    simp [otherCompensation, hn]⟩

/-- Gross-cap reading: once st. 1 applies and no st. 4 agreement was made, the two collide exactly
when years × net pay exceeds 18 × gross pay. -/
theorem collide_iff (t : Termination) (h : severanceDue t) (hn : t.otherCompensationAgreed = false) :
    Collide floor cap t ↔ 18 * t.avgPay < t.completedYears * t.avgNetPay := by
  constructor
  · intro ⟨_, _, hc⟩
    have hc' : ∀ a, ¬ (t.completedYears * t.avgNetPay ≤ 3 * a ∧ a ≤ 6 * t.avgPay) := hc
    have := hc' (6 * t.avgPay)
    omega
  · intro hlt
    refine ⟨floor_applies t h hn, Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro a ⟨h1, h2⟩
    have h1' : t.completedYears * t.avgNetPay ≤ 3 * a := h1
    have h2' : a ≤ 6 * t.avgPay := h2
    omega

/-- Same-base reading: they collide exactly when the worker has at least 19 completed years (and a
positive pay). -/
theorem collide_net_iff (t : Termination) (h : severanceDue t)
    (hn : t.otherCompensationAgreed = false) (hp : 0 < t.avgNetPay) :
    Collide floor netCap t ↔ 19 ≤ t.completedYears := by
  constructor
  · intro ⟨_, _, hc⟩
    have hc' : ∀ a, ¬ (t.completedYears * t.avgNetPay ≤ 3 * a ∧ a ≤ 6 * t.avgNetPay) := hc
    have := hc' (6 * t.avgNetPay)
    apply Classical.byContradiction
    intro hlt
    apply this
    refine ⟨?_, Nat.le_refl _⟩
    have : t.completedYears ≤ 18 := by omega
    have := Nat.mul_le_mul_right t.avgNetPay this
    omega
  · intro h19
    refine ⟨floor_applies t h hn, Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro a ⟨h1, h2⟩
    have h1' : t.completedYears * t.avgNetPay ≤ 3 * a := h1
    have h2' : a ≤ 6 * t.avgNetPay := h2
    have := Nat.mul_le_mul_right t.avgNetPay h19
    omega

/-- Two paragraphs of one act with the same conditions and no clause on priority: no rule settles
either over the other (posterior does not order provisions of one act; neither scope is narrower;
neither yields nor overrides). St. 4's exception is not part of `scope`. -/
theorem unsettled : ¬ Settled floor cap ∧ ¬ Settled cap floor :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness the worker is owed at least 13,333.33 KM by st. 2 and may be paid at most
9,600 KM by st. 3; nothing in the act decides which gives way. -/
theorem conflict : GenuineConflict floor cap :=
  ⟨witness, (collide_iff witness ⟨rfl, rfl, rfl, by decide⟩ rfl).2 (by decide), unsettled⟩

/-- Under the same-base reading too. -/
theorem conflict_net : GenuineConflict floor netCap :=
  ⟨witness, (collide_net_iff witness ⟨rfl, rfl, rfl, by decide⟩ rfl (by decide)).2 (by decide),
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0057CrossCheck
