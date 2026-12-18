import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0468: a self-filed amended profit tax return after the law's 180 days and by 30 September: allowed (Pravilnik o primjeni Zakona o porezu na dobit čl. 101 st. 3) vs not allowed, only a notice (FBiH Zakon o porezu na dobit čl. 50 st. 1 and 2)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 50 is the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026), adopted under čl. 60 st. 1 of the law. Čl. 101 st. 3 is the
88/16 text: read in MH-595 against the eleven amending rulebooks, only 87/20 čl. 6 and 36/24 (st. 1, the words
'elektronskim putem') and 101/24 and 43/25 (st. 5, the date) touch čl. 101; 88/16 prints st. 3 in its Croatian edition
with 'člankom', the consolidation 'članom'. Both texts govern since 2016. Formalized in MH-595.

Law čl. 50 st. 1: 'Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu iz člana 49. ovog zakona u roku 180
dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili dopune podataka na prijavi koja je
prethodno podnesena.' St. 2: 'Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu izmjene
porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave.' St. 3 and 4: the amended return
is filed on the same forms, marked as amended, with the reasons for the change.
Rulebook čl. 101 st. 1: a taxpayer whose tax period is the calendar year files its return 'do 31. marta odnosno do
zadnjeg radnog dana u ožujku tekuće za prethodnu godinu'. St. 3: 'Izmijenjenu prijavu poreza na dobit porezni obveznik
dostavlja u bilo kojem razdoblju do 30. rujna odnosno 180 dana od dana upisa odnosno prestanka poslovanja ili statusne
promjene prema rješenju o upisu u sudski registar, ili prema rješenju Ministra od dana završetka novog poreznog
razdoblja, na način propisan članom 50. Zakona.'
Delegation, law čl. 60 st. 1: the rulebook prescribes 'utvrđivanje porezne osnovice, procedure utvrđivanja i naplate
poreza, procedure za ostvarivanje prava na porezne poticaje, oblik, sadržaj, načine i rokove dostavljanja obrazaca
poreznih prijava i druga pitanja od značaja za primjenu ovog zakona'.

Readings the proof rests on.
* Law čl. 50 st. 1 and 2 read together: the taxpayer may file an amended return itself within 180 days of the first
  return; after that it notifies the office, and may not file one itself (st. 2 says what it does then). The model
  states the duty for the case st. 1 names (correcting an error or supplementing data), so it asserts nothing about
  amendments for other reasons.
* Rulebook čl. 101 st. 3, first alternative, is the calendar-year taxpayer's case (st. 1), and '30. rujna' is
  30 September of the year in which the return for the previous year is filed. It is a permission: 'u bilo kojem
  razdoblju do' allows filing on any day up to that date.
* 'na način propisan članom 50. Zakona' takes in the manner of čl. 50 (st. 3 and 4: the forms, the mark, the reasons),
  not its time limit: the law itself tells 'načine' from 'rokove' (čl. 60 st. 1, repeated in rulebook čl. 1 st. 1), and
  st. 3 sets its own time ('u bilo kojem razdoblju do 30. rujna'). A delegation to prescribe 'rokove dostavljanja' does
  not let the rulebook move a time limit the law fixes itself.
* Days are counted as Zakon o upravnom postupku (FBiH) čl. 98 st. 2 counts them: the day of the first return is not
  counted, so its 180th day is the day 180 days later. A last day that falls on a Sunday, a holiday or another day the
  office does not work moves to the next working day (čl. 99 st. 2): `shift`. The witness's last day, 19 August 2026,
  is a Wednesday (`shift = 0`), and the witness files 37 days later, so neither rule matters for it.
* **The open reading (`Reading`).** Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (33/02 … 44/22) čl. 22 st. 1
  says 'Porezni obveznik može izmijeniti prethodno podnesenu poreznu prijavu.' with no time limit, and its čl. 2 st. 1
  gives its provisions on 'podnošenje poreznih prijava' priority where other laws of the Federation regulate them
  differently ('tada će odredbe ovog zakona imati prioritet'; the paragraph last amended by 44/22). The profit tax law
  of 2016 is later and special for its return, and its čl. 51 sends only assessment, collection, appeals and other
  procedures to 'posebni propisi'. If čl. 2 makes čl. 22 prevail over čl. 50, the law sets no time limit for a
  self-filed amendment and the rulebook's date collides with nothing (`no_collision_on_taxAdministrationPriority`). The
  module proves the conflict on the reading that the profit tax law's own limit governs its return
  (`Reading.profitTaxLaw`); the text does not settle which reading is right, so the finding rests on it.

Modelling choices.
* Situation: the taxpayer's tax period is the calendar year or not; the amendment corrects an error or supplements
  data; whether the year in which the return is filed is a leap year; the day of that year (1 January = day 1) on
  which the first return was filed; the days by which čl. 99 st. 2 of the ZUP moves the law's last day. Conduct: the
  day of the same year on which the taxpayer itself files the amended return.
* The law's norm is a duty (file by its last day: `atMost`), the rulebook's a permission (file up to 30 September:
  `mayUpTo`), on the templates of `BihLaw/Patterns/Numeric.lean`; 30 September is day 273 of a common year and day 274
  of a leap year.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0468

open BihLaw.Patterns

/-- How far the time limit of law čl. 50 reaches, given Zakon o Poreznoj upravi čl. 2 and 22. -/
inductive Reading where
  /-- The profit tax law's own 180 days govern its amended return (later and special law). -/
  | profitTaxLaw
  /-- Zakon o Poreznoj upravi čl. 2 st. 1 gives its čl. 22 st. 1 (amendment without a time limit) priority. -/
  | taxAdministrationPriority
  deriving Repr, DecidableEq

/-- A profit taxpayer that files an amended return itself, in the year after its tax period. -/
structure Amendment where
  /-- Its tax period is the calendar year (rulebook čl. 101 st. 1). -/
  calendarYear : Bool
  /-- The amendment corrects an error or supplements data of the return filed before (law čl. 50 st. 1). -/
  correctsOrSupplements : Bool
  /-- The year in which the return is filed is a leap year. -/
  leapYear : Bool
  /-- The day of that year (1 January = day 1) on which the first return (law čl. 49) was filed. -/
  firstFiled : Nat
  /-- Days by which Zakon o upravnom postupku čl. 99 st. 2 moves the law's last day to a working day. -/
  shift : Nat
  deriving Repr

/-- 30 September as a day of the year the return is filed in. -/
def sept30 (s : Amendment) : Qty .calendarDay := ⟨if s.leapYear then 274 else 273⟩

/-- The last day of the law's 180 days (the day of the first return not counted), moved to a working day. -/
def lawLast (s : Amendment) : Qty .calendarDay := ⟨s.firstFiled + 180 + s.shift⟩

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

def taxAdministrationSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

/-- Law čl. 50 st. 1 and 2: "Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu iz člana 49. ovog zakona u
roku 180 dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili dopune podataka na prijavi koja
je prethodno podnesena." / "Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu izmjene
porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave."

Conditions encoded: a self-filed amended return that corrects an error or supplements data. Compliant: it is filed by
the 180th day after the first return (moved to a working day). Exception, on `Reading.taxAdministrationPriority`
only: Zakon o Poreznoj upravi čl. 2 st. 1 ("… podnošenje poreznih prijava … drugačije uređene drugim zakonima u
Federaciji, tada će odredbe ovog zakona imati prioritet …") with čl. 22 st. 1 ("Porezni obveznik može izmijeniti
prethodno podnesenu poreznu prijavu."). -/
def within180Days (r : Reading) : Norm Amendment (Qty .calendarDay) :=
  { source := lawSrc "čl. 50 st. 1 and 2"
    scope := fun s => s.correctsOrSupplements = true
    exceptions := [{ source := taxAdministrationSrc "čl. 2 st. 1 with čl. 22 st. 1"
                     holds := fun _ => r = .taxAdministrationPriority }]
    deontic := atMost lawLast }

/-- Rulebook čl. 101 st. 3 (first alternative, with st. 1): "Izmijenjenu prijavu poreza na dobit porezni obveznik
dostavlja u bilo kojem razdoblju do 30. rujna … na način propisan članom 50. Zakona."

Conditions encoded: the taxpayer's tax period is the calendar year. Allowed: filing the amended return on any day up to
30 September. -/
def until30September : Norm Amendment (Qty .calendarDay) :=
  { source := rulebookSrc "čl. 101 st. 3"
    scope := fun s => s.calendarYear = true
    deontic := mayUpTo sept30 }

/-- Witness: a calendar-year taxpayer files its 2025 return on Friday 20 February 2026 (day 51) and finds an error. -/
def witness : Amendment :=
  { calendarYear := true, correctsOrSupplements := true, leapYear := false, firstFiled := 51, shift := 0 }

theorem within180Days_applies {s : Amendment} (h : s.correctsOrSupplements = true) :
    (within180Days .profitTaxLaw).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [within180Days, List.mem_singleton] at he
  subst he
  intro h'
  exact Reading.noConfusion h'

theorem collide : Collide until30September (within180Days .profitTaxLaw) witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, within180Days_applies rfl,
    clash_mayUpTo_atMost (hp := sept30) (hd := lawLast) (by decide)⟩

/-- The witness in words: a company whose tax period is the calendar year files its 2025 profit tax return on Friday
20 February 2026, well before 31 March. On Friday 25 September 2026 it finds an error and wants to file an amended
return itself. Law čl. 50: its 180 days ran from 21 February and ended on Wednesday 19 August 2026 (day 231); after that
it only notifies the office (st. 2). Rulebook čl. 101 st. 3: it may file the amended return on any day up to
30 September 2026 (day 273). Filing it on 25 or 30 September is allowed by the rulebook and outside the law's limit.
The rulebook allows what the law does not. It is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). On `Reading.profitTaxLaw`. -/
theorem conflict : GenuineConflict until30September (within180Days .profitTaxLaw) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Every timely return collides: a first return filed by 31 March (day 90, or 91 in a leap year) gives a last day no
later than 27 September, and two days of moving it to a working day still leave it before 30 September. -/
theorem collide_of_timely (s : Amendment) (hc : s.calendarYear = true) (he : s.correctsOrSupplements = true)
    (ht : s.firstFiled ≤ (if s.leapYear then 91 else 90)) (hs : s.shift ≤ 2) :
    Collide until30September (within180Days .profitTaxLaw) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, within180Days_applies he,
    clash_mayUpTo_atMost (hp := sept30) (hd := lawLast) ?_⟩
  show s.firstFiled + 180 + s.shift < (if s.leapYear then 274 else 273)
  cases hl : s.leapYear <;> simp [hl] at ht ⊢ <;> omega

/-- 30 September is the law's own last day for a first return filed on 3 April (day 93 of a common year, 94 of a leap
year) whose last day needs no moving, in every year: the 180 days then end on 30 September. -/
theorem lawLast_eq_sept30_of_3_April (s : Amendment) (hs : s.shift = 0)
    (h : s.firstFiled = (if s.leapYear then 94 else 93)) : lawLast s = sept30 s := by
  simp only [lawLast, sept30, Qty.ext_iff', hs]
  cases hl : s.leapYear <;> simp [hl] at h ⊢ <;> omega

/-- Control: a first return filed on 3 April or later (a late return) gives the law's last day on or after
30 September, so the rulebook allows nothing the law forbids; on 3 April itself the two dates are the same. -/
theorem no_collision_from_3_April (s : Amendment) (h : (if s.leapYear then 94 else 93) ≤ s.firstFiled) :
    ¬ Collide until30September (within180Days .profitTaxLaw) s := by
  intro ⟨_, _, hc⟩
  apply not_clash_mayUpTo_atMost (hp := sept30) (hd := lawLast) _ hc
  show (if s.leapYear then 274 else 273) ≤ s.firstFiled + 180 + s.shift
  cases hl : s.leapYear <;> simp [hl] at h ⊢ <;> omega

/-- Control: the rulebook's first alternative governs only a calendar-year taxpayer. -/
theorem no_collision_other_period (r : Reading) (s : Amendment) (h : s.calendarYear = false) :
    ¬ Collide until30September (within180Days r) s := by
  intro ⟨⟨hc, _⟩, _, _⟩
  have : s.calendarYear = true := hc
  rw [h] at this
  exact Bool.noConfusion this

/-- On the other reading (Zakon o Poreznoj upravi čl. 2 gives čl. 22's amendment without a time limit priority over
law čl. 50) the law's limit governs no case, and the rulebook's date collides with nothing. -/
theorem no_collision_on_taxAdministrationPriority (s : Amendment) :
    ¬ Collide until30September (within180Days .taxAdministrationPriority) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0468
