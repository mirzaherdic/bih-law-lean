import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1343: taking over an employee (namještenik) in Unsko-sanski kanton without an internal advertisement: USK čl. 71, 73 vs FBiH Zakon o namještenicima čl. 21 st. 1

Formalized in MH-1010. "USK" is the Zakon o državnoj službi u Unsko-sanskom kantonu, "ZN" the FBiH Zakon o namještenicima u organima
državne službe.

USK:
* čl. 71: 'Organ državne službe može na osnovu pisanog sporazuma sa drugim organom državne službe uz saglasnost namještenika ili na
  pisani zahtjev namještenika preuzeti namještenika sa istog ili sličnog radnog mjesta.' It asks for no advertisement.
* čl. 73: a post not filled under čl. 70 (move inside the body) and 71 'se popunjava putem javnog oglasa'. No article of the part on
  employees (čl. 67–84) knows an internal advertisement.

ZN:
* čl. 21 st. 1: 'Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja namještenika iz drugog
  organa državne službe o čemu se objavljuje interni oglas.' Čl. 19: the head first considers a move inside the body.
* čl. 74 st. 1 tač. 5: fines the head who fills the post by take-over 'bez objavljivanja internog oglasa (član 21.)'.
* Outside čl. 21: a redundant employee moved from another body (čl. 39 st. 3 tač. 2).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is the filling of one post by taking over an employee of another body; the conduct is whether an internal
  advertisement is published.
* 'Uz saglasnost … ili na pisani zahtjev' are alternatives; the written agreement of the two bodies is needed in both.
* ZN čl. 27 extends to employees the 'eksterni premještaj' of the FBiH Zakon o državnoj službi. That is its čl. 35a (heading 'Eksterni
  premještaj i raspoređivanje'), a move to an institution of BiH; its čl. 22b ('Sporazumno preuzimanje') is another institute, and ZN
  čl. 74 st. 1 tač. 5 leaves no room for it. So čl. 27 is no exception for a take-over between bodies.
* The head could publish an advertisement voluntarily, so čl. 71 is a permission, not a prohibition of advertising. For the same
  reason the order of čl. 73 (a public advertisement next) is not modelled as a second clash.
* The claim is limited to the canton's own administration bodies (USK čl. 1). For cities, municipalities and other services USK čl. 93
  applies the law only 'ako posebnim zakonom nije drugačije propisano', so there it may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1343

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The filling of a post by taking over an employee of another body. -/
structure TakeOver where
  /-- The body that takes the employee over is an administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- 'upražnjeno radno mjesto namještenika' -/
  vacantEmployeePost : Bool
  /-- The post was filled by a move inside the body (USK čl. 70, ZN čl. 19). -/
  filledInternally : Bool
  /-- 'na osnovu pisanog sporazuma sa drugim organom državne službe' -/
  writtenAgreement : Bool
  /-- 'uz saglasnost namještenika' -/
  consent : Bool
  /-- 'na pisani zahtjev namještenika' -/
  writtenRequest : Bool
  /-- 'sa istog ili sličnog radnog mjesta' -/
  sameOrSimilarPost : Bool
  /-- A redundant employee moved from another body (ZN čl. 39 st. 3 tač. 2). -/
  redundant : Bool
  deriving DecidableEq, Repr

/-- Whether an internal advertisement is published for the take-over. -/
structure Procedure where
  internalAdvertisement : Bool
  deriving DecidableEq, Repr

/-- USK čl. 71 with čl. 73 (quoted above).

Conditions encoded: a body of the canton; a vacant employee post not filled internally (čl. 73 takes the ways of čl. 70 and 71
first); a written agreement; the employee's consent or written request; the same or a similar post. Allows: the take-over with no
internal advertisement. -/
def cantonal : Norm TakeOver Procedure :=
  { source := uskSource "čl. 71"
    enacted := 20170816
    scope := fun t => t.cantonalBody = true ∧ t.vacantEmployeePost = true ∧ t.filledInternally = false ∧ t.writtenAgreement = true ∧
      (t.consent = true ∨ t.writtenRequest = true) ∧ t.sameOrSimilarPost = true
    deontic := .permission fun _ p => p.internalAdvertisement = false }

/-- ZN čl. 39 st. 3 tač. 2: 'premještanjem u drugi organ državne službe istog ili različitog nivoa vlasti'. -/
def redundancy : Exception TakeOver :=
  { source := znSource "čl. 39 st. 3 tač. 2", holds := fun t => t.redundant = true }

/-- ZN čl. 21 st. 1 with čl. 1 and 19 (quoted above).

Conditions encoded: a body of the canton; a vacant employee post; not filled by a move inside the body; exception
čl. 39. Compliant: an internal advertisement is published for the take-over. -/
def federal : Norm TakeOver Procedure :=
  { source := znSource "čl. 21 st. 1"
    enacted := 20050816
    scope := fun t => t.cantonalBody = true ∧ t.vacantEmployeePost = true ∧ t.filledInternally = false
    exceptions := [redundancy]
    deontic := .duty fun _ p => p.internalAdvertisement = true }

/-- Witness: a vacant employee post in a cantonal ministry, nobody in it to move there; another ministry agrees in writing to
hand over an employee from a similar post, who consents and is not redundant. -/
def witness : TakeOver :=
  { cantonalBody := true, vacantEmployeePost := true, filledInternally := false, writtenAgreement := true, consent := true,
    writtenRequest := false, sameOrSimilarPost := true, redundant := false }

/-- In the witness čl. 71 lets the head take the employee over with nothing published; ZN asks for the internal advertisement. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl, rfl⟩,
    ⟨⟨rfl, rfl, rfl⟩, by simp [federal, redundancy, witness]⟩,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without a written agreement of the two bodies čl. 71 allows nothing. -/
theorem no_collision_without_agreement (t : TakeOver) (h : t.writtenAgreement = false) : ¬ Collide cantonal federal t :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.2.1)

/-- Control: a redundant employee may be moved without an advertisement under ZN too. -/
theorem no_collision_redundant (t : TakeOver) (h : t.redundant = true) : ¬ Collide cantonal federal t :=
  not_collide_of_defeated_right ⟨redundancy, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1343
