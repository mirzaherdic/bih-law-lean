import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0608, cross-check (MH-693)

Second formalization, written without reading `BihLaw.Findings.Bih0608` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-693 (`scripts/show.py finding BIH-0608 --blind`) and
the text in `corpus/fbih/zakon-o-porezu-na-dohodak/` (10/08, 9/10, 44/11, 7/13, 65/13),
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26; tač. 1, 3.3.1–3.3.11, 12.2 and 13 are word for word
54/20, its `meta.json`) and `corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dohodak/`.

The payment-order model (municipality codes of tač. 12.2, accounts, `placeOfCode`) is also used by
`BihLaw.Findings.Bih0609CrossCheck`.

**The duty** (Zakon o porezu na dohodak):

* čl. 37 st. 1: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav (3) ovoga
  Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog
  obveznika."
* čl. 2 st. 3: "Rezidentom Federacije, u smislu ovog Zakona, smatra se fizičko lice koje: 1) ima prebivalište na
  teritoriji Federacije, 2) na teritoriji Federacije neprekidno ili sa prekidima boravi 183 ili više dana u bilo
  kojem poreznom periodu, 3) ima prebivalište u Federaciji a na osnovu obavljanja nesamostalne djelatnosti van
  područja Federacije ostvaruje prihode iz federalnog budžeta i/ili budžeta Bosne i Hercegovine." Three
  alternatives ('ili' by the list); tač. 3 needs a domicile in the Federation, so it is inside tač. 1.
* čl. 2 st. 4: "Izuzetno, rezidentima Federacije smatraju se i fizička lica-povratnici koji su ostvarili povratak na
  područje Republike Srpske i/ili Brčko Distrikta kao i druga fizička lica koja imaju prebivalište na području
  Republike Srpske i/ili Brčko Distrikta a koja ostvaruju dohodak od nesamostalne djelatnosti kod poslodavaca koji
  imaju sjedište na području Federacije."
* čl. 37 st. 2: the same tax of residents "iz člana 2. stav (4)" and of "strani državljani" "plaća se prema mjestu
  gdje se nalazi sjedište poslodavca, odnosno isplatioca naknade za rad". The text does not say st. 2 prevails over
  st. 1 where both apply; it is written here as an `Exception` to st. 1 all the same, the narrower reading of
  st. 1 (the witness must fall outside st. 2, as the claim's situation does).
* čl. 27 st. 1 and 2: the advance on salary tax "obračunava se i obustavlja pri svakoj isplati plaće … a uplaćuje se
  istog dana ili prvog dana po izvršenoj isplati"; "Obračun, obustavu i uplatu … vrši poslodavac ili sam obveznik
  poreza." The duty to pay binds whoever pays; "plaća se" fixes where.

**What the legal order makes possible** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u
FBiH, 54/20; its points are cited as the corpus does, `čl. 3.3 st. 10` for tač. 3.3.10):

* tač. 1.2: public revenues are those paid "na depozitne račune propisane ovim pravilnikom"; tač. 1.4: "Sastavni dio
  ovog pravilnika jesu šifre općina i organizacioni kodovi federalnih budžetskih korisnika."
* tač. 10.1: "Svi obveznici uplate javnih prihoda u Federaciji dužni su ispuniti nalog za plaćanje u skladu sa
  odredbama ovog pravilnika." tač. 10.2 field 6: "Podnosilac platnog naloga upisuje jedan od brojeva računa javnih
  prihoda koji su sastavni dio ovog pravilnika."; field 14: "Prilikom uplate pojedinih vrsta javnih prihoda, lice
  upisuje šifre općina koje su sastavni dio ovog pravilnika."; field 11: "Vrsta javnih prihoda propisana ovim
  pravilnikom".
* tač. 3.3.2 no. 1: "Porez na dohodak od nesamostalne djelatnosti 716111"; tač. 3.3.3: the tax on income under
  čl. 10 of the law.
* tač. 3.3.10: "Prihodi iz tačke 3.3.2. ovog pravilnika uplaćuju se u korist računa javnih prihoda kantonalnog
  budžeta, a u platni nalog se unosi šifra općine prema prebivalištu/boravištu fizičkog lica. Izuzetno, kod uplate
  poreza na dohodak fizičkih lica koji imaju prebivalište izvan teritorije Federacije u platni nalog se unosi šifra
  općine isplatioca."
* tač. 12.2: the municipality codes, 79 municipalities and cities under the ten cantons (`sifreOpcina`, copied
  row by row, names as printed, 'Dobrezići 050' included).

And the other bylaw: Pravilnik o primjeni Zakona o porezu na dohodak (48/21 … 62/26) čl. 28 st. 3 "Uplata akontacije
poreza na dohodak od nesamostalne djelatnosti vrši se prema općini prebivališta poreznog obveznika." and st. 4
"Ukoliko porezni obveznik nema prebivalište u Federaciji, uplata akontacije … vrši se prema sjedištu poslodavca."

**What complying means.** The tax is paid by a payment order (`Order`): its revenue kind is 716111, its account is
one of the rulebook's (field 6: the model has only rulebook accounts), its municipality field holds a code
(field 14). The place an order pays to is the one its code names in tač. 12.2 (`placeOfCode`), with the account of
that municipality's canton's budget (tač. 3.3.10, first sentence). Paying "prema mjestu prebivališta" is an order
whose place is the taxpayer's domicile (`PaysByDomicile`). Every code of tač. 12.2 names a municipality of the
Federation (`placeOfCode_federation`), so an order can pay by the domicile only when the domicile is one of them.

**The defect.** A BiH citizen domiciled abroad, not a returnee, who stays 200 days in the Federation in the tax
period and earns a salary from an employer seated in the Federation, the tax determined under čl. 27: a resident
under čl. 2 st. 3 tač. 2, neither a čl. 2 st. 4 resident nor a foreign national, so čl. 37 st. 1 governs and st. 2
does not. No order pays by a domicile abroad (`defect`); every taxpayer st. 1 governs whose domicile is outside the
Federation is a case (`impossibleAt_of_domicile_outside`). The orders the bylaws prescribe for them (the payer's
municipality, the employer's seat) are possible and do not comply (`employer_seat_order_not_compliant`); a taxpayer
domiciled in the Federation can comply (`domiciled_in_federation_meetable`).

**Reading.** 'prebivalište' is the domicile, not the residence (boravište): the law names only the domicile in
st. 1 and both in čl. 2 st. 5, and tač. 3.3.10 names both and, for a domicile outside the Federation, neither. A
payment to the residence's municipality (where the taxpayer stays the 183 days) is not a payment by domicile.
-/

namespace BihLaw.Findings.Bih0608CrossCheck

open BihLaw

/-! ## The payment order (Pravilnik o načinu uplate, 54/20) -/

/-- The ten cantons under which tač. 12.2 lists the municipalities. -/
inductive Canton where
  | unskoSanski | posavski | tuzlanski | zenickoDobojski | bosanskoPodrinjski
  | srednjobosanski | hercegovackoNeretvanski | zapadnoHercegovacki | sarajevo | kanton10
  deriving Repr, DecidableEq

/-- tač. 12.2 "Šifre općina": municipality, its canton, its code; as printed. -/
def sifreOpcina : List (String × Canton × Nat) :=
  [ ("Bihać", .unskoSanski, 3), ("Bosanska Krupa", .unskoSanski, 8), ("Bosanski Petrovac", .unskoSanski, 11),
    ("Cazin", .unskoSanski, 19), ("Ključ", .unskoSanski, 48), ("Sanski Most", .unskoSanski, 76),
    ("Velika Kladuša", .unskoSanski, 97), ("Bužim", .unskoSanski, 124),
    ("Orašje", .posavski, 68), ("Odžak", .posavski, 66), ("Domaljevac-Šamac", .posavski, 12),
    ("Banovići", .tuzlanski, 1), ("Gračanica", .tuzlanski, 35), ("Gradačac", .tuzlanski, 36),
    ("Kalesija", .tuzlanski, 44), ("Kladanj", .tuzlanski, 47), ("Čelić", .tuzlanski, 56),
    ("Lukavac", .tuzlanski, 57), ("Srebrenik", .tuzlanski, 85), ("Tuzla", .tuzlanski, 94),
    ("Živinice", .tuzlanski, 106), ("Doboj-Istok", .tuzlanski, 128), ("Sapna", .tuzlanski, 138),
    ("Teočak", .tuzlanski, 142),
    ("Breza", .zenickoDobojski, 16), ("Kakanj", .zenickoDobojski, 43), ("Maglaj", .zenickoDobojski, 60),
    ("Olovo", .zenickoDobojski, 67), ("Tešanj", .zenickoDobojski, 90), ("Vareš", .zenickoDobojski, 96),
    ("Visoko", .zenickoDobojski, 98), ("Zavidovići", .zenickoDobojski, 102), ("Zenica", .zenickoDobojski, 103),
    ("Žepče", .zenickoDobojski, 105), ("Doboj-Jug", .zenickoDobojski, 132), ("Usora", .zenickoDobojski, 25),
    ("Goražde", .bosanskoPodrinjski, 33), ("Foča", .bosanskoPodrinjski, 134), ("Pale", .bosanskoPodrinjski, 136),
    ("Bugojno", .srednjobosanski, 17), ("Busovača", .srednjobosanski, 18), ("Donji Vakuf", .srednjobosanski, 26),
    ("Dobrezići", .srednjobosanski, 50), ("Fojnica", .srednjobosanski, 30), ("Gornji Vakuf", .srednjobosanski, 34),
    ("Jajce", .srednjobosanski, 42), ("Kiseljak", .srednjobosanski, 46), ("Kreševo", .srednjobosanski, 51),
    ("Novi Travnik", .srednjobosanski, 65), ("Travnik", .srednjobosanski, 91), ("Vitez", .srednjobosanski, 100),
    ("Čapljina", .hercegovackoNeretvanski, 21), ("Čitluk", .hercegovackoNeretvanski, 23),
    ("Grad Mostar", .hercegovackoNeretvanski, 180), ("Jablanica", .hercegovackoNeretvanski, 41),
    ("Konjic", .hercegovackoNeretvanski, 49), ("Neum", .hercegovackoNeretvanski, 107),
    ("Prozor-Rama", .hercegovackoNeretvanski, 73), ("Ravno", .hercegovackoNeretvanski, 207),
    ("Stolac", .hercegovackoNeretvanski, 86),
    ("Široki Brijeg", .zapadnoHercegovacki, 54), ("Grude", .zapadnoHercegovacki, 37),
    ("Ljubuški", .zapadnoHercegovacki, 59), ("Posušje", .zapadnoHercegovacki, 70),
    ("Hadžići", .sarajevo, 38), ("Ilijaš", .sarajevo, 40), ("Centar", .sarajevo, 77), ("Ilidža", .sarajevo, 78),
    ("Novo Sarajevo", .sarajevo, 79), ("Vogošća", .sarajevo, 80), ("Novi Grad", .sarajevo, 108),
    ("Stari Grad", .sarajevo, 109), ("Trnovo", .sarajevo, 93),
    ("Livno", .kanton10, 55), ("Tomislavgrad", .kanton10, 28), ("Kupres", .kanton10, 52),
    ("Glamoč", .kanton10, 32), ("Bosansko Grahovo", .kanton10, 13), ("Drvar", .kanton10, 27) ]

/-- tač. 12.2 lists 79 municipalities and cities. -/
theorem sifreOpcina_length : sifreOpcina.length = 79 := by decide

/-- A taxpayer's domicile: a municipality of the Federation (by its name in tač. 12.2), or a place outside the
Federation. -/
inductive Place where
  | federation (municipality : String)
  | republikaSrpska
  | brcko
  | abroad
  deriving Repr, DecidableEq

/-- An account of the rulebook (field 6 allows no other): a cantonal budget's public revenue account
(tač. 3.3.10, the accounts of tač. 12.1.2), or any other account of the rulebook (by its number). -/
inductive Account where
  | cantonalBudget (k : Canton)
  | otherRulebookAccount (n : Nat)
  deriving Repr, DecidableEq

/-- A payment order (tač. 10.2): field 11 (revenue kind), field 6 (account), field 14 (municipality code). -/
structure Order where
  revenueKind : Nat
  account : Account
  municipality : Nat
  deriving Repr, DecidableEq

/-- The place, and its canton, that a municipality code names in tač. 12.2 (none for a number not in it). -/
def placeOfCode (code : Nat) : Option (Place × Canton) :=
  match sifreOpcina.find? (fun e => e.2.2 == code) with
  | some (m, k, _) => some (.federation m, k)
  | none => none

/-- **Every code of tač. 12.2 names a municipality of the Federation.** -/
theorem placeOfCode_federation {code : Nat} {p : Place} {k : Canton} (h : placeOfCode code = some (p, k)) :
    ∃ m, p = .federation m := by
  unfold placeOfCode at h
  split at h
  · cases h; exact ⟨_, rfl⟩
  · cases h

/-- The order pays the tax by the place `p` (tač. 3.3.10, first sentence, with field 14 read on tač. 12.2): its code
names `p`, and its account is the budget of `p`'s canton. -/
def PaysBy (p : Place) (o : Order) : Prop :=
  ∃ k, placeOfCode o.municipality = some (p, k) ∧ o.account = .cantonalBudget k

/-- No order pays by a place outside the Federation. -/
theorem not_paysBy_outside {p : Place} (hp : ∀ m, p ≠ .federation m) (o : Order) : ¬ PaysBy p o := by
  intro ⟨k, hc, _⟩
  obtain ⟨m, hm⟩ := placeOfCode_federation hc
  exact hp m hm

/-! ## The duty (Zakon o porezu na dohodak čl. 37 st. 1) -/

/-- A natural person earning income in a tax period, as čl. 2 and čl. 37 st. 1 and 2 need it. -/
structure Situation where
  /-- "prebivalište" -/
  domicile : Place
  /-- days stayed in the Federation in the tax period ("boravi 183 ili više dana", čl. 2 st. 3 tač. 2) -/
  daysInFederation : Nat
  /-- "fizička lica-povratnici koji su ostvarili povratak na područje Republike Srpske i/ili Brčko Distrikta" -/
  returneeToRSorBrcko : Bool
  /-- "strani državljani" (čl. 37 st. 2) -/
  foreignNational : Bool
  /-- "dohodak od nesamostalne djelatnosti" -/
  employmentIncome : Bool
  /-- "kod poslodavaca koji imaju sjedište na području Federacije" -/
  employerSeatInFederation : Bool
  /-- the tax "utvrđen u skladu sa članom 27." -/
  determinedUnderCl27 : Bool

/-- čl. 2 st. 3: domicile in the Federation (tač. 1, and tač. 3 inside it), or 183 days' stay (tač. 2). -/
def Resident23 (s : Situation) : Prop :=
  (∃ m, s.domicile = .federation m) ∨ 183 ≤ s.daysInFederation

/-- čl. 2 st. 4, read broadly (the employer condition only for those domiciled in the RS or Brčko). -/
def Resident24 (s : Situation) : Prop :=
  s.returneeToRSorBrcko = true ∨
    ((s.domicile = .republikaSrpska ∨ s.domicile = .brcko) ∧ s.employmentIncome = true ∧
      s.employerSeatInFederation = true)

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- čl. 37 st. 2 as an exception to st. 1: the tax of čl. 2 st. 4 residents and of foreign nationals is paid by
the employer's seat. -/
def st2 : Exception Situation :=
  { source := zpd "čl. 37 st. 2", holds := fun s => Resident24 s ∨ s.foreignNational = true }

/-- Complying with čl. 37 st. 1: an order of revenue kind 716111 (tač. 3.3.2 no. 1) paying by the domicile. -/
def Compliant (s : Situation) (o : Order) : Prop :=
  o.revenueKind = 716111 ∧ PaysBy s.domicile o

/-- čl. 37 st. 1. Conditions: salary tax ("nesamostalne djelatnosti"), of a čl. 2 st. 3 resident, determined under
čl. 27; exception: st. 2. -/
def st1 : Norm Situation Order :=
  { source := zpd "čl. 37 st. 1"
    scope := fun s => Resident23 s ∧ s.employmentIncome = true ∧ s.determinedUnderCl27 = true
    exceptions := [st2]
    deontic := .duty Compliant }

/-- Every taxpayer čl. 37 st. 1 governs whose domicile is outside the Federation is a case. -/
theorem impossibleAt_of_domicile_outside (s : Situation) (ha : st1.applies s)
    (hp : ∀ m, s.domicile ≠ .federation m) : ImpossibleDutyAt st1 s :=
  ⟨ha, fun o ⟨_, hpay⟩ => not_paysBy_outside hp o hpay⟩

/-- The witness: a BiH citizen domiciled abroad, not a returnee, 200 days in the Federation, salary from an
employer seated in the Federation, the tax determined under čl. 27. A resident by čl. 2 st. 3 tač. 2; not under
čl. 2 st. 4 (no domicile in the RS or Brčko) nor a foreign national, so st. 2 does not take the case. -/
def witness : Situation :=
  { domicile := .abroad, daysInFederation := 200, returneeToRSorBrcko := false, foreignNational := false,
    employmentIncome := true, employerSeatInFederation := true, determinedUnderCl27 := true }

theorem witness_applies : st1.applies witness := by
  refine ⟨⟨Or.inr (by decide), rfl, rfl⟩, ?_⟩
  intro e he
  simp only [st1, List.mem_singleton] at he
  subst he
  simp [st2, Resident24, witness]

/-- čl. 37 st. 1 is an impossible duty: the salary tax of a resident by 183 days' stay domiciled abroad cannot be
paid by the place of domicile. -/
theorem defect : ImpossibleDuty st1 :=
  ⟨witness, impossibleAt_of_domicile_outside witness witness_applies (fun _ h => by cases h)⟩

/-- The order the bylaws prescribe for such a taxpayer (tač. 3.3.10 second sentence, Pravilnik o primjeni čl. 28
st. 4): the payer's, i.e. the employer's, municipality, here Centar (077) with the budget of Kanton Sarajevo. It is
an order the rulebook allows, and it does not comply with čl. 37 st. 1. -/
def employerSeatOrder : Order :=
  { revenueKind := 716111, account := .cantonalBudget .sarajevo, municipality := 77 }

theorem employerSeatOrder_paysBy : PaysBy (.federation "Centar") employerSeatOrder :=
  ⟨.sarajevo, by decide, rfl⟩

theorem employer_seat_order_not_compliant : ¬ Compliant witness employerSeatOrder :=
  fun ⟨_, h⟩ => not_paysBy_outside (fun _ h => by cases h) _ h

/-- Control: a resident domiciled in Bihać pays by domicile with code 003 and the budget of the Unsko-sanski
kanton, so the duty is not impossible for a domicile in the Federation. -/
def domiciledInBihac : Situation := { witness with domicile := .federation "Bihać" }

theorem domiciled_in_federation_meetable : ¬ ImpossibleDutyAt st1 domiciledInBihac := by
  intro ⟨_, hu⟩
  exact hu { revenueKind := 716111, account := .cantonalBudget .unskoSanski, municipality := 3 }
    ⟨rfl, .unskoSanski, by decide, rfl⟩

end BihLaw.Findings.Bih0608CrossCheck
