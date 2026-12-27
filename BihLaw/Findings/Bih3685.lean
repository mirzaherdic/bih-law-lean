import BihLaw.Defects

/-!
# BIH-3685 (rejected): longer detention to be proposed 30 days before its end (FBiH Zakon o vanparničnom postupku čl. 55)

Formalized in MH-2457. Zakon o vanparničnom postupku (ZVP): Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21; čl. 45 to 59 are as adopted in 2/98.
Zakon o zaštiti osoba sa duševnim smetnjama (ZZO): Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13.

* ZVP čl. 55: 'Ako zdravstvena ustanova ocijeni da zadržana osoba treba da ostane na liječenju i po isteku vremena određenog rješenjem suda, dužna je da 30 dana prije isteka tog vremena
  predloži sudu produženje zadržavanja.' Čl. 54 st. 1: the court sets a time 'koje ne može biti duže od jedne godine'.
* ZZO čl. 34 st. 1: 'Ako zdravstvena ustanova procjeni da prisilno smještena osoba treba ostati smještena i nakon isteka trajanja prisilnog smještaja određenog u rješenju suda, dužna je da 15
  dana prije isteka toga vremena predloži sudu donošenje rješenja o produženju prisilnog smještaja.' Čl. 33 st. 1: at most six months.
* ZZO čl. 22 st. 1: 'Osoba sa težim duševnim smetnjama koja uslijed svoje duševne smetnje ozbiljno i direktno ugrožava vlastiti život ili zdravlje ili sigurnost, odnosno život ili zdravlje
  ili sigurnost drugih osoba može se smjestiti u zdravstvenu ustanovu bez svog pristanka, po postupku za prisilno zadržavanje i prisilni smještaj propisanim ovim zakonom.'
* ZZO čl. 25 st. 2: 'Kada psihijatar ocijeni da ne postoje razlozi iz člana 22. ovog zakona za prisilno zadržavanje, otpustit će dovedenu osobu'. Čl. 28 st. 1 and 38: the same test for a
  patient who came with consent. Čl. 29 st. 1: 'odlučuje nadležni sud u vanparničnom postupku'.

**The special law sets its own time.** ZZO čl. 34 st. 1 has the same institution make the same proposal to the same court in the same non-contentious procedure, 15 days before the end.

**So the 30 days govern no detention.** Where the conditions of ZZO čl. 22 are met, the detention is a placement under that law and its čl. 34 st. 1 sets the time (`settled`: later and
narrower). Where they are not met, a person may not be kept without consent and is let go, so there is no detention to extend. That the special law is the complete rule on detention without
consent is an inference from čl. 22, 25 st. 2, 28 and 38: neither law says that čl. 55 no longer applies. `impossible_without_special_law`
proves the reading not taken: čl. 55 alone cannot be met for a detention of fewer than 30 days.

**What remains.** The special law has no shortest time either, so its own 15 days can lie before the ruling: BIH-3826, a finding of its own, not decided here.
-/

namespace BihLaw.Findings.Bih3685

/-- A court's ruling that keeps a person in a health institution, and what the institution finds. Days are counted from the ruling (day 0). -/
structure Detention where
  /-- the time the court set, in days (ZVP čl. 54 st. 1: at most one year, no least time) -/
  term : Nat
  /-- the institution finds that the person must stay longer -/
  mustStayLonger : Bool
  /-- a serious disorder that seriously and directly endangers the person or others (ZZO čl. 22) -/
  endangers : Bool
  deriving Repr

def zvpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vanparničnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21", article := "čl. 55" }

def specialSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti osoba sa duševnim smetnjama",
    gazette := "Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13", article := "čl. 34 st. 1" }

/-- The proposal is made on some day after the ruling, at the latest `ahead` days before the end of the time set. -/
def proposedAhead (ahead : Nat) (s : Detention) (day : Nat) : Prop := day + ahead ≤ s.term

/-- ZVP čl. 55 by its own words (quoted above). Condition: a detained person who must stay longer. The conduct is the day of the proposal. 2/98 was published on 20. 1. 1998 and entered into force on the eighth day (čl. 233). -/
def thirtyDaysAlone : Norm Detention Nat :=
  { source := zvpSource
    enacted := 19980128
    scope := fun s => s.mustStayLonger = true
    deontic := .duty (proposedAhead 30) }

/-- ZZO čl. 34 st. 1 (quoted above). Conditions: a person placed under čl. 22 who must stay longer. 37/01 was published on 15. 8. 2001 and entered into force the next day (čl. 58); 52/11 later cut the 30 days of this article to 15. -/
def specialTime : Norm Detention Nat :=
  { source := specialSource
    enacted := 20010816
    scope := fun s => s.mustStayLonger = true ∧ s.endangers = true
    deontic := .duty (proposedAhead 15) }

/-- The special law is narrower and later, and no rule points back to the 30 days. -/
theorem settled : Settled specialTime thirtyDaysAlone := by
  have hs : PrevailsBy .specialis specialTime thirtyDaysAlone :=
    ⟨rfl, rfl, fun _ h => h.1, ⟨21, true, false⟩, rfl, fun h => Bool.false_ne_true h.2⟩
  refine ⟨⟨.specialis, rfl, hs⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.false_ne_true (hp.2.2.1 ⟨21, true, false⟩ rfl).2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- *Lex posterior* points to the special law too. -/
theorem also_later : PrevailsBy .posterior specialTime thirtyDaysAlone :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- ZVP čl. 55 in the legal order as it stands: a placement under the special law has that law's time (čl. 34 st. 1), and a person who does not meet čl. 22 is not kept (čl. 25 st. 2). -/
def thirtyDays : Norm Detention Nat :=
  { thirtyDaysAlone with
    exceptions :=
      [{ source := specialSource, holds := fun s => s.endangers = true },
       { source := { specialSource with article := "čl. 25 st. 2" }, holds := fun s => s.endangers = false }] }

/-- The 30 days govern no detention. -/
theorem governs_nothing (s : Detention) : ¬ thirtyDays.applies s := by
  intro h
  cases he : s.endangers with
  | true => exact h.2 _ (List.Mem.head _) he
  | false => exact h.2 _ (List.Mem.tail _ (List.Mem.head _)) he

/-- The rejection. -/
theorem not_defect : ¬ ImpossibleDuty thirtyDays :=
  fun ⟨s, h, _⟩ => governs_nothing s h

/-- The finding's case: detention for 21 days of a person who must stay longer, in a placement under the special law. -/
def witness : Detention := { term := 21, mustStayLonger := true, endangers := true }

/-- In that case the special law's duty governs and can be met: a proposal up to day 6 is in time. A need found only
after day 6 comes too late for the 15 days as well: that is the special law's own weakness (BIH-3826). -/
theorem witness_met_under_special_law : specialTime.applies witness ∧ proposedAhead 15 witness 6 :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, by unfold proposedAhead; decide⟩

/-- The reading not taken: without the special law čl. 55 cannot be met for a detention of 21 days. -/
theorem impossible_without_special_law : ImpossibleDuty thirtyDaysAlone :=
  ⟨witness, Norm.applies_of_no_exceptions rfl rfl, fun day h => by
    have h : day + 30 ≤ 21 := h
    omega⟩

end BihLaw.Findings.Bih3685
