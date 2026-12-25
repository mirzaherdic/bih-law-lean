import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1380, cross-check (MH-1321)

Second formalization, written without reading `BihLaw.Findings.Bih1380` or the finding's explanation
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

**The suspension.** Both laws oblige the head of the body to suspend the employee at once when criminal proceedings are started 'за кривично дјело
почињено у обављању службене дужности' / 'za krivično djelo učinjeno u vršenju službene dužnosti' (cantonal čl. 65 st. 1 tač. а, federal
čl. 65 tač. 1). The federal article adds 'u skladu sa članom 64. stav 1.': proceedings on the facts that also found the disciplinary
responsibility. The other grounds (custody, čl. 65; the optional ones of čl. 65 st. 2 and čl. 66) are left out of both norms alike.

**The pay.** Cantonal čl. 67 st. 1: 'накнада плате у висини ½ основне плате исплаћене у мјесецу који је претходио суспензији'; st. 2 pays the
difference later, only if the employee is cleared, so it does not make the monthly amount full. Čl. 85 st. 1 applies the provisions on
'суспензију' to employees 'на одговарајући начин', and the canton's pay law (2/25, čl. 27 st. 3) says so for 'državnog službenika i
namještenika'. Federal čl. 67 tač. 1: 'namještenik koji je suspendovan prima puni iznos svoje plaće'.

**The doubt on the federal rule.** The Zakon o plaćama i naknadama u organima vlasti Federacije BiH (45/10) čl. 69 ended the application of
'odredbi Zakona o namještenicima … koje se odnose na plaće i naknade namještenika', without naming articles. Whether čl. 67 tač. 1 is one of them
the text leaves open: it speaks of 'plaće', but it stands in chapter VIII (discipline) among the 'prava namještenika u slučaju preventivne suspenzije',
not in chapter VI ('Plaće i naknade'), and 45/10 has no rule on the pay of a suspended employee that would take its place. The clause is
written as an exception on an open term; the conflict holds if the provision is not one of those, and there is none if it is
(`nema_sukoba_ako_je_prestala`).
-/

namespace BihLaw.Findings.Bih1380CrossCheck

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

/-- A month of preventive suspension. Amounts in fening. -/
structure Slucaj where
  tijelo : Tijelo
  poslovi : Poslovi
  /-- 'у складу са законом распоређено на одређено радно мјесто у том органу' (cantonal čl. 2 st. 3) -/
  rasporedjen : Bool
  /-- suspended by the head's decision because of criminal proceedings for an offence in the performance of official duty -/
  suspendovanZbogDjelaUSluzbi : Bool
  /-- the proceedings rest on the facts that found the disciplinary responsibility (federal čl. 64 st. 1) -/
  isteCinjenice : Bool
  /-- the proceedings are not over -/
  postupakTraje : Bool
  /-- basic pay paid in the month before the suspension -/
  osnovnaPlata : Nat
  /-- full pay (basic pay with its supplements) -/
  punaPlata : Nat
  deriving Repr, DecidableEq

/-- Namještenik of the cantonal law: čl. 2 st. 1 and 3. -/
def Slucaj.tkNamjestenik (s : Slucaj) : Prop :=
  s.tijelo.uTK ∧ s.poslovi ≠ .osnovneDjelatnosti ∧ s.rasporedjen = true

/-- Namještenik of the federal law: čl. 1, 3 and 6 (every level of authority in the Federation). -/
def Slucaj.fbihNamjestenik (s : Slucaj) : Prop :=
  s.poslovi ≠ .osnovneDjelatnosti

/-- 45/10 čl. 69: whether federal čl. 67 tač. 1 is a provision 'koje se odnose na plaće i naknade namještenika'. -/
def oPlacama : OpenTerm Slucaj where
  term := "koje se odnose na plaće i naknade namještenika"
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 69" }
  decidedBy := "the body or court that applies the Zakon o namještenicima"
  why := "the clause names no articles; čl. 67 tač. 1 speaks of pay but is a rule of the chapter on discipline, and 45/10 has none in its place"

/-- Cantonal čl. 65 st. 1 tač. а and st. 4, čl. 67 st. 1, čl. 85 st. 1. -/
def tkScope (s : Slucaj) : Prop :=
  s.tkNamjestenik ∧ s.suspendovanZbogDjelaUSluzbi = true ∧ s.postupakTraje = true

/-- Federal čl. 65 tač. 1 with čl. 64 st. 1, čl. 67 tač. 1. -/
def fbihScope (s : Slucaj) : Prop :=
  s.fbihNamjestenik ∧ s.suspendovanZbogDjelaUSluzbi = true ∧ s.isteCinjenice = true ∧ s.postupakTraje = true

/-- The cantonal law: the month's payment is half of the basic pay. -/
def tk : Norm Slucaj Nat where
  source := tkIzvor "čl. 67 st. 1; čl. 85 st. 1"
  scope := tkScope
  overrides := tkIskljucuje
  deontic := .duty fun s isplata => 2 * isplata = s.osnovnaPlata

/-- The federal law: the month's payment is the full pay, unless 45/10 čl. 69 ended the rule. -/
def fbih : Norm Slucaj Nat where
  source := fbihIzvor "čl. 67 st. 1 tač. 1; čl. 1"
  scope := fbihScope
  exceptions := [{ source := oPlacama.source, holds := oPlacama.Holds }]
  deontic := .duty fun s isplata => isplata = s.punaPlata

/-- The witness: an employee of a body of Tuzlanski kanton, basic pay 1.000 KM, full pay 1.100 KM, is suspended while criminal proceedings
for an offence in the performance of official duty go on, on the same facts as the disciplinary ones. -/
def svjedok : Slucaj := ⟨.kantonalno "Tuzlanski", .dopunski, true, true, true, true, 100000, 110000⟩

theorem tk_vazi : tkScope svjedok := by
  refine ⟨⟨rfl, by decide, rfl⟩, rfl, rfl⟩

theorem fbih_vazi : fbihScope svjedok := by
  refine ⟨?_, rfl, rfl, rfl⟩
  show Poslovi.dopunski ≠ Poslovi.osnovneDjelatnosti
  decide

/-- For that month the canton orders 500 KM and the federal law 1.100 KM, if čl. 67 tač. 1 still applies. -/
theorem conflict (h : ¬ oPlacama.Holds svjedok) : GenuineConflict tk fbih :=
  ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl tk_vazi,
      ⟨fbih_vazi, by
        intro e he
        cases he with
        | head => exact h
        | tail _ he => cases he⟩,
      fun c hc => by
        have h1 : 2 * c = 100000 := hc.1
        have h2 : c = 110000 := hc.2
        omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The amounts collide whenever there is a basic pay and full pay is no less than it. -/
theorem uvijek_razliciti (osnovna puna c : Nat) (h0 : 0 < osnovna) (h1 : osnovna ≤ puna) : ¬ (2 * c = osnovna ∧ c = puna) := by
  omega

/-- The other reading: if čl. 67 tač. 1 is one of the provisions 45/10 čl. 69 ended, nothing collides. -/
theorem nema_sukoba_ako_je_prestala (s : Slucaj) (h : oPlacama.Holds s) : ¬ GenuineConflictAt tk fbih s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih1380CrossCheck
