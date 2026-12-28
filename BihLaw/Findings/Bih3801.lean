import BihLaw.Defects

/-!
# BIH-3801: a peaceful assembly reported less than 24 hours before it begins must be banned as reported late, by a decision made at least 24 hours before (RS Zakon o javnom okupljanju čl. 13 st. 1 tač. b with st. 2)

Formalized in MH-2658. The defect is proved on the words of st. 1 and 2 read side by side. Another reading of st. 2 removes it and the text does not decide between them, so the finding stays a candidate.

**The law** (Službeni glasnik Republike Srpske 118/08):
* čl. 13 st. 1: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … b) nije blagovremeno i uredno prijavljen'.
* čl. 13 st. 2: 'Rješenje iz stava 1. ovog člana mora se donijeti najkasnije 24 sata prije prijavljenog početka održavanja mirnog okupljanja.'
* čl. 9 st. 2: the report is due 'najkasnije pet dana prije početka' (120 hours); st. 4: with specially justified reasons 'najkasnije 48 sati prije početka'. So a report less than 48 hours before is late whatever its reasons, and the open term of st. 4 plays no
  part in the witness.
* čl. 11: meetings of registered organisations in closed rooms are not reported.

**What makes the duty impossible**: the police decide on a report that names the place, the time and the organiser (čl. 9 st. 3, 10); before they know of the assembly there is nothing to ban. Whoever learns of it earlier can still ban it in time
(`met_if_known_24_hours_before`): the report is then late already, and st. 1 does not ask how the police learned of the assembly.

**Readings of st. 2** (`Reading`):
* `.duty`: a last hour for a decision st. 1 orders in every listed case. For it: 'će zabraniti' and 'mora' are both orders, st. 2 has no words on what follows once the hour has passed, and the ground is the lateness itself, so the latest reports are those it is
  most plainly meant for. The appeal decisions of BIH-3344 and BIH-3345 were read so.
* `.limitOfPower`: after that hour the police may no longer ban, so st. 1 asks nothing of them (`not_defect_if_limit_of_power`). For it: the hour protects the organiser, who must be able to appeal and to call the assembly off (čl. 14 st. 4, 6); the officers may
  still stop a dangerous assembly (čl. 21); and time limits for bans in the cantonal laws were read so in the searches (documentation/leads/mh-1651-public-order.md, mh-1999-public-gatherings.md). BIH-3796 and BIH-3378 leave such reports out of the ban too.
-/

namespace BihLaw.Findings.Bih3801

/-- A peaceful assembly that has to be reported. Times are hours before its reported beginning, so a larger number is earlier. -/
structure Report where
  /-- a report is due (čl. 9 st. 1, čl. 11) -/
  due : Bool
  /-- the report reaches the police -/
  reported : Nat
  /-- the police learn of the assembly, at the latest from the report -/
  known : Nat
  /-- the report gives specially justified reasons that the police accept (čl. 9 st. 4) -/
  excused : Bool
  /-- in due form ('uredno', čl. 10) -/
  complete : Bool
  deriving Repr

/-- The decision that bans the assembly. -/
structure Ban where
  /-- hours before the beginning at which it is made ('donijeti') -/
  made : Nat
  deriving Repr

inductive Reading where
  | duty
  | limitOfPower
  deriving Repr, DecidableEq

def InTime (s : Report) : Prop := 120 ≤ s.reported ∨ (48 ≤ s.reported ∧ s.excused = true)

/-- Čl. 13 st. 1 tač. b with st. 2 (quoted above). Conditions: a report is due and was not made both in time and in due form; on `.limitOfPower` also that the hour of st. 2 had not passed when the police learned of the assembly.
Compliant: a ban made after the police know of the assembly and at least 24 hours before its beginning (that it must also wait until
the report is late is not asked for, which only makes the duty easier to meet). -/
def mustBan (r : Reading) : Norm Report Ban :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju",
        gazette := "Službeni glasnik Republike Srpske 118/08", article := "čl. 13 st. 1 tač. b, st. 2" }
    scope := fun s => s.due = true ∧ s.reported ≤ s.known ∧ ¬ (InTime s ∧ s.complete = true) ∧ (r = .limitOfPower → 24 ≤ s.known)
    deontic := .duty fun s c => c.made ≤ s.known ∧ 24 ≤ c.made }

/-- Where the duty governs, it cannot be met exactly when the police learn of the assembly less than 24 hours before it. -/
theorem impossible_iff (r : Reading) (s : Report) (h : (mustBan r).scope s) : ImpossibleDutyAt (mustBan r) s ↔ s.known < 24 := by
  constructor
  · intro hi
    exact Nat.lt_of_not_le fun hk => hi.2 ⟨s.known⟩ ⟨Nat.le_refl _, hk⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun c hc => ?_⟩
    have hc : c.made ≤ s.known ∧ 24 ≤ c.made := hc
    omega

/-- A complete report six hours before the beginning; the police knew nothing earlier. -/
def witness : Report := { due := true, reported := 6, known := 6, excused := false, complete := true }

/-- The witness in words: on Friday morning an organiser reports, in due form, a protest on a square for the same afternoon, six hours later. The police had not heard of it. The report is late whatever its reasons, so st. 1 orders the ban; by st. 2 the ban had
to be made 18 hours before the report arrived. -/
theorem defect : ImpossibleDuty (mustBan .duty) :=
  ⟨witness, (impossible_iff _ witness (by simp [mustBan, witness, InTime])).2 (by decide)⟩

/-- The reasons for the delay do not help: with accepted reasons the report is as late. -/
theorem defect_with_reasons : ImpossibleDuty (mustBan .duty) :=
  ⟨{ witness with excused := true }, (impossible_iff _ _ (by simp [mustBan, witness, InTime])).2 (by decide)⟩

/-! ## Controls -/

/-- The other reading: if st. 2 limits the power to ban, the duty can be met wherever it governs. -/
theorem not_defect_if_limit_of_power : ¬ ImpossibleDuty (mustBan .limitOfPower) := by
  intro ⟨s, ha, hu⟩
  exact hu ⟨s.known⟩ ⟨Nat.le_refl _, ha.1.2.2.2 rfl⟩

/-- Police who know of the assembly 24 hours before it can meet the duty, also where the report comes later. -/
theorem met_if_known_24_hours_before (r : Reading) (s : Report) (h : 24 ≤ s.known) : ¬ ImpossibleDutyAt (mustBan r) s :=
  fun hi => hi.2 ⟨s.known⟩ ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih3801
