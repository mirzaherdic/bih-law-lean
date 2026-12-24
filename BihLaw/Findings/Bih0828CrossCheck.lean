import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0828, cross-check (MH-1146)

Second formalization, written without reading `BihLaw.Findings.Bih0828` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1146 and the text in
`corpus/canton-sarajevo/zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo/`.

**The texts** (Kanton Sarajevo, Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi).

* Čl. 69 st. 1: "Prelazak učenika koji nije posljedica odgojno-disciplinske mjere iz jedne škole u drugu koja
  ostvaruje isti obrazovni program, vrši se na osnovu pisanog akta - prevodnice, uz obavezu škole iz koje učenik
  prelazi da u roku od dva dana od dana prijema zahtjeva … dostavi prevodnicu školi u koju učenik prelazi."
  St. 2: the receiving school notifies the first one "u roku od dva dana od dana upisa učenika". St. 3: "Škola iz
  koje učenik odlazi ispisuje učenika u roku od sedam dana od dana prijema obavijesti o upisu učenika u drugu
  školu."
* Čl. 72 st. 1: "Učenik se može ispisati iz škole: a) kada prelazi u drugu srednju školu i b) u drugim
  opravdanim slučajevima u skladu sa aktom koji donosi Ministarstvo." St. 2: "Učenik iz stava (1) ovog člana može
  se ispisati iz škole najkasnije dva mjeseca prije završetka nastave u drugom polugodištu."

**Same situation.** Čl. 69 governs transfers in primary and secondary schools ('škola' is both, čl. 1 st. 1
tač. a); čl. 115 st. 3 tač. g names transfers "iz jedne srednje škole u drugu shodno čl. 69., 70. i 71.". Čl. 72
st. 1 tač. a names the transfer to another secondary school. Both speak of the same act, the 'ispis' from the
school the pupil leaves. The 'i' between tač. a and b lists two grounds, not one cumulative condition.

**Who strikes off.** Čl. 72 st. 3 has the parents (or the pupil of age) take the step, čl. 69 st. 3 the school.
The conduct modelled is what both articles date: the day the pupil is struck off the first school's register.

**Could st. 2 be read as barring the late transfer itself?** Čl. 69 sets no last day for a transfer, and even a
transfer completed before the cut-off collides: the notice may lawfully arrive up to two days after enrolment,
so after the cut-off (`witness`, `witness_in_time`).

**Priority.** One act. The conditions cross: čl. 69 also covers primary schools, čl. 72 also covers transfers
that follow a disciplinary measure, transfers to another programme and other justified cases. No clause orders them.
-/

namespace BihLaw.Findings.Bih0828CrossCheck

open BihLaw

inductive Level where
  | primary
  | secondary
  deriving DecidableEq

/-- Days are numbered from 1 September, the start of the school year (čl. 44 st. 4). -/
structure Situation where
  /-- the school the pupil leaves -/
  origin : Level
  /-- the other school the pupil transfers to; `none`: no transfer -/
  destination : Option Level
  /-- "koja ostvaruje isti obrazovni program" -/
  sameProgramme : Bool
  /-- the transfer is "posljedica odgojno-disciplinske mjere" -/
  disciplinary : Bool
  /-- čl. 72 st. 1 tač. b: another justified case under the Ministry's act -/
  otherJustifiedCase : Bool
  /-- the day of enrolment in the other school -/
  enrolledOn : Nat
  /-- the day the first school receives the notice of enrolment, if it has -/
  noticeOn : Option Nat
  /-- the day two months before the end of teaching in the second half-year -/
  cutoff : Nat
  /-- the last day of teaching in the second half-year -/
  teachingEnds : Nat

/-- The day the pupil is struck off the first school's register; `none`: not struck off. -/
structure Conduct where
  struckOffOn : Option Nat

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- Čl. 69 st. 3 with st. 1 and 2. Conditions: a transfer "iz jedne škole u drugu", "koji nije posljedica
odgojno-disciplinske mjere", to a school "koja ostvaruje isti obrazovni program"; the notice of enrolment has
been received. Content: the school strikes the pupil off "u roku od sedam dana od dana prijema obavijesti".
In force 19 July 2024 (27/24 of 11 July 2024, čl. 141). -/
def strikeOffAfterNotice : Norm Situation Conduct :=
  { source := law "čl. 69 st. 3"
    enacted := 20240719
    scope := fun s => s.destination.isSome = true ∧ s.disciplinary = false ∧ s.sameProgramme = true ∧
      s.noticeOn.isSome = true
    deontic := .duty fun s c => ∃ n d, s.noticeOn = some n ∧ c.struckOffOn = some d ∧ n ≤ d ∧ d ≤ n + 7 }

/-- Čl. 72 st. 2 with st. 1. Conditions: a pupil "iz stava (1)": one who "prelazi u drugu srednju školu" ('drugu':
he leaves a secondary school), or one of the "drugim opravdanim slučajevima". Content: he may be struck off
"najkasnije dva mjeseca prije završetka nastave u drugom polugodištu", so on no later day. -/
def latestStrikeOff : Norm Situation Conduct :=
  { source := law "čl. 72 st. 2"
    enacted := 20240719
    scope := fun s => (s.origin = .secondary ∧ s.destination = some .secondary) ∨ s.otherJustifiedCase = true
    deontic := .duty fun s c => ∀ d, c.struckOffOn = some d → d ≤ s.cutoff }

/-- Teaching ends on 12 June (day 285), so the cut-off is 12 April (day 224). A second-grade pupil of a secondary
school enrols on 11 April (day 223) in another with the same programme; its notice arrives on 13 April. -/
def witness : Situation :=
  { origin := .secondary, destination := some .secondary, sameProgramme := true, disciplinary := false,
    otherJustifiedCase := false, enrolledOn := 223, noticeOn := some 225, cutoff := 224, teachingEnds := 285 }

/-- In `witness` the pupil enrolled before the cut-off, the notice kept the two days of čl. 69 st. 2, and the
seven days of st. 3 run out before teaching ends. -/
theorem witness_in_time : witness.enrolledOn < witness.cutoff ∧
    witness.noticeOn = some (witness.enrolledOn + 2) ∧ 225 + 7 < witness.teachingEnds := by decide

/-- Wherever both govern and the notice arrives after the cut-off, no day of striking off honours both. -/
theorem collide_of_late_notice (s : Situation) (n : Nat) (ha : strikeOffAfterNotice.applies s)
    (hb : latestStrikeOff.applies s) (hn : s.noticeOn = some n) (hlate : s.cutoff < n) :
    Collide strikeOffAfterNotice latestStrikeOff s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨⟨m, d, hm, hd, hmd, _⟩, h2⟩
  have hle := h2 d hd
  rw [hn] at hm
  cases hm
  omega

/-- The control: a notice received by the cut-off can be acted on the same day, honouring both. -/
theorem no_collision_of_early_notice (s : Situation) (n : Nat) (hn : s.noticeOn = some n)
    (h : n ≤ s.cutoff) : ¬ Collide strikeOffAfterNotice latestStrikeOff s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨some n⟩ ⟨⟨n, n, hn, rfl, Nat.le_refl n, Nat.le_add_right n 7⟩, ?_⟩
  intro d hd
  cases hd
  exact h

/-- The conditions cross: a primary-school transfer falls only under čl. 69 st. 3, one that follows a
disciplinary measure only under čl. 72. -/
theorem unsettled : ¬ Settled strikeOffAfterNotice latestStrikeOff ∧
    ¬ Settled latestStrikeOff strikeOffAfterNotice :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with origin := .primary, destination := some .primary })
      (by simp [strikeOffAfterNotice, witness]) (by simp [latestStrikeOff, witness]))
    (not_moreSpecific_of (t := { witness with disciplinary := true })
      (by simp [latestStrikeOff, witness]) (by simp [strikeOffAfterNotice, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In `witness` a secondary-school pupil moves, not for discipline, to another secondary school with the same
programme, so čl. 69 st. 3 has him struck off between 13 and 20 April; as one who "prelazi u drugu srednju
školu" he may, by čl. 72 st. 2, be struck off on 12 April at the latest. -/
theorem conflict : GenuineConflict strikeOffAfterNotice latestStrikeOff :=
  ⟨witness,
    collide_of_late_notice witness 225
      (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩)
      (Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, rfl⟩)) rfl (by decide),
    unsettled⟩

end BihLaw.Findings.Bih0828CrossCheck
