import BihLaw.Defects

/-!
# BIH-0613: the health insurance contribution for an employee domiciled outside Bosnia and Herzegovina: 89.8% to a cantonal health insurance institute with "šifra općine prema prebivalištu zaposlenika" (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH tač. 6.1.4), whose only exception covers a domicile in the Republika Srpska or Brčko

The Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji
Bosne i Hercegovine (Službene novine Federacije BiH 54/20 … 84/26, the Tax Administration's unofficial consolidation
to 84/26 in `corpus/`, MH-688, MH-691; tač. 6.1.4 as the consolidation prints it; tač. 1, 6.1.2 and 12.2 as used
here are word for word 54/20), read with the Zakon o doprinosima (Službene novine
Federacije BiH 35/98 … 33/25, the Tax Administration's consolidation). The rulebook's entries are its points:
`čl. 6.1 st. 4` is tačka 6.1.4. Formalized in MH-694.

**The duty.** Tač. 6.1.4: "Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine …" The revenue is the health insurance contribution, tač. 6.1.2: "5. Doprinos za zdravstveno osiguranje 712111". The duty binds whoever pays
the contribution: "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za plaćanje u skladu sa
odredbama ovog pravilnika." (tač. 10.1).

**The exception.** The same point: "Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine, 89,8% iznosa se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine." Nothing else in the rulebook names an account or a code for an employee
domiciled elsewhere outside the Federation (tač. 6.1 and 10 read whole).

**What paying makes possible.** "Sastavni dio ovog pravilnika jesu šifre općina i organizacioni kodovi federalnih
budžetskih korisnika." (tač. 1.4); field 6: "Podnosilac platnog naloga upisuje jedan od brojeva računa javnih prihoda
koji su sastavni dio ovog pravilnika", field 14: "Prilikom uplate pojedinih vrsta javnih prihoda, lice upisuje šifre
općina koje su sastavni dio ovog pravilnika." (tač. 10.2). The codes (tač. 12.2, "Šifre općina") are 79, each listed
under one of the ten cantons ("UNSKO-SANSKI KANTON … KANTON 10"): every code names a municipality or city of the
Federation, and the code also tells which canton's account receives the 89.8%.

**The situation the law creates.** Zakon o doprinosima čl. 5 st. 2: "Obveznik doprinosa iz člana 4. stav 2. tačka 1.
ovog zakona je i fizičko lice - nerezident Federacije koje je na teritoriji Federacije: - u radnom odnosu kod pravnog
ili fizičkog lica - rezidenta Federacije;" (this indent, unlike the next two, has no proviso for international
treaties); čl. 5 st. 5: "Rezidentom Federacije u smislu ovog zakona smatra se fizičko lice koje na teritoriji Federacije
ima prebivalište ili boravište."; čl. 12 st. 2: "Doprinosi se uplaćuju po vrsti na propisane uplatne račune putem
ovlaštenih organizacija za obavljanje unutrašnjeg platnog prometa (OOPP)." The Zakon o zdravstvenom osiguranju (Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22) čl. 19 st. 1 makes insured persons of "1. lica koja su u radnom
odnosu u preduzećima, ustanovama, zadrugama i drugim oblicima organiziranja … (u daljem tekstu: pravna i fizička lica),
na teritoriji Federacije" (no domicile required), and čl. 86 st. 1 tač. 1 makes the employer liable to compute and pay
the contribution ("preduzeća, druga pravna i fizička lica koja obavljaju privrednu i neprivrednu djelatnost - za
radnike u radnom odnosu …").

**Why no conduct complies.** For an employee domiciled outside Bosnia and Herzegovina, the code the point asks for
names that place; every code of tač. 12.2 names a municipality of the Federation, field 14 takes no other, and the
exception reaches only a domicile in the Republika Srpska or the Brčko District.

**The reading.** `Reading.text`: the point governs every payment of the revenue, as it says ("Prihodi iz tačke 6.1.2.
rbr 5. do 12. ovog pravilnika uplaćuju se"). `Reading.fbihDomicile`: it governs only employees domiciled in the Federation (the
exception taking the Republika Srpska and Brčko), leaving the others unregulated; it is then meetable
(`fbihDomicile_meetable`), and the case is a gap rather than an impossible duty. The finding rests on the first
reading: the point's words cover every payment of the revenue, and the exception shows that employees domiciled
outside the Federation were considered and provided for only in part. A code by the employer's seat (as tač. 6.1.3
uses for the federal pension contribution) is what the point does not say.

Modelling choices.
* **A place** is a municipality of the Federation by its code of tač. 12.2 (`Place.fbih`), a place in the Republika
  Srpska or the Brčko District (`Place.rsBd`), or a place outside Bosnia and Herzegovina (`Place.abroad`).
* **The conduct** is the payment order for the 89.8%: the canton of a cantonal health insurance institute whose public revenue account it names
  (one of the ten) and the code in field 14. Account numbers are not modelled; the other part (10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine) is not part of the
  defect and is not modelled.
* **Complying**: the order uses an account of a cantonal health insurance institute and a code of the rulebook (fields 6 and 14, tač. 10.1), and its
  code names the employee's place of prebivalište.
-/

namespace BihLaw.Findings.Bih0613

open BihLaw

/-- The municipality codes of tač. 12.2, canton by canton: Unsko-sanski (8), Posavski (3), Tuzlanski (13),
Zeničko-dobojski (12), Bosansko-podrinjski (3), Srednjobosanski (12), Hercegovačko-neretvanski (9),
Zapadno-hercegovački (4), Kanton Sarajevo (9), Kanton 10 (6). -/
def codes : List Nat :=
  [3, 8, 11, 19, 48, 76, 97, 124,
   68, 66, 12,
   1, 35, 36, 44, 47, 56, 57, 85, 94, 106, 128, 138, 142,
   16, 43, 60, 67, 90, 96, 98, 102, 103, 105, 132, 25,
   33, 134, 136,
   17, 18, 26, 50, 30, 34, 42, 46, 51, 65, 91, 100,
   21, 23, 180, 41, 49, 107, 73, 207, 86,
   54, 37, 59, 70,
   38, 40, 77, 78, 79, 80, 108, 109, 93,
   55, 28, 52, 32, 13, 27]

theorem codes_length : codes.length = 79 := by decide

/-- A place of prebivalište, boravište or seat. -/
inductive Place where
  /-- a municipality or city of the Federation, by its code of tač. 12.2 -/
  | fbih (code : Nat)
  /-- a place in the Republika Srpska or Brčko District -/
  | rsBd (id : Nat)
  /-- a place outside Bosnia and Herzegovina -/
  | abroad (id : Nat)
  deriving DecidableEq

/-- A municipality of the Federation: a code of tač. 12.2. -/
def Place.InFbih (p : Place) : Prop := ∃ c, p = .fbih c ∧ c ∈ codes

/-- A place in the Republika Srpska or the Brčko District. -/
def Place.IsRsBd (p : Place) : Prop := ∃ i, p = .rsBd i

/-- A payment order for the 89.8%: the canton of a cantonal health insurance institute whose account it names and the code in field 14. -/
structure PaymentOrder where
  canton : Nat
  code : Nat

/-- What the order can be (tač. 10.1, 10.2 fields 6 and 14, 6.1.4): an account of one of the ten cantonal bodies and
a code of tač. 12.2. -/
def PaymentOrder.Allowed (o : PaymentOrder) : Prop :=
  1 ≤ o.canton ∧ o.canton ≤ 10 ∧ o.code ∈ codes

/-- The order's code names the place `p` (every code names a municipality of the Federation). -/
def PaymentOrder.ByPlace (o : PaymentOrder) (p : Place) : Prop := Place.fbih o.code = p

theorem not_byPlace_of_not_fbih {p : Place} (hp : ∀ c, p ≠ .fbih c) (o : PaymentOrder) : ¬ o.ByPlace p :=
  fun h => hp o.code h.symm

theorem meetable_of_inFbih {p : Place} (h : p.InFbih) : ∃ o : PaymentOrder, o.Allowed ∧ o.ByPlace p := by
  obtain ⟨c, hc, hmem⟩ := h
  exact ⟨⟨1, c⟩, ⟨Nat.le_refl 1, (by decide : (1 : Nat) ≤ 10), hmem⟩, hc.symm⟩

/-- One payment of the contribution on one employee's salary, with the facts the point and the Zakon o doprinosima
test. -/
structure Payment where
  /-- The payment is of a revenue of tač. 6.1.2 rbr 5 to 12. -/
  revenue : Bool
  /-- The employee's prebivalište. -/
  domicile : Place
  /-- The employee has a boravište in the Federation (Zakon o doprinosima čl. 5 st. 5). -/
  fbihResidence : Bool
  /-- The employee is employed on the territory of the Federation by a resident of the Federation (čl. 5 st. 2). -/
  employedByResident : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- Tač. 6.1.4, last sentence: "Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine, 89,8% iznosa se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine." -/
def rsBdException : Exception Payment :=
  { source := src "čl. 6.1 st. 4", holds := fun s => s.domicile.IsRsBd }

/-- Which payments the point governs. -/
inductive Reading where
  /-- as written: every payment of the revenue -/
  | text
  /-- only for employees domiciled in the Federation -/
  | fbihDomicile
  deriving DecidableEq

/-- Tač. 6.1.4: "Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine …"

Conditions encoded: a payment of the revenue of tač. 6.1.2 rbr 5 to 12; on `Reading.fbihDomicile` also an employee
domiciled in the Federation. Exception: a domicile in the Republika Srpska or the Brčko District (`rsBdException`).
Complying: an order the rulebook allows (an account of a cantonal health insurance institute, a code of tač. 12.2) whose code names the employee's
place of prebivalište. -/
def cantonalShareAt (r : Reading) : Norm Payment PaymentOrder :=
  { source := src "čl. 6.1 st. 4",
    scope := fun s => s.revenue = true ∧ (r = .fbihDomicile → s.domicile.InFbih),
    exceptions := [rsBdException],
    deontic := .duty fun s o => o.Allowed ∧ o.ByPlace s.domicile }

/-- The point on the reading the finding rests on. -/
def cantonalShare : Norm Payment PaymentOrder := cantonalShareAt .text

/-- Zakon o doprinosima čl. 5 st. 5 and st. 2 first indent: a non-resident (neither prebivalište nor boravište in the
Federation) employed in the Federation by a resident is a contributor. -/
def contributorArt5_2 (s : Payment) : Prop :=
  ¬ s.domicile.InFbih ∧ s.fbihResidence = false ∧ s.employedByResident = true

/-- The witness: a citizen of Croatia domiciled in Metković, with neither a domicile nor a residence in the Federation,
employed by a company seated in Čapljina and commuting daily; the employer pays the health insurance contribution (712111, tač. 6.1.2
rbr 5) on the salary. -/
def witness : Payment :=
  { revenue := true, domicile := .abroad 1, fbihResidence := false, employedByResident := true }

/-- The witness is a contributor under čl. 5 st. 2 of the Zakon o doprinosima. -/
theorem witness_contributor : contributorArt5_2 witness :=
  ⟨fun ⟨_, h, _⟩ => Place.noConfusion h, rfl, rfl⟩

/-- The witness in words: the point governs the payment (the revenue of rbr 5 to 12; the domicile is in Croatia, so the
exception for the Republika Srpska and Brčko does not hold) and asks for the code of the employee's domicile; every
code of tač. 12.2 names a municipality of the Federation, so no order the rulebook allows carries it. -/
theorem defect : ImpossibleDuty cantonalShare := by
  refine (impossibleDuty_iff (n := cantonalShare) rfl).2 ⟨witness, ⟨⟨rfl, fun h => nomatch h⟩, ?_⟩, ?_⟩
  · intro e he hh
    simp only [cantonalShare, cantonalShareAt, List.mem_singleton] at he
    subst he
    obtain ⟨_, h⟩ := hh
    exact Place.noConfusion h
  · intro o ⟨_, hb⟩
    exact not_byPlace_of_not_fbih (fun c h => Place.noConfusion h) o hb

/-- Read as governing only employees domiciled in the Federation, the point can be met in every situation it governs. -/
theorem fbihDomicile_meetable : ¬ ImpossibleDuty (cantonalShareAt .fbihDomicile) :=
  not_impossibleDuty_of_meetable (n := cantonalShareAt .fbihDomicile) rfl fun _ ⟨⟨_, hd⟩, _⟩ =>
    meetable_of_inFbih (hd rfl)

end BihLaw.Findings.Bih0613
