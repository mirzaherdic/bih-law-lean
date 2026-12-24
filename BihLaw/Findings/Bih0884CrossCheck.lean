import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0884, cross-check (MH-1160)

Second formalization, written without reading `BihLaw.Findings.Bih0884` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/`.

**The texts.**

* HBŽ Zakon o zdravstvenoj zaštiti čl. 64 st. 2: "Opća bolnica je zdravstvena ustanova koja, osim djelatnosti iz članka 63.
  ovog Zakona ima i specijalističko-konzultativnu službu i posteljne mogućnosti, najmanje za područje interne medicine,
  kirurgije, pedijatrije, ginekologije i porodiljstva." St. 3: "… Ako u mjestu ili neposrednoj blizini opće bolnice postoji
  dječja bolnica, opća bolnica ne mora imati jedinicu za pedijatriju."
* FBiH Zakon o zdravstvenoj zaštiti čl. 98 st. 1: "Opšta bolnica je zdravstvena ustanova koja obavlja najmanje djelatnosti
  hirurgije, interne medicine, pedijatrije, te ginekologije i porođajnog i ima posteljne, dijagnostičke i druge mogućnosti
  prilagođene svojoj namjeni."
* FBiH Pravilnik (5/20, 1/26; issued under čl. 55 st. 4 of that law) čl. 149 st. 2: "Opća bolnica mora imati organizirane
  bolničke odjele za djelatnosti iz stava (1) ovog člana, …"; st. 1 lists the same activities; čl. 1 st. 2 calls its
  conditions "minimum uvjeta koje mora ispunjavati zdravstvena ustanova".

**Readings.**

* The federal law governs health care "na teritoriji Federacije" (čl. 1), so a general hospital in the canton falls under
  both laws. The transitional time to align existing hospitals (FBiH čl. 237 st. 1, 24 months) is long over.
* Čl. 98 st. 1 is a definition that binds: an institution may work as a general hospital only if it performs "najmanje" the
  four activities. Neither the law nor the Pravilnik has an exception for a children's hospital nearby; čl. 102 st. 3 of the
  law lets a hospital contract out rehabilitation, pathology and laboratory diagnostics, not paediatrics.
* "Ne mora imati jedinicu za pedijatriju" is an exemption from st. 2: the hospital need not have the consultative service and
  beds for paediatrics, so it may leave the activity out. If one read it as freeing the hospital from the unit only, while the
  activity is still performed, čl. 98 st. 1 would be met but čl. 149 st. 2 would not (`conflict_pravilnik`, whose witness
  performs paediatrics without a department).
* "Neposredna blizina" is a matter of degree; the witness has the children's hospital in the same place.

**Added after the comparison.** The Pravilnik's čl. 219 has institutions "koje odobrenje za obavljanje djelatnosti nisu stekle u
skladu sa ranijim propisima" align within 12 months, and čl. 220 decides applications filed earlier by the earlier rules. The
first module reads this a contrario as sparing hospitals approved under the earlier rules; the blind text of this module had
missed it. It is now an exception to čl. 149 st. 2 (`ranijiPropisi`), and the witness is a hospital approved after the
Pravilnik. `conflict` rests on the law and does not depend on it.
-/

namespace BihLaw.Findings.Bih0884CrossCheck

open BihLaw

/-- The four activities both laws list. -/
inductive Djelatnost where
  | hirurgija | internaMedicina | pedijatrija | ginekologijaIPorodiljstvo
  deriving Repr, DecidableEq

inductive DjecjaBolnica where
  | uMjestu
  | uNeposrednojBlizini
  | nema
  deriving Repr, DecidableEq

/-- A hospital in the canton. -/
structure Situation where
  opcaBolnica : Bool
  djecja : DjecjaBolnica
  /-- approved, or its application filed, under the rules before the Pravilnik 5/20 (its čl. 219, 220) -/
  poRanijimPropisima : Bool
  deriving Repr, DecidableEq

/-- How the hospital is organised. -/
structure Organizacija where
  obavlja : Djelatnost → Bool
  /-- a unit (department) with beds for the activity -/
  jedinica : Djelatnost → Bool

/-- HBŽ čl. 64 st. 3 with st. 2: a general hospital with a children's hospital in the place or its immediate vicinity may be
without a paediatrics unit; the other three areas stay obligatory. -/
def bezPedijatrije : Norm Situation Organizacija :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 64 st. 3" }
    enacted := 20051228
    scope := fun s => s.opcaBolnica = true ∧ s.djecja ≠ .nema
    deontic := .permission fun _ c => ∀ d, d ≠ .pedijatrija → c.obavlja d = true ∧ c.jedinica d = true }

/-- FBiH Zakon čl. 98 st. 1: a general hospital performs at least the four activities. -/
def najmanjeCetiri : Norm Situation Organizacija :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 98 st. 1" }
    enacted := 20100810
    scope := fun s => s.opcaBolnica = true
    deontic := .duty fun _ c => ∀ d, c.obavlja d = true }

def srcPravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- Pravilnik čl. 219 (a contrario) and 220: hospitals under the earlier rules. -/
def ranijiPropisi : Exception Situation :=
  { source := srcPravilnik "čl. 219, 220", holds := fun s => s.poRanijimPropisima = true }

/-- FBiH Pravilnik čl. 149 st. 2 with st. 1: a general hospital must have an organised department for each of them. -/
def odjeli : Norm Situation Organizacija :=
  { source := srcPravilnik "čl. 149 st. 2"
    enacted := 20200130
    scope := fun s => s.opcaBolnica = true
    exceptions := [ranijiPropisi]
    deontic := .duty fun _ c => ∀ d, c.jedinica d = true }

/-- A new general hospital in a place that also has a children's hospital. -/
def bolnica : Situation := ⟨true, .uMjestu, false⟩

/-- No paediatrics at all. -/
def triDjelatnosti : Organizacija := ⟨fun d => d != .pedijatrija, fun d => d != .pedijatrija⟩

/-- Paediatrics performed, but without a unit for it. -/
def bezJedinice : Organizacija := ⟨fun _ => true, fun d => d != .pedijatrija⟩

/-- A general hospital in a place with a children's hospital leaves paediatrics out: the cantonal law allows it, while the
federal law asks every general hospital for paediatrics. The norms are of different legal orders and neither yields. -/
theorem conflict : GenuineConflict bezPedijatrije najmanjeCetiri :=
  ⟨bolnica, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => by cases h⟩, Norm.applies_of_no_exceptions rfl rfl,
    triDjelatnosti, fun d hd => by cases d <;> first | exact ⟨rfl, rfl⟩ | exact absurd rfl hd,
    fun h => Bool.noConfusion (h .pedijatrija)⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

theorem odjeli_applies : odjeli.applies bolnica :=
  ⟨rfl, fun e he => by
    cases List.mem_singleton.mp he
    exact fun h => Bool.noConfusion h⟩

/-- The same hospital performs paediatrics without a unit: still contrary to čl. 149 st. 2 of the Pravilnik. -/
theorem conflict_pravilnik : GenuineConflict bezPedijatrije odjeli :=
  ⟨bolnica, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => by cases h⟩, odjeli_applies,
    bezJedinice, fun d hd => by cases d <;> first | exact ⟨rfl, rfl⟩ | exact absurd rfl hd,
    fun h => Bool.noConfusion (h .pedijatrija)⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0884CrossCheck
