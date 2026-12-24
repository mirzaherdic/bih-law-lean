import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1160, cross-check (MH-1235)

Second formalization, written without reading `BihLaw.Findings.Bih1160` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona:

* čl. 56 st. 1: "Radni odnos u Ministarstvu ne može se zasnivati bez javnog oglasa."
* čl. 56 st. 2: "Izuzetno od odredbe stava 1. ovog člana, radni odnos u Ministarstvu može se zasnovati bez javnog oglasa
  kad o tome odluči ministar." No ground is named and no group of staff is singled out; čl. 1 says the law governs the
  "radni odnosi … službenika i namještenika Ministarstva".
* čl. 55 applies the laws on the staff of the canton's administration to the Ministry's staff "ako zakonom nije drugačije
  propisano". That sentence yields to čl. 56, not čl. 56 to it, so the permission does not give way.

**Federal law.** Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine:

* čl. 1: the employees "u organima državne uprave Federacije …, kantona, grada i općina". A cantonal ministry is such a
  body, so čl. 73 (other bodies, "shodno", "ako posebnim zakonom nije drugačije određeno") is not what brings it under the
  law, and its reservation for special laws does not reach the Ministry.
* čl. 3: an employee is a person who does the jobs of the list of čl. 6.
* čl. 19 st. 1 (first a transfer inside the body), čl. 21 st. 1 (then taking over from another body by an internal
  advertisement), čl. 23 st. 1: "Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda se
  popuna tog radnog mjesta vrši putem javnog oglašavanja." Čl. 30 st. 7 applies čl. 23 to fixed-term employment too.
* čl. 29 st. 1: where the person taken on fails the probation, the next candidate of the reserve list gets the post. No
  new advertisement is needed: an exception.
* čl. 79 told the cantons to repeal their laws on the employment of employees. It does not say čl. 23 gives way.

**The conduct** is how the head of the body deals with the vacancy: leaves it open, fills it after a public advertisement, or
employs somebody without one. Leaving it open is counted as compliant with čl. 23, the reading more favourable to harmony.
-/

namespace BihLaw.Findings.Bih1160CrossCheck

open BihLaw

/-- A vacancy in a body of the civil service in the Federation. -/
structure Situation where
  /-- the body is the Ministry of Internal Affairs of Hercegovačko-neretvanski kanton -/
  hnkMinistry : Bool
  /-- the body is an 'organ državne uprave' of the Federation, a canton, a city or a municipality (federal čl. 1) -/
  administrativeBody : Bool
  /-- the post is an employee's (namještenik), with jobs of the list of federal čl. 6 (čl. 3) -/
  employeePost : Bool
  /-- the post is vacant ('upražnjeno radno mjesto') -/
  vacant : Bool
  /-- a transfer inside the body was considered and is not possible (federal čl. 19 st. 1) -/
  noInternalTransfer : Bool
  /-- the internal advertisement was published and the post cannot be filled by it (federal čl. 21 st. 1, 23 st. 1) -/
  internalAdFailed : Bool
  /-- the person taken on failed the probation and a reserve list exists (federal čl. 29 st. 1) -/
  reserveList : Bool
  /-- the minister decided that employment is established without a public advertisement (cantonal čl. 56 st. 2) -/
  ministerDecided : Bool
  deriving Repr, DecidableEq

/-- What is done with the vacancy. -/
inductive Conduct where
  | leftVacant
  | employedByPublicAd
  | employedWithoutPublicAd
  deriving Repr, DecidableEq

/-- Cantonal čl. 56 st. 2: "Izuzetno od odredbe stava 1. ovog člana, radni odnos u Ministarstvu može se zasnovati bez javnog
oglasa kad o tome odluči ministar." Conditions: employment in the Ministry, for a post that is free; the minister so
decided. The day the act entered into force is not in the corpus; the legal orders differ, so no rule needs it. -/
def ministerMayWaive : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
        article := "čl. 56 st. 2" }
    scope := fun s => s.hnkMinistry = true ∧ s.vacant = true ∧ s.ministerDecided = true
    deontic := .permission fun _ c => c = .employedWithoutPublicAd }

/-- The act of the federal norms. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := article }

/-- Federal čl. 29 st. 1: after a failed probation the head "prima u radni odnos sljedećeg kandidata sa rezervne liste". -/
def reserveListException : Exception Situation :=
  { source := federal "čl. 29 st. 1", holds := fun s => s.reserveList = true }

/-- Federal čl. 23 st. 1: "Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda se popuna
tog radnog mjesta vrši putem javnog oglašavanja." Conditions: a body of čl. 1, a vacant employee's post, no transfer
inside the body (čl. 19 st. 1), the internal advertisement without result (čl. 21 st. 1). Published on 8 August 2005, in
force on the eighth day (čl. 81). -/
def publicAdvertisement : Norm Situation Conduct :=
  { source := federal "čl. 23 st. 1"
    enacted := 20050816
    scope := fun s => s.administrativeBody = true ∧ s.employeePost = true ∧ s.vacant = true ∧
      s.noInternalTransfer = true ∧ s.internalAdFailed = true
    exceptions := [reserveListException]
    deontic := .duty fun _ c => c ≠ .employedWithoutPublicAd }

/-- The witness: a vacant employee's post in the Ministry, transfer and internal advertisement without result, no reserve
list, and the minister's decision to employ without a public advertisement. -/
def witness : Situation :=
  { hnkMinistry := true, administrativeBody := true, employeePost := true, vacant := true, noInternalTransfer := true,
    internalAdFailed := true, reserveList := false, ministerDecided := true }

/-- The limit of the conflict: a post that is not an employee's is outside the federal norm. -/
theorem other_posts_outside {s : Situation} (h : s.employeePost = false) : ¬ publicAdvertisement.applies s := by
  intro ⟨hs, _⟩
  have := hs.2.1
  rw [h] at this
  cases this

/-- An employee's post in the Ministry is vacant, nobody could be transferred to it and the internal advertisement failed. The
minister decides to employ somebody without a public advertisement. Cantonal čl. 56 st. 2 allows it: it asks only for the
minister's decision. Federal čl. 23 st. 1 covers the post (a cantonal administrative body, an employee's post) and lets it be
filled only by a public advertisement. Different legal orders, and neither norm yields: genuine. -/
theorem conflict : GenuineConflict ministerMayWaive publicAdvertisement :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, by intro e he; cases he⟩,
      ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, by
        intro e he
        cases he with
        | head => intro h; cases h
        | tail _ h => cases h⟩,
      .employedWithoutPublicAd, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1160CrossCheck
