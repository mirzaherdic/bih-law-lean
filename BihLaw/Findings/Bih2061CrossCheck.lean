import BihLaw.Defeasible

/-!
# BIH-2061, cross-check (MH-1821)

Second formalization, written without reading `BihLaw.Findings.Bih2061` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1821 and the text in `corpus/`.

All in the rulebook, čl. 35 and 26.

* Čl. 35 st. 1 and 2: after the first failure the examination may be repeated within 30 to 90 days "od dana polaganja
  ispita", after the second once more "kroz daljih 90 dana".
* St. 3: "Ako niti nakon ponovljenog roka iz stava (2) ovog člana, kandidat ne položi ispit, upućuje se na ponovno obavljanje
  specijalizantskog, odnosno subspecijalizantskog staža u trajanju koje odredi ispitna komisija, a koje ne može biti kraće od
  90 dana."
* St. 5: "Ako kandidat ne pristupi polaganju specijalističkog, odnosno subspecijalističkog ispita ili odustane od započetog
  ispita bez opravdanog razloga, smatra se da ispit taj put nije položio i mora ga ponoviti u roku koji odredi ispitna
  komisija, a koji ne smije biti duži od 90 dana."
* Čl. 26 st. 1: "Nakon obavljenog programa specijalizantskog, odnosno subspecijalizantskog staža specijalizant, odnosno
  subspecijalizant polaže specijalistički, odnosno subspecijalistički ispit."

**Readings.** St. 5 deems the attempt failed 'taj put', so an absence at the third attempt is a third failure and st. 3
governs too; st. 5 has no words limiting it to the first two attempts. Its term does not name its first day. It is counted
from the examination the candidate missed, as st. 1 counts its own. (If it ran from the end of the new training, nothing
would collide: `no_conflict_if_counted_from_training_end`. St. 5 does not mention training.) The day of the event is not counted:
Zakon o upravnom postupku FBiH čl. 98 st. 2, "dan … u koji pada događaj od koga treba računati trajanje roka, ne uračunava se
u rok, već se za početak roka uzima prvi naredni dan". The candidate is sent to training after the missed examination, so the
training starts on day 1 at the earliest. The examination comes after it (čl. 26 st. 1).
-/

namespace BihLaw.Findings.Bih2061CrossCheck

open BihLaw

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26"
    article }

/-- What happened at the examination. -/
inductive Outcome where
  /-- sat to the end, 'nije položio' (čl. 33 st. 1) -/
  | failed
  /-- 'ne pristupi polaganju' -/
  | absent
  /-- 'odustane od započetog ispita' -/
  | gaveUp
  deriving DecidableEq, Repr

/-- A specialist (or subspecialist) examination not passed. -/
structure Situation where
  /-- how many times the candidate had not passed it before -/
  earlierFailures : Nat
  outcome : Outcome
  deriving DecidableEq, Repr

/-- What follows, in days after that examination (day 1 is the next day). -/
structure Conduct where
  /-- first day of the new training -/
  trainingStart : Nat
  /-- its length in days, 0 for none -/
  trainingDays : Nat
  /-- the day of the repeated examination -/
  examDay : Nat
  deriving DecidableEq, Repr

/-- Čl. 35 st. 5. -/
def bezOpravdanogRazloga : OpenTerm Situation where
  term := "bez opravdanog razloga"
  source := pravilnik "čl. 35 st. 5"
  decidedBy := "ispitna komisija"
  why := "the rulebook does not say which reasons justify staying away or giving up"

/-- The attempt counts as not passed: the candidate sat and failed, or stayed away or gave up without a justified reason. -/
def NotPassed (s : Situation) : Prop := s.outcome = .failed ∨ bezOpravdanogRazloga.Holds s

/-- Čl. 35 st. 3 with čl. 26 st. 1: a third attempt not passed. At least 90 days of new training first, the examination
after its last day. -/
def trainingFirst : Norm Situation Conduct where
  source := pravilnik "čl. 35 st. 3; čl. 26 st. 1"
  enacted := 20201027
  scope s := s.earlierFailures = 2 ∧ NotPassed s
  deontic := .duty fun _ c => 1 ≤ c.trainingStart ∧ 90 ≤ c.trainingDays ∧ c.trainingStart + c.trainingDays ≤ c.examDay

/-- Čl. 35 st. 5: any attempt the candidate stayed away from or gave up without a justified reason. The examination again
within at most 90 days. -/
def repeatWithin90 : Norm Situation Conduct where
  source := pravilnik "čl. 35 st. 5"
  enacted := 20201027
  scope s := (s.outcome = .absent ∨ s.outcome = .gaveUp) ∧ bezOpravdanogRazloga.Holds s
  deontic := .duty fun _ c => 1 ≤ c.examDay ∧ c.examDay ≤ 90

/-- The candidate, who failed twice, stays away from the third examination. -/
def witness : Situation := ⟨2, .absent⟩

/-- A candidate stays away from the first examination: only st. 5 governs. -/
def firstAttempt : Situation := ⟨0, .absent⟩

/-- If the commission finds no justified reason for the absence of `witness` (and there is such an absence at a first
attempt too, so that st. 5 is not merely a special case of st. 3), the candidate must first train for at least 90 days, which
puts the examination on day 91 or later, and must repeat it by day 90. The conditions of the two paragraphs cross: a third
failure by sitting falls under st. 3 only, an absence at a first attempt under st. 5 only. -/
theorem conflict (h : Determined [bezOpravdanogRazloga] witness)
    (h1 : Determined [bezOpravdanogRazloga] firstAttempt) : GenuineConflict trainingFirst repeatWithin90 := by
  have hw : bezOpravdanogRazloga.Holds witness := h _ (List.Mem.head _)
  have hf : bezOpravdanogRazloga.Holds firstAttempt := h1 _ (List.Mem.head _)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr hw⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, hw⟩, ?_⟩, ?_⟩
  · intro c ⟨⟨h1, h2, h3⟩, _, h5⟩
    omega
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · refine not_moreSpecific_of (t := ⟨2, .failed⟩) ⟨rfl, Or.inl rfl⟩ ?_
      intro hs
      rcases hs.1 with h | h <;> cases h
    · refine not_moreSpecific_of (t := firstAttempt) ⟨Or.inl rfl, hf⟩ ?_
      intro hs
      have := hs.1
      cases this

/-- On the reading that the 90 days of st. 5 run from the end of the new training, both can be met. -/
theorem no_conflict_if_counted_from_training_end :
    ∃ c : Conduct, (1 ≤ c.trainingStart ∧ 90 ≤ c.trainingDays ∧ c.trainingStart + c.trainingDays ≤ c.examDay) ∧
      c.examDay ≤ (c.trainingStart + c.trainingDays - 1) + 90 :=
  ⟨⟨1, 90, 91⟩, by decide⟩

end BihLaw.Findings.Bih2061CrossCheck
