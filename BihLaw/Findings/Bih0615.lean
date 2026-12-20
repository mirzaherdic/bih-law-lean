import BihLaw.Defects

/-!
# BIH-0615: profit tax a non-resident legal person pays itself on the sale of real estate in the Federation (Zakon o porezu na dobit čl. 39 st. 3): the payment order takes "šifra općine prema sjedištu pravnog lica" (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH tač. 3.1.4), and a seat abroad has no code

The Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji
Bosne i Hercegovine (Službene novine Federacije BiH 54/20 … 84/26, the Tax Administration's unofficial consolidation
to 84/26 in `corpus/`, MH-688, MH-691; tač. 1, 3.1 and 12.2 are word for word 54/20: tač. 1 and 12.2 by `meta.json`,
tač. 3.1 as read on the Tax Administration's copy of 54/20 in MH-694, `meta.json` not listing it, MH-696), read with the Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20; in `corpus/` as
articles, without norms) and the Pravilnik o primjeni Zakona o porezu na dobit (88/16 … 39/26). The rulebook's
entries are its points: `čl. 3.1 st. 4` is tačka 3.1.4. Formalized in MH-694.

**The duty.** Tač. 3.1.4: "Prihodi iz tačke 3.1.2. rbr 10. i 11. ovog pravilnika uplaćuju se u korist računa javnih
prihoda kantonalnog budžeta, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." Tač. 3.1.2: "10.
Porez na dobit 711211 11. Porez po odbitku 711212"; tač. 3.1.1: "Porez na dobit obračunava se i plaća u skladu sa
Zakonom o porezu na dobit". The federal kinds (rbr 1–9, tač. 3.1.3) are paid by the legal persons the table of tač.
3.1.5 lists by activity (banking, insurance, energy, post and telecommunications, gambling, holding and fund
activities); every other profit tax is rbr 10 or 11. "Pravno lice" is the legal person whose tax is paid: for the
withholding tax a resident payer pays, the payer; here the seller, who pays itself.

**What paying makes possible.** "Sastavni dio ovog pravilnika jesu šifre općina i organizacioni kodovi federalnih
budžetskih korisnika." (tač. 1.4); "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za
plaćanje u skladu sa odredbama ovog pravilnika." (tač. 10.1); field 6: "Podnosilac platnog naloga upisuje jedan od
brojeva računa javnih prihoda koji su sastavni dio ovog pravilnika", field 14: "Prilikom uplate pojedinih vrsta javnih
prihoda, lice upisuje šifre općina koje su sastavni dio ovog pravilnika." (tač. 10.2). A payment from abroad needs the
same fields (tač. 10.4.1, 10.4.2 "polje 14 (Općina), 3 cifre", 10.4.4). The codes (tač. 12.2) are 79, each listed
under one of the ten cantons: every code names a municipality or city of the Federation.

**The situation the law creates.** Zakon o porezu na dobit čl. 5 st. 2: "Nerezidentom se smatra pravno lice čije je
sjedište van granica Bosne i Hercegovine i/ili čije se mjesto stvarne uprave i nadzora poslovanja nalazi van granica
Bosne i Hercegovine."; čl. 3 st. 4: "Obveznik je i nerezident na osnovu ostvarenog prihoda od rezidenta Federacije.";
čl. 39 st. 1: "Oporezivim prihodom nerezidenta smatra se i prihod koji ostvari nerezidentno pravno lice od
rezidentnog pravnog lica ili drugog nerezidentnog lica na teritoriji Federacije na osnovu prodaje ili prijenosa, uz
naknadu, za nepokretnu imovinu, … ako ugovorima o izbjegavanju dvostrukog oporezivanja nije drugačije propisano.";
čl. 39 st. 3: "Nerezident – primalac prihoda iz stava (1) ovog člana dužan je nadležnoj organizacionoj jedinici
Porezne uprave, u općini na čijoj se teritoriji nalazi nepokretna imovina, … samostalno ili putem punomoćnika
određenog u skladu sa posebnim propisima podnijeti poreznu prijavu i izvršiti uplatu u roku 30 dana od dana
ostvarivanja prihoda." The Pravilnik o primjeni counts the sale of "nepokretne imovine na teritoriju Federacije" (čl.
63 st. 4 tač. a) under the withholding tax (čl. 63 st. 1: "… predstavlja osnovicu poreza po odbitku"); its return
(Obrazac POD 819, čl. 115 st. 2) names "općina i kanton u kojoj se imovina nalazi", but it gives no code or account
for the payment.

**Why no conduct complies.** For a non-resident seated abroad that pays the tax itself, the code the point asks for
names its seat abroad; every code of tač. 12.2 names a municipality of the Federation, and field 14 takes no other.
The law's own place, the municipality of the property, is where the return is filed (čl. 39 st. 3); the point does not
take it up.

**The reading.** `Reading.text`: the point governs every payment of rbr 10 and 11, as it says. `Reading.fbihSeat`: it
governs only legal persons seated in the Federation, leaving non-residents unregulated; it is then meetable
(`fbihSeat_meetable`), and the case is a gap rather than an impossible duty. The finding rests on the first reading;
a code by the property's municipality (by analogy to čl. 39 st. 3) or by the buyer's seat is what the point does not
say.

Modelling choices.
* **A place** is a municipality of the Federation by its code of tač. 12.2 (`Place.fbih`), a place in the Republika
  Srpska or Brčko District (`Place.rsBd`), or a place outside Bosnia and Herzegovina (`Place.abroad`).
* **The conduct** is the payment order: the canton whose budget's public revenue account it names (tač. 3.1.4, ten
  cantonal budgets) and the code in field 14. Account numbers are not modelled.
* **Complying**: the order uses an account and a code of the rulebook (fields 6 and 14, tač. 10.1), and its code names
  the seat of the legal person whose tax is paid.
* **The treaty proviso** of čl. 39 st. 1 is a fact of the witness (`treatyOtherwise := false`): no treaty is in
  `corpus/`, and the witness is a seller from a state whose treaty, if any, does not take the gain away from the
  Federation.
-/

namespace BihLaw.Findings.Bih0615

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

/-- A place: of a seat, or of real estate. -/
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

/-- A place outside Bosnia and Herzegovina. -/
def Place.IsAbroad (p : Place) : Prop := ∃ i, p = .abroad i

/-- A payment order of profit tax: the canton whose budget's public revenue account it names and the code in field 14. -/
structure PaymentOrder where
  canton : Nat
  code : Nat

/-- What the order can be (tač. 10.1, 10.2 fields 6 and 14, 3.1.4): an account of a cantonal budget and a code of
tač. 12.2. -/
def PaymentOrder.Allowed (o : PaymentOrder) : Prop :=
  1 ≤ o.canton ∧ o.canton ≤ 10 ∧ o.code ∈ codes

/-- The order's code names the place `p` (every code names a municipality of the Federation). -/
def PaymentOrder.ByPlace (o : PaymentOrder) (p : Place) : Prop := Place.fbih o.code = p

theorem not_byPlace_of_not_fbih {p : Place} (hp : ∀ c, p ≠ .fbih c) (o : PaymentOrder) : ¬ o.ByPlace p :=
  fun h => hp o.code h.symm

theorem meetable_of_inFbih {p : Place} (h : p.InFbih) : ∃ o : PaymentOrder, o.Allowed ∧ o.ByPlace p := by
  obtain ⟨c, hc, hmem⟩ := h
  exact ⟨⟨1, c⟩, ⟨Nat.le_refl 1, (by decide : (1 : Nat) ≤ 10), hmem⟩, hc.symm⟩

/-- One payment of profit tax, with the facts tač. 3.1.4 and the Zakon o porezu na dobit test. -/
structure Payment where
  /-- The payment is of a revenue of tač. 3.1.2 rbr 10 or 11 (711211, 711212). -/
  cantonalRevenue : Bool
  /-- The seat of the legal person whose tax is paid. -/
  taxpayerSeat : Place
  /-- The place of its effective management and supervision (Zakon o porezu na dobit čl. 5). -/
  management : Place
  /-- The tax is on the proceeds of selling real estate lying at this place (čl. 39 st. 1). -/
  property : Place
  /-- The buyer is a resident legal person (čl. 39 st. 1). -/
  buyerResident : Bool
  /-- A double taxation treaty provides otherwise (čl. 39 st. 1, the proviso). -/
  treatyOtherwise : Bool
  /-- The seller files and pays the tax itself, without a proxy (čl. 39 st. 3, "samostalno"). -/
  selfPays : Bool

/-- Which payments the point governs. -/
inductive Reading where
  /-- as written: every payment of rbr 10 and 11 -/
  | text
  /-- only for legal persons seated in the Federation -/
  | fbihSeat
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- Tač. 3.1.4: "Prihodi iz tačke 3.1.2. rbr 10. i 11. ovog pravilnika uplaćuju se u korist računa javnih prihoda
kantonalnog budžeta, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica."

Conditions encoded: a payment of a revenue of tač. 3.1.2 rbr 10 or 11; on `Reading.fbihSeat` also a legal person
seated in the Federation. No exception is written. Complying: an order the rulebook allows (fields 6 and 14) whose
code names the seat of the legal person whose tax is paid. -/
def seatCodeAt (r : Reading) : Norm Payment PaymentOrder :=
  { source := src "čl. 3.1 st. 4",
    scope := fun s => s.cantonalRevenue = true ∧ (r = .fbihSeat → s.taxpayerSeat.InFbih),
    deontic := .duty fun s o => o.Allowed ∧ o.ByPlace s.taxpayerSeat }

/-- The point on the reading the finding rests on. -/
def seatCode : Norm Payment PaymentOrder := seatCodeAt .text

/-- Zakon o porezu na dobit čl. 5 st. 2, čl. 39 st. 1 and 3: a non-resident (seat or management outside Bosnia and
Herzegovina) taxed on the proceeds of real estate in the Federation sold to a resident, no treaty providing otherwise,
which files and pays the tax itself. -/
def sellerPaysArt39 (s : Payment) : Prop :=
  (s.taxpayerSeat.IsAbroad ∨ s.management.IsAbroad) ∧ s.property.InFbih ∧ s.buyerResident = true ∧
    s.treatyOtherwise = false ∧ s.selfPays = true

/-- The witness: a wholesale trading company seated and managed in Austria, with no business unit in the Federation,
sells a building in Mostar (code 180) to a resident company and files the return and pays the tax on the proceeds
itself within 30 days; the payment is cantonal profit-tax revenue (711212, the seller's activity being none of the
table of tač. 3.1.5). -/
def witness : Payment :=
  { cantonalRevenue := true, taxpayerSeat := .abroad 1, management := .abroad 1, property := .fbih 180,
    buyerResident := true, treatyOtherwise := false, selfPays := true }

/-- The witness owes the tax under čl. 39 and pays it itself. -/
theorem witness_art39 : sellerPaysArt39 witness :=
  ⟨Or.inl ⟨1, rfl⟩, ⟨180, rfl, by decide⟩, rfl, rfl, rfl⟩

/-- The witness in words: tač. 3.1.4 governs the payment (revenue of rbr 11) and asks for the code of the municipality of
the seat of the legal person whose tax it is; the seller is seated in Austria, and every code of tač. 12.2 names a
municipality of the Federation, so no order the rulebook allows carries it. -/
theorem defect : ImpossibleDuty seatCode := by
  refine (impossibleDuty_iff (n := seatCode) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => nomatch h⟩, ?_⟩
  intro o ⟨_, hb⟩
  exact not_byPlace_of_not_fbih (fun c h => Place.noConfusion h) o hb

/-- Read as governing only legal persons seated in the Federation, the point can be met in every situation it governs. -/
theorem fbihSeat_meetable : ¬ ImpossibleDuty (seatCodeAt .fbihSeat) :=
  not_impossibleDuty_of_meetable (n := seatCodeAt .fbihSeat) rfl fun _ ⟨⟨_, hp⟩, _⟩ =>
    meetable_of_inFbih (hp rfl)

/-- The code the law's own place would give exists: the property lies in Mostar, a municipality of the Federation. The
point does not ask for it. -/
theorem property_has_code : witness.property.InFbih := ⟨180, rfl, by decide⟩

end BihLaw.Findings.Bih0615
