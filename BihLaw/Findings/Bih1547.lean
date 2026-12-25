import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1547: the Kanton Sarajevo police agreement after its period: in force at most three months (KU čl. 74 st. 2) vs applied at most 90 days (FBiH Zakon o radu čl. 140 st. 3)

Formalized in MH-1420.

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"):
* čl. 74 st. 2: 'Nakon isteka vremenskog perioda na koji je zaključen ovaj Kolektivni ugovor, ukoliko se ugovorne strane ne dogovore
  blagovremeno o zaključenju novog Kolektivnog ugovora, postojeći Kolektivni ugovor ostaje na snazi do zaključivanja novog Kolektivnog
  ugovora, a najduže tri mjeseca.'
* čl. 81: 'primjenjivat će se u vremenskom periodu od 01.01.2026. godine do 31.12.2027. godine'.
* čl. 2 st. 1: it binds the Government of the canton, the Ministry and the Police Administration as employer.

FBiH Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "ZOR"), čl. 140:
* st. 2: 'Kolektivni ugovor može se zaključiti na određeno vrijeme, koje ne može biti duže od tri godine.'
* st. 3: 'Kolektivni ugovor prestaje da važi istekom roka iz stava 2. ovog član, a primjenjivaće se najduže 90 dana nakon isteka roka na
  koji je zaključen.'
* st. 4: 'Kolektivni ugovor iz stava 2. ovog člana može se produžiti sporazumom strana koje su ga zaključile najkasnije 30 dana prije isteka
  važenja tog ugovora.'

**The question the texts leave open.** Is KU čl. 74 st. 2, agreed by the parties on 25 March 2026, itself a 'sporazum' that prolongs the agreement
under st. 4? If it is, the agreement is still valid on 31 March 2028 and the 90 days of st. 3 have not begun; if it only repeats st. 3 with another
number, 31 March 2028 is the 91st day. It is the open term `prolonged`, an exception to st. 3: `conflict` takes its negation as a hypothesis,
`no_collision_if_prolonged` proves the other side.

Modelling choices.
* Situation: a day, counted from 31 December 2027 (day 1 is 1 January 2028), and whether a new agreement has been concluded.
* Conduct: whether the employer applies the agreement on that day. 'Ostaje na snazi' is read as binding the employer to apply it (čl. 2); the
  law's 'primjenjivaće se najduže' as barring its application afterwards. Paying the same amounts on another basis is not applying the agreement.
* Neither act states how to count. The FBiH Zakon o upravnom postupku (čl. 98 st. 2), which does not govern here, shows the usual way: the day of the
  event is not counted and a term in months ends on the day of the same number. So three months from 31 December 2027 end on 31 March 2028, 90 days on
  30 March.
-/

namespace BihLaw.Findings.Bih1547

open BihLaw

set_option maxRecDepth 4000

/-- KU čl. 81: the last day of the period. -/
def periodEnd : Date := { year := 2027, month := 12, day := 31 }

/-- KU čl. 74 st. 2, 'najduže tri mjeseca': the last day of the three months. -/
def threeMonthsEnd : Date := { year := 2028, month := 3, day := 31 }

/-- A day on or after the end of the period, as the employer meets it. -/
structure Day where
  /-- days after 31 December 2027; 0 is that day itself -/
  after : Nat
  /-- a new collective agreement has been concluded -/
  newAgreement : Bool
  deriving Repr

/-- The calendar date of the day. -/
def Day.date (d : Day) : Date := periodEnd.addDays d.after

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

def zorSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- ZOR čl. 140 st. 4: whether KU čl. 74 st. 2 has prolonged the agreement on that day. -/
def prolonged : OpenTerm Day :=
  { term := "može se produžiti sporazumom strana koje su ga zaključile"
    source := zorSource "čl. 140 st. 4"
    decidedBy := "the competent court in a dispute on the application of the agreement (KU čl. 75 st. 2)"
    why := "the law does not say whether a clause agreed in advance in the agreement itself (KU čl. 74 st. 2) is such a prolongation, or only a \
separate agreement to prolong" }

/-- KU čl. 74 st. 2 with čl. 81 and čl. 2 (quoted above).

Conditions: the period has expired, no new agreement has been concluded, the three months have not run out. Compliant: the agreement is applied. -/
def agreementStays : Norm Day Bool :=
  { source := kuSource "čl. 74 st. 2, čl. 81"
    enacted := 20260325
    scope := fun d => 0 < d.after ∧ d.newAgreement = false ∧ d.date ≤ threeMonthsEnd
    deontic := .duty fun _ applied => applied = true }

/-- ZOR čl. 140 st. 3 (quoted above).

Conditions: more than 90 days have passed since the period expired. Exception: st. 4, the agreement was prolonged. Compliant: the agreement is
not applied. -/
def lawEnds : Norm Day Bool :=
  { source := zorSource "čl. 140 st. 3"
    scope := fun d => 90 < d.after
    exceptions := [{ source := zorSource "čl. 140 st. 4", holds := prolonged.Holds }]
    deontic := .duty fun _ applied => applied = false }

/-- The 90th day is 30 March 2028 (a leap year), the 91st is 31 March 2028, the last of the three months. -/
theorem day90 : periodEnd.addDays 90 = { year := 2028, month := 3, day := 30 } := by decide
theorem day91 : periodEnd.addDays 91 = threeMonthsEnd := by decide

/-- 31 March 2028, no new agreement concluded. -/
def witness : Day := { after := 91, newAgreement := false }

theorem law_applies (h : ¬ prolonged.Holds witness) : lawEnds.applies witness := by
  refine ⟨by show 90 < 91; decide, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact h

theorem agreement_applies : agreementStays.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide⟩

theorem unsettled : ¬ Settled agreementStays lawEnds ∧ ¬ Settled lawEnds agreementStays :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- On 31 March 2028, with no new agreement, KU čl. 74 st. 2 still keeps the agreement in force, so the Government of the canton must apply it; it
is the 91st day after the period expired, and ZOR čl. 140 st. 3 lets it be applied for at most 90. No conduct honours both, if čl. 74 st. 2 is no
prolongation under ZOR čl. 140 st. 4. No reconciling rule orders the two. -/
theorem conflict (h : ¬ prolonged.Holds witness) : GenuineConflict agreementStays lawEnds :=
  ⟨witness, ⟨agreement_applies, law_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled⟩

/-- The other side of the open term: where čl. 74 st. 2 has prolonged the agreement, nothing collides. -/
theorem no_collision_if_prolonged (d : Day) (h : prolonged.Holds d) : ¬ Collide agreementStays lawEnds d :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

theorem addDays_add (d : Date) (m n : Nat) : d.addDays (m + n) = (d.addDays m).addDays n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg Date.next ih

/-- The collision is that one day: on every other day the two texts agree or only one governs. -/
theorem only_day91 (d : Day) (h : Collide agreementStays lawEnds d) : d.after = 91 := by
  have hlow : 90 < d.after := h.2.1.1
  have hup : periodEnd.addDays d.after ≤ threeMonthsEnd := h.1.1.2.2
  refine Nat.le_antisymm (Nat.le_of_not_lt fun hgt => ?_) hlow
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (show 92 ≤ d.after from hgt)
  rw [hk, addDays_add] at hup
  have h1 : periodEnd.addDays 92 ≤ (periodEnd.addDays 92).addDays k := Date.le_addDays (by decide) k
  have h2 : threeMonthsEnd.key < (periodEnd.addDays 92).key := by decide
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 (Nat.le_trans h1 hup))

/-- Control: after a period ending on 31 December 2026, three months later is the 90th day (2027 is a common year), and the texts would agree. -/
theorem equal_in_common_year :
    ({ year := 2026, month := 12, day := 31 } : Date).addDays 90 = { year := 2027, month := 3, day := 31 } := by decide

end BihLaw.Findings.Bih1547
