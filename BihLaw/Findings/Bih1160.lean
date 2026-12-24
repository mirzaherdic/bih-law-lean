import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1160: employing a namještenik in the HNK Ministry of Internal Affairs without a public advertisement (HNK Zakon o unutrašnjim poslovima čl. 56 st. 2) vs filling the post by a public advertisement when the internal one fails (FBiH Zakon o namještenicima čl. 23 st. 1)

Formalized in MH-937.

HNK Zakon o unutrašnjim poslovima:
* čl. 56 st. 1: 'Radni odnos u Ministarstvu ne može se zasnivati bez javnog oglasa.' St. 2: 'Izuzetno od odredbe stava 1. ovog
  člana, radni odnos u Ministarstvu može se zasnovati bez javnog oglasa kad o tome odluči ministar.'
* čl. 55: the laws on the staff of the canton's administration apply to the Ministry's staff 'ako zakonom nije drugačije
  propisano'.

FBiH Zakon o namještenicima (ZN):
* čl. 1: it governs the status of employees 'u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i općina'.
* čl. 21 st. 1: a vacant post is first filled by take-over from another body, through an internal advertisement.
* čl. 23 st. 1: 'Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda se popuna tog radnog
  mjesta vrši putem javnog oglašavanja.' Čl. 74 st. 1 tač. 6 fines the head who employs without it.
* Cases the act itself takes out: the next candidate of the reserve list (čl. 29 st. 1), a trainee who passed the exam
  ('postavlja se bez javnog oglasa', čl. 38 st. 1), external transfer (čl. 27), a redundant employee moved from another body
  (čl. 39 st. 3 tač. 2).

Does ZN bind the canton? By its own čl. 1, yes. U-27/09 struck the cantons from čl. 1 of another law, the Zakon o državnoj
službi. Ustav FBiH čl. IV.C.12 tač. b takes a law out of application when the Constitutional Court finds *that* law
unconstitutional, and čl. IV.C.11 has a court that doubts a law refer it to that Court, not set it aside. No finding on ZN is
known, so it applies.

Modelling choices.
* The situation is one employment in the Ministry; the conduct is whether it follows a public advertisement.
* A move inside the Ministry (čl. 19) founds no employment and is outside the situation type.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms. ZN gives way nowhere to a cantonal law on
  this point. HNK čl. 55 makes the general staff laws yield to the HNK law only so far as they apply through čl. 55; it cannot
  make a federal law that applies by its own čl. 1 yield, so it is not encoded as `yields` of čl. 23.
-/

namespace BihLaw.Findings.Bih1160

open BihLaw

/-- One employment in a body of the administration. -/
structure Employment where
  /-- 'radni odnos u Ministarstvu' (the HNK Ministry of Internal Affairs, a cantonal body of ZN čl. 1) -/
  inMinistry : Bool
  /-- The post is one of a 'namještenik' (ZN čl. 3, 6), not of a civil servant or police officer. -/
  employeePost : Bool
  /-- 'upražnjeno radno mjesto' -/
  vacant : Bool
  /-- 'ne može popuniti putem internog oglasa' -/
  internalAdvertisementFailed : Bool
  /-- 'kad o tome odluči ministar': the minister decided to employ without a public advertisement. -/
  ministerDecided : Bool
  /-- The next candidate of the reserve list of an earlier public advertisement (ZN čl. 29 st. 1). -/
  fromReserveList : Bool
  /-- A trainee who passed the professional exam (ZN čl. 38 st. 1). -/
  traineeWhoPassed : Bool
  /-- An external transfer, or a redundant employee moved from another body (ZN čl. 27, 39 st. 3 tač. 2). -/
  transferred : Bool
  deriving DecidableEq, Repr

/-- Whether the employment follows a public advertisement. -/
structure Hiring where
  publicAdvertisement : Bool
  deriving DecidableEq, Repr

/-- HNK čl. 56 st. 2 (quoted above).

Conditions encoded: employment in the Ministry; the minister so decided. The text sets no other. Allows: employing without a
public advertisement. -/
def cantonal : Norm Employment Hiring :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
        article := "čl. 56 st. 2" }
    scope := fun e => e.inMinistry = true ∧ e.ministerDecided = true
    deontic := .permission fun _ h => h.publicAdvertisement = false }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- ZN čl. 29 st. 1: 'prima u radni odnos sljedećeg kandidata sa rezervne liste'. -/
def reserveList : Exception Employment :=
  { source := znSource "čl. 29 st. 1", holds := fun e => e.fromReserveList = true }

/-- ZN čl. 38 st. 1: 'Pripravnik koji uspješno položi stručni ispit postavlja se bez javnog oglasa'. -/
def trainee : Exception Employment :=
  { source := znSource "čl. 38 st. 1", holds := fun e => e.traineeWhoPassed = true }

/-- ZN čl. 27 (external transfer) and čl. 39 st. 3 tač. 2 ('premještanjem u drugi organ državne službe'). -/
def transfer : Exception Employment :=
  { source := znSource "čl. 27, čl. 39 st. 3 tač. 2", holds := fun e => e.transferred = true }

/-- ZN čl. 23 st. 1 (quoted above), with čl. 1 and 3.

Conditions encoded: a post of a namještenik in a cantonal body (here the Ministry); vacant; it cannot be filled by the internal
advertisement; exceptions čl. 27, 29, 38, 39. Compliant: employment by a public advertisement. -/
def federal : Norm Employment Hiring :=
  { source := znSource "čl. 23 st. 1"
    enacted := 20050816
    scope := fun e => e.inMinistry = true ∧ e.employeePost = true ∧ e.vacant = true ∧ e.internalAdvertisementFailed = true
    exceptions := [reserveList, trainee, transfer]
    deontic := .duty fun _ h => h.publicAdvertisement = true }

/-- Witness: a vacant post of an administrative employee; the internal advertisement brought no suitable candidate; the minister
decides to employ a person from outside without a public advertisement. -/
def witness : Employment :=
  { inMinistry := true, employeePost := true, vacant := true, internalAdvertisementFailed := true, ministerDecided := true,
    fromReserveList := false, traineeWhoPassed := false, transferred := false }

/-- In the witness the minister's decision is all čl. 56 st. 2 asks, so the cantonal law allows the employment without a public
advertisement; čl. 23 st. 1 ZN requires one, and none of its exceptions is met. Two legal orders, no clause giving way:
genuine. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨rfl, rfl, rfl, rfl⟩, by simp [federal, reserveList, trainee, transfer, witness]⟩,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without the minister's decision čl. 56 st. 2 allows nothing. -/
theorem no_collision_without_decision (e : Employment) (h : e.ministerDecided = false) : ¬ Collide cantonal federal e :=
  fun ⟨hc, _, _⟩ => Bool.noConfusion (h.symm.trans hc.1.2)

/-- Control: a trainee who passed the exam is appointed without a public advertisement under both laws. -/
theorem no_collision_trainee (e : Employment) (h : e.traineeWhoPassed = true) : ¬ Collide cantonal federal e :=
  not_collide_of_defeated_right ⟨trainee, List.Mem.tail _ (List.Mem.head _), h⟩

end BihLaw.Findings.Bih1160
