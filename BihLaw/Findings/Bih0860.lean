import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0860: the police board to be appointed under the conditions of 2019 within three months of 21 September 2018

Kanton Sarajevo, Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20,
18/26; amendments applied in `corpus/`), čl. 129 st. 2: 'U roku od tri mjeseca od dana stupanja na snagu ovog zakona, Vlada
Kantona će imenovati Policijski odbor u skladu sa uvjetima propisanim ovim zakonom.' Formalized in MH-826.

Who wrote what. 26/19 čl. 20 wrote st. 2 as quoted, and 26/19 čl. 17 the conditions of čl. 121. In 38/18 st. 2 had no period
('Vlada Kantona će nakon stupanja na snagu ovog zakona imenovati novi policijski odbor.') and čl. 121 another board: 'tri
policijska službenika iz policijskog organa … i dva državna službenika iz Ministarstva', from candidates the police body
proposed (38/18 and 26/19 read in the Ministry's copies of the gazette pages, the sources of `meta.json`).

**The reading of the period.** Inside the act 'ovaj zakon' is the Zakon o policijskim službenicima, whose entry into force
čl. 134 fixes: 'Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Kantona Sarajevo".' (38/18
published 13 September 2018; in force 21 September 2018). Read so (`Reading.act`), the three months ended on 21 December 2018,
while 26/19 was adopted on 19 June 2019, published on 27 June and in force on 5 July 2019. 26/19 has no period of its own for
the board, and it treats the other transitional periods as running from the act: its čl. 18 and 19 only lengthen those of
čl. 126 (to nine months) and čl. 127 (to 15 months). Counted from 26/19's entry into force (`Reading.amendingLaw`) the duty is
meetable (`amendingLaw_meetable`).

**The reading of the conditions.** 'Uvjeti propisani ovim zakonom' are those of čl. 121 as the act has read since the day st. 2
got these words (`Conditions.asAmended`). On the other reading, the conditions the act prescribed on the day of the
appointment (`Conditions.onTheDay`), a board appointed in autumn 2018 under the old čl. 121 would satisfy st. 2
(`onTheDay_meetable`). The finding rests on the first reading of both.
-/

namespace BihLaw.Findings.Bih0860

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 38/18: published 13 September 2018 (`meta.json` notes), in force on the eighth day (čl. 134). -/
def published38 : Date := ⟨2018, 9, 13⟩
def inForce38 : Date := published38.addDays 8
theorem inForce38_eq : inForce38 = ⟨2018, 9, 21⟩ := by decide

/-- 26/19: adopted 19 June 2019, published 27 June 2019, in force on the eighth day (`meta.json` notes). -/
def adopted26 : Date := ⟨2019, 6, 19⟩
def published26 : Date := ⟨2019, 6, 27⟩
def inForce26 : Date := published26.addDays 8
theorem inForce26_eq : inForce26 = ⟨2019, 7, 5⟩ := by decide

def start : Reading → Date
  | .act => inForce38
  | .amendingLaw => inForce26

/-- The last day of the three months, counted to the day of the same number in the third month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 3

theorem deadline_act : deadline .act = ⟨2018, 12, 21⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2019, 10, 5⟩ := by decide

/-- Which conditions 'u skladu sa uvjetima propisanim ovim zakonom' names. -/
inductive Conditions where
  /-- čl. 121 as 26/19, which wrote these words of st. 2, worded it -/
  | asAmended
  /-- čl. 121 as it read on the day of the appointment -/
  | onTheDay
  deriving DecidableEq

/-- The first day a board could be appointed under the conditions: those of 26/19 not before the Assembly adopted them; any
conditions of this act not before it entered into force. -/
def possibleFrom : Conditions → Date
  | .asAmended => adopted26
  | .onTheDay => inForce38

/-- The Government of Kanton Sarajevo on a day. -/
structure Situation where
  day : Date

def src : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := "čl. 129 st. 2" }

/-- čl. 129 st. 2 (quoted above).

Conditions encoded: a day on which the paragraph governs, from 26/19's entry into force (5 July 2019). The addressee is the
Government, with no further condition; no exception is written elsewhere.

Complying (conduct: the day the board is appointed): a calendar day no later than the last day of the period, and not before
a board could be appointed under the conditions meant. Those of 26/19 are čl. 121 st. 1 'pet članova, od kojih jedan član ima
saglasnost Sindikata policije, jedan član iz reda aktivnih policijskih službenika …, jedan član u statusu penzionisanog
policijskog službenika, te dva člana iz reda građana' and st. 2 'biraju se putem javnog konkursa'; a board of three police
officers and two civil servants chosen from proposals, as the act required before, has no retired officer and no citizens. A
later bound (publication, entry into force, the time of the competition) only makes compliance harder. -/
def appointAt (r : Reading) (k : Conditions) : Norm Situation Date :=
  { source := src
    enacted := 20190705
    scope := fun s => inForce26 ≤ s.day
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r ∧ possibleFrom k ≤ d }

/-- The paragraph on the readings the finding rests on. -/
def appoint : Norm Situation Date := appointAt .act .asAmended

/-- The witness: the Government on 5 July 2019, the day 26/19 enters into force. -/
def witness : Situation := ⟨⟨2019, 7, 5⟩⟩

/-- The duty governs the Government on that day and no day of appointment meets it: due by 21 December 2018, possible only
from 19 June 2019. -/
theorem defect : ImpossibleDuty appoint := by
  refine (impossibleDuty_iff (n := appoint) rfl).2
    ⟨witness, ⟨by simp only [appoint, appointAt]; decide, by simp [appoint, appointAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act) (b := adopted26) (by decide) ⟨h1, h2⟩

/-- Control: counted from 26/19's entry into force (to 5 October 2019), the duty can be met in every situation it governs, on
either reading of the conditions (appointment on 1 October 2019, for instance). -/
theorem amendingLaw_meetable (k : Conditions) : ¬ ImpossibleDuty (appointAt .amendingLaw k) :=
  not_impossibleDuty_of_meetable (n := appointAt .amendingLaw k) rfl
    fun _ _ => ⟨⟨2019, 10, 1⟩, by decide, by decide, by cases k <;> decide⟩

/-- Control: with the conditions as they read on the day of the appointment, a board appointed on 1 December 2018 under the
old čl. 121 would meet the paragraph, even with the period counted from 21 September 2018. -/
theorem onTheDay_meetable : ¬ ImpossibleDuty (appointAt .act .onTheDay) :=
  not_impossibleDuty_of_meetable (n := appointAt .act .onTheDay) rfl
    fun _ _ => ⟨⟨2018, 12, 1⟩, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih0860
