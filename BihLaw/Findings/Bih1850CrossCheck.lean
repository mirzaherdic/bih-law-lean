import BihLaw.Defeasible

/-!
# BIH-1850, cross-check (MH-1703)

Written from the claim and the corpus text, before the first module was opened.

**Zakon o Poreznoj upravi Federacije Bosne i Hercegovine** (ZPU; 33/02 … 44/22):

* čl. 76 st. 4: 'Ministarstvo kao drugostepeni organ rješava po žalbi …'; čl. 79 st. 2 sends the appeals against all other
  rulings of the Tax Administration through the same procedure ('po istom postupku utvrđenom u članovima 76. do člana 78.').
* čl. 78 st. 1: 'Protiv rješenja drugostepenog organa, dopuštena je tužba nadležnom sudu u Federaciji.' St. 2: 'Tužba nadležnom
  sudu u Federaciji podnosi se u roku od trideset (30) radnih dana od dana prijema rješenja drugostepenog organa.'
* čl. 3 tač. (5): 'Radni dan - svaki dan osim subote, nedjelje i javno objavljenih praznika.'
* čl. 2 st. 1: 'Ukoliko su odredbe ovog zakona kojima se reguliraju … žalbe na porezna rješenja, … drugačije uređene drugim
  zakonima u Federaciji, tada će odredbe ovog zakona imati prioritet nad drugim odredbama u navedenim oblastima.' St. 2 excepts
  three laws and a decision; the law on administrative disputes is none of them.

**Zakon o upravnim sporovima** (ZUS; 9/05):

* čl. 18 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu.'
* čl. 25 st. 1: 'Nadležni sud rješenjem će odbaciti tužbu ako utvrdi: • da je tužba neblagovremena (član 18.), …'
* čl. 8 st. 2, čl. 9: a dispute lies against an administrative act of second instance, or of first instance where no appeal is
  allowed. Čl. 11 excludes nothing that touches taxes.
* čl. 55: for what ZUS does not regulate, the law on civil procedure; its čl. 324 st. 2 does not count the day of delivery and st. 4
  moves the end of a period from a holiday, a Sunday or another day the court does not work to the next working day.

**Priority.** ZPU is the special law and claims priority (čl. 2 st. 1); ZUS is later (in force 24. 2. 2005 against 27. 7. 2002).
40/10 čl. 41 replaced in čl. 78 only the name of the court; the period is the text of 33/02, so ZPU keeps the date of the act.
If the amendment were taken as re-enacting the period, ZPU would prevail on every ground (`settled_if_reenacted`).
-/

namespace BihLaw.Findings.Bih1850CrossCheck

open BihLaw

/-- The ruling the claim attacks. -/
inductive Ruling where
  /-- the Ministry's ruling on an appeal against a ruling of the Tax Administration (ZPU čl. 76 st. 4, čl. 79 st. 2) -/
  | taxSecondInstance
  /-- another administrative act of second instance -/
  | otherSecondInstance
  /-- an administrative act of first instance against which the law allows no appeal -/
  | firstInstanceFinal
  /-- an administrative act of first instance open to appeal -/
  | firstInstanceAppealable
  deriving DecidableEq, Repr

/-- A claim before the competent court. Days are counted from the day of delivery, which is day 0. -/
structure Claim where
  ruling : Ruling
  /-- the ruling was delivered to the party that brings the claim -/
  delivered : Bool
  /-- the day is a working day: no Saturday, Sunday or public holiday -/
  working : Nat → Bool
  /-- the day on which the claim counts as handed to the court (ZUS čl. 19) -/
  filed : Nat

/-- Working days among days 1 to `n` after delivery. -/
def workingDays (w : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n + 1 => workingDays w n + (if w (n + 1) then 1 else 0)

/-- ZPU čl. 78 st. 2: before day `d` at most 29 working days have passed, so `d` is no later than the 30th one. -/
def InTimeTax (s : Claim) : Prop := s.filed = 0 ∨ workingDays s.working (s.filed - 1) < 30

/-- ZUS čl. 18 st. 2: no later than day 30, or than the first working day from day 30 on (čl. 55 with ZPP čl. 324 st. 4). -/
def InTimeGeneral (s : Claim) : Prop := ∀ k, 30 ≤ k → k < s.filed → s.working k = false

/-- How the court treats the claim as to time. -/
inductive Treatment where
  | takenAsTimely
  | rejectedAsLate
  deriving DecidableEq, Repr

def zpuAct : String := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"

def zpu : Source :=
  { jurisdiction := .fbih, rank := .law, act := zpuAct
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22"
    article := "čl. 78 st. 2" }

def zus : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima"
    gazette := "Službene novine Federacije BiH 9/05", article := "čl. 18 st. 2, čl. 25 st. 1" }

/-- The acts čl. 2 st. 2 of ZPU takes out of its priority. -/
def excepted : List String :=
  ["Zakon o naplati i djelimičnom otpisu dugovanja sportskim kolektivima",
   "Zakon o visini stope zatezne kamate na javne prihode",
   "Zakon o finansijskoj konsolidaciji privrednih društava u Federaciji Bosne i Hercegovine",
   "Odluka o uslovima raspolaganja obveznicama Federacije Bosne i Hercegovine na osnovu ratnih potraživanja pravnih lica"]

/-- ZPU čl. 78 st. 2. Conditions: a second-instance ruling under ZPU, received by the claimant. The claim is timely exactly within
30 working days. Čl. 2 st. 1 gives the provisions on 'žalbe na porezna rješenja' priority; čl. 78 stands in the chapter 'ŽALBE',
and the list of čl. 2 st. 1 follows the law's chapters, so the clause is read as covering it (`conflict_without_clause` shows
the result does not depend on that). -/
def taxPeriod : Norm Claim Treatment :=
  { source := zpu
    enacted := 20020727
    scope := fun s => s.ruling = .taxSecondInstance ∧ s.delivered = true
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ zpuAct ∧ src.act ∉ excepted
    deontic := .duty fun s c => c = .takenAsTimely ↔ InTimeTax s }

/-- ZUS čl. 18 st. 2 with čl. 25 st. 1. Conditions: an administrative act against which a dispute lies (čl. 8, 9), delivered to the
claimant (where it is not, čl. 18 st. 3 has its own period). A later claim must be rejected. No clause gives way to other laws. -/
def generalPeriod : Norm Claim Treatment :=
  { source := zus
    enacted := 20050224
    scope := fun s => s.ruling ≠ .firstInstanceAppealable ∧ s.delivered = true
    deontic := .duty fun s c => c = .takenAsTimely ↔ InTimeGeneral s }

/-! ## Priority -/

theorem special : PrevailsBy .specialis taxPeriod generalPeriod :=
  ⟨rfl, rfl, fun t h => ⟨by rw [h.1]; decide, h.2⟩,
    ⟨.otherSecondInstance, true, fun _ => true, 1⟩, ⟨by decide, rfl⟩, fun h => by cases h.1⟩

theorem clause : PrevailsBy .express taxPeriod generalPeriod :=
  Or.inr ⟨⟨rfl, rfl, by decide, by decide⟩, rfl, rfl⟩

theorem later : PrevailsBy .posterior generalPeriod taxPeriod := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> decide

/-! ## The collision -/

/-- A ruling delivered on a Monday, no holiday in the weeks after it; the claim is filed on day 35, a Monday. -/
def witness : Claim :=
  { ruling := .taxSecondInstance, delivered := true
    working := fun d => d % 7 != 5 && d % 7 != 6
    filed := 35 }

theorem witness_in_time : InTimeTax witness := Or.inr (by decide)

/-- Day 30 is a working day (a Wednesday), so the general period ended on it. -/
theorem witness_late : ¬ InTimeGeneral witness :=
  fun h => absurd (h 30 (by decide) (by decide)) (by decide)

/-- They collide wherever both govern and a claim is within one period and outside the other. -/
theorem collide_of {s : Claim} (ha : taxPeriod.scope s) (hb : generalPeriod.scope s)
    (ht : InTimeTax s) (hl : ¬ InTimeGeneral s) : Collide taxPeriod generalPeriod s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, fun _ h => hl (h.2.1 (h.1.2 ht))⟩

theorem collision : Collide taxPeriod generalPeriod witness :=
  collide_of ⟨rfl, rfl⟩ ⟨by decide, rfl⟩ witness_in_time witness_late

/-- Witness: the Ministry's ruling on a tax appeal is delivered on a Monday; the claim reaches the court on the 35th day, the 25th
working day. ZPU čl. 78 st. 2 makes it timely; under ZUS čl. 18 st. 2 it is late and čl. 25 st. 1 has the court reject it. The
special law and its clause point to ZPU, the later law to ZUS, so no rule settles the pair. -/
theorem conflict : GenuineConflict taxPeriod generalPeriod :=
  ⟨witness, collision, unsettled_specialis_posterior special later⟩

/-- The same if 'žalbe na porezna rješenja' is read as leaving the claim to the court out. -/
theorem conflict_without_clause :
    GenuineConflict { taxPeriod with overrides := fun _ => False } generalPeriod :=
  ⟨witness, collision, unsettled_specialis_posterior special later⟩

/-- The doubt: were 40/10 čl. 41 (the name of the court) taken as writing the period anew, ZPU would be the later law too, and
special, later and express would all point to its 30 working days. `d` is any day after ZUS entered into force. -/
theorem settled_if_reenacted (d : Nat) (hd : 20050224 < d) :
    Settled { taxPeriod with enacted := d } generalPeriod := by
  refine ⟨⟨.specialis, rfl, special⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨h₁, h₂⟩ => h₂ (special.2.2.1 t h₁)
  | posterior =>
    have h : d < 20050224 := hp.2.2.2.2
    omega
  | express => exact hp.elim id fun h => h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (show ¬ Rank.Above .law .law by decide)
    · cases h
    · exact h

end BihLaw.Findings.Bih1850CrossCheck
