import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1445 (rejected): who takes the post after a failed probation in Posavina: the candidate with the most points in the exam (čl. 33 st. 3) or the next one by the interview (čl. 34 st. 5)

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Narodne novine Županije Posavske 9/13,
11/13, 2/14, 6/17). Formalized in MH-1032.

* Čl. 33 st. 3: 'Ukoliko državni službenik ne preuzme dužnost ili mu iz bilo kojeg razloga prestane radni odnos u periodu od šest mjeseci od
  dana postavljenja, na upražnjeno radno mjesto postavlja se kandidat s Liste uspješnih kandidata koji je u provođenju ispita iz članka
  31.(2)b) ovog Zakona ostvario najveći broj bodova.'
* Čl. 33 st. 6: 'Postavljeni državni službenik preuzima dužnost polaganjem prisege …'
* Čl. 34 st. 1: 'Period probnog rada … ukupno traje šest mjeseci.' St. 2: '… donosi rješenje o ocjeni rada na kraju probnog perioda.'
* Čl. 34 st. 3 tač. b: '… ima pravo podnijeti priziv Povjerenstvu za prizive u roku od 8 dana od dana prijema rješenja. Priziv … ne
  odlaže izvršenje rješenja.'
* Čl. 34 st. 5: 'Ukoliko je državni službenik razriješen dužnosti, u skladu sa stavkom (3)b) ovog članka, na upražnjeno radno mjesto
  postavlja se sljedeći kandidat sa Liste uspješnih kandidata, u skladu s rezultatima usmenog intervjua, iz članka 33. ovog Zakona.'
* Čl. 48 tač. f: 'nezadovoljavajućim probnim periodom - na dan konačnosti rješenja o prestanku radnog odnosa;'

**The two rules follow each other in time.** Čl. 33 st. 3 asks when the employment ended ('prestane radni odnos'), and čl. 48, the
article on that event in the same words, answers for this ground: on the day the decision is final. The probation starts at the earliest
on the day of the appointment and lasts the same six months; the grade is given at its end, and the decision is final only after the 8
days for an appeal, or after a later decision on one (the FBiH Zakon o upravnom postupku has no waiver of the appeal). So the employment
always ends after the six months of čl. 33 st. 3 (`never_within_six_months`), a prolonged probation (čl. 34 st. 4) later still. Čl. 33
st. 3 covers those who never take up the post or leave during the six months, čl. 34 st. 5 those who fail at their end
(`not_genuine`).

**The reading not taken**: the employment counts as ended at once, on delivery, because the appeal does not delay the dismissal (čl. 34 st. 3
tač. b; whether that itself conflicts with čl. 48 tač. f is BIH-1443). Then the two meet in one case, a duty taken up on the very
day of the appointment and a decision delivered on the last day of the six months, and the framework, which compares whole scopes, does not
settle them (`conflict_if_ended_at_once`): čl. 34 st. 5 also covers later dismissals. But in that window čl. 34 st. 5 names one
reason and čl. 33 st. 3 'bilo koji razlog': there it is the special rule (`settled_in_window_if_ended_at_once`), and the pair is no
defect on this reading either.
-/

namespace BihLaw.Findings.Bih1445

open BihLaw
open BihLaw.Findings.Bih0409 (plusMonths)

/-- A dismissal after an unsatisfactory probation. -/
structure Dismissal where
  /-- the duty is taken up (čl. 33 st. 6) and the probation begins -/
  starts : Date
  /-- the day the decision is delivered -/
  delivered : Date
  /-- the day the decision on the appeal is served, if an appeal is lodged -/
  appealServed : Option Date

/-- Why the post became vacant again. -/
inductive Reason where
  | probation (d : Dismissal)
  /-- another end of the employment, on the day given -/
  | other (day : Date)

structure Case where
  /-- the day of the appointment -/
  appointed : Date
  reason : Reason
  /-- the candidate left on the list with the most points in the professional exam -/
  topInExam : Nat
  /-- the next candidate left on the list by the results of the interview -/
  nextByInterview : Nat

/-- The dates a dismissal after the probation can have. -/
def Case.Regular (k : Case) : Prop := k.appointed.Valid ∧ match k.reason with
  | .other _ => True
  | .probation d => d.starts.Valid ∧ d.delivered.Valid ∧ k.appointed ≤ d.starts ∧
      -- čl. 34 st. 1, 2: the grade is given when the six months have run
      plusMonths d.starts 6 ≤ d.delivered ∧
      -- an appeal is decided on a later day than the one on which the decision it attacks was delivered
      ∀ a, d.appealServed = some a → d.delivered < a

/-- When the employment ends after an unsatisfactory probation. -/
inductive EndDay where
  /-- when the decision is final (čl. 48 tač. f; taken) -/
  | onFinality
  /-- on delivery (čl. 34 st. 3 tač. b) -/
  | atOnce

def Case.ended (r : EndDay) (k : Case) : Date := match k.reason with
  | .other day => day
  | .probation d => match r with
    | .atOnce => d.delivered
    | .onFinality => d.appealServed.getD (d.delivered.addDays 8)

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

/-- Čl. 33 st. 3 (quoted above). Condition: the employment ended, for whatever reason, within six months of the appointment (the
other limb, a duty never taken up, does not meet čl. 34). Compliant: the candidate with the most points in the exam is appointed. -/
def byExam (r : EndDay) : Norm Case Nat :=
  { source := src "čl. 33 st. 3",
    scope := fun k => k.Regular ∧ k.ended r ≤ plusMonths k.appointed 6,
    deontic := .duty fun k c => c = k.topInExam }

/-- Čl. 34 st. 5 (quoted above). Condition: dismissed after an unsatisfactory probation. Compliant: the next candidate by the interview
is appointed. -/
def byInterview : Norm Case Nat :=
  { source := src "čl. 34 st. 5",
    scope := fun k => k.Regular ∧ ∃ d, k.reason = .probation d,
    deontic := .duty fun k c => c = k.nextByInterview }

/-- Six months later keeps the order of days. -/
theorem plusMonths_le {a b : Date} (ha : a.Valid) (hb : b.Valid) (h : a ≤ b) : plusMonths a 6 ≤ plusMonths b 6 := by
  rcases Nat.lt_or_ge a.key b.key with hlt | hge
  · have hl := (Date.lt_iff_lex ha hb).1 hlt
    have da := Date.daysIn_le a.year a.month
    have db := Date.daysIn_le b.year b.month
    obtain ⟨_, _, _, _⟩ := ha
    obtain ⟨_, _, _, _⟩ := hb
    have ca : (a.month - 1 + 6) / 12 = 0 ∨ (a.month - 1 + 6) / 12 = 1 := by omega
    have cb : (b.month - 1 + 6) / 12 = 0 ∨ (b.month - 1 + 6) / 12 = 1 := by omega
    simp only [Date.le_def, Date.key, plusMonths]
    rcases hl with hl | ⟨hy, hl | ⟨hm, hl⟩⟩ <;> rcases ca with ca | ca <;> rcases cb with cb | cb <;> omega
  · have : a = b := Date.eq_of_key_eq ha hb (Nat.le_antisymm h hge)
    subst this
    exact Nat.le_refl _

theorem date_lt_of_le_of_lt {a b c : Date} (h1 : a ≤ b) (h2 : b < c) : a < c := Nat.lt_of_le_of_lt h1 h2

theorem lt_addDays {d : Date} (h : d.Valid) : ∀ n, 0 < n → d < d.addDays n
  | n + 1, _ => date_lt_of_le_of_lt (Date.le_addDays h n) (Date.lt_next (Date.addDays_valid h n))

/-- After a failed probation the employment ends only after the six months from the appointment. -/
theorem never_within_six_months (k : Case) (hk : k.Regular) (d : Dismissal) (hd : k.reason = .probation d) :
    plusMonths k.appointed 6 < k.ended .onFinality := by
  obtain ⟨hv, h⟩ := hk
  rw [hd] at h
  obtain ⟨hs, hdel, hle, hend, happ⟩ := h
  have h1 := plusMonths_le hv hs hle
  have he : k.ended .onFinality = d.appealServed.getD (d.delivered.addDays 8) := by simp only [Case.ended, hd]
  have h2 : d.delivered < d.appealServed.getD (d.delivered.addDays 8) := by
    cases ha : d.appealServed with
    | some a => exact happ a ha
    | none => rw [Option.getD_none]; exact lt_addDays hdel 8 (by decide)
  rw [he]
  exact date_lt_of_le_of_lt h1 (date_lt_of_le_of_lt hend h2)

/-- The two rules govern no common case. -/
theorem not_genuine : ¬ GenuineConflict (byExam .onFinality) byInterview := by
  intro ⟨k, h⟩
  obtain ⟨hk, hw⟩ := h.1.1.1
  obtain ⟨_, d, hd⟩ := h.1.2.1.1
  have h1 : (plusMonths k.appointed 6).key < (k.ended .onFinality).key := never_within_six_months k hk d hd
  have h2 : (k.ended .onFinality).key ≤ (plusMonths k.appointed 6).key := hw
  omega

/-- Appointed and on duty on 1 March 2027, dismissed by a decision delivered on 1 September 2027; candidate 1 has the most points in the
exam, candidate 2 the better interview. -/
def lastDay : Case :=
  { appointed := ⟨2027, 3, 1⟩,
    reason := .probation { starts := ⟨2027, 3, 1⟩, delivered := ⟨2027, 9, 1⟩, appealServed := none },
    topInExam := 1, nextByInterview := 2 }

theorem lastDay_regular : lastDay.Regular := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, ?_⟩
  intro a ha
  cases ha

/-- The same, with the duty taken up a month after the appointment. -/
def lateStart : Case :=
  { lastDay with
    reason := .probation { starts := ⟨2027, 4, 1⟩, delivered := ⟨2027, 10, 1⟩, appealServed := none } }

theorem lateStart_regular : lateStart.Regular := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, ?_⟩
  intro a ha
  cases ha

/-- A civil servant who left after two months. -/
def leaver : Case := { lastDay with reason := .other ⟨2027, 5, 1⟩ }

theorem leaver_no_probation : ¬ ∃ d, leaver.reason = .probation d := by
  intro ⟨_, h⟩
  exact Reason.noConfusion h

/-- The reading not taken: with the end on delivery the two meet on the last day, and as whole rules neither is narrower. -/
theorem conflict_if_ended_at_once : GenuineConflict (byExam .atOnce) byInterview := by
  refine ⟨lastDay, ⟨Norm.applies_of_no_exceptions rfl ⟨lastDay_regular, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨lastDay_regular, _, rfl⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h1 : c = 1 := h1
    have h2 : c = 2 := h2
    omega
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      exact leaver_no_probation (h.1 leaver ⟨⟨by decide, trivial⟩, by decide⟩).2
    · intro h
      have := (h.1 lateStart ⟨lateStart_regular, _, rfl⟩).2
      exact absurd this (by decide)

/-- Čl. 34 st. 5 in the only window where the two can meet: the end within six months of the appointment, which is also the condition of
čl. 33 st. 3. -/
def byInterviewInWindow : Norm Case Nat :=
  { byInterview with
    scope := fun k => (k.Regular ∧ k.ended .atOnce ≤ plusMonths k.appointed 6) ∧ ∃ d, k.reason = .probation d }

/-- There one reason stands against any reason. -/
theorem settled_in_window_if_ended_at_once : Settled byInterviewInWindow (byExam .atOnce) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨leaver, ⟨⟨by decide, trivial⟩, by decide⟩, fun h => leaver_no_probation h.2⟩

end BihLaw.Findings.Bih1445
