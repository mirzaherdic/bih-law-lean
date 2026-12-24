import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1164: employing in the SBK Ministry of Internal Affairs a namještenik chosen by an internal advertisement (SBK Zakon o unutarnjim poslovima čl. 56 vs FBiH Zakon o namještenicima čl. 21 st. 1, čl. 22 st. 3)

Formalized in MH-938.

SBK Zakon o unutarnjim poslovima:
* čl. 56: 'Radni odnos u Ministarstvu ne može se zasnivati bez javnog oglasa.' The law has no exception.
* čl. 55: the laws on the staff of the canton's administration apply to the Ministry's staff 'ako zakonom nije drugačije
  propisano'.

FBiH Zakon o namještenicima (ZN):
* čl. 1: it governs the status of employees 'u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i općina'.
* čl. 19 st. 1: the head first considers moving an employee of the same body.
* čl. 21 st. 1: 'Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja namještenika iz drugog
  organa državne službe o čemu se objavljuje interni oglas.' St. 2: only 'namještenici iz organa državne službe svih nivoa vlasti
  u Federaciji' may apply. St. 3: it stays open for at least 10 days.
* čl. 22 st. 3: 'Rukovodilac organa državne službe odlučuje o prijemu namještenika u radni odnos sa liste kandidata koji
  ispunjavaju sve uvjete internog oglasa o čemu se donosi pisano rješenje'.
* čl. 23 st. 1: a public advertisement follows only 'ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog
  oglasa'.
* čl. 30 st. 7: admission for a fixed term goes 'prema odredbama čl. od 23. do 26.', by the public advertisement only (an exception;
  added by the cross-check, MH-1236).

Does ZN bind the canton? By its own čl. 1, yes. U-27/09 struck the cantons from čl. 1 of another law, the Zakon o državnoj
službi. Ustav FBiH čl. IV.C.12 takes a law out of application when the Constitutional Court finds *that* law unconstitutional, and
čl. IV.C.11 has a court that doubts a law refer the question to that Court. No decision on ZN is known, so it applies.

Modelling choices.
* 'zasnivanje radnog odnosa u Ministarstvu' covers the person taken over: before, the person had no employment in the Ministry,
  and ZN itself calls the step 'prijem u radni odnos' (čl. 22 st. 3, 5). A reading on which a take-over only continues an
  employment would leave čl. 56 without application here (`no_collision_if_continued`).
* 'javni oglas' and 'interni oglas' are two things: ZN sets them apart (čl. 21, 23), and an advertisement only employees of civil
  service bodies may answer is not public.
* The conduct is whether the person is employed and whether a public advertisement preceded.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms. SBK čl. 55 limits what applies through
  čl. 55; it cannot make a federal law that applies by its own čl. 1 yield, so it is not encoded as `yields`.
-/

namespace BihLaw.Findings.Bih1164

open BihLaw

/-- A person who may be employed on a post of a body of the administration. -/
structure Case where
  /-- The post is in the SBK Ministry of Internal Affairs, a cantonal body (ZN čl. 1). -/
  inMinistry : Bool
  /-- The person would found an employment in the Ministry (not a move inside it, ZN čl. 19). -/
  foundsEmployment : Bool
  /-- The post is one of a 'namještenik' (ZN čl. 3, 6), not of a civil servant or police officer. -/
  employeePost : Bool
  /-- 'upražnjeno radno mjesto' -/
  vacant : Bool
  /-- Days the internal advertisement was open; `none`: none was published (ZN čl. 21 st. 1, 3). -/
  internalAdvertisementDays : Option Nat
  /-- The person is a namještenik of another civil service body in the Federation (ZN čl. 21 st. 1, 2). -/
  employeeOfOtherBody : Bool
  /-- The person is on the list of those who meet all conditions of the internal advertisement (ZN čl. 22 st. 2, 3). -/
  onList : Bool
  /-- Employment for a fixed term (ZN čl. 30). -/
  fixedTerm : Bool
  deriving DecidableEq, Repr

/-- What the minister does. -/
structure Decision where
  employs : Bool
  /-- A public advertisement preceded. -/
  afterPublicAdvertisement : Bool
  deriving DecidableEq, Repr

/-- SBK čl. 56 (quoted above).

Conditions encoded: founding an employment in the Ministry; the text sets no other. Compliant: no employment, or one after a
public advertisement. -/
def cantonal : Norm Case Decision :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
        article := "čl. 56" }
    enacted := 19970314
    scope := fun c => c.inMinistry = true ∧ c.foundsEmployment = true
    deontic := .duty fun _ d => d.employs = true → d.afterPublicAdvertisement = true }

/-- ZN čl. 22 st. 3 with čl. 1, 21 and 23 st. 1 (quoted above).

Conditions encoded: a vacant post of a namještenik in a cantonal body (here the Ministry); an internal advertisement open for at
least 10 days; a namještenik of another civil service body; on the list of those who meet all its conditions. Allows: employing
the person, no public advertisement having preceded (it comes only when the internal one fails). -/
def federal : Norm Case Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 21 st. 1, čl. 22 st. 3" }
    enacted := 20050816
    scope := fun c => c.inMinistry = true ∧ c.employeePost = true ∧ c.vacant = true ∧
      (∃ n, c.internalAdvertisementDays = some n ∧ 10 ≤ n) ∧ c.employeeOfOtherBody = true ∧ c.onList = true
    exceptions :=
      [{ source :=
           { jurisdiction := .fbih, rank := .law,
             act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
             gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 30 st. 7" }
         holds := fun c => c.fixedTerm = true }]
    deontic := .permission fun _ d => d.employs = true ∧ d.afterPublicAdvertisement = false }

/-- Witness: a vacant post of an administrative employee in the Ministry; the internal advertisement was open for ten days; an
employee of a municipal body applied for permanent employment and meets all its conditions. -/
def witness : Case :=
  { inMinistry := true, foundsEmployment := true, employeePost := true, vacant := true, internalAdvertisementDays := some 10,
    employeeOfOtherBody := true, onList := true, fixedTerm := false }

/-- The federal law lets the minister employ the person permanently from the list of the internal advertisement; the cantonal law forbids any
employment in the Ministry that no public advertisement preceded. Two legal orders, no clause giving way: genuine. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, ⟨10, rfl, Nat.le_refl _⟩, rfl, rfl⟩,
      fun _ he => by cases he with
        | head => exact fun h => Bool.noConfusion h
        | tail _ h => cases h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the internal advertisement gave no suitable candidate, čl. 22 st. 3 allows nothing and nothing collides; the
public advertisement of čl. 23 st. 1 then meets čl. 56 too. -/
theorem no_collision_without_list (c : Case) (h : c.onList = false) : ¬ Collide federal cantonal c :=
  fun ⟨hf, _, _⟩ => Bool.noConfusion (h.symm.trans hf.1.2.2.2.2.2)

/-- The reading not followed: were a take-over no founding of an employment, čl. 56 would not reach it. -/
theorem no_collision_if_continued (c : Case) (h : c.foundsEmployment = false) : ¬ Collide federal cantonal c :=
  fun ⟨_, hc, _⟩ => Bool.noConfusion (h.symm.trans hc.1.2)

end BihLaw.Findings.Bih1164
