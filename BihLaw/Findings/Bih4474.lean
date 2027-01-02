import BihLaw.Defeasible

/-!
# BIH-4474: leave of an employed mother after a stillbirth or the death of the child, Zapadnohercegovački kanton

* ZR: FBiH Zakon o radu (26/16 to 39/24), čl. 66: 'Ako žena rodi mrtvo dijete ili ako dijete umre prije isteka porođajnog odsustva, ima pravo da produži porođajno odsustvo
  za onoliko vremena koliko je, prema nalazu ovlaštenog ljekara, potrebno …, a najmanje 45 dana od porođaja odnosno od smrti djeteta, za koje vrijeme joj pripadaju sva prava
  po osnovu porođajnog odsustva.' Čl. 68 st. 1: 'Za vrijeme korištenja porođajnog odsustva, radnik ima pravo na naknadu plaće, u skladu sa posebnim zakonom.'
* ZZ: Županija Zapadnohercegovačka, Zakon o zaštiti obitelji s djecom (22/22, 14/23, 2/25), čl. 24: the same case, 'ima pravo produžiti porodiljni dopust za onoliko vremena
  koliko je, prema nalazu ovlaštenog liječnika, potrebno …, a najviše 45 dana od poroda odnosno od smrti djeteta, za koje vrijeme ostvaruje naknadu sukladno članku 21.'
  The instruction (24/22, čl. 11, 13 st. 5, 14 st. 2) repeats 'najviše 45 dana'.

**Is a cantonal law a 'drugi zakon' of ZR čl. 1** ('ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno')? Read: no. ZR names 'propis kantona' where it gives way to
a canton, in the same chapter too (čl. 63 st. 1: 'ako propisom kantona nije predviđeno duže trajanje ovog prava'), and čl. 66 names none; čl. 181 orders the cantons to align their
regulations with ZR. So decided for a cantonal general labour law in BIH-1320; ZZ is a special law, for which the question is open. Other reading: `settled_if_cantonal_law_counts`.

**Leave and compensation.** ZZ čl. 24 has the title 'Naknada plaće u slučaju smrti djeteta', but its words limit the leave itself ('produžiti porodiljni dopust … a najviše 45 dana').
Read as a limit on the compensation only, it still collides with 'sva prava' (`conflict_if_compensation_only`), unless 'u skladu sa posebnim zakonom' also lets that law say for how
long the leave is paid (`no_collision_if_special_law_limits_pay`).

**Priority.** Two legal orders; no clause but the one of ZR čl. 1.
-/

namespace BihLaw.Findings.Bih4474

open BihLaw

/-- A woman employed in the canton under a contract of employment, who lost the child and asks for all the leave she is entitled to. -/
structure Loss where
  /-- The child was stillborn. -/
  stillborn : Bool
  /-- The child died before the maternity leave ran out. -/
  diedDuringLeave : Bool
  /-- Days from the birth, or from the child's death, that she needs to recover by the finding of the authorised doctor. -/
  neededDays : Nat
  /-- She has the nine months of service that ZZ čl. 21 st. 2 asks for the compensation. -/
  nineMonthsService : Bool
  /-- She is a director (ZR čl. 27 st. 4). -/
  director : Bool
  /-- Another law of the Federation, or a treaty, regulates the leave otherwise (ZR čl. 1). -/
  otherFederalLaw : Bool

/-- What she is granted, in days from the birth or the child's death. -/
structure Grant where
  leaveDays : Nat
  paidDays : Nat

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := article }

/-- 'Ako žena rodi mrtvo dijete ili ako dijete umre prije isteka porođajnog odsustva'; the same words in both laws. -/
def lost (s : Loss) : Prop := s.stillborn = true ∨ s.diedDuringLeave = true

/-- ZR čl. 66 (quoted above). Compliant: leave for as long as the doctor finds necessary and for 45 days at least, all of it with the rights of maternity leave, compensation among them
(čl. 68 st. 1). Exceptions: čl. 1, and čl. 27 st. 4 ('Na direktora se ne primjenjuju odredbe Glave IV-VII i XI ovog zakona'; čl. 66 is in Glava VI). -/
def atLeast45 : Norm Loss Grant :=
  { source := federal "čl. 66"
    scope := lost
    exceptions :=
      [ { source := federal "čl. 1", holds := fun s => s.otherFederalLaw = true },
        { source := federal "čl. 27 st. 4", holds := fun s => s.director = true } ]
    deontic := .duty fun s g => (s.neededDays ≤ g.leaveDays ∧ 45 ≤ g.leaveDays) ∧ (s.neededDays ≤ g.paidDays ∧ 45 ≤ g.paidDays) }

/-- ZZ čl. 24 (quoted above). Condition besides the loss: the service of čl. 21, to which it refers for the compensation. Compliant: no more leave, and no more paid days, than the doctor
finds necessary, and never more than 45. -/
def atMost45 : Norm Loss Grant :=
  { source := cantonal "čl. 24"
    enacted := 20220810
    scope := fun s => lost s ∧ s.nineMonthsService = true
    deontic := .duty fun s g => (g.leaveDays ≤ s.neededDays ∧ g.leaveDays ≤ 45) ∧ (g.paidDays ≤ s.neededDays ∧ g.paidDays ≤ 45) }

theorem federal_applies {s : Loss} (hl : lost s) (ho : s.otherFederalLaw = false) (hd : s.director = false) : atLeast45.applies s := by
  refine ⟨hl, ?_⟩
  intro e h
  simp only [atLeast45, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h <;> subst h <;> simp_all

/-- A saleswoman in Široki Brijeg with two years of service, whose child is stillborn. The doctor finds that she needs 70 days to recover. -/
def witness : Loss :=
  { stillborn := true, diedDuringLeave := false, neededDays := 70, nineMonthsService := true, director := false, otherFederalLaw := false }

theorem unsettled : ¬ Settled atLeast45 atMost45 ∧ ¬ Settled atMost45 atLeast45 :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The labour law gives her 70 days of paid leave, as the doctor finds; the cantonal law ends the leave and the compensation on day 45. -/
theorem conflict : GenuineConflict atLeast45 atMost45 := by
  refine ⟨witness, ⟨federal_applies (Or.inl rfl) rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, ?_⟩, unsettled⟩
  intro g ⟨⟨⟨h, _⟩, _⟩, ⟨⟨_, h'⟩, _⟩⟩
  have h : 70 ≤ g.leaveDays := h
  omega

/-- Every finding but one of exactly 45 days collides: a shorter one too, since the labour law then still gives 45 days and the canton only what the doctor finds. -/
theorem collide_unless_45 (s : Loss) (hl : lost s) (hn : s.nineMonthsService = true) (ho : s.otherFederalLaw = false) (hd : s.director = false)
    (h45 : s.neededDays ≠ 45) : Collide atLeast45 atMost45 s := by
  refine ⟨federal_applies hl ho hd, Norm.applies_of_no_exceptions rfl ⟨hl, hn⟩, ?_⟩
  intro g ⟨⟨⟨h1, h2⟩, _⟩, ⟨⟨h3, h4⟩, _⟩⟩
  omega

/-! ## Other readings and controls -/

/-- A finding of exactly 45 days keeps both laws. -/
theorem no_collision_at_45 (s : Loss) (h : s.neededDays = 45) : ¬ Collide atLeast45 atMost45 s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨45, 45⟩ ⟨⟨⟨Nat.le_of_eq h, Nat.le_refl _⟩, ⟨Nat.le_of_eq h, Nat.le_refl _⟩⟩,
    ⟨⟨Nat.le_of_eq h.symm, Nat.le_refl _⟩, ⟨Nat.le_of_eq h.symm, Nat.le_refl _⟩⟩⟩

/-- ZZ čl. 24 read, after its title, as a limit on the compensation only. -/
def compensationAtMost45 : Norm Loss Grant :=
  { atMost45 with deontic := .duty fun s g => g.paidDays ≤ s.neededDays ∧ g.paidDays ≤ 45 }

/-- The conflict stands on that reading: ZR gives 'sva prava' for the whole of the leave. -/
theorem conflict_if_compensation_only : GenuineConflict atLeast45 compensationAtMost45 := by
  refine ⟨witness, ⟨federal_applies (Or.inl rfl) rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro g ⟨⟨_, ⟨h, _⟩⟩, ⟨_, h'⟩⟩
  have h : 70 ≤ g.paidDays := h
  omega

/-- ZR čl. 66 with čl. 68 st. 1 read so that the special law also says for how long the leave is paid. -/
def leaveAtLeast45 : Norm Loss Grant :=
  { atLeast45 with deontic := .duty fun s g => s.neededDays ≤ g.leaveDays ∧ 45 ≤ g.leaveDays }

/-- With both of these readings nothing collides: 70 days of leave, 45 of them paid. -/
theorem no_collision_if_special_law_limits_pay (s : Loss) : ¬ Collide leaveAtLeast45 compensationAtMost45 s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨max s.neededDays 45, min s.neededDays 45⟩
    ⟨⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩, ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩⟩

/-- If a cantonal special law were a 'drugi zakon' of ZR čl. 1, ZR would give way and the pair would be settled. -/
theorem settled_if_cantonal_law_counts :
    Settled atMost45 { atLeast45 with yields := fun src => src.jurisdiction = .canton "Zapadnohercegovački" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih4474
