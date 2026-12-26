import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1962, cross-check (MH-1751)

Second formalization, written without reading `BihLaw.Findings.Bih1962` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1751 and the texts in `corpus/`.

**The texts**

* USK čl. 58 st. 3: 'Ako budžet ne bude donesen prije početka godine na koju se odnosi, vijeće će donijeti odluku o privremenom
  finansiranju najduže za vrijeme od tri mjeseca. …' 'Vijeće' is the council of a municipality or a city (čl. 17), 'načelnik' its
  executive organ (čl. 24).
* FBiH Zakon o budžetima čl. 35 st. 1: 'Ukoliko Parlament ne donese budžet prije početka fiskalne godine privremeno se, na osnovu odluke o
  privremenom finansiranju, nastavlja finansiranje …'; st. 2: 'Odluku o privremenom finansiranju donosi Vlada.'; st. 3: 'najduže za
  prva tri mjeseca fiskalne godine'. Čl. 38: 'Odredbe člana 32. i čl. od 34. do 37. ovog zakona shodno primjenjuju kantoni, gradovi,
  općine i vanbudžetski fondovi.'

**Readings**

* 'Shodno' (čl. 38): each body of čl. 35 is replaced by the one with its function. The Parliament adopts the budget; in a municipality
  the council does (čl. 7 st. 1). The Vlada is the executive that prepares and executes it; in a municipality that is the načelnik
  ('izvršni organ', Zakon o principima lokalne samouprave čl. 14 and 15). To put the council in the place of the Vlada would give both
  roles of čl. 35 to the body whose failure to adopt the budget is the condition of st. 1.
* Čl. 35 st. 2 names the Vlada only since 7/25 čl. 1 (in force 8. 2. 2025), which put it in the place of 'Parlament'. The blind version took
  the paragraph for one of 2014 and read the Mostar exceptions (čl. 35a, 35b, for 2014 and 2015) as no sign against the mayor; both
  corrected after the comparison with the first module. They were exceptions to 'Parlament', in a municipality the council, and so
  confirm that čl. 35 st. 2 names the municipal organ too. The collision exists since 8. 2. 2025. The theorems did not change.
* 'Donosi' names the one body that takes the decision.
* Zakon o budžetima čl. 105: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj
  zakon.' It names the norm to apply; between two legal orders it leaves the cantonal provision a finding, not a settled
  pair (`docs/method/conflicts.md`). It is encoded in `overrides`.
* The Zakon o principima čl. 18 st. 2 limits the financing in the first 90 days and does not say who decides on it.

-/

namespace BihLaw.Findings.Bih1962CrossCheck

open BihLaw

/-- A unit of local self-government of the canton and the decision on its temporary financing. -/
structure Situation where
  /-- the budget was adopted before the start of the year it is for -/
  budzetDonesenPrijePocetka : Bool
  /-- the months for which the temporary financing is decided, from the start of the year -/
  mjeseci : Nat
  deriving Repr, DecidableEq

/-- Who takes the decision on temporary financing. -/
inductive Donosilac where
  | vijece
  /-- načelnik, in a city gradonačelnik -/
  | nacelnik
  | drugi
  deriving Repr, DecidableEq

/-- The cantonal act. -/
def izvorUSK (clanak : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := clanak }

/-- The federal act. -/
def izvorFBiH (clanak : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
    article := clanak }

/-- No budget at the start of the year, and financing for at most three months. -/
def bezBudzeta (s : Situation) : Prop :=
  s.budzetDonesenPrijePocetka = false ∧ 0 < s.mjeseci ∧ s.mjeseci ≤ 3

/-- USK čl. 58 st. 3: where the budget is not adopted before the year starts, 'vijeće će donijeti odluku o privremenom finansiranju
najduže za vrijeme od tri mjeseca'. -/
def kantonalni : Norm Situation Donosilac where
  source := izvorUSK "čl. 58 st. 3"
  enacted := 20110528
  scope s := bezBudzeta s
  deontic := .duty fun _ c => c = .vijece

/-- FBiH čl. 35 st. 2 with čl. 38, applied 'shodno' to cities and municipalities: the executive takes the decision, in the case of st. 1
and for the period of st. 3. `overrides`: čl. 105. -/
def federalni : Norm Situation Donosilac where
  source := izvorFBiH "čl. 35 st. 2 u vezi sa čl. 38"
  enacted := 20250208
  scope := bezBudzeta
  overrides _ := True
  deontic := .duty fun _ c => c = .nacelnik

/-- Every decision on temporary financing that falls under the cantonal provision falls under the federal one, and one body
cannot be both. -/
theorem sukob (s : Situation) (h : kantonalni.scope s) : GenuineConflictAt kantonalni federalni s := by
  refine ⟨⟨⟨h, ?_⟩, ⟨h, ?_⟩, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c hc
    exact Donosilac.noConfusion (hc.1.symm.trans hc.2)
  · exact fun e => Jurisdiction.noConfusion e

/-- A municipality whose council has not adopted the budget by 1 January; financing for three months is to be decided. -/
def prviJanuar : Situation :=
  { budzetDonesenPrijePocetka := false, mjeseci := 3 }

/-- Witness: a municipality in Unsko-sanski kanton enters the year without a budget and needs a decision on temporary financing for three
months. The cantonal law has the council take it, the federal law the executive, in a municipality the načelnik. -/
theorem conflict : GenuineConflict kantonalni federalni :=
  ⟨prviJanuar, sukob _ (by simp [kantonalni, bezBudzeta, prviJanuar])⟩

end BihLaw.Findings.Bih1962CrossCheck
