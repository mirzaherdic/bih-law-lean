import BihLaw.Defeasible

/-!
# BIH-2457, second formalization (MH-2283)

Written from the claim and the articles alone. The rulebook on the disciplinary and material liability of the staff of the Indirect
Taxation Authority lets a member of staff sue against the final decision of the second-instance commission "u roku od 30 dana od dana
dostavljanja konačne odluke" (čl. 75 discipline, čl. 103 damages). The state law on administrative disputes gives 60 days from receipt of
the final administrative act (čl. 19 st. 2).

What carries the result:

* **A bylaw against a law.** Neither the date nor the narrower case of the rulebook settles that (`unsettled_of_rank_ne`).
* **The person is a civil servant.** Čl. 2 st. 1 tač. 3 names civil servants whose employment right a final administrative act violates. A
  staff member who is an employee ("zaposlenik") has the lawsuit of Zakon o radu u institucijama čl. 83 instead, so čl. 10 st. 1 tač. 1
  shuts the administrative dispute (`employee_not_reached`).
* **The 15 days of the civil service law do not reach this act.** Its čl. 63 st. 5 speaks of time limits "po odredbama ovog zakona i
  njegovim podzakonskim aktima". The Authority's disciplinary decisions rest on its own law (čl. 57, 61) and rulebook, and Zakon o sistemu
  indirektnog oporezivanja čl. 12 st. 1 takes Poglavlje VIII (disciplinary liability) out. An inference: if the 15 days did reach them,
  60 days would apply to nobody here (`no_conflict_if_fifteen_days`).
* **'može … u roku od 30 dana' is a limit**, not only a grant: the control is `no_conflict_if_only_a_grant`.

**After the comparison** (the first module was opened once this one was committed) two things were added. `conflict_open`: the first module is
right that 'u nekoj upravnoj stvari' (čl. 8 st. 2) is an open term, which the blind version took for granted. And
`no_conflict_if_labour_lawsuit`: Zakon o državnoj službi čl. 45, which the first module's sister (BIH-2466) cites, applies the labour law to civil
servants "osim ako ovim zakonom nije drugačije utvrđeno". If its čl. 83 st. 4 gives them a lawsuit too, čl. 10 st. 1 tač. 1 shuts the
administrative dispute for them as well. The text does not decide that, so the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih2457CrossCheck

/-- Zakon o Upravi za indirektno oporezivanje čl. 34 st. 1: "Zaposleni u UIO su državni službenici i zaposlenici". -/
inductive Staff where
  | civilServant
  | employee
  deriving Repr, DecidableEq

inductive Matter where
  | discipline
  | damages
  deriving Repr, DecidableEq

/-- A decision on a staff member of the Authority. -/
structure Situation where
  staff : Staff
  matter : Matter
  /-- The procedure began after the rulebook entered into force (čl. 108 leaves older ones to the rulebook of 77/08 and 80/11). -/
  begunUnderRulebook : Bool
  /-- Given by the second-instance commission on an appeal, so final (čl. 74 st. 4, čl. 95 st. 5). -/
  finalOnAppeal : Bool
  /-- Delivered to the staff member. -/
  delivered : Bool
  /-- The staff member claims that it violates their right. -/
  claimsViolation : Bool
  /-- Given under the civil service law or its bylaws, not under the Authority's own law and rulebook. -/
  underCivilServiceLaw : Bool
  deriving Repr, DecidableEq

/-- The day of filing, counted in calendar days from the delivery of the decision. -/
abbrev FilingDay := Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 6/20", article }

def disputes (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10", article }

/-- Čl. 75: "Protiv odluke Drugostepene komisije donesene po žalbi … zaposleni može podnijeti tužbu nadležnom sudu u roku od 30 dana od
dana dostavljanja konačne odluke"; čl. 103 the same for the "Drugostepene komisije za štete". 'Zaposleni' is every person employed in the
Authority, "bez obzira da li ima status državnog službenika ili zaposlenika" (čl. 2 tač. a). Only the case of a delivered decision is
modelled, not the silence of the commission. -/
def thirtyDays : Norm Situation FilingDay :=
  { source := rulebook "čl. 75; čl. 103", enacted := 20200205
    scope := fun s => s.begunUnderRulebook = true ∧ s.finalOnAppeal = true ∧ s.delivered = true
    deontic := .duty fun _ day => day ≤ 30 }

/-- Čl. 10 st. 1 tač. 1: no administrative dispute "protiv konačnih upravnih akata donesenih u stvarima u kojima je sudska zaštita
osigurana van upravnog spora". For an employee it is, by Zakon o radu u institucijama čl. 83 st. 4 (Zakon o Upravi čl. 34 st. 4). -/
def protectedElsewhere : Exception Situation :=
  { source := disputes "čl. 10 st. 1 tač. 1", holds := fun s => s.staff = .employee }

/-- "Izuzetno, po odredbama ovog zakona i njegovim podzakonskim aktima, … rok za podnošenje tužbe sudu je 15 dana." -/
def fifteenDays : Exception Situation :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine"
                gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24"
                article := "čl. 63 st. 5" }
    holds := fun s => s.underCivilServiceLaw = true }

/-- Čl. 19 st. 2: "Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe … primio pobijani konačni upravni akt". The
plaintiff is one whose right a final administrative act violates (čl. 2 st. 1 tač. 1; tač. 3 for "državni službenici ako je konačnim
upravnim aktom povrijeđeno njihovo pravo iz radnog odnosa"); the act is one by which an institution "rješava o izvjesnom pravu ili obavezi"
(čl. 8 st. 2). The Authority is an independent administrative organisation (Zakon o Upravi čl. 3 st. 1), so an institution of čl. 4. -/
def sixtyDays : Norm Situation FilingDay :=
  { source := disputes "čl. 19 st. 2", enacted := 20020802
    scope := fun s => s.finalOnAppeal = true ∧ s.delivered = true ∧ s.claimsViolation = true
    exceptions := [protectedElsewhere, fifteenDays]
    deontic := .permission fun _ day => day ≤ 60 }

/-- A customs officer with the status of a civil servant: the second-instance disciplinary commission confirmed a fine by a decision
delivered to them; they hold it unlawful and sue on day 45. The rulebook governs every final decision of that commission, and čl. 2 st. 1
tač. 3 opens the administrative dispute to civil servants. -/
def witness : Situation :=
  { staff := .civilServant, matter := .discipline, begunUnderRulebook := true, finalOnAppeal := true, delivered := true
    claimsViolation := true, underCivilServiceLaw := false }

theorem unsettled : ¬ Settled sixtyDays thirtyDays ∧ ¬ Settled thirtyDays sixtyDays :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem sixtyDays_applies {s : Situation} (h : sixtyDays.scope s) (hs : s.staff = .civilServant)
    (hc : s.underCivilServiceLaw = false) : sixtyDays.applies s := by
  refine ⟨h, ?_⟩
  intro e he hh
  simp only [sixtyDays, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact absurd (hs.symm.trans hh) (by decide)
  · exact absurd (hc.symm.trans hh) (by decide)

/-- **BIH-2457.** On day 45 the law still lets the civil servant of the witness situation sue; under the rulebook the time is over. -/
theorem conflict : GenuineConflict sixtyDays thirtyDays :=
  ⟨witness, ⟨sixtyDays_applies ⟨rfl, rfl, rfl⟩ rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    45, by show 45 ≤ 60; decide, by show ¬ 45 ≤ 30; decide⟩, unsettled⟩

/-- The same for a decision on damages (čl. 103). -/
theorem conflict_damages : GenuineConflictAt sixtyDays thirtyDays { witness with matter := .damages } :=
  ⟨⟨sixtyDays_applies ⟨rfl, rfl, rfl⟩ rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    45, by show 45 ≤ 60; decide, by show ¬ 45 ≤ 30; decide⟩, unsettled⟩

/-- Control: an employee is outside the law on administrative disputes, so nothing collides (their time is BIH-2458). -/
theorem employee_not_reached {s : Situation} (h : s.staff = .employee) : ¬ GenuineConflictAt sixtyDays thirtyDays s :=
  not_genuine_of_defeated (Or.inl ⟨protectedElsewhere, by simp [sixtyDays], h⟩)

/-- The reading not taken: the 15 days of the civil service law for every civil servant of the Authority. -/
def sixtyDaysNarrow : Norm Situation FilingDay :=
  { sixtyDays with exceptions := [protectedElsewhere, { fifteenDays with holds := fun s => s.staff = .civilServant }] }

theorem no_conflict_if_fifteen_days : ¬ GenuineConflict sixtyDaysNarrow thirtyDays := by
  intro ⟨s, h⟩
  refine not_genuine_of_defeated (Or.inl ?_) h
  cases hs : s.staff with
  | civilServant => exact ⟨{ fifteenDays with holds := fun s => s.staff = .civilServant }, by simp [sixtyDaysNarrow], hs⟩
  | employee => exact ⟨protectedElsewhere, by simp [sixtyDaysNarrow], hs⟩

/-- Control: if the rulebook only granted a lawsuit and did not limit it, nothing would collide. -/
theorem no_conflict_if_only_a_grant :
    ¬ GenuineConflict sixtyDays { thirtyDays with deontic := .permission fun _ day => day ≤ 30 } :=
  fun ⟨_, h⟩ => h.1.2.2

/-! ## Added after the comparison -/

/-- Čl. 8 st. 2: the act must decide on a right or duty "u nekoj upravnoj stvari". -/
def administrativeMatter : OpenTerm Situation :=
  { term := "u nekoj upravnoj stvari", source := disputes "čl. 8 st. 2", decidedBy := "the Administrative Division of the Court of BiH"
    why := "no law says whether such a decision against a civil servant settles an administrative matter" }

/-- `sixtyDays` with the open term among its conditions. -/
def sixtyDaysOpen : Norm Situation FilingDay :=
  { sixtyDays with scope := fun s => sixtyDays.scope s ∧ administrativeMatter.Holds s }

/-- If the decision on the civil servant of the witness situation settles an administrative matter, the conflict stands. -/
theorem conflict_open (h : Determined [administrativeMatter] witness) : GenuineConflict sixtyDaysOpen thirtyDays :=
  ⟨witness, ⟨⟨⟨⟨rfl, rfl, rfl⟩, h _ (List.mem_singleton.2 rfl)⟩, (sixtyDays_applies ⟨rfl, rfl, rfl⟩ rfl rfl).2⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, 45, by show 45 ≤ 60; decide, by show ¬ 45 ≤ 30; decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Zakon o državnoj službi čl. 45: "Na državnog službenika primjenjuju se Zakon o radu u institucijama Bosne i Hercegovine …, osim ako ovim
zakonom nije drugačije utvrđeno." Read so that every civil servant has the lawsuit of the labour law's čl. 83 st. 4 against a decision not
given under the civil service law; those given under it have the 15 days. -/
def labourLawsuitForServants : Exception Situation :=
  { source := disputes "čl. 10 st. 1 tač. 1", holds := fun s => s.staff = .civilServant ∧ s.underCivilServiceLaw = false }

/-- On that reading the 60 days reach no staff member of the Authority: an employee and a civil servant outside the civil service law have
the labour lawsuit, a civil servant within it the 15 days. -/
theorem no_conflict_if_labour_lawsuit :
    ¬ GenuineConflict { sixtyDaysOpen with exceptions := [protectedElsewhere, labourLawsuitForServants, fifteenDays] } thirtyDays := by
  intro ⟨s, h⟩
  refine not_genuine_of_defeated (Or.inl ?_) h
  cases hs : s.staff with
  | employee => exact ⟨protectedElsewhere, by simp, hs⟩
  | civilServant =>
    cases hc : s.underCivilServiceLaw with
    | false => exact ⟨labourLawsuitForServants, by simp, hs, hc⟩
    | true => exact ⟨fifteenDays, by simp, hc⟩

end BihLaw.Findings.Bih2457CrossCheck
