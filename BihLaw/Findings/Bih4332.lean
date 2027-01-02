import BihLaw.Defeasible

/-!
# BIH-4332: pay compensation of an employed mother who moved to Zeničko-dobojski kanton less than six months ago

* FBiH, Zakon o radu (ZR; 26/16 to 39/24), čl. 62 st. 1: 'žena ima pravo na porođajno odsustvo u trajanju od jedne godine neprekidno'. Čl. 68 st. 1: 'Za vrijeme korištenja porođajnog
  odsustva, radnik ima pravo na naknadu plaće, u skladu sa posebnim zakonom.'
* Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti … (ZDK; 4/25), čl. 99 st. 2: 'Naknadu plaće iz stava (1) ovog člana ostvaruje žena-majka koja ima prebivalište na području Kantona u
  periodu od 6 mjeseci prije podnošenja zahtjeva ili žena-majka čiji poslodavac ima sjedište na području Kantona pod uslovom da ovo pravo nije regulisano prema mjestu prebivališta porodilje i
  da isto pravo ne koristi po nekom drugom propisu.'

**Readings taken**, the first two as in BIH-3996.

* 'U skladu sa posebnim zakonom' leaves amount, payer and procedure to the special law, not whether a worker on the leave has the compensation (`no_collision_if_law_may_limit`).
* The compensation is the one the canton of her residence pays: ZDK čl. 99 st. 2 itself puts the canton of residence first, and its instruction has the body of the residence decide (čl. 7
  st. 3). If another canton (by the employer's seat) or the employer could owe it, both laws could be kept (`no_collision_if_other_payer`).
* Residence through the six months, not at some time in them (`no_collision_if_any_time`).
* The conditions after the second 'ili' belong to the mother whose employer is seated in the canton. They do not matter for the witness, who meets neither alternative.

No words decide the first two.

**Priority.** Two legal orders, and neither norm gives way to the other unless 'u skladu sa posebnim zakonom' is such a clause (the first control).
-/

namespace BihLaw.Findings.Bih4332

open BihLaw

/-- A mother who asks for compensation for her maternity leave. -/
structure Mother where
  employed : Bool
  onLeave : Bool
  /-- resides in the canton on the day of the request -/
  residesInCanton : Bool
  /-- days of unbroken residence in the canton up to the request -/
  daysInCanton : Nat
  employerInCanton : Bool
  /-- her place of residence has rules on this right -/
  regulatedAtResidence : Bool
  /-- uses the same right under another regulation -/
  hasItElsewhere : Bool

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

/-- Six months, counted here as 180 days; the witness is far from the line. -/
def sixMonths : Nat := 180

/-- ZR čl. 68 st. 1 with čl. 62 st. 1: a worker on the leave has the compensation, here from the canton where she resides, unless she already has it elsewhere. -/
def compensation : Norm Mother Payment :=
  { source := labourLaw "čl. 68 st. 1", scope := fun m => m.employed = true ∧ m.onLeave = true ∧ m.residesInCanton = true ∧ m.hasItElsewhere = false
    deontic := .permission fun _ p => p.byCanton = true }

/-- The second alternative of ZDK čl. 99 st. 2. -/
def ByEmployer (m : Mother) : Prop := m.employerInCanton = true ∧ m.regulatedAtResidence = false ∧ m.hasItElsewhere = false

/-- ZDK čl. 99 st. 1, 2: the canton's compensation goes to an employed mother on leave only if she is resident in the sense `resident` or has it through her employer. -/
def limitWith (resident : Mother → Prop) : Norm Mother Payment :=
  { source := cantonal "čl. 99 st. 2", scope := fun m => m.employed = true ∧ m.onLeave = true
    deontic := .duty fun m p => p.byCanton = true → resident m ∨ ByEmployer m }

/-- ZDK čl. 99 st. 2, first alternative as read here. -/
def SixMonthsResident (m : Mother) : Prop := m.residesInCanton = true ∧ sixMonths ≤ m.daysInCanton

def limit : Norm Mother Payment := limitWith SixMonthsResident

/-- She moved from Tuzla to Zenica three months before the birth, works for a company in Tuzla and asks for the compensation ten days after the birth. No one else pays her. -/
def newcomer : Mother :=
  { employed := true, onLeave := true, residesInCanton := true, daysInCanton := 100, employerInCanton := false, regulatedAtResidence := true, hasItElsewhere := false }

/-- The labour law gives her compensation while she is on the leave; the cantonal law gives it neither by residence (100 days) nor by the employer's seat. -/
theorem conflict : GenuineConflict compensation limit :=
  ⟨newcomer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨true, false⟩, rfl, fun h => (h rfl).elim (fun h' => absurd h'.2 (by decide)) fun h' => Bool.noConfusion h'.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If 'u skladu sa posebnim zakonom' let the special law choose who has the compensation, its limit would be an exception of the right. -/
theorem no_collision_if_law_may_limit (m : Mother) :
    ¬ Collide { compensation with exceptions := [{ source := labourLaw "čl. 68 st. 1", holds := fun m => ¬ (SixMonthsResident m ∨ ByEmployer m) }] } limit m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Classical.not_not.1 (ha.2 _ (List.mem_singleton.2 rfl))

/-- If another payer (the canton of the employer's seat, or the employer) could owe the compensation, both laws could be kept. -/
theorem no_collision_if_other_payer (m : Mother) :
    ¬ Collide { compensation with deontic := .duty fun _ p => p.byCanton = true ∨ p.byOther = true } limit m :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h' => Bool.noConfusion h'⟩

/-- If residence at some time within the six months were enough, every mother who resides in the canton on the day of the request would meet it. -/
theorem no_collision_if_any_time (m : Mother) :
    ¬ Collide compensation (limitWith fun m => m.residesInCanton = true ∨ 0 < m.daysInCanton) m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl (Or.inl ha.1.2.2.1)

/-- After six months of residence nothing collides. -/
theorem no_collision_after_six_months (m : Mother) (h : sixMonths ≤ m.daysInCanton) : ¬ Collide compensation limit m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl ⟨ha.1.2.2.1, h⟩

end BihLaw.Findings.Bih4332
