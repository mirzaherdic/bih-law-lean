import BihLaw.Defeasible

/-!
# BIH-3695, blind cross-check (MH-2554)

Independent second formalization, from the claim and the corpus text only (Brčko, Zakon o stečaju). The body that represents an insolvent
company must file for bankruptcy without delay (čl. 58 st. 5), within 60 days of insolvency (st. 6), and is fined if it has not filed
within 60 days (st. 15). Čl. 295 fines the same body if it has not filed within 30 days.
-/

namespace BihLaw.Findings.Bih3695CrossCheck

def zs (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o stečaju"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)"
    article }

/-- The body authorised to represent one debtor. Days are calendar days, counted from the day insolvency occurred. -/
structure Situation where
  /-- 'Ukoliko je stečajni dužnik pravno lice' (čl. 58 st. 5) -/
  legalPerson : Bool
  /-- 'nastupanje platežne nesposobnosti' (čl. 6 st. 3 and 5) -/
  insolvent : Bool
  /-- the first day on which the papers of čl. 58 st. 4 can be complete; without them the court returns the petition (st. 9) -/
  papersComplete : Nat

/-- Both provisions speak of the body authorised to represent an insolvent debtor that is a legal person. -/
def Governed (s : Situation) : Prop := s.legalPerson = true ∧ s.insolvent = true

/-- Čl. 58 st. 6: 'Prijedlog … mora se podnijeti u roku od 60 dana od dana nastupanja platežne nesposobnosti'; st. 15 fines only who
does not file 'u roku od 60 dana'; st. 5: 'bez odgađanja'. Allowed: to file by day 60, without delay. What is a delay is for a court;
here only the clear case is claimed, filing as soon as the papers of st. 4 are complete. The conduct is the day of filing. -/
def sixtyDays : Norm Situation Nat where
  source := zs "čl. 58 st. 5, 6, 15"
  scope := Governed
  deontic := .permission (fun s day => day ≤ 60 ∧ day ≤ s.papersComplete)

/-- Čl. 295: 'Novčanom kaznom od 10.000 KM do 20.000 KM kaznit će se za prekršaj organ ovlašten za zastupanje stečajnog dužnika ako ne
podnese prijedlog za otvaranje stečajnog postupka u roku od 30 dana od dana nastupanja platežne nesposobnosti u skladu s članom 58
stavovima 2, 6, 15, 16 i 17 ovog zakona'. The fine makes filing later than day 30 unlawful. -/
def thirtyDays : Norm Situation Nat where
  source := zs "čl. 295"
  scope := Governed
  deontic := .duty (fun _ day => day ≤ 30)

/-- A company became insolvent; its accounts and the bank's confirmation are complete on day 45. -/
def witness : Situation := { legalPerson := true, insolvent := true, papersComplete := 45 }

theorem unsettled {a b : Norm Situation Nat} (ha : a = sixtyDays) (hb : b = thirtyDays) : ¬ Settled a b ∧ ¬ Settled b a := by
  subst ha hb
  exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director files on day 45, when the papers are complete: in time under čl. 58 st. 6 and not fined under st. 15, but a misdemeanour
under čl. 295. Same act, same persons, same event, same condition: no rule of priority chooses. -/
theorem conflict : GenuineConflict sixtyDays thirtyDays := by
  refine ⟨witness, ⟨⟨by simp [sixtyDays, Governed, witness], by simp [sixtyDays]⟩,
    ⟨by simp [thirtyDays, Governed, witness], by simp [thirtyDays]⟩, 45, ?_, ?_⟩, unsettled rfl rfl⟩
  · simp [witness]
  · simp

/-! ## Controls -/

/-- St. 6 and 15 taken as the whole time limit, without the 'bez odgađanja' of st. 5. -/
def sixtyDaysFree : Norm Situation Nat :=
  { sixtyDays with deontic := .permission (fun _ day => day ≤ 60) }

/-- Control: then the conflict does not depend on when the papers are complete. -/
theorem conflict_without_st5 (s : Situation) (h : Governed s) : GenuineConflictAt sixtyDaysFree thirtyDays s :=
  ⟨⟨⟨h, by simp [sixtyDaysFree, sixtyDays]⟩, ⟨h, by simp [thirtyDays]⟩, 31, by simp [sixtyDaysFree], by simp⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the papers are complete within 30 days, filing at once meets both. -/
theorem no_collision_if_ready (s : Situation) (h : s.papersComplete ≤ 30) : ¬ Collide sixtyDays thirtyDays s := by
  intro ⟨_, _, day, ⟨_, h2⟩, h3⟩
  exact h3 (Nat.le_trans h2 h)

/-- Čl. 295 giving way to čl. 58, if 'u skladu s članom 58' were a clause of priority. -/
def thirtyDaysYielding : Norm Situation Nat :=
  { thirtyDays with yields := fun src => src = sixtyDays.source }

/-- Control: on that reading the 60 days would prevail. Not taken: the words say what filing is meant, and čl. 295 states its own
number of days beside them. -/
theorem settled_if_reference_yields : Settled sixtyDays thirtyDaysYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨h, hn⟩ => hn h
  | posterior => exact hp.2.2.1 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h

end BihLaw.Findings.Bih3695CrossCheck
