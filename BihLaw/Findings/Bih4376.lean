import BihLaw.Defeasible

/-!
# BIH-4376: pay compensation of a father on leave to care for a newborn, Srednjobosanski kanton

* FBiH, Zakon o radu (ZR; 26/16 to 39/24), čl. 62 st. 4: 'Nakon 42 dana poslije porođaja pravo na porođajno odsustvo može koristiti i radnik- otac djeteta, ako se roditelji tako sporazumiju.'
  St. 5: also where the mother died, left the child or 'iz drugih opravdanih razloga ne može da koristi porođajno odsustvo'. Čl. 68 st. 1: 'Za vrijeme korištenja porođajnog odsustva, radnik
  ima pravo na naknadu plaće, u skladu sa posebnim zakonom.'
* Srednjobosanski kanton, Zakon o socijalnoj zaštiti … (SBK; 10/05 to 4/26), čl. 150 st. 1: 'Naknada umjesto plaće ženi-majci u radnome odnosu za vrijeme dok odsustvuje s posla zbog trudnoće,
  porođaja i njege djeteta ostvaruje se …'. St. 3 and 4 speak of the 'žena-majka' too, st. 5 to 7 of the 'porodilja'; st. 7 has the claim made within 40 days of the birth, before a father's
  right by agreement begins. The law writes 'roditelji' where it means both (čl. 27 tač. 4) and has no clause that its nouns stand for both sexes. No other article gives a father pay compensation.

**Readings taken**, the first two as in BIH-3996 and BIH-4331.

* 'U skladu sa posebnim zakonom' (ZR čl. 68 st. 1) leaves amount, payer and procedure to the special law, not whether a worker on the leave has the compensation (`no_collision_if_law_may_limit`).
* The compensation is the one the canton pays; ZR čl. 68 st. 2 speaks only of a difference the employer may add (`no_collision_if_other_payer`).
* The silence on fathers is a refusal: the centre decides 'na osnovu zakona i drugih propisa' (Zakon o upravnom postupku čl. 4 st. 1, applied by SBK čl. 11), and the budget pays what is 'u skladu s ovim zakonom' (SBK čl. 162
  st. 1). Čl. 150 has no 'samo'. If it only gave mothers a right, the father's right would be one not carried out, and nothing would collide (`no_collision_if_silent`). BIH-4331 had no such doubt: that canton lists its fathers.
* ZR čl. 1 ('ako drugim zakonom … nije drugačije određeno') does not take in this law: for the compensation ZR čl. 68 has a reference of its own, and it gives the right itself. ZR names 'propis kantona' where it gives way to a
  canton (čl. 63 st. 1). BIH-1320 left cantonal special laws open; if one counts, the pair is settled (`settled_if_other_law`).

No words decide any of them.

**Priority.** Two legal orders, and neither norm gives way to the other on the readings taken.
-/

namespace BihLaw.Findings.Bih4376

open BihLaw

/-- A parent and the leave after a birth, in the canton. -/
structure Parent where
  isWorker : Bool
  /-- 'žena-majka'; otherwise the father -/
  isMother : Bool
  /-- uses the maternity leave -/
  onLeave : Bool
  /-- days since the birth -/
  daysSinceBirth : Nat
  parentsAgreed : Bool
  motherDead : Bool
  motherLeft : Bool
  /-- the mother cannot use the leave, for another justified reason -/
  motherPrevented : Bool

/-- Who pays compensation for the time of the leave. -/
structure Payment where
  byCanton : Bool
  byOther : Bool

def labourLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article }

/-- ZR čl. 62 st. 1, 4, 5: who may use the leave. -/
def LeaveRight (p : Parent) : Prop :=
  p.isMother = true ∨ (42 < p.daysSinceBirth ∧ p.parentsAgreed = true) ∨ p.motherDead = true ∨ p.motherLeft = true ∨ p.motherPrevented = true

/-- ZR čl. 68 st. 1 with čl. 62: a worker who uses the leave has the compensation, here from the canton. -/
def compensation : Norm Parent Payment :=
  { source := labourLaw "čl. 62 st. 4, čl. 68 st. 1", scope := fun p => p.isWorker = true ∧ LeaveRight p ∧ p.onLeave = true
    deontic := .permission fun _ c => c.byCanton = true }

/-- SBK čl. 150 st. 1: the canton's compensation for the leave goes to the 'žena-majka'. Her further conditions (insurance, twelve months, time limit) are left out: they do not concern a father. -/
def mothersOnly : Norm Parent Payment :=
  { source := cantonal "čl. 150 st. 1", scope := fun p => p.isWorker = true ∧ p.onLeave = true
    deontic := .duty fun p c => c.byCanton = true → p.isMother = true }

/-- An employed father from Travnik who took the leave by agreement; the mother went back to work. The child is two months old. -/
def father : Parent :=
  { isWorker := true, isMother := false, onLeave := true, daysSinceBirth := 60, parentsAgreed := true, motherDead := false, motherLeft := false, motherPrevented := false }

/-- The collision for every employed father on the leave, whatever gave him the right to it. -/
theorem collide (p : Parent) (hw : p.isWorker = true) (hf : p.isMother = false) (hl : p.onLeave = true) (hr : LeaveRight p) :
    Collide compensation mothersOnly p :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hw, hr, hl⟩, Norm.applies_of_no_exceptions rfl ⟨hw, hl⟩,
    ⟨true, false⟩, rfl, fun h => Bool.noConfusion (hf.symm.trans (h rfl))⟩

/-- The labour law gives him the leave by agreement and compensation for it; the cantonal law, the special law on that compensation, gives it to the mother only. -/
theorem conflict : GenuineConflict compensation mothersOnly :=
  ⟨father, collide father rfl rfl rfl (Or.inr (Or.inl ⟨by decide, rfl⟩)),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for a father whose wife died in childbirth (ZR čl. 62 st. 5), from the first day. -/
theorem conflict_widower : GenuineConflictAt compensation mothersOnly { father with daysSinceBirth := 1, parentsAgreed := false, motherDead := true } :=
  ⟨collide _ rfl rfl rfl (Or.inr (Or.inr (Or.inl rfl))),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If 'u skladu sa posebnim zakonom' let the special law choose who has the compensation, its limit would be an exception of the right. -/
theorem no_collision_if_law_may_limit (p : Parent) :
    ¬ Collide { compensation with exceptions := [{ source := labourLaw "čl. 68 st. 1", holds := fun p => ¬ p.isMother = true }] } mothersOnly p :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Classical.not_not.1 (ha.2 _ (List.mem_singleton.2 rfl))

/-- If another payer (the employer) could owe the compensation, both laws could be kept. -/
theorem no_collision_if_other_payer (p : Parent) :
    ¬ Collide { compensation with deontic := .duty fun _ c => c.byCanton = true ∨ c.byOther = true } mothersOnly p :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h' => Bool.noConfusion h'⟩

/-- If čl. 150 only gave mothers a right and said nothing of fathers, paying both would keep both laws. -/
theorem no_collision_if_silent (p : Parent) :
    ¬ Collide compensation { mothersOnly with deontic := .duty fun p c => p.isMother = true → c.byCanton = true } p :=
  fun ⟨_, _, _, hc, hn⟩ => hn fun _ => hc

/-- If the cantonal law were a 'drugi zakon' of ZR čl. 1 that settles the matter otherwise, it would prevail. -/
theorem settled_if_other_law :
    Settled mothersOnly { compensation with yields := fun src => src.jurisdiction = .canton "Srednjobosanski" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact h.elim (fun h => h) (fun h => h.1)

/-- For the mother nothing collides. -/
theorem no_collision_for_mother (p : Parent) (h : p.isMother = true) : ¬ Collide compensation mothersOnly p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4376
