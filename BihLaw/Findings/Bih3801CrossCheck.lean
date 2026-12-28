import BihLaw.Defects

/-!
# BIH-3801 (cross-check, MH-2729)

The police of Republika Srpska must ban a peaceful assembly that is not reported in time (čl. 13 st. 1 tač. b), by a
decision made at least 24 hours before its reported beginning (st. 2). For one reported later than that no decision can
comply.

Second formalization, written from the claim and the corpus text before the first module was opened. The method's module
`docs/method/defects.md` was read first, as the issue type requires; its general rules on impossible duties shaped the model.
-/

namespace BihLaw.Findings.Bih3801CrossCheck

/-- A reported assembly. -/
structure Assembly where
  /-- An organised, peaceful gathering of several people to express convictions or interests in public (čl. 8 st. 1),
  in a place suitable for it (čl. 2, 3). -/
  peaceful : Bool
  /-- A meeting of a registered party, union or association in closed premises, which is not reported (čl. 11). -/
  exempt : Bool
  /-- Whole hours from the receipt of the report to the reported beginning. -/
  hoursBefore : Nat
  /-- The report has all that čl. 10 asks for ('uredno'). -/
  complete : Bool
  /-- It explains why it was not made in the ordinary time (čl. 9 st. 4). -/
  explained : Bool

/-- What the competent body does about the report. -/
structure Conduct where
  /-- It bans the assembly by a decision. -/
  ban : Bool
  /-- Whole hours from the making of the decision to the reported beginning. -/
  hoursBefore : Nat

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službeni glasnik Republike Srpske 118/08", article }

/-- čl. 9 st. 4: 'Izuzetno od stava 2. ovog člana, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48
sati prije početka održavanja mirnog okupljanja, uz obrazloženje neprijavljivanja u roku iz stava 2. ovog člana.' -/
def specialReasons : OpenTerm Assembly :=
  { term := "naročito opravdanih razloga"
    source := law "čl. 9 st. 4"
    decidedBy := "the Ministry of the Interior (organisational unit), on appeal the minister"
    why := "The law does not say which reasons are particularly justified." }

/-- Reported in time. Čl. 9 st. 2: 'najkasnije pet dana prije početka održavanja mirnog okupljanja' (120 hours); čl. 9
st. 4: up to 48 hours before, for particularly justified reasons **and** with an explanation. -/
def InTime (s : Assembly) : Prop :=
  120 ≤ s.hoursBefore ∨ (48 ≤ s.hoursBefore ∧ s.explained = true ∧ specialReasons.Holds s)

/-- Čl. 13 st. 1: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … b) nije blagovremeno i uredno
prijavljen'. Conditions: a peaceful assembly that has to be reported (čl. 9 st. 1, not čl. 11), whose report is not both in
time and complete. -/
def Governed (s : Assembly) : Prop :=
  s.peaceful = true ∧ s.exempt = false ∧ ¬ (InTime s ∧ s.complete = true)

/-- What complying takes:
* the decision bans the assembly (čl. 13 st. 1);
* it is made in time (čl. 13 st. 2): 'Rješenje iz stava 1. ovog člana mora se donijeti najkasnije 24 sata prije prijavljenog
  početka održavanja mirnog okupljanja';
* it is not made before the report arrived: it rules on how the assembly was reported (st. 1 tač. b), and its time runs
  back from the **reported** beginning (st. 2), which exists only with the report (čl. 10 st. 1 tač. b). -/
def Complies (s : Assembly) (c : Conduct) : Prop :=
  c.ban = true ∧ 24 ≤ c.hoursBefore ∧ c.hoursBefore ≤ s.hoursBefore

def ban : Norm Assembly Conduct :=
  { source := law "čl. 13 st. 1 tač. b (with st. 2)"
    enacted := 20081224
    scope := Governed
    deontic := .duty Complies }

/-- The report of a peaceful protest, complete, arrives six hours before the beginning. -/
def witness : Assembly :=
  { peaceful := true, exempt := false, hoursBefore := 6, complete := true, explained := true }

/-- Six hours are too late even with an explanation and the best reasons: čl. 9 st. 4 ends at 48 hours. -/
theorem witness_governed : ban.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [ban, Governed, InTime, witness])

/-- The assembly of the witness was reported six hours before its beginning, so not in time, and čl. 13 st. 1 tač. b
orders the ban. The ban had to be made at least 24 hours before the beginning, 18 hours or more before the report came. No
decision complies. -/
theorem defect : ImpossibleDuty ban := by
  refine ⟨witness, witness_governed, ?_⟩
  intro c ⟨_, h1, h2⟩
  have h3 : c.hoursBefore ≤ 6 := h2
  omega

/-- The duty is impossible for every late report with less than 24 hours left. -/
theorem impossible_below_24 (s : Assembly) (hp : s.peaceful = true) (he : s.exempt = false)
    (h : s.hoursBefore < 24) : ImpossibleDutyAt ban s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hp, he, ?_⟩, ?_⟩
  · rintro ⟨h1 | h1, _⟩ <;> omega
  · intro c ⟨_, h1, h2⟩
    omega

/-- Control: with 24 hours or more left it can be met. -/
theorem possible_from_24 (s : Assembly) (h : 24 ≤ s.hoursBefore) : ¬ ImpossibleDutyAt ban s :=
  fun hi => hi.2 ⟨true, 24⟩ ⟨rfl, Nat.le_refl _, h⟩

/-- A reading not taken: st. 2 bounds the power, so that after the 24 hours the duty of st. 1 is no longer there and the
late assembly simply goes unbanned. Against it: st. 2 says how the decision 'mora se donijeti', and st. 1 says 'će …
zabraniti' of every assembly not reported in time, with no case left out; the law nowhere says what happens to one
reported within the last day. -/
def banIfTimeBoundsPower : Norm Assembly Conduct :=
  { ban with exceptions := [{ source := law "čl. 13 st. 2", holds := fun s => s.hoursBefore < 24 }] }

/-- Control: on that reading the duty is never impossible. -/
theorem not_impossible_if_time_bounds_power : ¬ ImpossibleDuty banIfTimeBoundsPower :=
  fun ⟨_, ha, hu⟩ =>
    hu ⟨true, 24⟩ ⟨rfl, Nat.le_refl _, Nat.le_of_not_lt (ha.2 _ (List.mem_singleton.2 rfl))⟩

/-- Another reading not taken: st. 2 only tells the body to hurry, and a later decision still complies. -/
def banIfTimeOnlyInstructs : Norm Assembly Conduct :=
  { ban with deontic := .duty fun s c => c.ban = true ∧ c.hoursBefore ≤ s.hoursBefore }

/-- Control: on that reading it is never impossible either. -/
theorem not_impossible_if_time_only_instructs : ¬ ImpossibleDuty banIfTimeOnlyInstructs :=
  fun ⟨_, _, hu⟩ => hu ⟨true, 0⟩ ⟨rfl, Nat.zero_le _⟩

end BihLaw.Findings.Bih3801CrossCheck
