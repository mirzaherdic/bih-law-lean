import BihLaw.Defects

/-!
# BIH-3827: an extension of an involuntary placement to be proposed 7 days before its end, where the court set fewer than 7 days (Brčko Zakon o zaštiti lica s mentalnim poremećajima čl. 25)

Formalized in MH-3123.

Zakon o zaštiti lica s mentalnim poremećajima (ZZL), Službeni glasnik Brčko distrikta BiH 12/06.
* čl. 25: 'Ako zdravstvena ustanova utvrdi da prisilno smješteno lice treba ostati smješteno i nakon isteka trajanja prisilnog smještaja određenog u rješenju suda, dužna je da 7 dana prije isteka toga vremena
  predloži sudu donošenje rješenja o produženju prisilnog smještaja koji ne može biti duži od šest mjeseci.'
* čl. 24 st. 1: 'Ako sud odluči da se zadržano lice smjesti u zdravstvenu ustanovu odredit će i vrijeme trajanja prisilnog smještaja koje ne može biti duže od šest mjeseci.' No shortest time.
* čl. 26: the extension is ruled on 'po istom postupku' as the first ruling, 'najkasnije do isteka prethodno određenog trajanja prisilnog smještaja'.

**No other rule gives another time.** The Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine čl. 52 (30 days) gives way to this article (BIH-3686), and would leave still less time.

**What makes compliance impossible.** What is to be extended is the time 'određenog u rješenju suda', so nothing can be proposed before the ruling. The proposal is due 7 days before the end. Where the ruling
sets fewer than 7 days, that day lies before the ruling.

**The reading** (`Reading`). `.asWritten`: the duty holds for every placed person who must stay longer, and the proposal is due at the latest 7 days before the end (a proposal on exactly that day is stricter, and
impossible all the more: `exact_day_impossible`). The others are not taken, and on each of them there is no defect:
* `.onlyWithTimeLeft`: a duty only where 7 days are left when the need is found. The article writes no such case, and the institution would then have no duty to propose at all.
* `.promptlyIfLate`: where 7 days are not left, a proposal before the end is enough. The article writes no such case either.
* `.window`: a proposal within the last 7 days. The fine for this duty says 'u roku od 7 dana prije isteka' (čl. 41 tač. i), which can be read so and is the act's own paraphrase of the duty: the strongest point against the
  finding. But čl. 25 has no 'u roku' and names a point in time. A window would also forbid an early proposal and let one come on the last day, though the court must hear the matter again before the end (čl. 26).
That the first is the reading is an inference, and the finding depends on it (the choice made for the same duty in the RS law, BIH-3963).
-/

namespace BihLaw.Findings.Bih3827

/-- A court's ruling on an involuntary placement, and what the institution finds. Days are counted from the ruling (day 0), before which no extension of its time can be proposed. -/
structure Placement where
  /-- The person is placed under a ruling of the non-contentious court (čl. 23, 24). Measures against offenders are executed under other laws (čl. 32 st. 2) and are outside. -/
  byRuling : Bool
  /-- The time the court set, in days. -/
  term : Nat
  /-- čl. 24 st. 1: not longer than six months (184 days is the longest six months can be). -/
  atMostSixMonths : term ≤ 184
  /-- The institution finds that the person must stay longer. -/
  mustStayLonger : Bool
  /-- The day on which it finds so. -/
  found : Nat
  /-- It finds so while the placement runs. -/
  foundInTerm : found < term

inductive Reading where
  | asWritten
  | onlyWithTimeLeft
  | promptlyIfLate
  | window
  deriving Repr, DecidableEq

/-- What čl. 25 asks: a proposal not before the need is found, and in the time the reading gives. -/
def inTime (r : Reading) (p : Placement) (day : Nat) : Prop :=
  p.found ≤ day ∧
    match r with
    | .asWritten => day + 7 ≤ p.term
    | .onlyWithTimeLeft => day + 7 ≤ p.term
    | .promptlyIfLate => day + 7 ≤ p.term ∨ (p.term < p.found + 7 ∧ day < p.term)
    | .window => p.term ≤ day + 7 ∧ day < p.term

/-- čl. 25 (quoted above).

Conditions encoded: a person placed by a ruling of the court under that chapter; the institution finds that the person must stay longer; on `.onlyWithTimeLeft` also 7 days are left then. No exception is written
in the act. Conduct: the day of the proposal. -/
def propose (r : Reading) : Norm Placement Nat :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti lica s mentalnim poremećajima",
        gazette := "Službeni glasnik Brčko distrikta BiH 12/06", article := "čl. 25" }
    scope := fun p => p.byRuling = true ∧ p.mustStayLonger = true ∧ (r = .onlyWithTimeLeft → p.found + 7 ≤ p.term)
    deontic := .duty (inTime r) }

theorem governs {p : Placement} (h : p.byRuling = true) (hl : p.mustStayLonger = true) : (propose .asWritten).applies p :=
  Norm.applies_of_no_exceptions rfl ⟨h, hl, fun e => Reading.noConfusion e⟩

/-- Where fewer than 7 days are left when the need is found, no day of proposal complies. -/
theorem late_impossible (p : Placement) (h : p.term < p.found + 7) (day : Nat) : ¬ inTime .asWritten p day := by
  intro ⟨hf, ht⟩
  have ht : day + 7 ≤ p.term := ht
  omega

/-- Every placement for fewer than 7 days that must be extended, however early the need is found. -/
theorem short_term_impossible (p : Placement) (h : p.byRuling = true) (hl : p.mustStayLonger = true) (ht : p.term < 7) : ImpossibleDutyAt (propose .asWritten) p :=
  ⟨governs h hl, late_impossible p (by omega)⟩

/-- Placement for 5 days; after 3 of them the institution finds that the person must stay longer. -/
def witness : Placement :=
  { byRuling := true, term := 5, atMostSixMonths := by decide, mustStayLonger := true, found := 3, foundInTerm := by decide }

/-- A court places a person for five days (lawful: čl. 24 st. 1 sets only a longest time), and on day 3 the institution finds that the person must stay longer. The proposal was due two days before the ruling whose
time it would extend. The case falls under čl. 25: a placement ordered by the court and the institution's finding. -/
theorem defect : ImpossibleDuty (propose .asWritten) :=
  ⟨witness, short_term_impossible witness rfl rfl (by decide)⟩

/-- The same without any delay of the institution: it finds the need on the day of the ruling. -/
theorem defect_found_at_once : ImpossibleDutyAt (propose .asWritten) { witness with found := 0, foundInTerm := by decide } :=
  short_term_impossible _ rfl rfl (by decide)

/-- If the proposal had to be made exactly 7 days before the end, the short placement would leave no day either. -/
theorem exact_day_impossible (p : Placement) (ht : p.term < 7) (day : Nat) : day + 7 ≠ p.term := by
  omega

/-- Control: where 7 days are left, a proposal on the day the need is found complies. -/
theorem met_with_time_left (p : Placement) (h : p.found + 7 ≤ p.term) : inTime .asWritten p p.found :=
  ⟨Nat.le_refl _, h⟩

/-- Control: read as a duty only where 7 days are left, it can always be met. -/
theorem onlyWithTimeLeft_meetable : ¬ ImpossibleDuty (propose .onlyWithTimeLeft) :=
  not_impossibleDuty_of_meetable (n := propose .onlyWithTimeLeft) rfl fun p h => ⟨p.found, Nat.le_refl _, h.1.2.2 rfl⟩

/-- Control: read as 'as soon as it finds so' where 7 days are not left, it can always be met. -/
theorem promptlyIfLate_meetable : ¬ ImpossibleDuty (propose .promptlyIfLate) :=
  not_impossibleDuty_of_meetable (n := propose .promptlyIfLate) rfl fun p _ => by
    refine ⟨p.found, Nat.le_refl _, ?_⟩
    by_cases h : p.found + 7 ≤ p.term
    · exact .inl h
    · exact .inr ⟨by omega, p.foundInTerm⟩

/-- Control: read as 'within the last 7 days', it can always be met, on the last day before the end at the latest. -/
theorem window_meetable : ¬ ImpossibleDuty (propose .window) :=
  not_impossibleDuty_of_meetable (n := propose .window) rfl fun p _ => by
    have hf := p.foundInTerm
    exact ⟨p.term - 1, by omega, by omega, by omega⟩

end BihLaw.Findings.Bih3827
