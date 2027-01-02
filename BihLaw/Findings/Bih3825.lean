import BihLaw.Defeasible

/-!
# BIH-3825 (rejected): the extension of an insane offender's placement, 15 days before its end, and the fine that speaks of 30 days

Examined in MH-3123. Zakon o zaštiti osoba sa duševnim smetnjama, Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13.
* čl. 34 st. 1: 'Ako zdravstvena ustanova procjeni da prisilno smještena osoba treba ostati smještena i nakon isteka trajanja prisilnog smještaja određenog u rješenju suda, dužna je da 15 dana prije isteka toga
  vremena predloži sudu donošenje rješenja o produženju prisilnog smještaja.'
* čl. 54 st. 1: 'Pravna osoba će se kazniti za prekršaj … ako: … 9. u roku od 30 dana prije isteka trajanja prisilnog smještaja ne zatraži od suda donošenje rješenja o produženom prisilnom smještaju neuračunljive
  osobe (član 34. stav 1.)'.
* čl. 44 st. 3: čl. 22 to 37 apply to the placement of an insane offender.
Until 52/11 both said 30 days. 52/11 čl. 13 put 15 in čl. 34 and its čl. 24, which changed čl. 54, left item 9 as it was.

**The fine is the sanction of čl. 34 st. 1.** Item 9 names that paragraph in brackets, as the other items name theirs. What it punishes is a breach of that duty: an institution that made the proposal when čl. 34 st. 1
says has committed none. Then nobody is asked for anything čl. 34 does not ask, and nothing collides, whatever 'u roku od 30 dana prije isteka' means (`not_genuine`). This is an inference from the bracket; no clause says so.

**And by its words** 'u roku od 30 dana prije isteka' can be the last 30 days: the 15th day lies in them, so a proposal made as čl. 34 says is in time even if item 9 were a duty of its own
(`no_collision_if_window`). Only if item 9 is a duty of its own **and** means the 30th day at the latest can an institution that follows čl. 34 be fined (`collide_if_own_last_day`); even then a proposal by the
30th day meets both where the need is found by then and čl. 34 only names a last day (`both_met_if_found_early`). And item 9 would then be the narrower rule of the same act, for insane offenders only, so the pair
would be settled (`settled_if_own_duty`).

**What remains** is a slip of drafting: a figure that 52/11 forgot to change.
-/

namespace BihLaw.Findings.Bih3825

/-- A placement the institution holds a person under. Days are counted from the ruling (day 0). -/
structure Placement where
  /-- The time the court set, in days (čl. 33 st. 1, 34 st. 2). -/
  term : Nat
  /-- The person committed an offence while insane (čl. 44 st. 1). -/
  insaneOffender : Bool
  /-- The institution finds that the person must stay longer. -/
  mustStayLonger : Bool
  /-- The day on which it finds so. -/
  found : Nat
  /-- Čl. 34 st. 1 can still be met then. The other cases are BIH-3826 (a duty nobody can meet), whatever item 9 says. -/
  timeLeft : found + 15 ≤ term

/-- '15 dana prije isteka': the last day, or the only day, for the proposal. -/
inductive DutyReading where
  | atLatest
  | onThatDay
  deriving Repr, DecidableEq

/-- 'u roku od 30 dana prije isteka': within the last 30 days, or on the 30th day before the end at the latest. -/
inductive FineReading where
  | window
  | atLatest
  deriving Repr, DecidableEq

/-- Whether item 9 punishes the breach of čl. 34 st. 1 (the bracket), or sets a duty of its own. -/
inductive Role where
  | sanction
  | ownDuty
  deriving Repr, DecidableEq

/-- The proposal is made when čl. 34 st. 1 says. -/
def asArt34 (r : DutyReading) (p : Placement) (day : Nat) : Prop :=
  p.found ≤ day ∧
    match r with
    | .atLatest => day + 15 ≤ p.term
    | .onThatDay => day + 15 = p.term

/-- The proposal is made in the time item 9 names. -/
def asItem9 (t : FineReading) (p : Placement) (day : Nat) : Prop :=
  p.found ≤ day ∧
    match t with
    | .window => p.term ≤ day + 30 ∧ day < p.term
    | .atLatest => day + 30 ≤ p.term

/-- Čl. 34 st. 1 (quoted above), which čl. 44 st. 3 applies to insane offenders. Condition: a placed person who must stay longer. Conduct: the day of the proposal. -/
def propose (r : DutyReading) : Norm Placement Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti osoba sa duševnim smetnjama",
        gazette := "Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13", article := "čl. 34 st. 1" }
    scope := fun p => p.mustStayLonger = true
    deontic := .duty (asArt34 r) }

/-- Čl. 54 st. 1 tač. 9 (quoted above). Conditions: an insane offender ('neuračunljive osobe') who must stay longer (the extension of čl. 34 st. 1, in brackets). As a sanction it is kept by whoever kept čl. 34 st. 1,
and also by a proposal in its own time. -/
def fine (r : DutyReading) (t : FineReading) (o : Role) : Norm Placement Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti osoba sa duševnim smetnjama",
        gazette := "Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13", article := "čl. 54 st. 1" }
    scope := fun p => p.mustStayLonger = true ∧ p.insaneOffender = true
    deontic := .duty fun p day => asItem9 t p day ∨ (o = .sanction ∧ asArt34 r p day) }

/-- A proposal on the 15th day before the end always does what čl. 34 st. 1 says. -/
theorem fifteenth_day (r : DutyReading) (p : Placement) : asArt34 r p (p.term - 15) := by
  have h := p.timeLeft
  refine ⟨by omega, ?_⟩
  cases r
  · show p.term - 15 + 15 ≤ p.term
    omega
  · show p.term - 15 + 15 = p.term
    omega

/-- The rejection: the fine punishes the breach of čl. 34 st. 1, so the two never collide, on either reading of the 15 days and either reading of the 30. -/
theorem not_genuine (r : DutyReading) (t : FineReading) : ¬ GenuineConflict (propose r) (fine r t .sanction) := by
  intro ⟨p, ⟨_, _, hc⟩, _⟩
  exact hc (p.term - 15) ⟨fifteenth_day r p, .inr ⟨rfl, fifteenth_day r p⟩⟩

/-- The second ground: even as a duty of its own, a term of the last 30 days holds the 15th day. -/
theorem no_collision_if_window (r : DutyReading) (p : Placement) : ¬ Collide (propose r) (fine r .window .ownDuty) p := by
  intro ⟨_, _, hc⟩
  have h := p.timeLeft
  exact hc (p.term - 15) ⟨fifteenth_day r p, .inl ⟨by omega, by omega, by omega⟩⟩

/-- Control: both a duty of its own and a last day, and the need is found with at least 30 days left: a proposal at once meets both. -/
theorem both_met_if_found_early (p : Placement) (h : p.found + 30 ≤ p.term) :
    asArt34 .atLatest p p.found ∧ asItem9 .atLatest p p.found :=
  ⟨⟨Nat.le_refl _, by show p.found + 15 ≤ p.term; omega⟩, Nat.le_refl _, h⟩

/-- Placement for 180 days; on day 160 the institution finds that the insane offender must stay longer. -/
def late : Placement :=
  { term := 180, insaneOffender := true, mustStayLonger := true, found := 160, timeLeft := by decide }

/-- The reading not taken: item 9 a duty of its own, with the 30th day as the last. A need found 20 days before the end can be proposed in time under čl. 34 and not under item 9. -/
theorem collide_if_own_last_day (r : DutyReading) : Collide (propose r) (fine r .atLatest .ownDuty) late := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro day ⟨_, h⟩
  cases h with
  | inl h =>
    have h1 : 160 ≤ day := h.1
    have h2 : day + 30 ≤ 180 := h.2
    omega
  | inr h => exact Role.noConfusion h.1

/-- On that reading too the pair is settled: item 9 speaks of insane offenders only, čl. 34 st. 1 of every placed person. -/
theorem settled_if_own_duty (r : DutyReading) (t : FineReading) : Settled (fine r t .ownDuty) (propose r) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { late with insaneOffender := false }, rfl, fun h => Bool.false_ne_true h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3825
