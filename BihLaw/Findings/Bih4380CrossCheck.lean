import BihLaw.Defeasible

/-!
# BIH-4380, cross-check (MH-3981)

Second formalization, written without reading `BihLaw.Findings.Bih4380` or the finding's explanation (`docs/method/cross-check.md`).

* Čl. 24 st. 1: "Na zahtjev ratnog vojnog invalida i demobiliziranog branioca, pravo na profesionalnu rehabilitaciju utvrđuje se na osnovu nalaza,
  ocjene i mišljenja komisije …"
* Čl. 24 st. 2: "Komisija iz stava 1. ovoga člana dužna je, u roku od 30 dana od dana primitka zahtjeva, ocijeniti radnu sposobnost i o tome, u
  daljnjem roku od osam dana, napismeno obavijestiti demobiliziranog branioca i općinsku službu …"
* Čl. 25 st. 1: the service "dužna je uputiti ratnog vojnog invalida na profesionalnu rehabilitaciju u roku od 30 dana od dana podnošenja zahtjeva
  ratnog vojnog invalida, odnosno odmah na početku određenog oblika profesionalne rehabilitacije ako to zahtijeva rok dulji od 30 dana."
* Čl. 25 st. 2: a demobilised veteran is referred within 60 days "od dana stjecanja prava".

**Readings.** The conduct is the day the service has the commission's report. Čl. 24 st. 2 is read as allowing the commission all of its time, and
the referral as waiting for the report, since the right is established on it (st. 1): both are inferences. St. 2 names only the veteran among those informed, but
"komisija iz stava 1." decides on the request of an invalid too. Čl. 25 st. 1 counts from the request of st. 1, not from a later one for the referral.

* The proviso of čl. 25 st. 1 is read for a form of rehabilitation that starts after the 30 days. Its words "ako to zahtijeva rok dulji od 30
  dana" may as well cover a referral that needs longer because the commission is not done; then nothing collides
  (`no_collision_if_proviso_covers_assessment`). No words decide.
* Čl. 24 st. 2 starts when the commission receives the request; an invalid's request that has not reached it falls under čl. 25 st. 1 alone, so the
  conditions cross. Without that condition čl. 25 st. 1, for invalids only, would be the special rule and prevail (`settled_if_receipt_is_no_condition`).
-/

namespace BihLaw.Findings.Bih4380CrossCheck

open BihLaw

inductive Applicant where
  | warInvalid
  | demobilisedVeteran
  deriving DecidableEq

/-- A request for vocational rehabilitation; days are counted from its filing. -/
structure Request where
  applicant : Applicant
  /-- unemployed and able to be rehabilitated (čl. 22) -/
  meetsConditions : Bool
  /-- the commission has the request -/
  reachedCommission : Bool
  /-- day it reached the commission -/
  receivedAfter : Nat
  /-- day the form of rehabilitation starts -/
  programmeStarts : Nat

def law (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o dopunskim pravima branilaca"
    gazette := "Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26", article }

/-- Čl. 24 st. 2 with st. 1: 30 days to assess and eight more to report. Conduct: the day on which the service has the report. -/
def commissionTime : Norm Request Nat :=
  { source := law "čl. 24 st. 2"
    scope := fun s => s.reachedCommission = true
    deontic := .permission fun s d => d ≤ s.receivedAfter + 30 + 8 }

/-- Čl. 25 st. 1: some day up to the thirtieth is left for the referral once the report is there. -/
def referral : Norm Request Nat :=
  { source := law "čl. 25 st. 1"
    scope := fun s => s.applicant = .warInvalid ∧ s.meetsConditions = true
    exceptions := [{ source := law "čl. 25 st. 1 (odnosno odmah na početku …)", holds := fun s => 30 < s.programmeStarts }]
    deontic := .duty fun _ d => ∃ n, n ≤ 30 ∧ d ≤ n }

/-- An unemployed war invalid whose request reached the commission on the day of filing; the course starts on day 20. -/
def witness : Request :=
  { applicant := .warInvalid, meetsConditions := true, reachedCommission := true, receivedAfter := 0, programmeStarts := 20 }

theorem referral_applies : referral.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [referral, List.mem_singleton] at he
  subst he
  simp [witness]

/-- A report on day 38 is in time for the commission and leaves the service no day on which it could still refer the invalid in time. -/
theorem collide : Collide commissionTime referral witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, referral_applies, 38, ?_, ?_⟩
  · show 38 ≤ 0 + 30 + 8
    omega
  · intro ⟨n, h1, h2⟩
    omega

/-- One act, conditions that cross, no clause on priority. -/
theorem conflict : GenuineConflict commissionTime referral :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with applicant := .demobilisedVeteran }) rfl (fun h => by cases h.1))
    (not_moreSpecific_of (t := { witness with reachedCommission := false }) ⟨rfl, rfl⟩ (fun h => by cases h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If the proviso lets the referral wait as long as the report itself takes longer than 30 days, every report day leaves a lawful day. -/
theorem no_collision_if_proviso_covers_assessment (s : Request) :
    ¬ Collide commissionTime { referral with deontic := .duty fun _ d => ∃ n, d ≤ n ∧ (30 < n → 30 < d) } s := by
  intro ⟨_, _, d, _, h⟩
  exact h ⟨d, Nat.le_refl d, fun h => h⟩

/-- Čl. 24 st. 2 for every request, whether the commission has it or not. -/
def commissionTimeForAll : Norm Request Nat := { commissionTime with scope := fun _ => True }

/-- Then čl. 25 st. 1 is strictly narrower and prevails. -/
theorem settled_if_receipt_is_no_condition : Settled referral commissionTimeForAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with applicant := .demobilisedVeteran }, trivial, fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If čl. 24 st. 2 only limits the commission and allows nothing, a report within 30 days keeps both. -/
theorem no_collision_if_only_a_limit (s : Request) :
    ¬ Collide { commissionTime with deontic := .duty fun s d => d ≤ s.receivedAfter + 30 + 8 } referral s :=
  fun h => h.2.2 0 ⟨Nat.zero_le _, 0, Nat.zero_le _, Nat.le_refl _⟩

end BihLaw.Findings.Bih4380CrossCheck
