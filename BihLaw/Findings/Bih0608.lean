import BihLaw.Defects

/-!
# BIH-0608: the tax on the salary of a resident by 183 days' stay who is domiciled outside the Federation, payable "prema mjestu prebivališta" (Zakon o porezu na dohodak FBiH čl. 37 st. 1), where the payment rules know no place outside the Federation

Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the corpus text, the Tax
Administration's unofficial consolidation corrected to the Government register's texts, MH-291), čl. 37 st. 1 as
7/13 čl. 11 left it; read with the Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele
javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20 … 84/26, the Tax Administration's
unofficial consolidation to 84/26 in `corpus/`, ingested in MH-688; the points used are word for word 54/20, and no
amending act names them, `meta.json`). Its entries are its points: `čl. 3.3 st. 10` is tačka 3.3.10. Formalized in
MH-690.

**The duty.** Čl. 37 st. 1: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav (3)
ovoga Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog
obveznika." Čl. 2 st. 3 makes a resident of a person who "1) ima prebivalište na teritoriji Federacije, 2) na
teritoriji Federacije neprekidno ili sa prekidima boravi 183 ili više dana u bilo kojem poreznom periodu, 3) ima
prebivalište u Federaciji a na osnovu obavljanja nesamostalne djelatnosti van područja Federacije ostvaruje prihode iz
federalnog budžeta i/ili budžeta Bosne i Hercegovine": tač. 2 needs no prebivalište in the Federation. Čl. 27 st. 2:
"Obračun, obustavu i uplatu akontacije poreza na dohodak od nesamostalne djelatnost vrši poslodavac ili sam obveznik
poreza." Exception: čl. 3 (persons who "ne podliježu" the tax).

**What paying makes possible.** The rulebook governs "način uplate, pripadnosti i raspodjele javnih prihoda na
teritoriji Federacije" (tač. 1.1); public revenues are those paid "na depozitne račune propisane ovim pravilnikom, u
korist: budžeta Federacije, kantona, jedinica lokalne samouprave (općina i gradova) …" (tač. 1.2); "Sastavni dio ovog
pravilnika jesu šifre općina" (tač. 1.4); "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za
plaćanje u skladu sa odredbama ovog pravilnika" (tač. 10.1); the payment order's field 6: "Podnosilac platnog naloga
upisuje jedan od brojeva računa javnih prihoda koji su sastavni dio ovog pravilnika", field 14: "Prilikom uplate
pojedinih vrsta javnih prihoda, lice upisuje šifre općina koje su sastavni dio ovog pravilnika" (tač. 10.2). For
income tax: "Prihodi iz tačke 3.3.2. ovog pravilnika uplaćuju se u korist računa javnih prihoda kantonalnog budžeta, a
u platni nalog se unosi šifra općine prema prebivalištu/boravištu fizičkog lica." (tač. 3.3.10, first sentence; the
revenue 716111 "Porez na dohodak od nesamostalne djelatnosti", tač. 3.3.2 no. 1, 3.3.3). The rulebook carries the
place of payment in the municipality code. Its codes (tač. 12.2, "Šifre općina") are 79, each listed under one of the
ten cantons ("UNSKO-SANSKI KANTON … KANTON 10"): every code names a municipality or city of the Federation.

**Why no conduct complies.** For a resident under tač. 2 whose prebivalište is outside the Federation, paying "prema
mjestu prebivališta" needs a payment order whose code names that place; every code names a municipality of the
Federation. The rulebook's own way out, "Izuzetno, kod uplate poreza na dohodak fizičkih lica koji imaju prebivalište
izvan teritorije Federacije u platni nalog se unosi šifra općine isplatioca." (tač. 3.3.10, second sentence), and the
Pravilnik o primjeni Zakona o porezu na dohodak čl. 28 st. 4 ("Ukoliko porezni obveznik nema prebivalište u
Federaciji, uplata akontacije poreza na dohodak od nesamostalne djelatnosti vrši se prema sjedištu poslodavca.") pay by
another place: they meet the bylaws, not čl. 37 st. 1. The law itself gives such a fallback where it wants one (čl. 37
st. 6: "a kada se radi o fizičkom licu koje nema prebivalište na teritoriji Federacije obračunati i obustavljeni porez
na ostvareni dobitak plaća se prema sjedištu isplatioca"); st. 1 has none.

**Prebivalište.** The Pravilnik o poreznoj rezidentnosti (33/22, 89/22, 21/24) čl. 8 st. 1: "Mjesto prebivališta je
mjesto i adresa u kojem se lice nastani s namjerom da tamo stalno živi"; a place of stay is "mjesto boravka" (čl. 9
st. 1, "s namjerom da tamo privremeno živi"), which after 183 days counts as "stalno mjesto stanovanja" (čl. 9 st. 2),
not as prebivalište. A person who keeps a permanent home abroad and stays 200 days in the Federation is domiciled abroad.

**The reading.** `Reading.text`: st. 1 governs every resident under čl. 2 st. 3, as it says (7/13 inserted "iz člana 2.
stav (3) ovoga Zakona", tač. 2 included). `Reading.fbihDomicile`: st. 1 read as governing only taxpayers with a
prebivalište in the Federation, leaving the others to the bylaws (the place rule read as a rule on which Federation
budget the revenue belongs to, which has nothing to say for a place outside the Federation); the duty is then meetable
(`fbihDomicile_meetable`). The finding rests on the first reading.

Modelling choices.
* **A place** is a municipality of the Federation by its code of tač. 12.2 (`Place.fbih`) or a place outside the
  Federation (`Place.rsBd` for the Republika Srpska and Brčko District, `Place.abroad`); `Place.InFbih` is a
  municipality whose code is in the list.
* **The conduct** is a payment order for the tax: the cantonal budget whose public revenue account it names (one of
  the ten of tač. 12.1.2, as tač. 3.3.10 sends income tax "u korist računa javnih prihoda kantonalnog budžeta") and
  the municipality code it carries. The account numbers are not modelled (12.1 was not compared with the amending acts).
* **Complying**: the order uses an account and a code of the rulebook (tač. 10.2 fields 6 and 14, 10.1), and its
  code names the taxpayer's place of prebivalište (čl. 37 st. 1, as tač. 3.3.10 carries a place).
-/

namespace BihLaw.Findings.Bih0608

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

/-- A place of prebivalište (or of a municipality a code names). -/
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

/-- A payment order for income tax: the canton whose budget's public revenue account it names (tač. 12.1.2, ten
cantonal budgets) and the municipality code it carries (field 14). -/
structure PaymentOrder where
  canton : Nat
  code : Nat

/-- What a payment order of income tax can be (tač. 10.1, 10.2 fields 6 and 14, 3.3.10): an account of a cantonal
budget of the rulebook and a code of tač. 12.2. -/
def PaymentOrder.Allowed (o : PaymentOrder) : Prop :=
  1 ≤ o.canton ∧ o.canton ≤ 10 ∧ o.code ∈ codes

/-- The order pays by the place `p`: its code names `p` (every code names a municipality of the Federation). -/
def PaymentOrder.ByPlace (o : PaymentOrder) (p : Place) : Prop := Place.fbih o.code = p

/-- No allowed payment order pays by a place outside the Federation. -/
theorem not_byPlace_of_not_fbih {p : Place} (hp : ∀ c, p ≠ .fbih c) (o : PaymentOrder) : ¬ o.ByPlace p :=
  fun h => hp o.code h.symm

/-- A place of the Federation can always be paid by: an order to canton 1's budget with its code. -/
theorem meetable_of_inFbih {p : Place} (h : p.InFbih) : ∃ o : PaymentOrder, o.Allowed ∧ o.ByPlace p := by
  obtain ⟨c, hc, hmem⟩ := h
  exact ⟨⟨1, c⟩, ⟨Nat.le_refl 1, (by decide : (1 : Nat) ≤ 10), hmem⟩, hc.symm⟩

/-- One employee's income tax on salary for one tax period, with the facts čl. 2 st. 3 and čl. 37 st. 1 test. -/
structure Employee where
  /-- The place of the taxpayer's prebivalište (čl. 2 st. 3 tač. 1 and 3: in the Federation; čl. 37 st. 1). -/
  domicile : Place
  /-- Days stayed on the territory of the Federation in the tax period, with or without breaks (čl. 2 st. 3 tač. 2). -/
  daysInFbih : Nat
  /-- Earns income from the Federation's or the State's budget for employment outside the Federation (tač. 3). -/
  budgetPaidAbroad : Bool
  /-- The tax is on income from employment and determined under čl. 27. -/
  byArticle27 : Bool
  /-- A person čl. 3 exempts from the tax (st. 1 tač. 1–7, st. 2). -/
  exemptArt3 : Bool

/-- Čl. 2 st. 3: a resident under tač. 1, 2 or 3 (alternatives: who "smatra se" resident). -/
def residentArt2_3 (s : Employee) : Prop :=
  s.domicile.InFbih ∨ 183 ≤ s.daysInFbih ∨ (s.domicile.InFbih ∧ s.budgetPaidAbroad = true)

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- Čl. 3 st. 1 ("Obavezi obračunavanja i plaćanja poreza na dohodak ne podliježu sljedeća fizička lica …") and st. 2
("Oporezivanju ne podliježu fizička lica - rezidenti Federacije koja se nalaze u radnom odnosu sa Uredom visokog
predstavnika …"). -/
def exemption : Exception Employee :=
  { source := src "čl. 3", holds := fun s => s.exemptArt3 = true }

/-- Which taxpayers čl. 37 st. 1 governs. -/
inductive Reading where
  /-- as written: every resident under čl. 2 st. 3 -/
  | text
  /-- only residents with a prebivalište in the Federation -/
  | fbihDomicile
  deriving DecidableEq

/-- Čl. 37 st. 1: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav (3) ovoga
Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog obveznika."

Conditions encoded: the tax on salary determined under čl. 27, of a resident under čl. 2 st. 3 (tač. 1, 2 or 3);
on `Reading.fbihDomicile` also a prebivalište in the Federation. Exception: čl. 3.

Complying (conduct: the payment order, by the employer or the taxpayer, čl. 27 st. 2): an order the rulebook allows
(an account of a cantonal budget, tač. 3.3.10, 10.2 field 6; a code of tač. 12.2, field 14) whose code names the
taxpayer's place of prebivalište. -/
def payAt (r : Reading) : Norm Employee PaymentOrder :=
  { source := src "čl. 37 st. 1",
    scope := fun s => s.byArticle27 = true ∧ residentArt2_3 s ∧ (r = .fbihDomicile → s.domicile.InFbih),
    exceptions := [exemption],
    deontic := .duty fun s o => o.Allowed ∧ o.ByPlace s.domicile }

/-- The paragraph on the reading the finding rests on. -/
def pay : Norm Employee PaymentOrder := payAt .text

/-- The witness: a citizen of Bosnia and Herzegovina whose prebivalište is in Germany (the person keeps a home there; not a
foreign national, so outside čl. 37 st. 2, and not domiciled in the Republika Srpska or Brčko, so no resident under
čl. 2 st. 4), employed on a building site of a company seated in Tuzla, who stays in the Federation 200 days of the
tax period. The person is a resident under čl. 2 st. 3 tač. 2; the employer withholds the advance under čl. 27. -/
def witness : Employee :=
  { domicile := .abroad 1, daysInFbih := 200, budgetPaidAbroad := false, byArticle27 := true, exemptArt3 := false }

/-- The witness in words: st. 1 governs the tax on the salary (a čl. 2 st. 3 resident, tax under čl. 27, no čl. 3
exemption), and asks for it to be paid by the place of prebivalište, in Germany. A payment order of income tax carries
one of the 79 codes of tač. 12.2, each a municipality of the Federation, so no order pays by that place. -/
theorem defect : ImpossibleDuty pay := by
  refine (impossibleDuty_iff (n := pay) rfl).2 ⟨witness, ⟨⟨rfl, Or.inr (Or.inl (by decide)), fun h => nomatch h⟩, ?_⟩, ?_⟩
  · intro e he hh
    simp only [pay, payAt, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion (hh : witness.exemptArt3 = true)
  · intro o ⟨_, hb⟩
    exact not_byPlace_of_not_fbih (fun c h => Place.noConfusion h) o hb

/-- Read as governing only taxpayers with a prebivalište in the Federation, the paragraph can be met in every
situation it governs (`meetable_of_inFbih`). -/
theorem fbihDomicile_meetable : ¬ ImpossibleDuty (payAt .fbihDomicile) :=
  not_impossibleDuty_of_meetable (n := payAt .fbihDomicile) rfl fun _ ⟨⟨_, _, hd⟩, _⟩ =>
    meetable_of_inFbih (hd rfl)

end BihLaw.Findings.Bih0608
