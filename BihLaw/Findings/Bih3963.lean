import BihLaw.Defects

/-!
# BIH-3963: longer detention to be proposed 30 days before its end, where the court set fewer than 30 days (RS Zakon o vanparničnom postupku čl. 55)

Formalized in MH-2783.

Zakon o vanparničnom postupku (ZVP), Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24; čl. 44 to 59 are as adopted in 36/09.
* čl. 55: 'Ako zdravstvena ustanova ocijeni da zadržano lice treba da ostane na liječenju i po isteku vremena određenog rješenjem suda, dužna je da 30 dana prije isteka tog vremena
  predloži sudu produženje zadržavanja.'
* čl. 54 st. 1: 'Kad sud odluči da se primljeno duševno bolesno lice zadrži u zdravstvenoj ustanovi odrediće i vrijeme zadržavanja koje ne može biti duže od godinu dana.' No shortest time.
* čl. 49: no notice to the court, and so no detention under this procedure, for a person kept on a decision made in proceedings on legal capacity or in criminal or misdemeanour proceedings.

Zakon o zaštiti mentalnog zdravlja (ZZMZ), Službeni glasnik Republike Srpske 67/20.
* čl. 33: 'Na sprovođenje medicinske intervencije bez pristanka lica sa smetnjama u mentalnom zdravlju u vidu zadržavanja, odnosno smještaja u bolnici, kliničkom centru ili u specijalnu
  bolnicu primjenjuju se propisi kojim se uređuje vanparnični postupak.' Čl. 8 says the same of every matter the law does not regulate.
* čl. 34: for an institute for forensic psychiatry the regulations on criminal procedure and on the execution of sanctions apply instead.

**The special law does not displace the 30 days.** The laws of FBiH and Brčko on persons with mental disorders set their own time for the proposal, and BIH-3685 and BIH-3686 fell for that reason. The RS law is
later and narrower than the ZVP too, but none of its 68 articles sets a longest time of detention or a time for proposing a longer one: čl. 33 sends the whole matter to the ZVP. So čl. 55 governs.

**What makes compliance impossible.** What is to be extended is the time 'određenog rješenjem suda', so nothing can be proposed before the ruling. The proposal is due 30 days before the end. Where the ruling sets
fewer than 30 days, that day lies before the ruling.

**The reading** (`Reading`). `.asWritten`: the duty holds for every detained person who must stay longer, and the proposal is due at the latest 30 days before the end (a proposal on exactly that day is a stricter
reading, and impossible all the more: `exact_day_impossible`). `.onlyWithTimeLeft`: the duty holds only where 30 days are left when the need is found. `.promptlyIfLate`: where 30 days are not left, a proposal before the
end is enough. On the last two there is no defect (`onlyWithTimeLeft_meetable`, `promptlyIfLate_meetable`). The first is taken because čl. 55 names one time and no other case, and no article gives another time. The
others are the more sensible rules, so the finding depends on the reading (the choice made in BIH-1999 and BIH-1599).
-/

namespace BihLaw.Findings.Bih3963

/-- A court's ruling that keeps a person in a health institution, and what the institution finds. Days are counted from the ruling (day 0), before which no extension of its time can be proposed. -/
structure Detention where
  /-- The person is detained under a ruling of the non-contentious court (ZVP čl. 53, 54; ZZMZ čl. 33). -/
  byRuling : Bool
  /-- The person is kept on a decision made in criminal or misdemeanour proceedings (ZVP čl. 49, ZZMZ čl. 34). -/
  criminal : Bool
  /-- The time the court set, in days. -/
  term : Nat
  /-- ZVP čl. 54 st. 1: not longer than one year. -/
  atMostYear : term ≤ 365
  /-- The institution finds that the person must stay longer. -/
  mustStayLonger : Bool
  /-- The day on which it finds so. -/
  found : Nat
  /-- It finds so while the person is still detained. -/
  foundInTerm : found < term

inductive Reading where
  | asWritten
  | onlyWithTimeLeft
  | promptlyIfLate
  deriving Repr, DecidableEq

/-- What čl. 55 asks: a proposal not before the need is found and at the latest 30 days before the end; on `.promptlyIfLate`, before the end where 30 days are not left. -/
def inTime (r : Reading) (d : Detention) (day : Nat) : Prop :=
  d.found ≤ day ∧ (day + 30 ≤ d.term ∨ (r = .promptlyIfLate ∧ d.term < d.found + 30 ∧ day < d.term))

/-- ZVP čl. 55 (quoted above).

Conditions encoded: a person detained by the ruling of čl. 53 and 54; the institution finds that the person must stay longer; on `.onlyWithTimeLeft` also 30 days are left then. Exception: detention in criminal or
misdemeanour matters (ZZMZ čl. 34). ZZMZ čl. 33 is no exception: it applies this article. Conduct: the day of the proposal. 36/09 was published on 7. 5. 2009 and entered into force on the eighth day (čl. 242). -/
def propose (r : Reading) : Norm Detention Nat :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o vanparničnom postupku",
        gazette := "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24", article := "čl. 55" }
    enacted := 20090515
    scope := fun d => d.byRuling = true ∧ d.mustStayLonger = true ∧ (r = .onlyWithTimeLeft → d.found + 30 ≤ d.term)
    exceptions :=
      [{ source :=
           { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti mentalnog zdravlja",
             gazette := "Službeni glasnik Republike Srpske 67/20", article := "čl. 34" }
         holds := fun d => d.criminal = true }]
    deontic := .duty (inTime r) }

theorem governs {d : Detention} (h : d.byRuling = true) (hl : d.mustStayLonger = true) (hc : d.criminal = false) :
    (propose .asWritten).applies d := by
  refine ⟨⟨h, hl, fun e => Reading.noConfusion e⟩, ?_⟩
  intro e he hh
  cases he with
  | head => exact Bool.false_ne_true (hc.symm.trans hh)
  | tail _ h' => cases h'

/-- Where fewer than 30 days are left when the need is found, no day of proposal complies. -/
theorem late_impossible (d : Detention) (h : d.term < d.found + 30) (day : Nat) : ¬ inTime .asWritten d day := by
  intro ⟨hf, ht⟩
  cases ht with
  | inl h' => omega
  | inr h' => exact Reading.noConfusion h'.1

/-- Every detention for fewer than 30 days that must be extended, however early the need is found. -/
theorem short_term_impossible (d : Detention) (h : d.byRuling = true) (hl : d.mustStayLonger = true) (hc : d.criminal = false) (ht : d.term < 30) :
    ImpossibleDutyAt (propose .asWritten) d :=
  ⟨governs h hl hc, late_impossible d (by omega)⟩

/-- Detention for 21 days; after ten of them the institution finds that the person must stay longer. -/
def witness : Detention :=
  { byRuling := true, criminal := false, term := 21, atMostYear := by decide, mustStayLonger := true, found := 10, foundInTerm := by decide }

/-- A court keeps a person in a psychiatric hospital for 21 days (lawful: čl. 54 st. 1 sets only a longest time), and on day 10 the hospital finds that the person must stay longer. The proposal was due nine
days before the ruling whose time it would extend. The case falls under čl. 55 because ZZMZ čl. 33 applies the ZVP to detention without consent. -/
theorem defect : ImpossibleDuty (propose .asWritten) :=
  ⟨witness, short_term_impossible witness rfl rfl rfl (by decide)⟩

/-- The same without any delay of the institution: it finds the need on the day of the ruling. -/
theorem defect_found_at_once : ImpossibleDutyAt (propose .asWritten) { witness with found := 0, foundInTerm := by decide } :=
  short_term_impossible _ rfl rfl rfl (by decide)

/-- If the proposal had to be made exactly 30 days before the end, the short detention would leave no day either. -/
theorem exact_day_impossible (d : Detention) (ht : d.term < 30) (day : Nat) : day + 30 ≠ d.term := by
  omega

/-- Control: where 30 days are left, a proposal on the day the need is found complies. -/
theorem met_with_time_left (r : Reading) (d : Detention) (h : d.found + 30 ≤ d.term) : inTime r d d.found :=
  ⟨Nat.le_refl _, .inl h⟩

/-- Control: read as a duty only where 30 days are left, čl. 55 can always be met. -/
theorem onlyWithTimeLeft_meetable : ¬ ImpossibleDuty (propose .onlyWithTimeLeft) :=
  not_impossibleDuty_of_meetable (n := propose .onlyWithTimeLeft) rfl fun d h =>
    ⟨d.found, met_with_time_left _ d (h.1.2.2 rfl)⟩

/-- Control: read as 'as soon as it finds so' where 30 days are not left, čl. 55 can always be met. -/
theorem promptlyIfLate_meetable : ¬ ImpossibleDuty (propose .promptlyIfLate) :=
  not_impossibleDuty_of_meetable (n := propose .promptlyIfLate) rfl fun d _ => by
    refine ⟨d.found, Nat.le_refl _, ?_⟩
    by_cases h : d.found + 30 ≤ d.term
    · exact .inl h
    · exact .inr ⟨rfl, by omega, d.foundInTerm⟩

end BihLaw.Findings.Bih3963
