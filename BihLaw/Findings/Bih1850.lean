import BihLaw.Defeasible

/-!
# BIH-1850: time limit for a claim against the second-instance tax ruling: 30 working days (FBiH Zakon o Poreznoj upravi čl. 78 st. 2) vs 30 days (FBiH Zakon o upravnim sporovima čl. 18 st. 2)

Formalized in MH-1356; `shift` added after the cross-check (MH-1703).

* Zakon o Poreznoj upravi Federacije BiH (ZPU; 33/02 to 44/22) čl. 78 st. 1 and 2: 'Protiv rješenja drugostepenog organa, dopuštena je tužba nadležnom
  sudu u Federaciji.' 'Tužba nadležnom sudu u Federaciji podnosi se u roku od trideset (30) radnih dana od dana prijema rješenja drugostepenog
  organa.' Čl. 3 tač. (5): 'Radni dan - svaki dan osim subote, nedjelje i javno objavljenih praznika.'
* ZPU čl. 2 st. 1: where the provisions of this law on, among others, 'prava i obaveze … poreznih obveznika' and 'žalbe na porezna rješenja' are
  'drugačije uređene drugim zakonima u Federaciji, tada će odredbe ovog zakona imati prioritet'. St. 2 excepts four named acts, not the law below.
* Zakon o upravnim sporovima (ZUS; 9/05) čl. 18 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi
  tužbu.' Čl. 25 st. 1: 'Nadležni sud rješenjem će odbaciti tužbu ako utvrdi: … da je tužba neblagovremena (član 18.)'.

**Both govern.** The Ministry's ruling on a tax appeal (ZPU čl. 76 st. 4) is an administrative act of the second instance (ZUS čl. 8, 9 st. 1), so the claim of
ZPU čl. 78 starts an administrative dispute. ZUS čl. 18 has no reservation for another law, though čl. 17 st. 1 and čl. 20 have one.

**The conduct is the court's.** The party can meet both limits by suing early; the court cannot both reject a claim as late and take it up.

**Priority.**
* *Specialis*: tax rulings against all administrative acts: to the ZPU.
* *Express*: ZPU čl. 2 st. 1: to the ZPU. Chapter XVI, 'Žalbe', holds čl. 78, and the time to sue is a right of the taxpayer.
* *Posterior*: to the ZUS (in force 24. 2. 2005; the ZPU 27. 7. 2002). 40/10 čl. 41 replaced in čl. 78 only the words 'Vrhovnom sudu Federacije' by 'nadležnom sudu
  u Federaciji'. A change of a name does not make the time limit a rule of 2010, as in BIH-1695, and the later changes to čl. 2 left its rule as it was, as
  in BIH-0568.
The rules point both ways, so the conflict is genuine.

**The reading not taken.** Counted as a rule of 2010, čl. 78 st. 2 would prevail on every ground (`settled_if_2010`).
-/

namespace BihLaw.Findings.Bih1850

open BihLaw

/-- A claim against an administrative act of the second instance, by the party the act was delivered to. -/
structure Claim where
  /-- the act is the Federal Ministry of Finance's ruling on a tax appeal (ZPU čl. 76 st. 4, 78 st. 1) -/
  taxRuling : Bool
  /-- working days from the delivery of the act to the claim -/
  workingDays : Nat
  /-- Saturdays, Sundays and public holidays in the same time -/
  otherDays : Nat
  /-- days by which the end of the 30-day period moves when day 30 is a holiday, a Sunday or another day the court does not work
  (ZUS čl. 55 with čl. 324 st. 4 of the law on civil procedure); 0 when day 30 is a working day. Added in MH-1703. -/
  shift : Nat := 0
  deriving Repr

/-- Calendar days from the delivery to the claim. -/
def Claim.calendarDays (s : Claim) : Nat := s.workingDays + s.otherDays

/-- What the court does about the time of the claim. -/
inductive Ruling where
  | rejectsAsLate
  | takesUp
  deriving DecidableEq, Repr

def zpuAct : String := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"

def zusAct : String := "Zakon o upravnim sporovima"

/-- ZPU čl. 78 st. 2 with st. 1 (quoted above). Condition encoded: a second-instance tax ruling. Compliant: the claim is rejected as late exactly when more than
30 working days have passed. `overrides`: čl. 2 st. 1. `date`: the day the paragraph's act entered into force. -/
def taxLimit (date : Nat) : Norm Claim Ruling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zpuAct,
        gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article := "čl. 78 st. 2" }
    enacted := date
    scope := fun s => s.taxRuling = true
    overrides := fun src => src.act = zusAct
    deontic := .duty fun s c => c = .rejectsAsLate ↔ 30 < s.workingDays }

/-- ZUS čl. 18 st. 2 with čl. 25 st. 1 (quoted above): every claim of a party the act was delivered to. Compliant: the claim is rejected as late exactly
when more than 30 days have passed, the end of the period moved to a working day where needed (`shift`). -/
def generalLimit : Norm Claim Ruling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zusAct, gazette := "Službene novine Federacije BiH 9/05", article := "čl. 18 st. 2" }
    enacted := 20050224
    scope := fun _ => True
    deontic := .duty fun s c => c = .rejectsAsLate ↔ 30 + s.shift < s.calendarDays }

/-- The norms collide on every tax claim lodged after the 30-day period has ended and within 30 working days. -/
theorem collide_of (date : Nat) (s : Claim) (ht : s.taxRuling = true) (hw : s.workingDays ≤ 30) (hc : 30 + s.shift < s.calendarDays) :
    Collide (taxLimit date) generalLimit s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ht, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h1, h2⟩
  have hr : c = .rejectsAsLate := h2.2 hc
  have hl : 30 < s.workingDays := h1.1 hr
  omega

theorem more_specific (date : Nat) : MoreSpecific (taxLimit date) generalLimit :=
  ⟨fun _ _ => trivial, ⟨false, 0, 0, 0⟩, trivial, fun h => Bool.noConfusion h⟩

/-- The special law's own clause points to it as well. -/
theorem express_tax (date : Nat) : PrevailsBy .express (taxLimit date) generalLimit :=
  Or.inr ⟨rfl, rfl, rfl⟩

/-- The later law is the general one. -/
theorem posterior_general : PrevailsBy .posterior generalLimit (taxLimit 20020727) :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Delivered on Monday 1. 6. 2026, lodged on Monday 6. 7. 2026: 35 days, of which 25 are working days. Day 30, 1. 7. 2026, is a Wednesday. -/
def witness : Claim := { taxRuling := true, workingDays := 25, otherDays := 10 }

/-- The witness in words: the Ministry's ruling refusing a tax appeal reaches the taxpayer on 1 June, and the claim is lodged on 6 July. Under ZPU čl. 78 st. 2
it is in time and the court takes it up; under ZUS čl. 18 st. 2 it is five days late and čl. 25 st. 1 orders the court to reject it. -/
theorem conflict : GenuineConflict (taxLimit 20020727) generalLimit :=
  ⟨witness, collide_of _ witness rfl (by decide) (by decide),
    unsettled_specialis_posterior ⟨rfl, rfl, more_specific _⟩ posterior_general⟩

/-- Control: within the 30 calendar days the two laws agree. -/
theorem no_collision_within_30 (date : Nat) (s : Claim) (h : s.calendarDays ≤ 30) : ¬ Collide (taxLimit date) generalLimit s := by
  intro ⟨_, _, hc⟩
  have hw : s.workingDays ≤ 30 := by unfold Claim.calendarDays at h; omega
  refine hc .takesUp ⟨⟨fun e => Ruling.noConfusion e, fun e => ?_⟩, ⟨fun e => Ruling.noConfusion e, fun e => ?_⟩⟩ <;> omega

/-- The reading not taken: 40/10 (in force 22. 7. 2010) wrote čl. 78 st. 2 anew. The special rule would then be the later one too, and prevail. -/
theorem settled_if_2010 : Settled (taxLimit 20100722) generalLimit := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, more_specific _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨_, h⟩ => h trivial
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20100722 < 20050224 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, taxLimit, generalLimit])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1850
