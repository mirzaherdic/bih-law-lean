import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1342: taking over an employee (namještenik) in Tuzlanski kanton without an internal advertisement: TK čl. 71 st. 4, 72 st. 2 vs FBiH Zakon o namještenicima čl. 21 st. 1

Formalized in MH-1008.

TK Zakon o državnoj službi:
* čl. 71 st. 4: 'Орган државне службе може, на основу писменог споразума са другим органом државне службе у Кантону, независно од
  нивоа власти и уз сагласност намјештеника, преузети намјештеника са сличног радног мјеста, узимајући у обзир услове прописане у
  ставу (2) овог члана' (st. 2: ratings, engagement and results).
* čl. 72 st. 2: the post is filled 'на начин за који се … одлучи руководилац органа државне службе'. Čl. 73 st. 1: only a post not
  filled under čl. 71 'може' be filled by an internal advertisement, so čl. 71 needs none.

FBiH Zakon o namještenicima (ZN):
* čl. 21 st. 1: 'Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja namještenika iz drugog
  organa državne službe o čemu se objavljuje interni oglas.' Čl. 19: the head first considers a move inside the body.
* čl. 74 st. 1 tač. 5: fines the head who fills the post by take-over 'bez objavljivanja internog oglasa (član 21.)'.
* Outside čl. 21: a redundant employee moved from another body (čl. 39 st. 3 tač. 2).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The situation is the filling of one post by taking over an employee of another body; the conduct is whether an internal
  advertisement is published.
* ZN čl. 27 extends to employees the 'eksterni premještaj' of the Zakon o državnoj službi. That is its čl. 35a (heading 'Eksterni
  premještaj i raspoređivanje'), a move to an institution of BiH; its čl. 22b ('Sporazumno preuzimanje', added by 8/06) is another
  institute, and ZN čl. 74 st. 1 tač. 5 leaves no room for it. So čl. 27 is no exception for a take-over between bodies.
* The head could publish an advertisement voluntarily, so čl. 71 st. 4 is a permission, not a prohibition of advertising.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1342

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The filling of a post by taking over an employee of another body. -/
structure TakeOver where
  /-- Both bodies are bodies of the canton, its cities or municipalities. -/
  inCanton : Bool
  /-- 'упражњено радно мјесто намјештеника' / 'upražnjeno radno mjesto namještenika' -/
  vacantEmployeePost : Bool
  /-- The post was filled by a move inside the body (TK čl. 71 st. 1, ZN čl. 19). -/
  filledInternally : Bool
  /-- 'на основу писменог споразума' -/
  writtenAgreement : Bool
  /-- 'уз сагласност намјештеника' -/
  consent : Bool
  /-- 'са сличног радног мјеста' -/
  similarPost : Bool
  /-- 'узимајући у обзир услове прописане у ставу (2)' -/
  ratingsConsidered : Bool
  /-- A redundant employee moved from another body (ZN čl. 39 st. 3 tač. 2). -/
  redundant : Bool
  deriving DecidableEq, Repr

/-- Whether an internal advertisement is published for the take-over. -/
structure Procedure where
  internalAdvertisement : Bool
  deriving DecidableEq, Repr

/-- TK čl. 71 st. 4 with čl. 72 st. 2 (quoted above).

Conditions encoded: a body in the canton and another one there; a vacant employee post not filled internally; a written agreement;
the employee's consent; a similar post; the conditions of st. 2 considered. Allows: the take-over with no internal advertisement. -/
def cantonal : Norm TakeOver Procedure :=
  { source := tkSource "čl. 71 st. 4"
    enacted := 20210511
    scope := fun t => t.inCanton = true ∧ t.vacantEmployeePost = true ∧ t.filledInternally = false ∧ t.writtenAgreement = true ∧
      t.consent = true ∧ t.similarPost = true ∧ t.ratingsConsidered = true
    deontic := .permission fun _ p => p.internalAdvertisement = false }

/-- ZN čl. 39 st. 3 tač. 2: 'premještanjem u drugi organ državne službe istog ili različitog nivoa vlasti'. -/
def redundancy : Exception TakeOver :=
  { source := znSource "čl. 39 st. 3 tač. 2", holds := fun t => t.redundant = true }

/-- ZN čl. 21 st. 1 with čl. 1 and 19 (quoted above).

Conditions encoded: a cantonal, city or municipal body; a vacant employee post; not filled by a move inside the body; exception
čl. 39. Compliant: an internal advertisement is published for the take-over. -/
def federal : Norm TakeOver Procedure :=
  { source := znSource "čl. 21 st. 1"
    enacted := 20050816
    scope := fun t => t.inCanton = true ∧ t.vacantEmployeePost = true ∧ t.filledInternally = false
    exceptions := [redundancy]
    deontic := .duty fun _ p => p.internalAdvertisement = true }

/-- Witness: a vacant employee post in a cantonal ministry, nobody in it to move there; a municipality agrees in writing to hand
over an employee from a similar post, who consents and is not redundant. -/
def witness : TakeOver :=
  { inCanton := true, vacantEmployeePost := true, filledInternally := false, writtenAgreement := true, consent := true,
    similarPost := true, ratingsConsidered := true, redundant := false }

/-- In the witness the cantonal law lets the head take the employee over with nothing published; ZN asks for the internal
advertisement. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨rfl, rfl, rfl⟩, by simp [federal, redundancy, witness]⟩,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without the employee's consent čl. 71 st. 4 allows nothing. -/
theorem no_collision_without_consent (t : TakeOver) (h : t.consent = false) : ¬ Collide cantonal federal t :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.2.2.1)

/-- Control: a redundant employee may be moved without an advertisement under ZN too. -/
theorem no_collision_redundant (t : TakeOver) (h : t.redundant = true) : ¬ Collide cantonal federal t :=
  not_collide_of_defeated_right ⟨redundancy, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1342
