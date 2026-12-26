import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2414: the USK police agreement after its term: its rules applied for three more months (KU čl. 70) vs at most 90 days (FBiH Zakon o radu čl. 140 st. 3)

Formalized in MH-1826. The twin of BIH-1547 (Kanton Sarajevo).

Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije … i Sindikata policijskih službenika … (Službeni glasnik Unsko-sanskog
kantona 13/24, signed 2. 4. 2024; "KU"):
* čl. 70: 'Nakon isteka roka na koji je zaključen ovaj Ugovor, u njemu sadržana pravna pravila kojima se uređuje zaključivanje, obaveze, sadržaj i obim
  prava i dalje se primjenjuju, najduže tri mjeseca.'
* čl. 73 st. 1: 'Ugovor stupa na snagu danom potpisivanja'. St. 2: 'Ugovor se primjenjuje na vremenski period od tri godine od dana stupanja na snagu i
  primjenu.' St. 5: 'Postupak zaključivanja novog ugovora ili ugovora o produženju važenja ovog ugovorne strane su dužne otpočeti najkasnije tri mjeseca
  prije isteka …'.

FBiH Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "ZOR"), čl. 140:
* st. 3: 'Kolektivni ugovor prestaje da važi istekom roka iz stava 2. ovog član, a primjenjivaće se najduže 90 dana nakon isteka roka na koji je zaključen.'
* st. 4: 'Kolektivni ugovor iz stava 2. ovog člana može se produžiti sporazumom strana koje su ga zaključile najkasnije 30 dana prije isteka važenja tog
  ugovora.'

**KU čl. 70 is not itself a prolongation under st. 4.** In BIH-1547 that question is open, because the Sarajevo clause keeps the agreement 'na snazi'. Here the
text answers it: čl. 70 speaks of applying the rules after the term, the very case of st. 3, does not say that the agreement stays in force, and
čl. 73 st. 5 names the prolongation as another agreement still to be concluded ('ugovora o produženju važenja'). So a prolongation is a fact of the
situation (`prolonged`), absent in the witness; where there is one, nothing collides (`no_collision_if_prolonged`).

**'Najduže tri mjeseca'.** The clause orders the rules applied ('i dalje se primjenjuju') and ends that order after three months; no body is given the power to end
it sooner. Read as a mere permission to apply them so long, it still collides with the law (`conflict_if_permission`). Only as a bare ceiling, which
leaves open whether they are applied at all, would it not (`no_collision_if_ceiling_only`); then 'i dalje se primjenjuju' would say nothing.

**No clause settles it.** The canton's Zakon o policijskim službenicima (čl. 97 st. 2) and ZOR čl. 19 st. 3 apply the most favourable of several rules on 'neko pravo iz radnog
odnosa'. How long an expired agreement is applied is a rule on the agreement as a source, not a right of an officer; ZOR čl. 140 st. 3 is also an express
limit, which čl. 19 st. 3 respects ('osim ako to ovim zakonom nije izričito zabranjeno'). `settled_if_most_favourable` proves the other reading.

Modelling choices.
* Situation: a day after the term, counted from 2 April 2027. Conduct: whether the Government, as employer, applies the agreement's rules on that day.
* Neither act says how to count. The usual way: the day of the event is not counted, and a term in months or years ends on the day of the same number. If the
  three years are held to end on 1 April 2027, the day is 1 July, again the 91st (`day91_if_term_ends_1_april`).
-/

namespace BihLaw.Findings.Bih2414

open BihLaw

set_option maxRecDepth 4000

/-- KU čl. 73 st. 1–2: the last day of the three years. -/
def termEnd : Date := { year := 2027, month := 4, day := 2 }

/-- KU čl. 70, 'najduže tri mjeseca': the last day of the three months. -/
def threeMonthsEnd : Date := { year := 2027, month := 7, day := 2 }

/-- A day on or after the end of the term. -/
structure Day where
  /-- days after 2 April 2027; 0 is that day itself -/
  after : Nat
  /-- a new collective agreement has been concluded -/
  newAgreement : Bool
  /-- the parties have prolonged this one in time by a separate agreement (ZOR čl. 140 st. 4, KU čl. 73 st. 5) -/
  prolonged : Bool
  deriving Repr

/-- The calendar date of the day. -/
def Day.date (d : Day) : Date := termEnd.addDays d.after

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article }

def zorSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- KU čl. 70 with čl. 73 st. 2 (quoted above).

Conditions: the term has expired (so no prolongation), no new agreement, the three months have not run out. Compliant: the rules are applied. -/
def agreementGoesOn : Norm Day Bool :=
  { source := kuSource "čl. 70"
    enacted := 20240402
    scope := fun d => 0 < d.after ∧ d.newAgreement = false ∧ d.prolonged = false ∧ d.date ≤ threeMonthsEnd
    deontic := .duty fun _ applied => applied = true }

/-- ZOR čl. 140 st. 3 (quoted above).

Condition: more than 90 days since the term expired. Exception: st. 4, a prolongation. Compliant: the agreement is not applied. -/
def lawEnds : Norm Day Bool :=
  { source := zorSource "čl. 140 st. 3"
    scope := fun d => 90 < d.after
    exceptions := [{ source := zorSource "čl. 140 st. 4", holds := fun d => d.prolonged = true }]
    deontic := .duty fun _ applied => applied = false }

/-- The 90th day is 1 July 2027, the 91st is 2 July 2027, the last of the three months. -/
theorem day90 : termEnd.addDays 90 = { year := 2027, month := 7, day := 1 } := by decide
theorem day91 : termEnd.addDays 91 = threeMonthsEnd := by decide

/-- If the term is held to end on 1 April 2027, the last day of the three months, 1 July, is again the 91st. -/
theorem day91_if_term_ends_1_april :
    ({ year := 2027, month := 4, day := 1 } : Date).addDays 91 = { year := 2027, month := 7, day := 1 } := by decide

/-- 2 July 2027, no new agreement and no prolongation. -/
def witness : Day := { after := 91, newAgreement := false, prolonged := false }

theorem law_applies : lawEnds.applies witness := by
  refine ⟨by show 90 < 91; decide, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact fun h => Bool.noConfusion h

theorem agreement_scope : agreementGoesOn.scope witness := ⟨by decide, rfl, rfl, by decide⟩

theorem collide : Collide agreementGoesOn lawEnds witness :=
  ⟨Norm.applies_of_no_exceptions rfl agreement_scope, law_applies, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩

/-- On 2 July 2027, with no new agreement and no prolongation, KU čl. 70 still orders the agreement's rules applied; it is the 91st day after the term, and ZOR
čl. 140 st. 3 lets them be applied for at most 90. No conduct honours both and no reconciling rule orders the two. -/
theorem conflict : GenuineConflict agreementGoesOn lawEnds :=
  ⟨witness, collide, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- KU čl. 70 read as only allowing the rules to be applied for three months. -/
def agreementMayGoOn : Norm Day Bool := { agreementGoesOn with deontic := .permission fun _ applied => applied = true }

/-- On that reading the agreement allows on 2 July 2027 what the law forbids. -/
theorem conflict_if_permission : GenuineConflict agreementMayGoOn lawEnds :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl agreement_scope, law_applies, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- KU čl. 70 read as a bare ceiling: after three months the rules are not applied, and before that nothing is said. -/
def agreementCeiling : Norm Day Bool :=
  { agreementGoesOn with deontic := .duty fun d applied => threeMonthsEnd < d.date → applied = false }

/-- Control: two ceilings never collide. -/
theorem no_collision_if_ceiling_only (d : Day) : ¬ Collide agreementCeiling lawEnds d :=
  fun hc => hc.2.2 false ⟨fun _ => rfl, rfl⟩

/-- Control: where the parties prolonged the agreement in time, nothing collides. -/
theorem no_collision_if_prolonged (d : Day) (h : d.prolonged = true) : ¬ Collide agreementGoesOn lawEnds d :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- ZOR čl. 140 st. 3 giving way to the agreement, as it would if the length of its application were 'neko pravo iz radnog odnosa' under a clause for the most
favourable right. -/
def lawYields : Norm Day Bool := { lawEnds with yields := fun src => src = kuSource "čl. 70" }

/-- Control: on that reading, not taken, the pair is settled for the agreement. -/
theorem settled_if_most_favourable : Settled agreementGoesOn lawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem addDays_add (d : Date) (m n : Nat) : d.addDays (m + n) = (d.addDays m).addDays n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg Date.next ih

/-- The collision is that one day: on every other day the two texts agree or only one governs. -/
theorem only_day91 (d : Day) (h : Collide agreementGoesOn lawEnds d) : d.after = 91 := by
  have hlow : 90 < d.after := h.2.1.1
  have hup : termEnd.addDays d.after ≤ threeMonthsEnd := h.1.1.2.2.2
  refine Nat.le_antisymm (Nat.le_of_not_lt fun hgt => ?_) hlow
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (show 92 ≤ d.after from hgt)
  rw [hk, addDays_add] at hup
  have h1 : termEnd.addDays 92 ≤ (termEnd.addDays 92).addDays k := Date.le_addDays (by decide) k
  have h2 : threeMonthsEnd.key < (termEnd.addDays 92).key := by decide
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 (Nat.le_trans h1 hup))

end BihLaw.Findings.Bih2414
