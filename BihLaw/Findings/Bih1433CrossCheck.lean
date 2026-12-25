import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1433, cross-check (MH-1341)

Second formalization, written without reading `BihLaw.Findings.Bih1433` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1341 and the texts in `corpus/`.

**The texts.**

* K10 čl. 6 st. 3: "0snovna plaća ne može biti manja od 70% od prosječne neto plaće isplaćene u Federaciji BiH prema posljednjem
  objavljenom statističkom podatku." St. 4: where the base times the coefficient is less, "policijskom službeniku će se isplatiti plaća u
  navedenom postotku." St. 2: the basic salary is that of full working time; st. 5: for part time it is set in proportion.
* FBiH čl. 33 st. 1: "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za
  ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou."
* FBiH čl. 6 st. 3 has the same floor of 70 % for federal officers, and čl. 31 st. 1 tells the cantons to align with čl. 6.

**Readings.**

* The cap compares the canton's 'osnovna plaća' with the federal 'plaća'. That may be the federal basic salary, or that and the special
  supplement for the post ('do 30 %', čl. 10 st. 1). The norm takes the wider sum, the reading that favours no conflict; with a supplement
  of 0 it is the narrow one. Pay for overtime, night work and holidays belongs to a person's month, not to a post, and is left out.
* The federal floor (čl. 6 st. 3) holds in the witness. So the cap and the floor leave no amount although the federal salary is lawful.
* Čl. 31 st. 1 with čl. 6 st. 3 asks the canton for the same floor. It does not lift the cap: čl. 33 is in the same part of the same law,
  is the narrower rule and has no reservation for čl. 6. The federal law then also asks for both, which adds to the defect.
* The union's consent (čl. 33) conditions the coefficients; the cap ('s tim da') binds with it or without it.
* Čl. 3 st. 2 of each law lets a government pay out a set percentage of salaries in a fiscal year. It is written here as an exception to
  the floor, in favour of no conflict; there is none in the witness.
-/

namespace BihLaw.Findings.Bih1433CrossCheck

open BihLaw

/-- Zakon o plaćama i naknadama policijskih službenika Kantona 10, the text with 1/24 applied. -/
def k10 (clan : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Kantona 10"
    gazette := "Narodne novine Hercegbosanske županije 8/22, 1/24", article := clan }

/-- Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine. -/
def fbih (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10", article := clan }

/-- Whether the federal level has a post to compare with. -/
inductive FederalnoMjesto where
  | isto
  | slicno
  | nema
  deriving Repr, DecidableEq

/-- The salary of a post held by an officer. Amounts are monthly, in fening. -/
structure Situation where
  /-- employee of the K10 internal affairs bodies with police powers (K10 čl. 2 tač. a) -/
  policijskiSluzbenikK10 : Bool
  punoRadnoVrijeme : Bool
  /-- a unified payout coefficient is set for the fiscal year (K10 čl. 3 st. 2) -/
  isplatniKoeficijent : Bool
  /-- average net salary paid in the Federation, last published figure -/
  prosjecnaNetoPlaca : Nat
  /-- the canton's base times the coefficient of the officer's grade (K10 čl. 6 st. 1 and 4) -/
  umnozak : Nat
  federalnoMjesto : FederalnoMjesto
  /-- federal basic salary for that post -/
  federalnaOsnovna : Nat
  /-- special supplement set for that federal post (FBiH čl. 10) -/
  federalniDodatak : Nat
  deriving Repr, DecidableEq

/-- K10 čl. 3 st. 2. -/
def isplatni : Exception Situation where
  source := k10 "čl. 3 st. 2"
  holds s := s.isplatniKoeficijent = true

/-- K10 čl. 6 st. 3: a K10 police officer on full working time (st. 2, 5); the basic salary is at least 70 % of the average net salary.
In force since 22. 7. 2022. -/
def pod : Norm Situation Nat where
  source := k10 "čl. 6 st. 3"
  enacted := 20220722
  scope s := s.policijskiSluzbenikK10 = true ∧ s.punoRadnoVrijeme = true
  exceptions := [isplatni]
  deontic := .duty fun s placa => 70 * s.prosjecnaNetoPlaca ≤ 100 * placa

/-- K10 čl. 6 st. 4: where, besides, the product is below 70 % of the average, the officer is paid 70 %. -/
def isplata : Norm Situation Nat where
  source := k10 "čl. 6 st. 4"
  enacted := 20220722
  scope s := s.policijskiSluzbenikK10 = true ∧ s.punoRadnoVrijeme = true ∧ 100 * s.umnozak < 70 * s.prosjecnaNetoPlaca
  exceptions := [isplatni]
  deontic := .duty fun s placa => 100 * placa = 70 * s.prosjecnaNetoPlaca

/-- FBiH čl. 33 st. 1: a post in the canton with the same or a similar post at the federal level; the basic salary is at most 90 % of
the salary for the federal post. Salaries of full time are compared. -/
def plafon : Norm Situation Nat where
  source := fbih "čl. 33 st. 1"
  enacted := 20100730
  scope s := s.policijskiSluzbenikK10 = true ∧ s.punoRadnoVrijeme = true ∧ s.federalnoMjesto ≠ .nema
  deontic := .duty fun s placa => 100 * placa ≤ 90 * (s.federalnaOsnovna + s.federalniDodatak)

/-- Average net salary 1.500 KM; the federal basic salary for the same post 1.100 KM, its supplement 55 KM (5 %); the canton's product
1.000 KM. -/
def svjedok : Situation := ⟨true, true, false, 150000, 100000, .isto, 110000, 5500⟩

/-- The federal salary of the witness keeps the federal law's own floor (čl. 6 st. 3), and its supplement the 30 % of čl. 10 st. 1. -/
theorem svjedok_federalno_zakonit :
    70 * svjedok.prosjecnaNetoPlaca ≤ 100 * svjedok.federalnaOsnovna ∧
      100 * svjedok.federalniDodatak ≤ 30 * svjedok.federalnaOsnovna := by decide

theorem pod_applies {s : Situation} (h : pod.scope s) (hk : s.isplatniKoeficijent = false) : pod.applies s := by
  refine ⟨h, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  intro hx
  exact absurd (hk.symm.trans hx) (by decide)

theorem isplata_applies {s : Situation} (h : isplata.scope s) (hk : s.isplatniKoeficijent = false) : isplata.applies s := by
  refine ⟨h, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  intro hx
  exact absurd (hk.symm.trans hx) (by decide)

/-- Wherever both govern and the federal salary for the post is below 7/9 of the average, no basic salary keeps both. -/
theorem collide_of_lt {s : Situation} (hp : pod.applies s) (hc : plafon.applies s)
    (h : 9 * (s.federalnaOsnovna + s.federalniDodatak) < 7 * s.prosjecnaNetoPlaca) : Collide pod plafon s := by
  refine ⟨hp, hc, fun c hh => ?_⟩
  have h1 : 70 * s.prosjecnaNetoPlaca ≤ 100 * c := hh.1
  have h2 : 100 * c ≤ 90 * (s.federalnaOsnovna + s.federalniDodatak) := hh.2
  omega

/-- A K10 officer works full time in a post that the federal level has too. The canton must pay a basic salary of at least 1.050 KM (70 %
of 1.500 KM); the federal law allows at most 1.039,50 KM (90 % of 1.155 KM). The laws are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict pod plafon :=
  ⟨svjedok, collide_of_lt (pod_applies ⟨rfl, rfl⟩ rfl) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same with the exact payment of st. 4. -/
theorem conflict_st4 : GenuineConflict isplata plafon := by
  refine ⟨svjedok, ⟨isplata_applies ⟨rfl, rfl, by decide⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c hc
  have h1 : 100 * c = 70 * 150000 := hc.1
  have h2 : 100 * c ≤ 90 * (110000 + 5500) := hc.2
  omega

/-- Control: from 7/9 of the average on, 90 % of the federal salary keeps both (exact where it is a whole number of fening). -/
theorem no_collision_of_ge {s : Situation} {c : Nat} (hc : 100 * c = 90 * (s.federalnaOsnovna + s.federalniDodatak))
    (h : 7 * s.prosjecnaNetoPlaca ≤ 9 * (s.federalnaOsnovna + s.federalniDodatak)) : ¬ Collide pod plafon s := by
  intro hk
  refine hk.2.2 c ⟨?_, ?_⟩
  · show 70 * s.prosjecnaNetoPlaca ≤ 100 * c
    omega
  · show 100 * c ≤ 90 * (s.federalnaOsnovna + s.federalniDodatak)
    omega

end BihLaw.Findings.Bih1433CrossCheck
