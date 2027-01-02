import BihLaw.Defeasible

/-!
# BIH-4331: pay compensation of a father who takes the maternity leave by agreement, Zeničko-dobojski kanton

* FBiH, Zakon o radu (ZR; 26/16 to 39/24), čl. 62 st. 4: 'Nakon 42 dana poslije porođaja pravo na porođajno odsustvo može koristiti i radnik- otac djeteta, ako se roditelji tako sporazumiju.'
  St. 5: also where the mother died, left the child or 'iz drugih opravdanih razloga ne može da koristi porođajno odsustvo'. Čl. 68 st. 1: 'Za vrijeme korištenja porođajnog odsustva, radnik
  ima pravo na naknadu plaće, u skladu sa posebnim zakonom.'
* Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti … (ZDK; 4/25), čl. 101: 'Naknadu umjesto plaće iz člana 99. ovog Zakona može ostvariti i radnik - otac djeteta, odnosno njegov usvojitelj
  ukoliko porodiljsko odsustvo koristi zbog smrti majke djeteta ili zbog toga što je majka napustila dijete ili je iz opravdanih razloga spriječena koristiti porodiljsko odsustvo.' The
  canton's instruction on the payment repeats the three cases (čl. 2 st. 1 b).

**Readings taken**, as in BIH-3996.

* 'U skladu sa posebnim zakonom' (ZR čl. 68 st. 1) leaves amount, payer and procedure to the special law, not whether a worker on the leave has the compensation (`no_collision_if_law_may_limit`).
* The compensation is the one the canton pays (ZDK čl. 105 st. 6); ZR čl. 68 st. 2 speaks only of a difference the employer may add (`no_collision_if_other_payer`).
* A mother who agrees to go back to work is not 'spriječena' (`no_collision_if_agreement_prevents`).

No words decide any of them.

**Priority.** Two legal orders, and neither norm gives way to the other unless 'u skladu sa posebnim zakonom' is such a clause (the first control).
-/

namespace BihLaw.Findings.Bih4331

open BihLaw

/-- A father, or adoptive father, and the leave after a birth; he resides in the canton. -/
structure Father where
  isWorker : Bool
  /-- uses the maternity leave -/
  onLeave : Bool
  /-- days since the birth -/
  daysSinceBirth : Nat
  parentsAgreed : Bool
  motherDead : Bool
  motherLeft : Bool
  /-- the mother cannot use the leave -/
  motherPrevented : Bool
  /-- the reason that prevents her is justified -/
  reasonJustified : Bool

/-- Who pays compensation for the time of the leave. -/
structure Payment where
  byCanton : Bool
  byOther : Bool

def labourLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- The three cases of ZR čl. 62 st. 5 and ZDK čl. 101. -/
def ThreeCases (f : Father) : Prop := f.motherDead = true ∨ f.motherLeft = true ∨ (f.motherPrevented = true ∧ f.reasonJustified = true)

/-- ZR čl. 62 st. 4, 5: when the father may use the leave. -/
def LeaveRight (f : Father) : Prop := (42 < f.daysSinceBirth ∧ f.parentsAgreed = true) ∨ ThreeCases f

/-- ZR čl. 68 st. 1 with čl. 62 st. 4, 5: a worker who uses the leave has the compensation, here from the canton. -/
def compensation : Norm Father Payment :=
  { source := labourLaw "čl. 62 st. 4, čl. 68 st. 1", scope := fun f => f.isWorker = true ∧ LeaveRight f ∧ f.onLeave = true
    deontic := .permission fun _ p => p.byCanton = true }

/-- ZDK čl. 101: the canton's compensation goes to a father on the leave only in the cases `cases`. -/
def limitWith (cases : Father → Prop) : Norm Father Payment :=
  { source := cantonal "čl. 101", scope := fun f => f.isWorker = true ∧ f.onLeave = true
    deontic := .duty fun f p => p.byCanton = true → cases f }

def limit : Norm Father Payment := limitWith ThreeCases

/-- An employed father from Zenica who took the leave by agreement; the mother is well and went back to work. The child is two months old. -/
def father : Father :=
  { isWorker := true, onLeave := true, daysSinceBirth := 60, parentsAgreed := true, motherDead := false, motherLeft := false, motherPrevented := false
    reasonJustified := false }

/-- The labour law gives him the leave by agreement and compensation for it; the cantonal law gives the compensation to a father only in three other cases. -/
theorem conflict : GenuineConflict compensation limit :=
  ⟨father,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨by decide, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨true, false⟩, rfl, fun h => by
        rcases h rfl with h | h | h
        · exact Bool.noConfusion h
        · exact Bool.noConfusion h
        · exact Bool.noConfusion h.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If 'u skladu sa posebnim zakonom' let the special law choose who has the compensation, its limit would be an exception of the right. -/
theorem no_collision_if_law_may_limit (f : Father) :
    ¬ Collide { compensation with exceptions := [{ source := labourLaw "čl. 68 st. 1", holds := fun f => ¬ ThreeCases f }] } limit f :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Classical.not_not.1 (ha.2 _ (List.mem_singleton.2 rfl))

/-- If another payer (the employer) could owe the compensation, both laws could be kept. -/
theorem no_collision_if_other_payer (f : Father) :
    ¬ Collide { compensation with deontic := .duty fun _ p => p.byCanton = true ∨ p.byOther = true } limit f :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h' => Bool.noConfusion h'⟩

/-- If the parents' agreement counted as a justified reason that prevents the mother, the cantonal law would cover every father the labour law covers. -/
theorem no_collision_if_agreement_prevents (f : Father) :
    ¬ Collide compensation (limitWith fun f => ThreeCases f ∨ f.parentsAgreed = true) f :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2.1.elim (fun h => Or.inr h.2) Or.inl

/-- In the three cases nothing collides. -/
theorem no_collision_in_three_cases (f : Father) (h : ThreeCases f) : ¬ Collide compensation limit f :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4331
