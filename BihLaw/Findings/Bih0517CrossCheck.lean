import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0517, cross-check (MH-568)

Second formalization, written without reading `BihLaw.Findings.Bih0517` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-568, the text in
`corpus/canton-unsko-sanski/zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona/` (the official consolidated text
27/24) and, for the dates, the issues 14/06 and 8/24 of Službeni glasnik Unsko-sanskog kantona from the gazette
archive (sluzbeniglasnikusk.com, the files MH-557 downloaded: ids 235 and 646).

**The texts** (Zakon o policijskim službenicima Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona
27/24 – prečišćeni tekst):

* čl. 133 st. 2 (added by 8/24 čl. 36): "U roku od tri mjeseca od dana stupanja na snagu ovog Zakona ministar će u
  saradnji sa Ministarstvom zdravstva, rada i socijalne politike donijeti pravilnik o redovnom i vanrednom
  zdravstvenom pregledu policijskih službenika."
* čl. 133 (first paragraph, unnumbered): "U roku od tri mjeseca od stupanja na snagu ovog Zakona ministar će donijeti
  propise o: … q) evidencijama i registrima (član 34.)." Point q) is 8/24's "alineja 17."; points a) to p) are
  14/06's.
* čl. 38b st. 1 (8/24 čl. 5): "Odsjek za pravne i kadrovske poslove Uprave policije poslove će po službenoj dužnosti
  u roku od 30 dana od dana stupanja na snagu ovog Zakona provesti postupak usklađivanja uvjeta za obavljanje
  dodatne aktivnosti sa izdatim odobrenjima …"; st. 2: "… će u roku od tri mjeseca od dana stupanja na snagu ovog
  Zakona uspostaviti knjige evidencije o izdatim odobrenjima iz stava (2) člana 38a. Zakona."
* čl. 114b (8/24 čl. 31): "Odsjek nadležan za pravne i kadrovske poslove Uprave policije će u roku od 30 dana od
  dana stupanja na snagu ovog Zakona uspostaviti evidenciju policijskih službenika kojima je … izrečena suspenzija."
* čl. 126 st. 5: "… kandidat za imenovanje na položaj direktora Uprave policije do kojeg će doći nakon stupanja na
  snagu ovog Zakona, a prije 1. 1. 2007. godine, …": the act itself places "stupanje na snagu ovog Zakona" before
  1 January 2007.
* čl. 139 lists the consolidated acts (14/06, 5/08, 3/14, 31/18, 8/24); the consolidated text has no clause of its
  own on entry into force.
* 14/06 (masthead "Godina X - Broj 14 / 5. septembra 2006."), its čl. 140: "Ovaj Zakon stupa na snagu osmog dana od
  dana objavljivanja u \"Službenom glasniku Unskosanskog kantona\"."
* 8/24 (masthead "Petak, 8. marta 2024."), its čl. 39: "Ovaj Zakon stupa na snagu osmi dan od dana objavljivanja u
  „Službenom glasniku Unsko-sanskog kantona”."

**Dates.** The act (14/06) in force on 13 September 2006 (`Date.addDays 8` of 5 September 2006); three months end
on 13 December 2006 (`addThreeMonths`, the same day number three months later), 30 days on 13 October 2006. 8/24 in
force on 16 March 2024 (`dutyStart`), the day the five duties join the act. The proof holds for any period end
before 16 March 2024 (`impossible_of_periodEnd`); even without the gazette dates, čl. 126 st. 5 puts the act's entry
into force before 1 January 2007, so every one of these periods ended in 2007 at the latest (`bound_from_text`).

**What complying means.** The minister adopts the rulebook on regular and extraordinary medical examinations
(`acts`) in cooperation with the Ministry of Health, Labour and Social Policy (`withHealthMinistry`) on a day within
the period. What is possible: st. 2 governs only from 16 March 2024. The situation is the minister on that day
without the rulebook (`doneAtStart = false`); a rulebook already adopted would count (left disjunct of
`CompliantBy`), so the witness excludes it, and any adoption falls on that day or later.

**The defect.** The minister, with no rulebook on 16 March 2024, had to adopt it by 13 December 2006 and can do so
only from 16 March 2024 (`defect`). Point q) (the minister's regulation on records and registers), čl. 38b st. 1 and
2 and čl. 114b (the Odsjek's alignment and registers) are cases of the same shape (`defect_records`,
`defect_alignment`, `defect_approvalRegisters`, `defect_suspensionRecord`).

**Reading.** St. 2 is a paragraph *of the act*: 8/24 čl. 36 adds it to čl. 133 of the Zakon o policijskim
službenicima, in the same words as the lead-in of st. 1 ("od stupanja na snagu ovog Zakona"), which since 2006 has
meant the act's entry into force; čl. 126 st. 5 uses the words for that day too. So "stupanja na snagu ovog Zakona" is
14/06's entry into force. Read as 8/24's entry into force, the duty is meetable (`amending_law_reading_meetable`); the
Assembly very likely meant that. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0517CrossCheck

open BihLaw

/-- Three months later: the same day number in the third month after (that month's last day where it has none). -/
def addThreeMonths (d : Date) : Date :=
  if d.month ≤ 9 then
    { year := d.year, month := d.month + 3, day := min d.day (Date.daysIn d.year (d.month + 3)) }
  else
    { year := d.year + 1, month := d.month - 9, day := min d.day (Date.daysIn (d.year + 1) (d.month - 9)) }

/-- 14/06, published 5 September 2006 (masthead). -/
def published14_06 : Date := ⟨2006, 9, 5⟩

/-- The act's entry into force (14/06 čl. 140): the eighth day after publication. -/
def inForce : Date := published14_06.addDays 8

theorem inForce_eq : inForce = ⟨2006, 9, 13⟩ := by decide

/-- "U roku od tri mjeseca od dana stupanja na snagu ovog Zakona". -/
def periodEnd : Date := addThreeMonths inForce

theorem periodEnd_eq : periodEnd = ⟨2006, 12, 13⟩ := by decide

/-- "u roku od 30 dana od dana stupanja na snagu ovog Zakona". -/
def periodEnd30 : Date := inForce.addDays 30

theorem periodEnd30_eq : periodEnd30 = ⟨2006, 10, 13⟩ := by decide +kernel

/-- 8/24, published 8 March 2024 (masthead). -/
def published8_24 : Date := ⟨2024, 3, 8⟩

/-- 8/24's entry into force (its čl. 39, "osmi dan od dana objavljivanja"): the day the duties join the act. -/
def dutyStart : Date := published8_24.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2024, 3, 16⟩ := by decide

/-- Who acts. -/
inductive Body where
  /-- "ministar" (unutrašnjih poslova) -/
  | minister
  /-- "Odsjek za pravne i kadrovske poslove Uprave policije" -/
  | odsjek
  | other
  deriving DecidableEq

/-- What is to be done. -/
inductive Task where
  /-- "pravilnik o redovnom i vanrednom zdravstvenom pregledu policijskih službenika" (čl. 133 st. 2) -/
  | medicalRulebook
  /-- "propise o: … q) evidencijama i registrima (član 34.)" (čl. 133) -/
  | recordsRegulation
  /-- "provesti postupak usklađivanja uvjeta za obavljanje dodatne aktivnosti sa izdatim odobrenjima" (čl. 38b st. 1) -/
  | alignment
  /-- "uspostaviti knjige evidencije o izdatim odobrenjima" (čl. 38b st. 2) -/
  | approvalRegisters
  /-- "uspostaviti evidenciju policijskih službenika kojima je … izrečena suspenzija" (čl. 114b) -/
  | suspensionRecord
  deriving DecidableEq

/-- The body and the task, on the day the duty arises. -/
structure Situation where
  body : Body
  task : Task
  /-- the task already done on the day the duty arises -/
  doneAtStart : Bool

structure Conduct where
  /-- does the task ("donijeti", "provesti", "uspostaviti") -/
  acts : Bool
  /-- "u saradnji sa Ministarstvom zdravstva, rada i socijalne politike" -/
  withHealthMinistry : Bool
  day : Date

def zps (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article }

/-- Complying, the period ending on `p`, with the manner `how` the article asks: the task already done, or done in
that manner on a day the duty governs and within the period. -/
def CompliantBy (how : Conduct → Prop) (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.doneAtStart = true ∨ (c.acts = true ∧ how c ∧ dutyStart ≤ c.day ∧ c.day ≤ p)

/-- A duty of these provisions: the body `b` must do the task `t` in the manner `how` by `p`. -/
def taskDuty (article : String) (b : Body) (t : Task) (how : Conduct → Prop) (p : Date) :
    Norm Situation Conduct :=
  { source := zps article
    enacted := 20240316
    scope := fun s => s.body = b ∧ s.task = t
    deontic := .duty (CompliantBy how p) }

/-- čl. 133 st. 2, the period ending on `p`. Its conditions: the minister ("ministar će") and the rulebook on medical
examinations; the manner: "u saradnji sa Ministarstvom zdravstva, rada i socijalne politike". No exception is
written. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  taskDuty "čl. 133 st. 2" .minister .medicalRulebook (fun c => c.withHealthMinistry = true) p

/-- čl. 133 st. 2 as written: three months from 13 September 2006. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the minister on 16 March 2024 without the rulebook on medical examinations. -/
def witness : Situation := { body := .minister, task := .medicalRulebook, doneAtStart := false }

theorem not_compliant {how : Conduct → Prop} {p : Date} (hp : p < dutyStart) {s : Situation}
    (hn : s.doneAtStart = false) (c : Conduct) : ¬ CompliantBy how p s c := by
  intro hc
  rcases hc with h | ⟨_, _, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- Any of these duties, with any period ending before 16 March 2024, is impossible for its body and task not done
on that day. -/
theorem taskDuty_impossible {article : String} {b : Body} {t : Task} {how : Conduct → Prop} {p : Date}
    (hp : p < dutyStart) : ImpossibleDuty (taskDuty article b t how p) :=
  ⟨{ body := b, task := t, doneAtStart := false }, ⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩, not_compliant hp rfl⟩

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, ⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩, not_compliant hp rfl⟩

/-- čl. 133 st. 2 as written is an impossible duty: the three months ended on 13 December 2006, the duty arose on
16 March 2024. -/
theorem defect : ImpossibleDuty duty := by
  show ImpossibleDuty (dutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- Point q) of čl. 133: the minister's regulation on records and registers, three months. -/
theorem defect_records :
    ImpossibleDuty (taskDuty "čl. 133 tač. q" .minister .recordsRegulation (fun _ => True) periodEnd) := by
  rw [periodEnd_eq]; exact taskDuty_impossible (by rw [dutyStart_eq]; decide)

/-- čl. 38b st. 1: the Odsjek's alignment of approvals, 30 days. -/
theorem defect_alignment :
    ImpossibleDuty (taskDuty "čl. 38b st. 1" .odsjek .alignment (fun _ => True) periodEnd30) := by
  rw [periodEnd30_eq]; exact taskDuty_impossible (by rw [dutyStart_eq]; decide)

/-- čl. 38b st. 2: the Odsjek's register of approvals, three months. -/
theorem defect_approvalRegisters :
    ImpossibleDuty (taskDuty "čl. 38b st. 2" .odsjek .approvalRegisters (fun _ => True) periodEnd) := by
  rw [periodEnd_eq]; exact taskDuty_impossible (by rw [dutyStart_eq]; decide)

/-- čl. 114b: the Odsjek's record of suspensions, 30 days. -/
theorem defect_suspensionRecord :
    ImpossibleDuty (taskDuty "čl. 114b" .odsjek .suspensionRecord (fun _ => True) periodEnd30) := by
  rw [periodEnd30_eq]; exact taskDuty_impossible (by rw [dutyStart_eq]; decide)

/-- Without the gazette dates: čl. 126 st. 5 puts the act's entry into force before 1 January 2007; three months from
any day of 2006 end by 31 March 2007, before 16 March 2024. -/
theorem bound_from_text {f : Date} (hf : f.year = 2006) (hv : f.Valid) : ImpossibleDuty (dutyBy (addThreeMonths f)) := by
  apply impossible_of_periodEnd
  rw [dutyStart_eq, Date.lt_def]
  obtain ⟨_, h2, _, _⟩ := hv
  have := Date.daysIn_le (f.year + 1) (f.month - 9)
  have := Date.daysIn_le f.year (f.month + 3)
  unfold addThreeMonths
  split <;> simp only [Date.key] <;> omega

/-- The reading not taken: three months from 8/24's entry into force, 16 June 2024. Read so, the minister complies by
adopting the rulebook with the Ministry of Health on 16 March 2024. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy (addThreeMonths dutyStart)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (fun c => c.withHealthMinistry = true)
      (addThreeMonths dutyStart)) rfl
    fun _ _ => ⟨⟨true, true, dutyStart⟩, Or.inr ⟨rfl, rfl, Nat.le_refl _, by decide⟩⟩

theorem amending_law_periodEnd_eq : addThreeMonths dutyStart = ⟨2024, 6, 16⟩ := by decide

end BihLaw.Findings.Bih0517CrossCheck
