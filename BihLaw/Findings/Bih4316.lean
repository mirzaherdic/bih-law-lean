import BihLaw.Defeasible

/-!
# BIH-4316: maternity leave of an employed mother in Posavina Canton after the death of the child

* ZR: FBiH Zakon o radu (26/16 … 39/24) čl. 66: 'Ako žena rodi mrtvo dijete ili ako dijete umre prije isteka porođajnog odsustva, ima pravo da produži
  porođajno odsustvo za onoliko vremena koliko je, prema nalazu ovlaštenog ljekara, potrebno da se oporavi …, a najmanje 45 dana od porođaja odnosno od smrti
  djeteta, za koje vrijeme joj pripadaju sva prava po osnovu porođajnog odsustva.'
* KP: Županija Posavska, Zakon o zaštiti obitelji s djecom (9/26) čl. 24. St. 1: an employed mother of a stillborn child or 'kojoj dijete umre prije isteka
  porodiljnog dopusta, ima pravo na porodiljni dopust za period koji je, prema nalazu ovlaštenog liječnika, potreban za oporavak'. St. 2: 'Pravo iz stavka (1)
  ovoga članka ne može trajati kraće od 45 dana od dana poroda, odnosno od dana smrti djeteta, niti dulje od jedne godine od dana poroda.'

**KP čl. 20 st. 3** ('Početak primjene, načini ostvarenja i trajanje porodiljnog dopusta, određuje se u skladu s propisima o radu') sends the length of the leave to
the labour law. It is not read as an exception of the cap: čl. 24 st. 2 is the article on this very case and sets the length itself, and the labour law has no
longest time, so the reference would leave the cap without any case. Other reading: `no_collision_if_labour_law_governs`.

**ZR čl. 1** ('ako drugim zakonom … nije drugačije određeno'). A cantonal law is not read as such a law, as in BIH-1320 (certified) and BIH-2495 (left a candidate on
this question, for a special cantonal law): ZR names 'propis kantona' where it gives way to a canton (čl. 63 st. 1 among them), čl. 66 does not; čl. 68 st. 1 leaves to
a special law the pay, not the leave; and KP čl. 20 st. 3 shows that the cantonal law did not mean to set the leave otherwise. If it were one, the pair would be settled:
`settled_if_cantonal_law_counts`.

**The cap is on the leave.** 'Pravo iz stavka (1)' is the right to the leave; pay follows it (st. 3). The heading 'Naknada plaće u slučaju smrti djeteta' points to the pay.
Read so, the leave could go on without cantonal pay: `no_collision_if_cap_on_pay`.
-/

namespace BihLaw.Findings.Bih4316

open BihLaw

/-- A woman in an employment relationship in the canton whose child was born alive and died. Days are counted from the birth (day 0). -/
structure Loss where
  /-- The day of the child's death. -/
  deathDay : Nat
  /-- The day on which her maternity leave would have ended had the child lived (ZR čl. 62). -/
  leaveEnd : Nat
  /-- Days from the death that she needs to recover, by the doctor's finding. -/
  recovery : Nat
  /-- The length of the year from the birth, in days. -/
  year : Nat
  /-- She asks for the extension. -/
  asks : Bool
  /-- She is a director (ZR čl. 27 st. 4: 'Na direktora se ne primjenjuju odredbe Glave IV-VII i XI', čl. 66 is in Glava VI). -/
  director : Bool
  /-- Another law of the Federation or a treaty provides otherwise (ZR čl. 1). -/
  otherFederalLaw : Bool

/-- What she gets. -/
structure Leave where
  /-- The day the leave ends. -/
  leaveUntil : Nat
  /-- The day the cantonal pay ends. -/
  payUntil : Nat

def labour (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Posavske 9/26", article := article }

/-- ZR čl. 66 (quoted above). Conditions: the child died before the leave ran out, and she uses the right. Compliant: leave for the recovery found, at least 45
days from the death. Exceptions: čl. 1, čl. 27 st. 4. -/
def extension : Norm Loss Leave :=
  { source := labour "čl. 66"
    scope := fun s => s.deathDay < s.leaveEnd ∧ s.asks = true
    exceptions :=
      [ { source := labour "čl. 1", holds := fun s => s.otherFederalLaw = true },
        { source := labour "čl. 27 st. 4", holds := fun s => s.director = true } ]
    deontic := .duty fun s l => s.deathDay + 45 ≤ l.leaveUntil ∧ s.deathDay + s.recovery ≤ l.leaveUntil }

theorem extension_applies {s : Loss} (hd : s.deathDay < s.leaveEnd) (ha : s.asks = true) (ho : s.otherFederalLaw = false)
    (hr : s.director = false) : extension.applies s := by
  refine ⟨⟨hd, ha⟩, ?_⟩
  intro e h
  simp only [extension, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h <;> subst h <;> simp_all

/-- KP čl. 24 st. 2, second half (quoted above), with the condition of st. 1. Compliant: the leave ends a year after the birth at the latest. -/
def cap : Norm Loss Leave :=
  { source := cantonal "čl. 24 st. 2"
    enacted := 20260723
    scope := fun s => s.deathDay < s.leaveEnd
    deontic := .duty fun s l => l.leaveUntil ≤ s.year }

/-- KP čl. 24 st. 2, first half: at least 45 days from the death. -/
def floor : Norm Loss Leave :=
  { cap with deontic := .duty fun s l => s.deathDay + 45 ≤ l.leaveUntil }

/-- A shop worker began her leave on the day of birth; the child dies on day 340, and the doctor finds 30 days enough. -/
def witness : Loss :=
  { deathDay := 340, leaveEnd := 365, recovery := 30, year := 365, asks := true, director := false, otherFederalLaw := false }

theorem unsettled : ¬ Settled extension cap ∧ ¬ Settled cap extension :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The labour law gives her leave at least to day 385; the cantonal law ends it on day 365. -/
theorem conflict : GenuineConflict extension cap := by
  refine ⟨witness, ⟨extension_applies (show 340 < 365 by decide) rfl rfl rfl, Norm.applies_of_no_exceptions rfl (show 340 < 365 by decide), ?_⟩, unsettled⟩
  intro l ⟨⟨h1, _⟩, h2⟩
  have h1 : 340 + 45 ≤ l.leaveUntil := h1
  have h2 : l.leaveUntil ≤ 365 := h2
  omega

/-- The same where the leave began 28 days before the birth (ZR čl. 62 st. 2) and so ends on day 337: a death on day 330 gives leave to day 375. -/
theorem conflict_early_start :
    GenuineConflictAt extension cap { witness with deathDay := 330, leaveEnd := 337 } := by
  refine ⟨⟨extension_applies (show 330 < 337 by decide) rfl rfl rfl, Norm.applies_of_no_exceptions rfl (show 330 < 337 by decide), ?_⟩, unsettled⟩
  intro l ⟨⟨h1, _⟩, h2⟩
  have h1 : 330 + 45 ≤ l.leaveUntil := h1
  have h2 : l.leaveUntil ≤ 365 := h2
  omega

/-- The cap also breaks the floor of its own paragraph. -/
theorem conflict_within_paragraph : GenuineConflict floor cap := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 340 < 365 by decide), Norm.applies_of_no_exceptions rfl (show 340 < 365 by decide), ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro l ⟨h1, h2⟩
  have h1 : 340 + 45 ≤ l.leaveUntil := h1
  have h2 : l.leaveUntil ≤ 365 := h2
  omega

/-! ## Other readings and controls -/

/-- KP čl. 24 st. 2 with the cap giving way to the 45 days. -/
def capAfterFloor : Norm Loss Leave :=
  { cap with deontic := .duty fun s l => l.leaveUntil ≤ s.year ∨ l.leaveUntil ≤ s.deathDay + 45 }

/-- On that reading a longer recovery still collides: death on day 300 and 90 days found by the doctor, so leave to day 390. -/
theorem conflict_if_floor_prevails :
    GenuineConflictAt extension capAfterFloor { witness with deathDay := 300, recovery := 90 } := by
  refine ⟨⟨extension_applies (show 300 < 365 by decide) rfl rfl rfl, Norm.applies_of_no_exceptions rfl (show 300 < 365 by decide), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro l ⟨⟨_, h1⟩, h2⟩
  have h1 : 300 + 90 ≤ l.leaveUntil := h1
  have h2 : l.leaveUntil ≤ 365 ∨ l.leaveUntil ≤ 300 + 45 := h2
  omega

/-- Where both periods end within the year, nothing collides. -/
theorem no_collision_within_year (s : Loss) (h1 : s.deathDay + 45 ≤ s.year) (h2 : s.deathDay + s.recovery ≤ s.year) :
    ¬ Collide extension cap s :=
  fun ⟨_, _, hc⟩ => hc { leaveUntil := s.year, payUntil := s.year } ⟨⟨h1, h2⟩, Nat.le_refl _⟩

/-- KP čl. 20 st. 3 read as leaving the length of the leave to the labour law in this case too. -/
def capUnderReference : Norm Loss Leave :=
  { cap with exceptions := [{ source := cantonal "čl. 20 st. 3", holds := fun _ => True }] }

theorem no_collision_if_labour_law_governs (s : Loss) : ¬ Collide extension capUnderReference s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (List.mem_singleton.mpr rfl) trivial

/-- The cap read as one on the pay only; ZR čl. 68 st. 1 leaves the pay to a special law. -/
def capOnPay : Norm Loss Leave :=
  { cap with deontic := .duty fun s l => l.payUntil ≤ s.year }

theorem no_collision_if_cap_on_pay (s : Loss) : ¬ Collide extension capOnPay s :=
  fun ⟨_, _, hc⟩ => hc { leaveUntil := s.deathDay + 45 + s.recovery, payUntil := 0 }
    ⟨⟨by show s.deathDay + 45 ≤ s.deathDay + 45 + s.recovery; omega, by show s.deathDay + s.recovery ≤ s.deathDay + 45 + s.recovery; omega⟩,
      Nat.zero_le _⟩

/-- If a cantonal law were a 'drugi zakon' in ZR čl. 1, ZR would give way and the pair would be settled. -/
theorem settled_if_cantonal_law_counts :
    Settled cap { extension with yields := fun src => src.jurisdiction = .canton "Posavski" } := by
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

end BihLaw.Findings.Bih4316
