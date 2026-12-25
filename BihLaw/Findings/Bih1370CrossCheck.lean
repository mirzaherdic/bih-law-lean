import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1370, cross-check (MH-1321)

Second formalization, written without reading `BihLaw.Findings.Bih1370` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1321 and the texts in `corpus/`.

**Scope of both laws.** The cantonal law (čl. 1, čl. 2 st. 1 and 3) governs a намјештеник assigned to a post in a body of the
Canton, a city or a municipality of the Canton who does 'допунске послове основне дјелатности и послове помоћне дјелатности'.
The federal law (čl. 1, 3 and 6) governs the namještenici of the bodies 'Federacije …, kantona, grada i općina' who do the
jobs of the same two kinds. An employee of a body in Tuzlanski kanton falls under both.

**The cantonal clause on the federal law.** Čl. 109 st. 2: with the entry into force of 7/17 'на подручју Кантона се престаје
примјењивати Закон о намјештеницима у органима државне службе у Федерацији Босне и Херцеговине (… број: 49/05)'. It is written
below as `overrides`. A canton's law cannot take a federal law out of force, and the framework lets such a clause work only
within one legal order (`unsettled_of_order_ne`): the pair stays unsettled. The federal law yields to no cantonal law; its
čl. 79 told the cantons to repeal theirs.

**Why the federal class is the light one.** Čl. 53 st. 3 takes the severe breaches from the Zakon o državnoj službi u FBiH, whose čl. 55
st. 2 lists 'kršenje pravila radne discipline u državnoj službi' (tač. i) among the breaches of a civil servant, without a class. St. 2 of čl. 53 names this very case and calls it light: the
special words of the article prevail over its general reference, or the item of st. 2 would have no case. `bez_sukoba_ako_je_teska` proves what the other reading
gives: were the case severe under the federal law too, a cut of 10 % would be within its fine.
Čl. 52 ('utvrđene ovim ili drugim zakonom') lets other laws add breaches; it does not let them move one that čl. 53 classes, and
čl. 54 fixes the measures for the breaches 'iz člana 53.'.

**The cantonal rule reaches employees** through čl. 85 st. 1: the provisions on civil servants on 'дисциплинску одговорност, дисциплински
поступак и суспензију … на одговарајући начин се примјењују и на намјештенике …, ако овим законом за намјештенике није другачије прописано'.
Čl. 69 to 84 have no disciplinary rule for employees.

**Both laws make it a light breach**; they differ in the measures. Federal čl. 54 opens with 'mogu izreći sljedeće' and lists two for light
breaches; the list is closed, as disciplinary penalties are those the law names. So a cut in pay is not allowed there.
-/

namespace BihLaw.Findings.Bih1370CrossCheck

open BihLaw

def tkIzvor (clan : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону"
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article := clan }

def fbihIzvor (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := clan }

/-- Čl. 109 st. 2 of the cantonal law names the federal law on employees. -/
def tkIskljucuje (src : Source) : Prop :=
  src.act = "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"

/-- Where the body belongs. -/
inductive Tijelo where
  | federalno
  | kantonalno (kanton : String)
  | gradsko (kanton : String)
  | opcinsko (kanton : String)
  deriving Repr, DecidableEq

/-- Čl. 2 st. 1 of the cantonal law: bodies 'Кантона, града и општина на подручју Кантона'. -/
def Tijelo.uTK : Tijelo → Prop
  | .federalno => False
  | .kantonalno k | .gradsko k | .opcinsko k => k = "Tuzlanski"

/-- Whose jobs: 'dopunski poslovi osnovne djelatnosti', 'poslovi pomoćne djelatnosti', or those of a civil servant. -/
inductive Poslovi where
  | dopunski
  | pomocni
  | osnovneDjelatnosti
  deriving Repr, DecidableEq

/-- An employee leaves work during working hours. -/
structure Slucaj where
  tijelo : Tijelo
  poslovi : Poslovi
  /-- 'у складу са законом распоређено на одређено радно мјесто у том органу' (cantonal čl. 2 st. 3) -/
  rasporedjen : Bool
  /-- 'настале као резултат његове кривице' (cantonal čl. 59 st. 1) -/
  kriv : Bool
  /-- left work during working hours -/
  napustio : Bool
  /-- with the approval of the superior or the head of the body -/
  odobreno : Bool
  /-- the breach is one of a frequent series of light ones (cantonal čl. 59 st. 4 tač. л: then severe) -/
  ucestalo : Bool
  deriving Repr, DecidableEq

/-- Namještenik of the cantonal law: čl. 2 st. 1 and 3. -/
def Slucaj.tkNamjestenik (s : Slucaj) : Prop :=
  s.tijelo.uTK ∧ s.poslovi ≠ .osnovneDjelatnosti ∧ s.rasporedjen = true

/-- Namještenik of the federal law: čl. 1, 3 and 6 (every level of authority in the Federation). -/
def Slucaj.fbihNamjestenik (s : Slucaj) : Prop :=
  s.poslovi ≠ .osnovneDjelatnosti

/-- The class of a breach. -/
inductive Tezina where
  | laka
  | teska
  deriving Repr, DecidableEq

/-- Every measure and penalty of cantonal čl. 60 st. 1 and federal čl. 54. Reductions of pay in % of the basic pay and months. -/
inductive Mjera where
  | opomena
  | pismenaOpomena
  | javnaOpomena
  | umanjenjePlate (posto mjeseci : Nat)
  | suspenzijaUcescaNaOglasu (godina : Nat)
  | suspenzijaPovecanjaPlate (godina : Nat)
  | premjestajNaNizeMjesto
  | prestanakRadnogOdnosa
  deriving Repr, DecidableEq

/-- Federal čl. 54 tač. 1: 'za lahke povrede službene dužnosti izriču se disciplinske mjere: opomena, javna opomena'. -/
def fbihLaka : Mjera → Prop
  | .opomena | .javnaOpomena => True
  | _ => False

/-- Federal čl. 54 tač. 2: a fine up to 40 % of the basic pay for up to six months, suspension of the pay rise for up to two years,
end of employment. -/
def fbihTeska : Mjera → Prop
  | .umanjenjePlate p m => p ≤ 40 ∧ m ≤ 6
  | .suspenzijaPovecanjaPlate g => g ≤ 2
  | .prestanakRadnogOdnosa => True
  | _ => False

/-- Cantonal čl. 60 st. 1 tač. а: 'За лаке повреде службене дужности могу се изрећи: 1) опомена; 2) писмена опомена; 3) умањење основне
плате државног службеника до 10% за период до три мјесеца.' -/
def tkLaka : Mjera → Prop
  | .opomena | .pismenaOpomena => True
  | .umanjenjePlate p m => p ≤ 10 ∧ m ≤ 3
  | _ => False

/-- Čl. 59 st. 3 tač. б: 'напуштање посла у току радног времена, без одобрења надређеног службеника односно руководиоца органа државне
службе или из неоправданих разлога', not frequent (st. 4 tač. л). The second alternative, unjustified reasons, is a judgement of the body;
it is left out of both norms alike, so the situations are those of leaving without approval. -/
def tkScope (s : Slucaj) : Prop :=
  s.tkNamjestenik ∧ s.kriv = true ∧ s.napustio = true ∧ s.odobreno = false ∧ s.ucestalo = false

/-- Čl. 53 st. 2 tač. 2: 'napuštanje posla u toku radnog vremena bez odobrenja, ili iz neopravdanih razloga'. -/
def fbihScope (s : Slucaj) : Prop :=
  s.fbihNamjestenik ∧ s.napustio = true ∧ s.odobreno = false

/-- The cantonal law lets the head of the body pronounce any measure of tač. а. -/
def tk : Norm Slucaj Mjera where
  source := tkIzvor "čl. 59 st. 3; čl. 60 st. 1; čl. 85 st. 1"
  scope := tkScope
  overrides := tkIskljucuje
  deontic := .permission fun _ m => tkLaka m

/-- The federal law: only a warning or a public warning may be pronounced. -/
def fbih : Norm Slucaj Mjera where
  source := fbihIzvor "čl. 53 st. 2 tač. 2; čl. 54 st. 1 tač. 1; čl. 1"
  scope := fbihScope
  deontic := .duty fun _ m => fbihLaka m

/-- The witness: an employee on supporting jobs in a body of Tuzlanski kanton once leaves work during working hours without approval. -/
def svjedok : Slucaj := ⟨.kantonalno "Tuzlanski", .dopunski, true, true, true, false, false⟩

theorem tk_vazi : tkScope svjedok := by
  refine ⟨⟨rfl, by decide, rfl⟩, rfl, rfl, rfl, rfl⟩

theorem fbih_vazi : fbihScope svjedok := by
  refine ⟨?_, rfl, rfl⟩
  show Poslovi.dopunski ≠ Poslovi.osnovneDjelatnosti
  decide

/-- For that breach the canton allows a cut of 10 % of the basic pay for three months; the federal law allows no cut at all. -/
theorem conflict : GenuineConflict tk fbih :=
  ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl tk_vazi, Norm.applies_of_no_exceptions rfl fbih_vazi,
    .umanjenjePlate 10 3, ⟨by decide, by decide⟩, fun h => h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a warning is lawful under both laws, so the body can avoid the clash; the canton's power is what goes beyond the federal law. -/
theorem opomena_u_oba : tkLaka .opomena ∧ fbihLaka .opomena := ⟨trivial, trivial⟩

/-- Control, the reading not taken: were the breach severe under federal čl. 53 st. 3, the canton's cut would be a lawful fine. -/
theorem bez_sukoba_ako_je_teska (p m : Nat) (h : tkLaka (.umanjenjePlate p m)) : fbihTeska (.umanjenjePlate p m) := by
  have h1 : p ≤ 10 := h.1
  have h2 : m ≤ 3 := h.2
  exact ⟨by omega, by omega⟩

end BihLaw.Findings.Bih1370CrossCheck
