import BihLaw.Defeasible

/-!
# BIH-4377: pay compensation of a mother of twins who works half time in the children's second year, Srednjobosanski kanton

* FBiH, Zakon o radu (ZR; 26/16 to 39/24), čl. 63 st. 1: 'Nakon isteka porođajnog odsustva, žena sa djetetom najmanje do jedne godine života ima pravo da radi polovinu punog radnog vremena, a za
  blizance, treće i svako slijedeće dijete ima pravo da radi polovinu punog radnog vremena do navršene dvije godine života djeteta, ako propisom kantona nije predviđeno duže trajanje ovog prava.'
  Čl. 64: until three, 'ako je djetetu, prema nalazu nadležne zdravstvene ustanove, potrebna pojačana briga i njega'. Čl. 68 st. 3: 'Za vrijeme rada sa polovinom punog radnog vremena iz čl. 63. i
  64. ovog zakona, radnik ima za polovinu punog radnog vremena za koje ne radi, pravo na naknadu plaće, u skladu sa posebnim zakonom.'
* Srednjobosanski kanton, Zakon o socijalnoj zaštiti … (SBK; 10/05 to 4/26), čl. 150 st. 1: compensation 'u vremenu regulisanom propisima o radu i radnim odnosima, a najdulje 12 mjeseci od dana
  odsustvovanja s posla zbog trudnoće, rođenja i njege djeteta'. St. 5: 'Porodilja koja radi skraćeno radno vrijeme u vrijeme porodiljskoga bolovanja zadržava pravo na novčanu naknadu … u
  trajanju od jedne godine u iznosu od 50% …'.

**Readings taken**, the first two as in BIH-3996.

* 'U skladu sa posebnim zakonom' (ZR čl. 68 st. 3) leaves amount, payer and procedure to the special law, not for how long: ZR ties the right to 'vrijeme rada' (`no_collision_if_law_may_limit`).
* The compensation is the one the canton pays (`no_collision_if_other_payer`). For the canton's own civil servants and employees the employer does pay: their pay law (čl. 30 st. 3) gives full pay for this very half time. The
  witness works for a private company, for which no other law names a payer.
* The twelve months of st. 1 end every compensation of the article, that of st. 5 too: st. 5 'zadržava' the right of st. 1. If čl. 150 only dealt with the time of the leave, the canton would have no rule for the second year, a
  right not carried out (`no_collision_if_leave_only`).
* The year of st. 5 is the year of the leave ('u vrijeme porodiljskoga bolovanja'), not a new one from the start of half-time work. If it were a new one, the conflict would shrink to the last days: with a leave that began
  28 days before the birth it ends 28 days before the children are two (`conflict_if_new_year`); with a leave from the birth on nothing is left (`no_collision_if_new_year_from_birth`).
* ZR čl. 1 ('ako drugim zakonom … nije drugačije određeno') does not take in this law: čl. 68 has a reference of its own, and čl. 63 lets a 'propis kantona' set a longer time only. If it does, the pair is settled
  (`settled_if_other_law`).

No words decide the first, third and fifth.

**Priority.** Two legal orders, and neither norm gives way to the other on the readings taken.

**Text.** St. 1 is read in a later amending law. St. 5 no later law replaced, and 2/06, not found, may have changed it; the conflict needs st. 1 only.

**Modelling choices.** Time in days, a year as 365; the witnesses are away from the line.
-/

namespace BihLaw.Findings.Bih4377

open BihLaw

/-- An employed mother in the canton on one day after the birth, counted from the start of her absence. -/
structure Mother where
  employed : Bool
  /-- 'blizance, treće i svako slijedeće dijete' -/
  twinsOrThird : Bool
  /-- 'potrebna pojačana briga i njega' (ZR čl. 64) -/
  needsMoreCare : Bool
  /-- days of leave before the birth, at most 28 (ZR čl. 62 st. 2) -/
  daysBeforeBirth : Nat
  /-- days of leave used in all; half-time work starts then -/
  leaveDays : Nat
  /-- the day in question, counted from the start of the absence -/
  day : Nat
  worksHalfTime : Bool

/-- Who pays compensation, on that day, for the half not worked. -/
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

/-- The child's age in days. -/
def Mother.childAge (m : Mother) : Nat := m.day - m.daysBeforeBirth

/-- ZR čl. 63 st. 1 and čl. 64: the right to half-time work on that day, once the leave is over. -/
def HalfTimeRight (m : Mother) : Prop :=
  m.leaveDays < m.day ∧ (m.childAge < 365 ∨ (m.twinsOrThird = true ∧ m.childAge < 730) ∨ (m.needsMoreCare = true ∧ m.childAge < 1095))

/-- ZR čl. 68 st. 3: a worker who works half time under čl. 63 or 64 has compensation for the other half, here from the canton. -/
def compensation : Norm Mother Payment :=
  { source := labourLaw "čl. 63 st. 1, čl. 68 st. 3", scope := fun m => m.employed = true ∧ HalfTimeRight m ∧ m.worksHalfTime = true
    deontic := .permission fun _ c => c.byCanton = true }

/-- SBK čl. 150 st. 1 and 5: the canton pays no employed mother compensation after the day `last`. -/
def limitWith (last : Mother → Nat) : Norm Mother Payment :=
  { source := cantonal "čl. 150 st. 1 i 5", scope := fun m => m.employed = true
    deontic := .duty fun m c => c.byCanton = true → m.day ≤ last m }

/-- 'najdulje 12 mjeseci od dana odsustvovanja s posla' -/
def limit : Norm Mother Payment := limitWith fun _ => 365

theorem unsettled (last : Mother → Nat) : ¬ Settled compensation (limitWith last) ∧ ¬ Settled (limitWith last) compensation :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The collision on every day of half-time work after the last day the canton pays. -/
theorem collide (last : Mother → Nat) (m : Mother) (he : m.employed = true) (hr : HalfTimeRight m) (hh : m.worksHalfTime = true) (hd : last m < m.day) :
    Collide compensation (limitWith last) m :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨he, hr, hh⟩, Norm.applies_of_no_exceptions rfl he,
    ⟨true, false⟩, rfl, fun h => absurd (h rfl) (Nat.not_le.2 hd)⟩

/-- A mother of twins, employed by a private company in Travnik. She went on leave 28 days before the birth, used the whole year and works half time since. It is day 500; the twins are some 15 months old. -/
def mother : Mother :=
  { employed := true, twinsOrThird := true, needsMoreCare := false, daysBeforeBirth := 28, leaveDays := 365, day := 500, worksHalfTime := true }

/-- The labour law gives her half-time work until the twins are two and compensation for the other half as long as she works so; the cantonal law, the special law on that compensation, pays for twelve months from the
start of her absence at most. -/
theorem conflict : GenuineConflict compensation limit :=
  ⟨mother, collide _ mother rfl ⟨by decide, Or.inr (Or.inl ⟨rfl, by decide⟩)⟩ rfl (by decide), unsettled _⟩

/-- The same for one child of two and a half who needs more care (ZR čl. 64). -/
theorem conflict_more_care :
    GenuineConflictAt compensation limit { mother with twinsOrThird := false, needsMoreCare := true, day := 940 } :=
  ⟨collide _ _ rfl ⟨by decide, Or.inr (Or.inr ⟨rfl, by decide⟩)⟩ rfl (by decide), unsettled _⟩

/-! ## Other readings and controls -/

/-- St. 5 read as a new year from the start of half-time work: on day 740 the twins are not yet two and the year is over. -/
theorem conflict_if_new_year : GenuineConflictAt compensation (limitWith fun m => m.leaveDays + 365) { mother with day := 740 } :=
  ⟨collide _ _ rfl ⟨by decide, Or.inr (Or.inl ⟨rfl, by decide⟩)⟩ rfl (by decide), unsettled _⟩

/-- On that reading nothing is left for twins where the leave ran for a year from the birth. -/
theorem no_collision_if_new_year_from_birth (m : Mother) (hb : m.daysBeforeBirth = 0) (hl : m.leaveDays = 365) (hc : m.needsMoreCare = false) :
    ¬ Collide compensation (limitWith fun m => m.leaveDays + 365) m := by
  intro ⟨ha, _, _, _, hn⟩
  refine hn fun _ => ?_
  have hr := ha.1.2.1.2
  simp only [Mother.childAge, hb, hc] at hr
  show m.day ≤ m.leaveDays + 365
  rcases hr with h | h | h
  · omega
  · have := h.2
    omega
  · exact Bool.noConfusion h.1

/-- If 'u skladu sa posebnim zakonom' let the special law set how long, its limit would be an exception of the right. -/
theorem no_collision_if_law_may_limit (m : Mother) :
    ¬ Collide { compensation with exceptions := [{ source := labourLaw "čl. 68 st. 3", holds := fun m => 365 < m.day }] } limit m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Nat.not_lt.1 (ha.2 _ (List.mem_singleton.2 rfl))

/-- If another payer (the employer) could owe the compensation, both laws could be kept. -/
theorem no_collision_if_other_payer (m : Mother) :
    ¬ Collide { compensation with deontic := .duty fun _ c => c.byCanton = true ∨ c.byOther = true } limit m :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h' => Bool.noConfusion h'⟩

/-- If čl. 150 dealt with the year of the leave alone, it would have no rule for the time after it, and nothing would collide. -/
theorem no_collision_if_leave_only (m : Mother) :
    ¬ Collide compensation { limit with scope := fun m => m.employed = true ∧ m.day ≤ 365 } m :=
  fun ⟨_, hb, _, _, hn⟩ => hn fun _ => hb.1.2

/-- If the cantonal law were a 'drugi zakon' of ZR čl. 1 that settles the matter otherwise, it would prevail. -/
theorem settled_if_other_law :
    Settled limit { compensation with yields := fun src => src.jurisdiction = .canton "Srednjobosanski" } := by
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

/-- In the first twelve months nothing collides. -/
theorem no_collision_first_year (m : Mother) (h : m.day ≤ 365) : ¬ Collide compensation limit m :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4377
