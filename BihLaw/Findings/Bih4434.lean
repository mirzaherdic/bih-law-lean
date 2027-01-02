import BihLaw.Defects

/-!
# BIH-4434: doctor's certificates for every month of the maternity leave, and a claim due within 90 days of the birth, Kanton 10 (rejected)

Kanton 10, Odluka o pravu na naknadu umjesto plaće ženi-majci … (Narodne novine Hercegbosanske županije 1/13, 6/15, 10/26):

* točka VI st. 3: 'Uz zahtjev se prilaže slijedeća dokumentacija: … e. Liječničke doznake pojedinačno za svaki mjesec počevši od prvog dana korištenja porodiljnog dopusta, pa sve dok porodiljni
  dopust traje'; st. 5: 'stranka je dužna podnijeti zahtjev u roku 90 dana od dana rođenja djeteta';
* točka VII st. 1: the institute asks the Ministry for the money 'do 5-og u tekućem mjesecu za protekli mjesec'; točka IV st. 2: the compensation is paid 'razmjerno vremenu korištenja porodiljnog
  dopusta'.

**Reading taken.** Item e describes a series of certificates, one for each month, that goes on as long as the leave does. Those of the months begun are enclosed with the claim; the others follow
month by month, as the compensation is paid for the month past. Then the duty can be met in every case (`not_defect`). This is an inference: st. 3 says 'uz zahtjev se prilaže', and no clause
speaks of a later delivery. Grounds: 'pojedinačno za svaki mjesec … pa sve dok porodiljni dopust traje' has no use for a single bundle; the payment runs by months past; the mother may end the
leave after 42 days from the birth (Zakon o radu čl. 62 st. 3), so on the day of the claim nobody knows its last month; and read to the letter, the item would keep every mother who uses the
ordinary leave of a year from claiming in time.

**The letter as a control.** With all certificates enclosed at once the duty is impossible for a long leave, but only if no certificate is issued before its month begins
(`impossible_if_all_at_once`). No provision read in the corpus says so; if a doctor may certify the coming months, the letter can be kept too (`met_if_issued_ahead`).
-/

namespace BihLaw.Findings.Bih4434

open BihLaw

/-- A mother who claims the compensation. Days are counted from the first day of the leave, months as 30 days. -/
structure Claimant where
  /-- the day of the birth -/
  birth : Nat
  /-- months of leave she will have used in the end -/
  months : Nat

/-- The first day of month `m` of the leave, the first month being 0. -/
def monthBegins (m : Nat) : Nat := 30 * m

/-- The claim and the certificates: those enclosed with it, and those delivered after it. -/
structure Claim where
  day : Nat
  enclosed : Nat → Bool
  later : Nat → Bool

def source : Source :=
  { jurisdiction := .canton "10", rank := .bylaw
    act := "Odluka o pravu na naknadu umjesto plaće ženi-majci, za vrijeme odsutnosti s posla radi trudnoće, porođaja i njege djeteta"
    gazette := "Narodne novine Hercegbosanske županije 1/13, 6/15, 10/26", article := "čl. VI st. 3 tač. e, st. 5" }

/-- In time (st. 5), and with no certificate for a month that has not begun. -/
def Possible (s : Claimant) (c : Claim) : Prop :=
  c.day ≤ s.birth + 90 ∧ ∀ m, c.enclosed m = true → monthBegins m ≤ c.day

/-- Točka VI st. 3 item e with st. 5, as read: certificates of the months begun with the claim, the others later. -/
def certificates : Norm Claimant Claim :=
  { source := source
    scope := fun s => 0 < s.months
    deontic := .duty fun s c => Possible s c ∧ ∀ m, m < s.months → (monthBegins m ≤ c.day → c.enclosed m = true) ∧ (c.day < monthBegins m → c.later m = true) }

/-- Every mother can meet the duty: she claims on the day of the birth, with the certificates of the months begun. -/
theorem not_defect : ¬ ImpossibleDuty certificates :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨{ day := s.birth, enclosed := fun m => decide (monthBegins m ≤ s.birth), later := fun _ => true },
      ⟨Nat.le_add_right _ _, fun _ h => of_decide_eq_true h⟩, fun _ _ => ⟨fun h => decide_eq_true h, fun _ => rfl⟩⟩

/-! ## The letter of the item, not taken -/

/-- All certificates enclosed with the claim; none is issued before its month begins. -/
def allAtOnce : Norm Claimant Claim :=
  { certificates with deontic := .duty fun s c => Possible s c ∧ ∀ m, m < s.months → c.enclosed m = true }

/-- A leave of twelve months begun 28 days before the birth: on the 90th day after it the certificates of the later months do not exist. -/
theorem impossible_if_all_at_once : ImpossibleDuty allAtOnce := by
  refine ⟨{ birth := 28, months := 12 }, Norm.applies_of_no_exceptions rfl (by decide : 0 < 12), ?_⟩
  rintro c ⟨⟨h1, h2⟩, h3⟩
  have h4 := h2 11 (h3 11 (by decide : 11 < 12))
  have h1 : c.day ≤ 28 + 90 := h1
  have h4 : 30 * 11 ≤ c.day := h4
  omega

/-- The same letter, if a doctor may certify months to come. -/
def allAtOnceAhead : Norm Claimant Claim :=
  { certificates with deontic := .duty fun s c => c.day ≤ s.birth + 90 ∧ ∀ m, m < s.months → c.enclosed m = true }

theorem met_if_issued_ahead : ¬ ImpossibleDuty allAtOnceAhead :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨{ day := s.birth, enclosed := fun _ => true, later := fun _ => false }, Nat.le_add_right _ _, fun _ _ => rfl⟩

end BihLaw.Findings.Bih4434
