import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3670, cross-check (MH-2717)

Second formalization, written without reading `BihLaw.Findings.Bih3670` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law** (Službeni glasnik Brčko distrikta BiH 44/11):

* čl. 35 st. 5: "U okviru obaveze iz stava 2 tačka d) ovog člana, maloljetnik može raditi najviše 120 sati u periodu
  od šest mjeseci, koliko može trajati ova posebna obaveza, ali tako da se ne ometa njegovo školovanje ili zaposlenje
  i ne šteti njegovom zdravlju."
* čl. 35 st. 2 tač. d): "da se uključi u rad humanitarnih organizacija ili poslove socijalnog, lokalnog ili ekološkog
  sadržaja"
* čl. 40 st. 1: "Pri izricanju neke od vaspitnih mjera pojačanog nadzora iz čl. 37, 38 i 39 ovog zakona, sud može
  maloljetniku odrediti jednu ili više posebnih obaveza iz člana 35 ovog zakona …"
* čl. 40 st. 2: "Posebne obaveze iz člana 35 stava 2 tački od c) do j) traju koliko i izrečena mjera pojačanog
  nadzora, s tim da sud može u tom vremenu izmijeniti ili obustaviti obaveze koje je izrekao."
* čl. 39 st. 4 (the same in čl. 37 st. 4 and čl. 38 st. 2): "Ova mjera može da traje najmanje šest mjeseci, a najviše
  dvije godine, s tim da sud naknadno odlučuje o njenom prestanku."

*Conduct.* For how many months the juvenile is held to the work obligation.

*Conditions.* Čl. 35 st. 5 speaks of the obligation of tač. d) wherever it is imposed: čl. 40 st. 1 takes the
obligations "from čl. 35". Čl. 40 st. 2 speaks of the obligations of tač. c) to j) (so with this one, without a) and
b)) beside
a measure of supervision. The conditions cross. The court's power to change or end the obligation (the end of čl. 40
st. 2) is an exception of the duration; it is a power, so without such a decision the two durations stand against each
other. With a supervision of six months nothing collides (`no_collision_if_six_months`).

*Readings that would remove the conflict*, as controls: čl. 35 st. 5 as the special rule for this one obligation also
beside supervision (`no_collision_if_six_months_kept`), and čl. 40 st. 2 as the special rule beside supervision
(`no_collision_if_only_alone`). No clause of the law chooses, and they point opposite ways.
-/

namespace BihLaw.Findings.Bih3670CrossCheck

open BihLaw

def zakon (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- The special obligations of čl. 35 st. 2, as čl. 40 st. 2 groups them. -/
inductive Obligation where
  /-- tač. a) and b): school and work, which čl. 40 st. 2 leaves out -/
  | schoolOrWork
  /-- tač. d): work of humanitarian organisations, social, local or ecological work -/
  | humanitarianWork
  /-- the others of tač. c) to j) -/
  | otherListed
  deriving Repr, DecidableEq

/-- A court has imposed a special obligation on a juvenile. -/
structure Situation where
  obligation : Obligation
  /-- set beside a measure of intensified supervision (čl. 40 st. 1) -/
  besideSupervision : Bool
  /-- how long that measure lasts, in months -/
  supervisionMonths : Nat
  /-- the court has changed or ended the obligation (end of čl. 40 st. 2; čl. 35 st. 7) -/
  changedByCourt : Bool
  deriving Repr, DecidableEq

/-- Čl. 35 st. 5: this obligation can last six months. The conduct is the number of months it lasts. -/
def sixMonths : Norm Situation Nat :=
  { source := zakon "čl. 35 st. 5",
    scope := fun s => s.obligation = .humanitarianWork,
    deontic := .duty fun _ months => months ≤ 6 }

/-- The end of čl. 40 st. 2: the court may change or end the obligations it has imposed. -/
def changed : Exception Situation :=
  { source := zakon "čl. 40 st. 2", holds := fun s => s.changedByCourt = true }

/-- Čl. 40 st. 2: the obligations of tač. c) to j) beside a measure of supervision, which lasts six months to two years
(čl. 37 st. 4, čl. 38 st. 2, čl. 39 st. 4), last as long as the measure. -/
def asLongAsSupervision : Norm Situation Nat :=
  { source := zakon "čl. 40 st. 2",
    scope := fun s => s.obligation ≠ .schoolOrWork ∧ s.besideSupervision = true ∧
      6 ≤ s.supervisionMonths ∧ s.supervisionMonths ≤ 24,
    exceptions := [changed],
    deontic := .duty fun s months => months = s.supervisionMonths }

/-- Humanitarian work beside a measure of supervision that lasts two years; the court has changed nothing. -/
def witness : Situation :=
  { obligation := .humanitarianWork, besideSupervision := true, supervisionMonths := 24, changedByCourt := false }

/-- The same obligation as a measure of its own: only čl. 35 st. 5. -/
def alone : Situation := { witness with besideSupervision := false }

/-- Another obligation beside supervision: only čl. 40 st. 2. -/
def otherObligation : Situation := { witness with obligation := .otherListed }

/-- The two durations collide whenever the supervision lasts longer than six months. -/
theorem collide_of (s : Situation) (ha : sixMonths.scope s) (hb : asLongAsSupervision.scope s)
    (hc : s.changedByCourt = false) (hm : 6 < s.supervisionMonths) :
    Collide sixMonths asLongAsSupervision s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, ⟨hb, ?_⟩, ?_⟩
  · intro e he hh
    have h : e = changed := List.mem_singleton.1 he
    rw [h] at hh
    have hh' : s.changedByCourt = true := hh
    rw [hc] at hh'
    cases hh'
  · intro c h
    have h1 : c ≤ 6 := h.1
    have h2 : c = s.supervisionMonths := h.2
    omega

theorem not_narrower_six : ¬ MoreSpecific sixMonths asLongAsSupervision :=
  not_moreSpecific_of (t := alone) (by simp [sixMonths, alone, witness]) (by simp [asLongAsSupervision, alone])

theorem not_narrower_supervision : ¬ MoreSpecific asLongAsSupervision sixMonths :=
  not_moreSpecific_of (t := otherObligation) (by simp [asLongAsSupervision, otherObligation, witness])
    (by simp [sixMonths, otherObligation])

/-- The court puts a juvenile under supervision, which lasts two years, and beside it orders humanitarian work. By
čl. 35 st. 5 this obligation lasts six months at most, by čl. 40 st. 2 it lasts the two years. The conditions cross (the
obligation alone; another obligation beside supervision), so neither article is the special rule. -/
theorem conflict : GenuineConflict sixMonths asLongAsSupervision :=
  ⟨witness, collide_of witness rfl (by simp [asLongAsSupervision, witness]) rfl (by decide),
    unsettled_within_act_of_incomparable rfl not_narrower_six not_narrower_supervision
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a supervision of six months, the shortest, leaves a duration that keeps both. -/
theorem no_collision_if_six_months (s : Situation) (h : s.supervisionMonths = 6) :
    ¬ Collide sixMonths asLongAsSupervision s :=
  fun hc => hc.2.2 6 ⟨Nat.le_refl 6, h.symm⟩

/-- Control: once the court has changed or ended the obligation, nothing collides. -/
theorem no_collision_if_changed (s : Situation) (h : s.changedByCourt = true) :
    ¬ Collide sixMonths asLongAsSupervision s :=
  not_collide_of_defeated_right ⟨changed, List.mem_singleton.2 rfl, h⟩

/-- Control: čl. 40 st. 2 if čl. 35 st. 5 kept its own duration for this obligation. -/
def supervisionExceptWork : Norm Situation Nat :=
  { asLongAsSupervision with
    exceptions := [changed, { source := zakon "čl. 35 st. 5", holds := fun s => s.obligation = .humanitarianWork }] }

theorem no_collision_if_six_months_kept : ¬ GenuineConflict sixMonths supervisionExceptWork := by
  intro ⟨s, hc, _⟩
  exact hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.1.1

/-- Control: čl. 35 st. 5 if it spoke only of the obligation imposed as a measure of its own. -/
def sixMonthsAlone : Norm Situation Nat :=
  { sixMonths with
    exceptions := [{ source := zakon "čl. 40 st. 2", holds := fun s => s.besideSupervision = true }] }

theorem no_collision_if_only_alone : ¬ GenuineConflict sixMonthsAlone asLongAsSupervision := by
  intro ⟨s, hc, _⟩
  exact hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1.2.1

end BihLaw.Findings.Bih3670CrossCheck
