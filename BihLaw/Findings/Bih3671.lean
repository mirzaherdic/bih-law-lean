import BihLaw.Defeasible

/-!
# BIH-3671: how long work for a humanitarian or community purpose lasts beside intensified supervision (RS law on children and juveniles in criminal proceedings čl. 35 st. 5 against čl. 40 st. 2)

Formalized in MH-2652. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (Službeni glasnik Republike Srpske 13/10, 61/13, 68/20):
* čl. 35 st. 2 г) (Latin g): the obligation 'да се укључи у рад хуманитарних организација или послове социјалног, локалног или еколошког садржаја'.
* čl. 35 st. 5: 'У оквиру обавезе из става 2. тачка г) овог члана, малољетник може радити највише 120 часова у периоду од шест мјесеци, колико
  може трајати ова посебна обавеза, …'
* čl. 40 st. 1: with a measure of intensified supervision (čl. 37, 38, 39) the court may set 'једну или више посебних обавеза из члана 35.'.
* čl. 40 st. 2: 'Посебне обавезе из члана 35. став 2. т. од в) до и) овог закона трају колико и изречена мјера појачаног надзора, с тим да суд
  може у том времену измијенити или обуставити обавезе које је изрекао.'
* čl. 37 st. 4, 38 st. 2, 39 st. 4: the supervision lasts 'најмање шест мјесеци, а највише (најдуже) двије године'.

**The court's power to change or stop** (čl. 40 st. 2, second half; also čl. 35 st. 7 and čl. 45) is an `Exception`: once used, čl. 40 st. 2 no longer
keeps the obligation running and nothing collides (`no_collision_once_stopped`). It is a power, so the case where the court has not used it remains; and
čl. 40 st. 2 read as only allowing the obligation to run on still collides with the six months (`conflict_as_permission`).

**Reading.** The six months of čl. 35 st. 5 are a rule on the obligation wherever it is imposed. If čl. 40 st. 2 took them over with the obligation, nothing
would collide (`no_conflict_if_limit_taken_over`); but its range of items, в) to и), takes in this one and leaves out only the first two.
-/

namespace BihLaw.Findings.Bih3671

open BihLaw

/-- The items of čl. 35 st. 2, in the order of the Cyrillic alphabet: а, б, в, г, д, ђ, е, ж, з, и. -/
inductive Item where
  | a | b | v | g | d | dj | e | zh | z | i
  deriving DecidableEq

/-- A special obligation of čl. 35 st. 2 at a moment after it was imposed. -/
structure Obligation where
  item : Item
  /-- the month since it was imposed that is running: 7 once six months have passed -/
  month : Nat
  /-- the length in months of the intensified supervision (čl. 37, 38 or 39) it was set with under čl. 40 st. 1; `none` if imposed alone -/
  supervision : Option Nat
  /-- the court has changed or stopped it -/
  stopped : Bool

/-- Whether the obligation is treated as running, so that the juvenile is held to the work in that month. -/
structure Conduct where
  running : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- Čl. 35 st. 5 (quoted above). Condition: the obligation of item г) (Latin g). After six months it does not run. -/
def sixMonths : Norm Obligation Conduct :=
  { source := src "čl. 35 st. 5"
    scope := fun s => s.item = .g
    deontic := .duty fun s c => 6 < s.month → c.running = false }

/-- Čl. 40 st. 2 (quoted above). Conditions: an obligation of items в) to и), set with intensified supervision of six months to two years that still
lasts. It runs. Exception: the court has changed or stopped it. -/
def asLongAsSupervision : Norm Obligation Conduct :=
  { source := src "čl. 40 st. 2"
    scope := fun s => s.item ≠ .a ∧ s.item ≠ .b ∧ ∃ n, s.supervision = some n ∧ 6 ≤ n ∧ n ≤ 24 ∧ s.month ≤ n
    exceptions := [{ source := src "čl. 40 st. 2", holds := fun s => s.stopped = true }]
    deontic := .duty fun _ c => c.running = true }

/-- The work of item г) (Latin g), set with supervision of one year, in the seventh month; the court has not stopped it. -/
def witness : Obligation := ⟨.g, 7, some 12, false⟩

theorem witness_sixMonths : sixMonths.applies witness :=
  Norm.applies_of_no_exceptions rfl rfl

theorem witness_scope : asLongAsSupervision.scope witness :=
  ⟨by decide, by decide, 12, rfl, by decide, by decide, by decide⟩

/-- The work imposed alone: only čl. 35 st. 5. -/
theorem not_narrower_work : ¬ MoreSpecific sixMonths asLongAsSupervision :=
  not_moreSpecific_of (t := ⟨.g, 1, none, false⟩) rfl (fun ⟨_, _, _, hn, _⟩ => nomatch hn)

/-- Another obligation beside supervision: only čl. 40 st. 2. -/
theorem not_narrower_beside : ¬ MoreSpecific asLongAsSupervision sixMonths :=
  not_moreSpecific_of (t := ⟨.v, 1, some 12, false⟩)
    ⟨by decide, by decide, 12, rfl, by decide, by decide, by decide⟩ (fun h => nomatch h)

/-- The witness is in the seventh month of a year of supervision, with the work of item г) (Latin g) set beside it. By čl. 35 st. 5 the obligation has run
out, by čl. 40 st. 2 it goes on to the end of the year. One act; čl. 35 st. 5 also covers the work imposed alone, čl. 40 st. 2 also the other items, so
neither is the special one. -/
theorem conflict : GenuineConflict sixMonths asLongAsSupervision := by
  refine ⟨witness, ⟨witness_sixMonths, ⟨witness_scope, ?_⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl not_narrower_work not_narrower_beside
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [asLongAsSupervision, witness]
  · intro c ⟨h₁, h₂⟩
    exact Bool.false_ne_true ((h₁ (by decide)).symm.trans h₂)

/-- Once the court has stopped the obligation, čl. 40 st. 2 no longer keeps it running. -/
theorem no_collision_once_stopped (s : Obligation) (h : s.stopped = true) :
    ¬ Collide sixMonths asLongAsSupervision s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-! ## Other readings -/

/-- Čl. 40 st. 2 as only allowing the obligation to run as long as the supervision, which the court may cut short: it still allows the seventh month,
which čl. 35 st. 5 does not. -/
theorem conflict_as_permission :
    GenuineConflict
      { asLongAsSupervision with deontic := .permission fun _ _ => True } sixMonths := by
  refine ⟨witness, ⟨⟨witness_scope, ?_⟩, witness_sixMonths, ⟨true⟩, trivial, ?_⟩,
    unsettled_within_act_of_incomparable rfl not_narrower_beside not_narrower_work
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [asLongAsSupervision, witness]
  · intro h
    exact Bool.false_ne_true (h (by decide)).symm

/-- The reading not taken: čl. 40 st. 2 takes the six months over with the obligation. Then nothing collides. -/
theorem no_conflict_if_limit_taken_over :
    ¬ GenuineConflict sixMonths
      { asLongAsSupervision with
        exceptions := asLongAsSupervision.exceptions ++
          [⟨src "čl. 35 st. 5", fun s => s.item = .g ∧ 6 < s.month⟩] } := by
  intro ⟨s, ⟨ha, hb, hc⟩, _⟩
  have hm : ¬ 6 < s.month := fun h => hb.2 _ (List.mem_append_right _ (List.mem_singleton.2 rfl)) ⟨ha.1, h⟩
  exact hc ⟨true⟩ ⟨fun h => absurd h hm, rfl⟩

end BihLaw.Findings.Bih3671
