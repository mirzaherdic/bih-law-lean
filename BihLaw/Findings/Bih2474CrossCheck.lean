import BihLaw.Defeasible

/-!
# BIH-2474, cross-check (MH-2287)

The base of the salary of police officers in Srednjobosanski kanton for 7/2025 to 12/2025 (460,00 KM) against the federal rule that the basic
salary for the same or a similar post in a canton may not exceed 90 % of the salary for it at the federal level (480,00 KM base).
Written from the articles in `corpus/`, before the first module was opened.

Added after the comparison: the first module takes as an open term whether the cap reaches an act that sets only the base. The text does not
decide it, so the theorems here hold on the reading that it does.

Unit of the amounts of salary: base in fening × coefficient in hundredths × thousandths, so 10 000 000 is 1 KM and nothing is rounded.
-/

namespace BihLaw.Findings.Bih2474CrossCheck

open BihLaw

/-- The ranks that stand in both tables of coefficients (federal law čl. 9, cantonal law čl. 9). The federal
'glavni generalni inspektor policije' (8.20) has no cantonal counterpart. -/
inductive Cin where
  | generalniInspektor | glavniInspektor | samostalniInspektor | visiInspektor | inspektor
  | mladjiInspektor | starijiNarednik | narednik | starijiPolicajac | policajac
  deriving DecidableEq, Repr

/-- Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26) čl. 9, in hundredths. -/
def koefKanton : Cin → Nat
  | .generalniInspektor => 695 | .glavniInspektor => 590 | .samostalniInspektor => 490 | .visiInspektor => 430
  | .inspektor => 400 | .mladjiInspektor => 360 | .starijiNarednik => 330 | .narednik => 310
  | .starijiPolicajac => 290 | .policajac => 270

/-- Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (45/10) čl. 9, in hundredths. -/
def koefFederacija : Cin → Nat
  | .generalniInspektor => 695 | .glavniInspektor => 590 | .samostalniInspektor => 490 | .visiInspektor => 430
  | .inspektor => 400 | .mladjiInspektor => 360 | .starijiNarednik => 330 | .narednik => 310
  | .starijiPolicajac => 290 | .policajac => 270

/-- The monthly basic salary of one police officer of the canton, and the federal post it is compared with. -/
structure Obracun where
  cin : Cin
  godina : Nat
  mjesec : Nat
  /-- full years of service ('puna godina radnog staža') -/
  staz : Nat
  /-- full working time, 40 hours a week -/
  punoRadnoVrijeme : Bool
  /-- the same or a similar post exists at the federal level ('ista ili slična radna mjesta'), with the same rank -/
  istoIliSlicnoMjesto : Bool
  /-- the budget of the canton has the means planned for the salaries at this base -/
  sredstvaPlanirana : Bool
  /-- a single pay-out percentage was set to keep macroeconomic stability (federal law čl. 3 st. 2) -/
  isplatniKoeficijent : Bool
  /-- average net salary in the Federation, last published figure, in fening -/
  prosjek : Nat
  /-- the federal post's special supplement, percent of the basic salary without years of service (federal law čl. 10) -/
  dodatakFed : Nat

/-- Čl. 6 st. 1, 3, 4 and čl. 7 st. 3 of both pay laws: base times coefficient, raised for each full year of service
(`stopa` thousandths a year, at most 20 %), and never less than 70 % of the average net salary. -/
def osnovnaPlaca (osnovica koef stopa staz prosjek : Nat) : Nat :=
  max (osnovica * koef * (1000 + min (stopa * staz) 200)) (prosjek * 70 * 1000)

/-- The basic salary under the canton's rules: 0,5 % a year of service (čl. 7 st. 3). -/
def placaKanton (osnovica : Nat) (s : Obracun) : Nat :=
  osnovnaPlaca osnovica (koefKanton s.cin) 5 s.staz s.prosjek

/-- The basic salary of the same post at the federal level: 0,5 % a year of service (čl. 7 st. 3). -/
def placaFederacija (osnovica : Nat) (s : Obracun) : Nat :=
  osnovnaPlaca osnovica (koefFederacija s.cin) 5 s.staz s.prosjek

/-- The canton's duty for any base. čl. 21 st. 2: 'Za obračunavanje plata budžetskih korisnika kojima se plate uređuju … Zakonom o platama i naknadama policijskih službenika Srednjobosanskog kantona utvrđuje se osnovica u iznosu od 460,00 KM i bod za obračun plate u visini 1, a primjenjuje se od 1. jula 2025. godine' (text of 9/25). The base is multiplied with the coefficient of čl. 9 of the cantonal pay law (its čl. 6 st. 1).
Conditions: a month of the period; full working time (čl. 6 st. 2, 5); the limit of the planned means (čl. 21 st. 1: 'isplaćivat će se do visine sredstava planiranih u Budžetu za te namjene').
A pay-out percentage would change the amount, so that case is left out of both norms alike. `overrides`: čl. 57, 'Ako drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta te o pravima i obavezama korisnika
budžetskih sredstava koje su u suprotnosti s ovim Zakonom, primjenjuju se odredbe ovoga Zakona', is granted at its widest; a canton's clause
does not reach a federal law, so it orders nothing here. -/
def kantonSa (osnovica : Nat) : Norm Obracun Nat where
  source := {
    jurisdiction := .canton "Srednjobosanski"
    rank := .law
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2025. godinu"
    gazette := "Službene novine Srednjobosanskog kantona 1/25, 7/25, 9/25"
    article := "čl. 21 st. 2" }
  enacted := 20250729
  scope := fun s => s.godina = 2025 ∧ 7 ≤ s.mjesec ∧ s.mjesec ≤ 12 ∧ s.punoRadnoVrijeme = true ∧
    s.sredstvaPlanirana = true ∧ s.isplatniKoeficijent = false
  overrides := fun _ => True
  deontic := .duty fun s placa => placa = placaKanton osnovica s

/-- 460,00 KM. -/
def kanton : Norm Obracun Nat := kantonSa 46000

def izvorFed : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 45/10"
  article := "čl. 33 st. 1" }

/-- Where the federal base of the year stands. čl. 18 st. 2: 'Osnovica za obračun plaće u visini od 480 KM i bod za obračun plaće u iznosu od 1,0 primjenjivat će se od 1.1.2025. godine'; st. 1 of the same article names the law 45/10 among those the salaries are paid under. -/
def izvorOsnovice : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu"
  gazette := "Službene novine Federacije BiH 7/25"
  article := "čl. 18 st. 2" }

/-- Čl. 33 st. 1: 'osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na
federalnom nivou'. 'Plaća' is read as the basic salary, like with like. The federal base is a parameter. The rule speaks of the salary
itself, so it is a limit on what the canton may set and pay, not only on the text of its table of coefficients. It gives way to nothing
(no 'osim ako'), and čl. 31 st. 1 does not list čl. 8 (the base) among what the canton must follow: the canton may have a base of its own, within the limit. -/
def granicaSa (osnovica : Nat) : Norm Obracun Nat where
  source := izvorFed
  enacted := 20100730
  scope := fun s => s.godina = 2025 ∧ s.punoRadnoVrijeme = true ∧ s.istoIliSlicnoMjesto = true ∧ s.isplatniKoeficijent = false
  deontic := .duty fun s placa => placa * 100 ≤ 90 * placaFederacija osnovica s

/-- Base 480,00 KM (`izvorOsnovice`). -/
def granica : Norm Obracun Nat := granicaSa 48000

/-- The other reading of 'plaće': the whole salary of čl. 7 st. 2, here with the special supplement of čl. 10 (up to 30 %, in the special
unit up to 50 %, of the basic salary without the part for years of service). -/
def granicaUkupna : Norm Obracun Nat :=
  { granica with
    deontic := .duty fun s placa =>
      placa * 100 ≤ 90 * (placaFederacija 48000 s + 48000 * koefFederacija s.cin * 10 * s.dodatakFed) }

/-- An officer of rank `c`, without full years of service, in full-time work in July 2025; the same post exists in the federal police;
average net salary 1.400 KM (an assumed figure: it only has to leave the 70 % floor below both salaries); `d` percent federal supplement. -/
def svjedok (c : Cin) (d : Nat) : Obracun where
  cin := c
  godina := 2025
  mjesec := 7
  staz := 0
  punoRadnoVrijeme := true
  istoIliSlicnoMjesto := true
  sredstvaPlanirana := true
  isplatniKoeficijent := false
  prosjek := 140000
  dodatakFed := d

/-- In every rank the two collide: 460,00 KM times the coefficient is more than 90 % of 480,00 KM times the same coefficient. -/
theorem collide_svaki_cin (c : Cin) : Collide kanton granica (svjedok c 0) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · exact ⟨rfl, Nat.le_of_ble_eq_true rfl, Nat.le_of_ble_eq_true rfl, rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl, rfl, rfl⟩
  · intro p ⟨h1, h2⟩
    have h1' : p = placaKanton 46000 (svjedok c 0) := h1
    subst h1'
    revert h2
    cases c <;> decide

theorem unsettled : ¬ Settled kanton granica ∧ ¬ Settled granica kanton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: a police officer of the rank inspektor (coefficient 4,00 in both tables). The canton's budget law orders a basic salary of
1840,00 KM; the federal law allows at most 1728,00 KM. Both laws govern this salary, the legal orders differ, and neither gives way. -/
theorem conflict : GenuineConflict kanton granica :=
  ⟨svjedok .inspektor 0, collide_svaki_cin .inspektor, unsettled⟩

/-- The conflict does not rest on reading 'plaće' as the basic salary: with the whole salary on the federal side it stays for a federal post
whose supplement ('u iznosu do 30 %') is 6 % or less. -/
theorem conflict_ukupna : GenuineConflict kanton granicaUkupna := by
  refine ⟨svjedok .inspektor 6, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · exact ⟨rfl, Nat.le_of_ble_eq_true rfl, Nat.le_of_ble_eq_true rfl, rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl, rfl, rfl⟩
  · intro p ⟨h1, h2⟩
    have h1' : p = placaKanton 46000 (svjedok .inspektor 6) := h1
    subst h1'
    revert h2
    decide
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: on that reading nothing collides for a federal post with the full supplement of 30 %. -/
theorem no_collision_ukupna_30 (c : Cin) : ¬ Collide kanton granicaUkupna (svjedok c 30) := by
  intro h
  refine h.2.2 (placaKanton 46000 (svjedok c 30)) ⟨rfl, ?_⟩
  show placaKanton 46000 (svjedok c 30) * 100 ≤ _
  cases c <;> decide

/-- Control: a cantonal base of 432,00 KM (90 % of the federal one) collides with nothing. -/
theorem no_collision_90 (c : Cin) : ¬ Collide (kantonSa 43200) granica (svjedok c 0) := by
  intro h
  refine h.2.2 (placaKanton 43200 (svjedok c 0)) ⟨rfl, ?_⟩
  show placaKanton 43200 (svjedok c 0) * 100 ≤ _
  cases c <;> decide

/-- Control: the result depends on the federal base; with 511,12 KM or more at the federal level nothing would collide. -/
theorem no_collision_visa_federalna (c : Cin) : ¬ Collide kanton (granicaSa 51112) (svjedok c 0) := by
  intro h
  refine h.2.2 (placaKanton 46000 (svjedok c 0)) ⟨rfl, ?_⟩
  show placaKanton 46000 (svjedok c 0) * 100 ≤ _
  cases c <;> decide

end BihLaw.Findings.Bih2474CrossCheck
