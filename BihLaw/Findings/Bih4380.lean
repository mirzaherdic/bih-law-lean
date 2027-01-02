import BihLaw.Defeasible

/-!
# BIH-4380: vocational rehabilitation of a war invalid, Srednjobosanski kanton: the commission's time and the municipal service's time

Srednjobosanski kanton, Zakon o dopunskim pravima branilaca (7/16, 6/26):

* čl. 24 st. 1: 'Na zahtjev ratnog vojnog invalida i demobiliziranog branioca, pravo na profesionalnu rehabilitaciju utvrđuje se na osnovu nalaza, ocjene i mišljenja
  komisije stručne ustanove za ocjenjivanje radne sposobnosti …'
* čl. 24 st. 2: 'Komisija iz stava 1. ovoga člana dužna je, u roku od 30 dana od dana primitka zahtjeva, ocijeniti radnu sposobnost i o tome, u daljnjem roku od
  osam dana, napismeno obavijestiti demobiliziranog branioca i općinsku službu …'
* čl. 25 st. 1: the municipal service 'dužna je uputiti ratnog vojnog invalida na profesionalnu rehabilitaciju u roku od 30 dana od dana podnošenja zahtjeva ratnog
  vojnog invalida, odnosno odmah na početku određenog oblika profesionalne rehabilitacije ako to zahtijeva rok dulji od 30 dana.'
* čl. 25 st. 2: a demobilised veteran is referred within 60 days 'od dana stjecanja prava'.

**Permission.** Two ceilings do not clash as duties; the commission's time also tells it that it is in time until its last day (as in BIH-1150, BIH-2627). The
conduct is the day of the finding. What čl. 25 st. 1 asks of that day: that the service can still refer in time and after it. That the referral comes after the
finding is an inference: one is referred on a right, and čl. 24 st. 1 has the right established on the finding.

**The eight days.** St. 2 names only the demobilised veteran as the one to be told. The main theorem does without them: the 30 days run from the day the commission
receives the request, those of the service from the filing. With them (a war invalid who is also a demobilised veteran): `conflict_with_report`.

**The reading that decides: priority.** Both norms stand in one act, so only *lex specialis* could order them. Čl. 24 speaks of war invalids and demobilised veterans, čl. 25 st. 1
of war invalids alone. The commission's time exists only once it has received a request ('od dana primitka zahtjeva'); the service's duty runs from
the filing, also while nobody has passed the request on. With receipt as a condition the scopes cross and nothing settles the pair (`conflict`). If
receipt only starts the count, čl. 25 st. 1 is strictly narrower and prevails (`settled_if_receipt_only_starts_count`): the commission would have to be quicker for war
invalids. No clause decides between the two.
-/

namespace BihLaw.Findings.Bih4380

open BihLaw

/-- A request for vocational rehabilitation by a person who meets čl. 22. Days are counted from its filing (day 0). -/
structure Request where
  warInvalid : Bool
  demobilisedVeteran : Bool
  /-- The commission has received the request. -/
  reachedCommission : Bool
  /-- The day it received it. -/
  received : Nat
  /-- The form of rehabilitation starts only after more than 30 days (čl. 25 st. 1, second half). -/
  startsLater : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o dopunskim pravima branilaca"
    gazette := "Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26", article := article }

/-- With the finding known on day `o`, a referral on day `d` is in time (čl. 25 st. 1) and rests on the finding (čl. 24 st. 1). -/
def Lawful (o d : Nat) : Prop := d ≤ 30 ∧ o ≤ d

/-- Čl. 24 st. 2 with st. 1 (quoted above). Conditions: a request of a war invalid or a demobilised veteran, received by the commission. Allowed: the finding up
to the 30th day from receipt. -/
def commissionTime : Norm Request Nat :=
  { source := src "čl. 24 st. 2"
    scope := fun s => (s.warInvalid = true ∨ s.demobilisedVeteran = true) ∧ s.reachedCommission = true
    deontic := .permission fun s o => o ≤ s.received + 30 }

/-- Čl. 25 st. 1 with čl. 24 st. 1 (quoted above). Condition: a request of a war invalid. The day of the finding must leave a lawful day for the referral.
Exception: the second half of the sentence. -/
def serviceTime : Norm Request Nat :=
  { source := src "čl. 25 st. 1"
    scope := fun s => s.warInvalid = true
    exceptions := [ { source := src "čl. 25 st. 1", holds := fun s => s.startsLater = true } ]
    deontic := .duty fun _ o => ∃ d, Lawful o d }

theorem no_lawful_day (o : Nat) (h : 30 < o) : ¬ ∃ d, Lawful o d := by
  intro ⟨d, h1, h2⟩
  omega

theorem service_applies (s : Request) (h1 : s.warInvalid = true) (h2 : s.startsLater = false) : serviceTime.applies s := by
  refine ⟨h1, ?_⟩
  intro e he
  simp only [serviceTime, List.mem_singleton] at he
  subst he
  simp [h2]

/-- Witness: an unemployed war invalid files the request on 1 March; the commission receives it on 5 March (day 4). A course can start at any time. -/
def witness : Request :=
  { warInvalid := true, demobilisedVeteran := true, reachedCommission := true, received := 4, startsLater := false }

/-- A request of a demobilised veteran who is no war invalid. -/
def veteranOnly : Request := { witness with warInvalid := false }

/-- A war invalid's request that has not been passed on. -/
def notPassedOn : Request := { witness with reachedCommission := false }

/-- The commission gives its finding on 4 April (day 34), in time under čl. 24 st. 2; the service had to refer by 31 March (day 30). -/
theorem conflict : GenuineConflict commissionTime serviceTime := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, service_applies _ rfl rfl, 34, (by decide : 34 ≤ 4 + 30),
    no_lawful_day 34 (by decide)⟩, ?_⟩
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := veteranOnly) ⟨Or.inr rfl, rfl⟩ (fun h => Bool.noConfusion h)
  · exact not_moreSpecific_of (t := notPassedOn) rfl (fun h => Bool.noConfusion h.2)

/-- Čl. 24 st. 2 with the eight days for the report, which the paragraph gives for a demobilised veteran. The conduct is the day the service learns the finding. -/
def commissionTimeWithReport : Norm Request Nat :=
  { source := src "čl. 24 st. 2"
    scope := fun s => s.demobilisedVeteran = true ∧ s.reachedCommission = true
    deontic := .permission fun s o => o ≤ s.received + 30 + 8 }

/-- With the report the service may learn the finding on day 38 even if the commission received the request on the day of filing. -/
theorem conflict_with_report : GenuineConflict commissionTimeWithReport serviceTime := by
  refine ⟨{ witness with received := 0 }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, service_applies _ rfl rfl, 38,
    (by decide : 38 ≤ 0 + 30 + 8), no_lawful_day 38 (by decide)⟩, ?_⟩
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := veteranOnly) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h)
  · exact not_moreSpecific_of (t := notPassedOn) rfl (fun h => Bool.noConfusion h.2)

/-! ## Controls -/

/-- The commission's time with receipt as the start of the count only. -/
def commissionTimeAnyRequest : Norm Request Nat :=
  { commissionTime with scope := fun s => s.warInvalid = true ∨ s.demobilisedVeteran = true }

/-- On that reading the rule for the war invalid alone is special and prevails. -/
theorem settled_if_receipt_only_starts_count : Settled serviceTime commissionTimeAnyRequest :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, veteranOnly, Or.inr rfl, fun h => Bool.noConfusion h⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A finding by day 30 leaves a lawful day. -/
theorem in_time (o : Nat) (h : o ≤ 30) : ∃ d, Lawful o d := ⟨30, Nat.le_refl _, h⟩

/-- A form that starts only after 30 days: the referral waits for its start and nothing collides. -/
theorem no_collision_if_starts_later (s : Request) (h : s.startsLater = true) : ¬ Collide commissionTime serviceTime s :=
  not_collide_of_defeated_right ⟨_, by simp [serviceTime]; rfl, h⟩

/-- The reading not taken: if the 'zahtjev' of čl. 25 st. 1 were a second one, filed on a day `r` after the finding, every finding would leave a lawful day.
Čl. 25 st. 2 counts from the day the right was acquired; st. 1 does not. -/
theorem apart_if_second_request (o r : Nat) (h : o ≤ r) : ∃ d, d ≤ r + 30 ∧ o ≤ d := ⟨r, Nat.le_add_right _ _, h⟩

/-- The reading not taken: čl. 24 st. 2 only as a limit. One day of the finding then keeps both. -/
theorem apart_if_only_a_ceiling (s : Request) : ∃ o, o ≤ s.received + 30 ∧ ∃ d, Lawful o d :=
  ⟨0, Nat.zero_le _, 30, Nat.le_refl _, Nat.zero_le _⟩

end BihLaw.Findings.Bih4380
