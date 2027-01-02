import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2526: two days of paid leave for every blood donation 'neovisno od stavka (1)' (ŽZH police agreement čl. 22 st. 4) vs at most seven days a year 'iz prethodnih stavaka' (čl. 22 st. 7): no genuine conflict

Formalized in MH-3885.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine 20/24), čl. 22:
* st. 1: paid leave on listed occasions (item a: a death in the family, 'do 7 radnih dana').
* st. 4: 'U tijeku jedne kalendarske godine djelatniku će se odobrili plaćeni dopust u sljedećim slučajevima neovisno od stavka (1) ovog članka: a) za pripremanje stručnog
  ispita do 5 radnih dana, b) po svakom darivanju krvi 2 slijedeća radna dana ili 2 dana po želji djelatnika u roku od 30 dana, uz njegov pismeni zahtjev.'
* st. 5: two free days as a reward; st. 6: leave for examinations during schooling.
* st. 7: 'Ukupan zbroj dana plaćenog dopusta iz prethodnih stavaka, u jednoj kalendarskoj godini ne može preći 7 (sedam) dana, osim iz slučaja iz stavka (5).'

**St. 7 is a limit on the rights it adds up**, those of st. 4 among them. It speaks of the leave 'iz prethodnih stavaka', st. 4 is one of these, and it names the one
paragraph that is outside the sum. It has no other object than these rights: a total of leave is made of nothing else. So it is written as an `Exception` of st. 4 where the
days would pass seven. 'Neovisno od stavka (1)' then says that the donation is an occasion of its own beside those of st. 1. This is an inference from the words of st. 7;
no clause says 'osim ako'.

**The other reading** sets the two paragraphs side by side and takes 'neovisno od stavka (1)' as a right outside the sum. Then they collide (`collide_side_by_side`), but
leave for a donation is one of the cases of st. 7 and st. 4 is the narrower rule, so it prevails (`settled_side_by_side`). Which paragraph wins depends on the reading;
on neither are both owed.
-/

namespace BihLaw.Findings.Bih2526

open BihLaw

/-- The occasion for which an employee asks for paid leave. -/
inductive Ground where
  /-- an occasion of st. 1 -/
  | listed
  /-- st. 4 item a -/
  | professionalExam
  /-- st. 4 item b -/
  | bloodDonation
  /-- st. 5 -/
  | reward
  /-- st. 6 -/
  | schooling
  deriving Repr, DecidableEq

/-- A written request for paid leave of an employee of the ministry. -/
structure Request where
  ground : Ground
  /-- days of paid leave already used in the calendar year, without those of st. 5 -/
  used : Nat
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

/-- Čl. 22 st. 7 as a limit of the donor's leave: the two days would take the year's sum above seven. -/
def limit : Exception Request :=
  { source := source "čl. 22 st. 7", holds := fun r => 7 < r.used + 2 }

/-- Čl. 22 st. 4 tač. b with its own words only (quoted above). The conduct is the number of days the ministry grants. -/
def donorSideBySide : Norm Request Nat :=
  { source := source "čl. 22 st. 4 tač. b"
    enacted := 20240911
    scope := fun r => r.ground = .bloodDonation
    deontic := .duty fun _ days => days = 2 }

/-- Čl. 22 st. 4 tač. b read with st. 7. -/
def donor : Norm Request Nat := { donorSideBySide with exceptions := [limit] }

/-- Čl. 22 st. 7 (quoted above). Condition: any leave of the earlier paragraphs but that of st. 5. Compliant: the sum of the year stays at seven or below; a year in which more
was already used leaves no day. -/
def yearly : Norm Request Nat :=
  { source := source "čl. 22 st. 7"
    enacted := 20240911
    scope := fun r => r.ground ≠ .reward
    deontic := .duty fun r days => days = 0 ∨ r.used + days ≤ 7 }

/-- No situation makes both paragraphs owed: where the two days fit in the year both are met by granting them, and where they do not fit st. 7 limits st. 4. -/
theorem no_collision (r : Request) : ¬ Collide donor yearly r := by
  intro hc
  have hfit : ¬ 7 < r.used + 2 := hc.1.2 limit (List.mem_singleton.2 rfl)
  exact hc.2.2 2 ⟨rfl, Or.inr (by omega)⟩

/-- The candidate is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict donor yearly :=
  fun ⟨r, h⟩ => no_collision r h.1

/-- An employee who used seven days on the death of a parent and gives blood in the autumn. -/
def witness : Request := { ground := .bloodDonation, used := 7 }

/-- In the candidate's case st. 7 takes the day away: st. 4 does not govern and granting nothing is lawful. -/
theorem displaced_in_witness : ¬ donor.applies witness :=
  Norm.not_applies_of_defeated ⟨limit, List.mem_singleton.2 rfl, (by decide : 7 < 7 + 2)⟩

/-- St. 4 is not emptied: whoever has used five days or fewer gets the two days. -/
theorem donor_keeps (r : Request) (hg : r.ground = .bloodDonation) (hu : r.used ≤ 5) : donor.applies r := by
  refine ⟨hg, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  have h' : 7 < r.used + 2 := h
  omega

/-! ## Control: the two paragraphs side by side -/

/-- Without st. 7 as a limit the two collide in the candidate's case. -/
theorem collide_side_by_side : Collide donorSideBySide yearly witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (by decide : Ground.bloodDonation ≠ .reward), ?_⟩
  intro days ⟨h1, h2⟩
  have h1' : days = 2 := h1
  have h2' : days = 0 ∨ 7 + days ≤ 7 := h2
  omega

/-- But then st. 4 is the narrower rule of the same act and prevails. -/
theorem settled_side_by_side : Settled donorSideBySide yearly :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun r h => by
        have h' : r.ground = .bloodDonation := h
        show r.ground ≠ .reward
        rw [h']; decide,
      { ground := .listed, used := 0 }, (by decide : Ground.listed ≠ .reward), (by decide : ¬ Ground.listed = .bloodDonation)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_side_by_side : ¬ GenuineConflict donorSideBySide yearly :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_side_by_side) h

end BihLaw.Findings.Bih2526
