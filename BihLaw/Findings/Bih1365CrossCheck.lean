import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1365, cross-check (MH-1321)

Second formalization, written without reading `BihLaw.Findings.Bih1365` or the finding's explanation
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
st. 2 lists 'neopravdan izostanak s posla' (tač. h) among the breaches of a civil servant, without a class. St. 2 of čl. 53 names this very case and calls it light: the
special words of the article prevail over its general reference, or the item of st. 2 would have no case. A longer absence, outside st. 2, may be
severe under that reference.
Čl. 52 ('utvrđene ovim ili drugim zakonom') lets other laws add breaches; it does not let them move one that čl. 53 classes, and
čl. 54 fixes the measures for the breaches 'iz člana 53.'.

**The cantonal rule reaches employees** through čl. 85 st. 1: the provisions on civil servants on 'дисциплинску одговорност, дисциплински
поступак и суспензију … на одговарајући начин се примјењују и на намјештенике …, ако овим законом за намјештенике није другачије прописано'.
Čl. 69 to 84 have no disciplinary rule for employees.

**'Neopravdan'** is the same word in both laws, for the same absence. Whoever decides whether an absence is excused decides it for
both, so the counts below are of days already found unexcused, and the conflict does not turn on that finding.

**What collides.** The breach is one and has one class. The measures of the two classes share nothing (`mjere_bez_presjeka`).
-/

namespace BihLaw.Findings.Bih1365CrossCheck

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

/-- An employee's unexcused absence. -/
structure Slucaj where
  tijelo : Tijelo
  poslovi : Poslovi
  /-- 'у складу са законом распоређено на одређено радно мјесто у том органу' (cantonal čl. 2 st. 3) -/
  rasporedjen : Bool
  /-- 'настале као резултат његове кривице' (cantonal čl. 59 st. 1) -/
  kriv : Bool
  /-- unexcused days in a row -/
  uzastopno : Nat
  /-- unexcused days in the calendar month -/
  uMjesecu : Nat
  /-- unexcused days, with interruptions, within 30 days -/
  saPrekidimaU30 : Nat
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

/-- How the body treats the breach: its class and the measure pronounced, if any. -/
structure Postupanje where
  tezina : Tezina
  mjera : Option Mjera

/-- Cantonal čl. 60 st. 1 tač. б: for severe breaches: suspension from vacancies for up to two years, basic pay cut by up to 30 % for up to
six months, transfer to a lower post, end of employment. -/
def tkTeska : Mjera → Prop
  | .suspenzijaUcescaNaOglasu g => g ≤ 2
  | .umanjenjePlate p m => p ≤ 30 ∧ m ≤ 6
  | .premjestajNaNizeMjesto => True
  | .prestanakRadnogOdnosa => True
  | _ => False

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

/-- Čl. 59 st. 4 tač. и: 'Тешке повреде службене дужности су: … неоправдан изостанак с посла два дана узастопно или до пет дана са
прекидима током 30 дана'. One day with nothing to interrupt is not 'са прекидима', so that branch starts at two. -/
def tkScope (s : Slucaj) : Prop :=
  s.tkNamjestenik ∧ s.kriv = true ∧ (s.uzastopno = 2 ∨ (2 ≤ s.saPrekidimaU30 ∧ s.saPrekidimaU30 ≤ 5))

/-- Čl. 53 st. 2 tač. 4: 'Lahke povrede službene dužnosti su: … neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom
jednog mjeseca'. -/
def fbihScope (s : Slucaj) : Prop :=
  s.fbihNamjestenik ∧ (s.uzastopno = 2 ∨ s.uMjesecu = 3)

/-- The cantonal law: the absence is a severe breach, punished, if at all, from tač. б of čl. 60 st. 1. -/
def tk : Norm Slucaj Postupanje where
  source := tkIzvor "čl. 59 st. 4; čl. 85 st. 1; čl. 60 st. 1"
  scope := tkScope
  overrides := tkIskljucuje
  deontic := .duty fun _ c => c.tezina = .teska ∧ ∀ m, c.mjera = some m → tkTeska m

/-- The federal law: the same absence is a light breach, punished, if at all, by a warning or a public warning. -/
def fbih : Norm Slucaj Postupanje where
  source := fbihIzvor "čl. 53 st. 2 tač. 4; čl. 54 st. 1 tač. 1; čl. 1"
  scope := fbihScope
  deontic := .duty fun _ c => c.tezina = .laka ∧ ∀ m, c.mjera = some m → fbihLaka m

/-- The witness: an employee on supporting jobs in a body of Tuzlanski kanton is absent without excuse, by own fault, on two days in a row. -/
def svjedok : Slucaj := ⟨.kantonalno "Tuzlanski", .dopunski, true, true, 2, 2, 0⟩

theorem tk_vazi : tkScope svjedok := by
  refine ⟨⟨rfl, by decide, rfl⟩, rfl, Or.inl rfl⟩

theorem fbih_vazi : fbihScope svjedok := by
  refine ⟨?_, Or.inl rfl⟩
  show Poslovi.dopunski ≠ Poslovi.osnovneDjelatnosti
  decide

/-- Two days in a row without excuse: 'два дана узастопно' of the canton's list of severe breaches and 'dva dana uzastopno' of the federal
list of light ones. No treatment of the breach is both. -/
theorem conflict : GenuineConflict tk fbih :=
  ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl tk_vazi, Norm.applies_of_no_exceptions rfl fbih_vazi,
    fun _ h => by
      have h1 := h.1.1
      have h2 := h.2.1
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The conflict is not one of names only: no measure is open to both. -/
theorem mjere_bez_presjeka (m : Mjera) : ¬ (tkTeska m ∧ fbihLaka m) := by
  cases m <;> simp [tkTeska, fbihLaka]

/-- The cantonal law as a power: it lets the commission end the employment. -/
def tkOtkaz : Norm Slucaj Postupanje :=
  { tk with deontic := .permission fun _ c => c.tezina = .teska ∧ ∃ m, c.mjera = some m ∧ tkTeska m }

/-- Read as a power ('могу се изрећи'), the cantonal rule still collides: dismissal, which the federal law does not allow here. -/
theorem otkaz_conflict : GenuineConflict tkOtkaz fbih :=
  ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl tk_vazi, Norm.applies_of_no_exceptions rfl fbih_vazi,
    ⟨.teska, some .prestanakRadnogOdnosa⟩, ⟨rfl, _, rfl, trivial⟩, fun h => h.2 _ rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: five days in a row are in neither the federal item nor, read literally, the first branch of the cantonal one. -/
theorem pet_dana_van : ¬ fbihScope { svjedok with uzastopno := 5, uMjesecu := 5 } := by
  intro h
  rcases h.2 with h | h <;> exact absurd h (by decide)

end BihLaw.Findings.Bih1365CrossCheck
