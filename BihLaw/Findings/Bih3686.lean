import BihLaw.Defects

/-!
# BIH-3686 (rejected): longer detention to be proposed 30 days before its end (Brčko Zakon o vanparničnom postupku čl. 52)

Formalized in MH-2457. Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine (ZVP-B): Službeni glasnik Brčko distrikta BiH 5/01, 36/17; čl. 42 to 56 are as adopted in 5/01.
Zakon o zaštiti lica s mentalnim poremećajima (ZZL): Službeni glasnik Brčko distrikta BiH 12/06.

* ZVP-B čl. 52: 'Ako zdravstvena ustanova ocijeni da zadržana osoba treba da ostane na liječenju i po isteku vremena određenog rješenjem suda, dužna je da 30 dana prije isteka tog vremena
  predloži sudu produženje zadržavanja.' Čl. 51 st. 1: the court sets a time 'koje ne može biti duže od šest mjeseci'.
* ZZL čl. 25: 'Ako zdravstvena ustanova utvrdi da prisilno smješteno lice treba ostati smješteno i nakon isteka trajanja prisilnog smještaja određenog u rješenju suda, dužna je da 7 dana prije
  isteka toga vremena predloži sudu donošenje rješenja o produženju prisilnog smještaja koji ne može biti duži od šest mjeseci.'
* ZZL čl. 17 st. 1: 'Lice s mentalnim poremećajima koje uslijed svoje mentalne smetnje ozbiljno i direktno ugrožava vlastiti život ili zdravlje ili sigurnost, odnosno život ili zdravlje ili
  sigurnost drugih lica, i ima apsolutnu potrebu za hospitalizacijom, može se smjestiti u zdravstvenu ustanovu bez pristanka, po postupku za prisilno zadržavanje i prisilni smještaj
  propisanim ovim zakonom.'
* ZZL čl. 20 st. 2: 'Kada psihijatar ocijeni da ne postoje razlozi za prisilno zadržavanje, lice neće biti zadržano'. Čl. 22 st. 1 and 29 st. 1: the same test for a patient who came with
  consent. Čl. 23 st. 1: 'odlučuje nadležni sud u vanparničnom postupku'.

**The special law sets its own time.** ZZL čl. 25 has the same institution make the same proposal to the same court in the same non-contentious procedure, 7 days before the end.

**So the 30 days govern no detention.** Where the conditions of ZZL čl. 17 are met, the detention is a placement under that law and its čl. 25 sets the time (`settled`: later and
narrower). Where they are not met, a person may not be kept without consent and is let go, so there is no detention to extend. That the special law is the complete rule on detention without
consent is an inference from čl. 17, 20 st. 2, 22 and 29 st. 1: neither law says that čl. 52 no longer applies. `impossible_without_special_law`
proves the reading not taken: čl. 52 alone cannot be met for a detention of fewer than 30 days.

**What remains.** The special law has no shortest time either, so its own 7 days can lie before the ruling: BIH-3827, a finding of its own, not decided here.
-/

namespace BihLaw.Findings.Bih3686

/-- A court's ruling that keeps a person in a health institution, and what the institution finds. Days are counted from the ruling (day 0). -/
structure Detention where
  /-- the time the court set, in days (ZVP-B čl. 51 st. 1: at most six months, no least time) -/
  term : Nat
  /-- the institution finds that the person must stay longer -/
  mustStayLonger : Bool
  /-- a serious disorder that seriously and directly endangers the person or others, with absolute need of hospital care (ZZL čl. 17) -/
  endangers : Bool
  deriving Repr

def zvpSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/01, 36/17", article := "čl. 52" }

def specialSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti lica s mentalnim poremećajima",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/06", article := "čl. 25" }

/-- The proposal is made on some day after the ruling, at the latest `ahead` days before the end of the time set. -/
def proposedAhead (ahead : Nat) (s : Detention) (day : Nat) : Prop := day + ahead ≤ s.term

/-- ZVP-B čl. 52 by its own words (quoted above). Condition: a detained person who must stay longer. The conduct is the day of the proposal. The date is the adoption of 5/01; its entry into force is not known, but lies years before 12/06. -/
def thirtyDaysAlone : Norm Detention Nat :=
  { source := zvpSource
    enacted := 20010430
    scope := fun s => s.mustStayLonger = true
    deontic := .duty (proposedAhead 30) }

/-- ZZL čl. 25 (quoted above). Conditions: a person placed under čl. 17 who must stay longer. The date is the adoption of 12/06; its entry into force is not known, but is later still. -/
def specialTime : Norm Detention Nat :=
  { source := specialSource
    enacted := 20060125
    scope := fun s => s.mustStayLonger = true ∧ s.endangers = true
    deontic := .duty (proposedAhead 7) }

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

/-- ZVP-B čl. 52 in the legal order as it stands: a placement under the special law has that law's time (čl. 25), and a person who does not meet čl. 17 is not kept (čl. 20 st. 2). -/
def thirtyDays : Norm Detention Nat :=
  { thirtyDaysAlone with
    exceptions :=
      [{ source := specialSource, holds := fun s => s.endangers = true },
       { source := { specialSource with article := "čl. 20 st. 2" }, holds := fun s => s.endangers = false }] }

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

/-- In that case the special law's duty governs and can be met: a proposal up to day 14 is in time. -/
theorem witness_met_under_special_law : specialTime.applies witness ∧ proposedAhead 7 witness 14 :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, by unfold proposedAhead; decide⟩

/-- The reading not taken: without the special law čl. 52 cannot be met for a detention of 21 days. -/
theorem impossible_without_special_law : ImpossibleDuty thirtyDaysAlone :=
  ⟨witness, Norm.applies_of_no_exceptions rfl rfl, fun day h => by
    have h : day + 30 ≤ 21 := h
    omega⟩

end BihLaw.Findings.Bih3686
