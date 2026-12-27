import BihLaw.Defeasible

/-!
# BIH-3920: the pre-emptive right to new shares of a Brčko joint-stock company: 15 days from the notice (Zakon o preduzećima čl. 253 st. 1) vs a notice published at least 30 days before the time ends (čl. 253 st. 2)

Zakon o preduzećima Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 49/11, 11/20. Formalized in MH-2603.

* čl. 253 st. 1: 'Postojeći dioničari imaju pravo preče kupovine kod upisa novih dionica, srazmjerno njihovim postojećim udjelima u osnovnom kapitalu, samo ako se ulozi za nove dionice uplaćuju u novcu. Ovo pravo se ostvaruje u roku od petnaest (15) dana od obavještenja o tom pravu.'
* čl. 253 st. 2: 'Uprava će objaviti obavještenje o vrijednosti dionica nove emisije i rok za ostvarivanje prava preče kupovine u najmanje dva dnevna lista dostupna na području Brčko distrikta BiH najkasnije trideset (30) dana prije isteka roka za korištenje tog prava.'
* čl. 253 st. 3: 'Pravo preče kupovine može biti djelimično ili u cijelosti uskraćeno u odluci o povećanju osnovnog kapitala.' Written as an exception of both paragraphs; only a complete exclusion is modelled.

**The reading.** 'Obavještenje o tom pravu' (st. 1) is the notice of st. 2: the article knows no other, and st. 2 puts into it the time for using the right (`Notice.published`). This is an inference. If a second, personal notice to the shareholder starts the 15 days, both paragraphs can be
met (`no_collision_if_personal`). So can they if the 15 days are only the shortest time (`no_collision_if_minimum`); but st. 1 says that the right 'se ostvaruje u roku od', not 'najmanje'.
-/

namespace BihLaw.Findings.Bih3920

open BihLaw

/-- An issue of new shares by a joint-stock company with existing shareholders. -/
structure Issue where
  /-- the contributions for the new shares are paid in cash (st. 1) -/
  cash : Bool
  /-- the decision on the increase excludes the right completely (st. 3) -/
  excluded : Bool

/-- What the management arranges; days counted from any fixed day. -/
structure Timetable where
  /-- the day the notice is published in the newspapers -/
  published : Nat
  /-- the day a separate, personal notice reaches the shareholder, if one is sent -/
  personal : Nat
  /-- the last day for using the right -/
  lastDay : Nat

/-- Which notice starts the 15 days of st. 1. -/
inductive Notice where
  | published
  | personal

def Notice.day : Notice → Timetable → Nat
  | .published, t => t.published
  | .personal, t => t.personal

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

/-- Čl. 253 st. 3 (quoted above). -/
def exclusion : Exception Issue := { source := src "čl. 253 st. 3", holds := fun s => s.excluded = true }

/-- Čl. 253 st. 1. Condition: the new shares are paid in cash. Compliant: the time ends on the fifteenth day from the notice. -/
def fifteenDays (r : Notice) : Norm Issue Timetable :=
  { source := src "čl. 253 st. 1", scope := fun s => s.cash = true, exceptions := [exclusion],
    deontic := .duty fun _ t => t.lastDay = r.day t + 15 }

/-- Čl. 253 st. 2. Condition: there is a pre-emptive right, so by st. 1 the new shares are paid in cash. Compliant: the notice is published at the latest 30 days before the time ends. -/
def thirtyDays : Norm Issue Timetable :=
  { source := src "čl. 253 st. 2", scope := fun s => s.cash = true, exceptions := [exclusion],
    deontic := .duty fun _ t => t.published + 30 ≤ t.lastDay }

theorem not_excluded : ∀ e ∈ [exclusion], ¬ e.holds ⟨true, false⟩ := by
  intro e he
  cases he with
  | head => exact Bool.noConfusion
  | tail _ h => cases h

/-- The witness in words: a joint-stock company issues new shares for cash and does not exclude the right. The notice is in the newspapers on 1 March. By st. 1 the time ends on 16 March, by st. 2 not before 31 March. The two paragraphs have the same conditions and stand in one article. -/
theorem conflict : GenuineConflict (fifteenDays .published) thirtyDays := by
  refine ⟨⟨true, false⟩, ⟨⟨rfl, not_excluded⟩, ⟨rfl, not_excluded⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro t h
  have h1 : t.lastDay = t.published + 15 := h.1
  have h2 : t.published + 30 ≤ t.lastDay := h.2
  omega

/-! ## Controls -/

/-- The reading not taken: a personal notice, sent 15 days after the publication, starts the 15 days. -/
theorem no_collision_if_personal (s : Issue) : ¬ Collide (fifteenDays .personal) thirtyDays s :=
  fun h => h.2.2 ⟨0, 15, 30⟩ ⟨rfl, Nat.le_refl 30⟩

/-- The reading not taken: 15 days are the shortest time. -/
def fifteenDaysMinimum : Norm Issue Timetable :=
  { fifteenDays .published with deontic := .duty fun _ t => t.published + 15 ≤ t.lastDay }

theorem no_collision_if_minimum (s : Issue) : ¬ Collide fifteenDaysMinimum thirtyDays s :=
  fun h => h.2.2 ⟨0, 0, 30⟩ ⟨by show 0 + 15 ≤ 30; decide, Nat.le_refl 30⟩

end BihLaw.Findings.Bih3920
