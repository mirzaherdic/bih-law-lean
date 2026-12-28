import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2573: seven days of paid leave used, then a blood donation: no further day (KU čl. 22 st. 7) vs at least one for every donation (ZR čl. 53 st. 4)

Formalized in MH-2668.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 20/24; "KU"), čl. 22:
* st. 1: 'Djelatnik ima pravo na dopust uz naknadu plaće (plaćeni dopust) u jednoj kalendarskoj godini temeljem slijedećih okolnosti: a) Smrt člana uže obitelji …, do 7 radnih dana …'
* st. 4: 'U tijeku jedne kalendarske godine djelatniku će se [odobriti] plaćeni dopust u sljedećim slučajevima neovisno od stavka (1) ovog članka: … b) po svakom darivanju krvi
  2 slijedeća radna dana ili 2 dana po želji djelatnika u roku od 30 dana, uz njegov pismeni zahtjev.' (the gazette prints 'odobrili')
* st. 7: 'Ukupan zbroj dana plaćenog dopusta iz prethodnih stavaka, u jednoj kalendarskoj godini ne može preći 7 (sedam) dana, osim iz slučaja iz stavka (5).'
* čl. 62, 67: in force the day after publication (11. 9. 2024), valid 24 months, applied at most 90 days longer.

Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; the amendment applied in `corpus/`, not an official consolidation; "ZR"):
* čl. 53 st. 4: 'Radnik dragovoljni davatelj krvi, za svako darivanje ima pravo na najmanje jedan dan plaćenog odsustva.' (unchanged since 11/17, in force 11. 8. 2017)
* čl. 19 st. 1: 'Kolektivnim ugovorom … ne mogu se utvrditi nepovoljnija prava od prava utvrđenih ovim Zakonom.'

ZR reaches the ministry's staff through their own laws, for what those do not regulate: employees by Zakon o namještenicima čl. 2, civil servants by Zakon o državnim službenicima
čl. 54, police officers by Zakon o policijskim službenicima čl. 97. None of them has a rule on the day for a blood donation.

Readings the proof rests on. Each is an inference; the other reading is a control below.
1. KU st. 7 also limits the leave of st. 4: st. 4 is one of the 'prethodni stavci', and st. 7 names st. 5 as its only exception. 'Neovisno od stavka (1)' then says that the
   donation is a ground of its own. If st. 4 prevails inside KU, the worker gets two days (`not_genuine_if_paragraph_four_prevails`).
2. The day of ZR čl. 53 st. 4 is leave that st. 7 counts: KU st. 4 b grants leave for the same donation, so the ministry's leave for it is leave 'iz prethodnih stavaka'. If st. 7
   counts only what KU itself adds, the ministry can grant the law's day beside it (`honours_both_if_law_day_is_not_counted`).
3. 'Plaćeno odsustvo do sedam radnih dana' (five for the police) in the three status laws does not regulate the day for a donation. ZR čl. 53 has such a yearly maximum in st. 1 and the
   donor's day beside it in st. 4. If the maximum covers it, ZR does not apply (`not_genuine_if_status_law_regulates_it`).

Modelling choices.
* Situation: a member of the ministry's staff who gives blood; the date; the paid leave already used in the calendar year under KU čl. 22 st. 1, 4 and 6. Award leave (st. 5) is outside
  the total and left out.
* Conduct: the working days of paid leave the ministry grants for this donation, those under KU and those under ZR kept apart.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law"): KU stands below ZR ('sukladno zakonu i drugim propisima', ZR čl. 140 st. 1). ZR čl. 19 says which rule
is applied; the lower rule stays in the gazette as one that collides. Read as an exception that takes the case out of KU, nothing collides (`not_genuine_if_agreement_gives_way`).
-/

namespace BihLaw.Findings.Bih2573

open BihLaw

/-- A member of the ministry's staff who has given blood. -/
structure Donation where
  /-- 'dragovoljni davatelj krvi' -/
  voluntary : Bool
  /-- the day of the decision, `YYYYMMDD` -/
  date : Nat
  /-- days of paid leave used this calendar year under KU čl. 22 st. 1, 4 and 6 -/
  used : Nat
  deriving DecidableEq, Repr

/-- The working days of paid leave the ministry grants for the donation. -/
structure Grant where
  underAgreement : Nat
  underLaw : Nat
  deriving DecidableEq, Repr

/-- All the days granted for the donation. -/
def Grant.total (c : Grant) : Nat := c.underAgreement + c.underLaw

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def zrSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

/-- KU čl. 22 st. 7 (quoted above).

Condition: KU is applied, from 11. 9. 2024 for 24 months and at most 90 days more (čl. 62, 67; reckoned here to 10. 12. 2026).
Compliant: with the days granted now the year's total does not pass seven; once seven are used, no day. -/
def agreement : Norm Donation Grant :=
  { source := kuSource "čl. 22 st. 7"
    enacted := 20240911
    scope := fun d => 20240911 ≤ d.date ∧ d.date ≤ 20261210
    deontic := .duty fun d c => c.total = 0 ∨ d.used + c.total ≤ 7 }

/-- ZR čl. 53 st. 4 (quoted above).

Conditions: the worker gives blood voluntarily; ZR is in force (11. 8. 2017). 'Za svako darivanje': whatever leave was used before. Compliant: at least one day. -/
def law : Norm Donation Grant :=
  { source := zrSource "čl. 53 st. 4"
    enacted := 20170811
    scope := fun d => d.voluntary = true ∧ 20170811 ≤ d.date
    deontic := .duty fun _ c => 1 ≤ c.total }

/-- An employee used seven days on the death of a parent in January 2026 and gives blood on 20 April 2026. -/
def witness : Donation := { voluntary := true, date := 20260420, used := 7 }

/-- They collide for every voluntary donor who has used seven days or more, while KU is applied. -/
theorem collide_of_used (d : Donation) (hv : d.voluntary = true) (h1 : 20240911 ≤ d.date) (h2 : d.date ≤ 20261210)
    (hu : 7 ≤ d.used) : Collide agreement law d :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2⟩, Norm.applies_of_no_exceptions rfl ⟨hv, by omega⟩, by
    intro c
    show ¬ ((c.total = 0 ∨ d.used + c.total ≤ 7) ∧ 1 ≤ c.total)
    omega⟩

/-- An employee of the ministry has used the seven days of paid leave of the year on a parent's death and then gives blood. KU čl. 22 st. 7 lets the ministry grant no further day; ZR čl. 53
st. 4, which reaches the employee through Zakon o namještenicima čl. 2, gives at least one for every donation. KU stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_used witness rfl (by decide) (by decide) (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: while a day of the seven is left, one day honours both. -/
theorem honours_both_below_seven (d : Donation) (h : d.used ≤ 6) :
    ∃ c : Grant, (c.total = 0 ∨ d.used + c.total ≤ 7) ∧ 1 ≤ c.total :=
  ⟨⟨1, 0⟩, Or.inr (by show d.used + (1 + 0) ≤ 7; omega), Nat.le_refl 1⟩

/-- Control, the other reading 1: KU čl. 22 st. 4 ('neovisno od stavka (1)') is an exception of st. 7. -/
def agreementParagraphFourPrevails : Norm Donation Grant :=
  { agreement with exceptions := [{ source := kuSource "čl. 22 st. 4 tač. b", holds := fun _ => True }] }

theorem not_genuine_if_paragraph_four_prevails : ¬ GenuineConflict agreementParagraphFourPrevails law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Control, the other reading 2: st. 7 counts only the days KU itself gives. -/
def agreementOwnDaysOnly : Norm Donation Grant :=
  { agreement with deontic := .duty fun d c => c.underAgreement = 0 ∨ d.used + c.underAgreement ≤ 7 }

/-- Then the ministry grants the law's day beside the seven, and nothing collides. -/
theorem honours_both_if_law_day_is_not_counted (d : Donation) : ¬ Collide agreementOwnDaysOnly law d :=
  fun h => h.2.2 ⟨0, 1⟩ ⟨Or.inl rfl, Nat.le_refl 1⟩

/-- Control, the other reading 3: the yearly maximum of the status law (here Zakon o namještenicima čl. 50 st. 1, for an employee) regulates this leave too, so ZR does not apply. -/
def lawExcluded : Norm Donation Grant :=
  { law with exceptions := [{ source := znSource "čl. 2, 50 st. 1", holds := fun _ => True }] }

theorem not_genuine_if_status_law_regulates_it : ¬ GenuineConflict agreement lawExcluded :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Control: ZR čl. 19 (no less favourable rights in an agreement) read as taking the case out of KU, not only as naming the rule to apply. -/
def agreementGivesWay : Norm Donation Grant :=
  { agreement with exceptions := [{ source := zrSource "čl. 19", holds := fun d => d.voluntary = true }] }

theorem not_genuine_if_agreement_gives_way : ¬ GenuineConflict agreementGivesWay law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1.1⟩) h

end BihLaw.Findings.Bih2573
