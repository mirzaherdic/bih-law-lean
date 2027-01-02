import BihLaw.Defects

/-!
# BIH-3826: an extension of an involuntary placement to be proposed 15 days before its end, where the court set fewer than 15 days (FBiH Zakon o zaštiti osoba sa duševnim smetnjama čl. 34 st. 1)

Formalized in MH-3123.

Zakon o zaštiti osoba sa duševnim smetnjama (ZZO), Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13. The 15 days and the six months are text of 52/11 (čl. 12 and 13), before it 30 days and one year.
* čl. 34 st. 1: 'Ako zdravstvena ustanova procjeni da prisilno smještena osoba treba ostati smještena i nakon isteka trajanja prisilnog smještaja određenog u rješenju suda, dužna je da 15 dana prije isteka toga
  vremena predloži sudu donošenje rješenja o produženju prisilnog smještaja.'
* čl. 33 st. 1: 'Ako sud odluči da se primljena osoba zadrži u zdravstvenoj ustanovi odredit će i vrijeme zadržavanja koje ne može biti duže od šest mjeseci.' No shortest time. Čl. 34 st. 2 has the same form for an
  extension: 'u intervalima koji nisu duži od šest mjeseci'.
* čl. 35: the extension is ruled on 'po istom postupku' as the first ruling, 'najkasnije do isteka prethodno određenog trajanja prisilnog smještaja'.
* čl. 44 st. 3: čl. 22 to 37 apply to the placement of an insane offender. (Zakon o krivičnom postupku čl. 410 st. 3: the criminal court's temporary placement before it lasts six months, fixed; not the witness.)

**No other rule gives another time.** The Zakon o vanparničnom postupku čl. 55 (30 days) gives way to this article (BIH-3685), and would leave still less time.

**What makes compliance impossible.** What is to be extended is the time 'određenog u rješenju suda', so nothing can be proposed before the ruling. The proposal is due 15 days before the end. Where the ruling
sets fewer than 15 days, that day lies before the ruling.

**The reading** (`Reading`). `.asWritten`: the duty holds for every placed person who must stay longer, and the proposal is due at the latest 15 days before the end (a proposal on exactly that day is stricter, and
impossible all the more: `exact_day_impossible`). The others are not taken, and on each of them there is no defect:
* `.onlyWithTimeLeft`: a duty only where 15 days are left when the need is found. The article writes no such case, and the institution would then have no duty to propose at all.
* `.promptlyIfLate`: where 15 days are not left, a proposal before the end is enough. The article writes no such case either.
* `.window`: a proposal within the last 15 days. The fine for this duty says 'u roku od 30 dana prije isteka' (čl. 54 st. 1 tač. 9), which can be read so; čl. 34 st. 1 has no 'u roku' and names a point in time. A window would also forbid an early proposal and
  let one come on the last day, though the court must hear the matter again before the end (čl. 35).
That the first is the reading is an inference, and the finding depends on it (the choice made for the same duty in the RS law, BIH-3963).
-/

namespace BihLaw.Findings.Bih3826

/-- A court's ruling on an involuntary placement, and what the institution finds. Days are counted from the ruling (day 0), before which no extension of its time can be proposed. -/
structure Placement where
  /-- The person is placed under a ruling of the non-contentious court (čl. 29 to 33), an insane offender included (čl. 44 st. 1 and 3). -/
  byRuling : Bool
  /-- The time the court set, in days. -/
  term : Nat
  /-- čl. 33 st. 1: not longer than six months (184 days is the longest six months can be). -/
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

/-- What čl. 34 st. 1 asks: a proposal not before the need is found, and in the time the reading gives. -/
def inTime (r : Reading) (p : Placement) (day : Nat) : Prop :=
  p.found ≤ day ∧
    match r with
    | .asWritten => day + 15 ≤ p.term
    | .onlyWithTimeLeft => day + 15 ≤ p.term
    | .promptlyIfLate => day + 15 ≤ p.term ∨ (p.term < p.found + 15 ∧ day < p.term)
    | .window => p.term ≤ day + 15 ∧ day < p.term

/-- čl. 34 st. 1 (quoted above).

Conditions encoded: a person placed by a ruling of the court under that chapter; the institution finds that the person must stay longer; on `.onlyWithTimeLeft` also 15 days are left then. No exception is written
in the act. Conduct: the day of the proposal. -/
def propose (r : Reading) : Norm Placement Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti osoba sa duševnim smetnjama",
        gazette := "Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13", article := "čl. 34 st. 1" }
    scope := fun p => p.byRuling = true ∧ p.mustStayLonger = true ∧ (r = .onlyWithTimeLeft → p.found + 15 ≤ p.term)
    deontic := .duty (inTime r) }

theorem governs {p : Placement} (h : p.byRuling = true) (hl : p.mustStayLonger = true) : (propose .asWritten).applies p :=
  Norm.applies_of_no_exceptions rfl ⟨h, hl, fun e => Reading.noConfusion e⟩

/-- Where fewer than 15 days are left when the need is found, no day of proposal complies. -/
theorem late_impossible (p : Placement) (h : p.term < p.found + 15) (day : Nat) : ¬ inTime .asWritten p day := by
  intro ⟨hf, ht⟩
  have ht : day + 15 ≤ p.term := ht
  omega

/-- Every placement for fewer than 15 days that must be extended, however early the need is found. -/
theorem short_term_impossible (p : Placement) (h : p.byRuling = true) (hl : p.mustStayLonger = true) (ht : p.term < 15) : ImpossibleDutyAt (propose .asWritten) p :=
  ⟨governs h hl, late_impossible p (by omega)⟩

/-- Placement for 10 days; after 5 of them the institution finds that the person must stay longer. -/
def witness : Placement :=
  { byRuling := true, term := 10, atMostSixMonths := by decide, mustStayLonger := true, found := 5, foundInTerm := by decide }

/-- A court places a person for ten days (lawful: čl. 33 st. 1 sets only a longest time), and on day 5 the institution finds that the person must stay longer. The proposal was due five days before the ruling whose
time it would extend. The case falls under čl. 34 st. 1: a placement ordered by the court and the institution's finding. -/
theorem defect : ImpossibleDuty (propose .asWritten) :=
  ⟨witness, short_term_impossible witness rfl rfl (by decide)⟩

/-- The same without any delay of the institution: it finds the need on the day of the ruling. -/
theorem defect_found_at_once : ImpossibleDutyAt (propose .asWritten) { witness with found := 0, foundInTerm := by decide } :=
  short_term_impossible _ rfl rfl (by decide)

/-- If the proposal had to be made exactly 15 days before the end, the short placement would leave no day either. -/
theorem exact_day_impossible (p : Placement) (ht : p.term < 15) (day : Nat) : day + 15 ≠ p.term := by
  omega

/-- Control: where 15 days are left, a proposal on the day the need is found complies. -/
theorem met_with_time_left (p : Placement) (h : p.found + 15 ≤ p.term) : inTime .asWritten p p.found :=
  ⟨Nat.le_refl _, h⟩

/-- Control: read as a duty only where 15 days are left, it can always be met. -/
theorem onlyWithTimeLeft_meetable : ¬ ImpossibleDuty (propose .onlyWithTimeLeft) :=
  not_impossibleDuty_of_meetable (n := propose .onlyWithTimeLeft) rfl fun p h => ⟨p.found, Nat.le_refl _, h.1.2.2 rfl⟩

/-- Control: read as 'as soon as it finds so' where 15 days are not left, it can always be met. -/
theorem promptlyIfLate_meetable : ¬ ImpossibleDuty (propose .promptlyIfLate) :=
  not_impossibleDuty_of_meetable (n := propose .promptlyIfLate) rfl fun p _ => by
    refine ⟨p.found, Nat.le_refl _, ?_⟩
    by_cases h : p.found + 15 ≤ p.term
    · exact .inl h
    · exact .inr ⟨by omega, p.foundInTerm⟩

/-- Control: read as 'within the last 15 days', it can always be met, on the last day before the end at the latest. -/
theorem window_meetable : ¬ ImpossibleDuty (propose .window) :=
  not_impossibleDuty_of_meetable (n := propose .window) rfl fun p _ => by
    have hf := p.foundInTerm
    exact ⟨p.term - 1, by omega, by omega, by omega⟩

end BihLaw.Findings.Bih3826
