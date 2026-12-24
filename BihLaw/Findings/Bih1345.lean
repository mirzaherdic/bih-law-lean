import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1345: taking over an employee (namještenik) in Zapadnohercegovački kanton without an internal advertisement: ŽZH čl. 22 st. 1, 3 vs FBiH Zakon o namještenicima čl. 21 st. 1

Formalized in MH-1016. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH
Zakon o namještenicima u organima državne službe.

ŽZH:
* čl. 22 st. 1: 'Tijelo državne službe može sporazumno s drugim tijelom državne službe u Županiji, uz suglasnost ili pismeni zahtjev
  namještenika, preuzeti namještenika na poziciju koja je odgovarajuća poziciji s koje se vrši preuzimanje.' St. 3: 'Preuzimanje se
  vrši pismenim sporazumom tijela državne službe.'
* čl. 21 st. 1: a vacant post is filled by an internal competition; čl. 57 tač. e: fines filling a post by take-over 'bez objavljivanja
  internog natječaja (članak 21.)'.

ZN:
* čl. 21 st. 1: 'Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja namještenika iz drugog
  organa državne službe o čemu se objavljuje interni oglas.' Čl. 19: the head first considers a move inside the body.
* čl. 74 st. 1 tač. 5: fines the head who fills the post by take-over 'bez objavljivanja internog oglasa (član 21.)'.
* Outside čl. 21: a redundant employee moved to another body (čl. 39 st. 3 tač. 2).

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause
by which ZN gives way.

Modelling choices.
* The situation is the filling of one post by taking over an employee of another body; the conduct is whether an internal
  advertisement is published.
* Does ŽZH itself allow the take-over without one, despite its čl. 21 st. 1 and 57 tač. e? Yes, on either reading of čl. 57 tač. e proved
  in BIH-1300: čl. 22 is a way of filling a post of its own, and the strictly narrower rule of the same act.
* Čl. 22 st. 2 (take-over without the employee's consent, for stated needs of the service) is a second permission of the same kind and
  is left out; it makes the clash no smaller.
* The head could publish an advertisement voluntarily, so čl. 22 st. 1 is a permission, not a prohibition of advertising.
* ZN čl. 27 extends to employees the 'eksterni premještaj' of the Zakon o državnoj službi. That is its čl. 35a, a move to an institution
  of BiH; its čl. 22b ('Sporazumno preuzimanje', added by 8/06) is another institute, and ZN čl. 74 st. 1 tač. 5 leaves no room for it.
  So čl. 27 is no exception for a take-over between bodies (the reading of BIH-1342).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1345

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The filling of a post by taking over an employee of another body. -/
structure TakeOver where
  /-- Both bodies are bodies of the canton, its cities or municipalities (ŽZH čl. 1, 22 st. 1; ZN čl. 1). -/
  inCanton : Bool
  /-- 'upražnjeno radno mjesto namještenika' -/
  vacantEmployeePost : Bool
  /-- The post was filled by a move inside the body (ZN čl. 19). -/
  filledInternally : Bool
  /-- 'pismenim sporazumom tijela državne službe' -/
  writtenAgreement : Bool
  /-- 'uz suglasnost ili pismeni zahtjev namještenika' -/
  consentOrRequest : Bool
  /-- 'na poziciju koja je odgovarajuća poziciji s koje se vrši preuzimanje' -/
  correspondingPosition : Bool
  /-- A redundant employee moved from another body (ZN čl. 39 st. 3 tač. 2). -/
  redundant : Bool
  deriving DecidableEq, Repr

/-- Whether an internal advertisement is published for the take-over. -/
structure Procedure where
  internalAdvertisement : Bool
  deriving DecidableEq, Repr

/-- ŽZH čl. 22 st. 1 with st. 3 (quoted above).

Conditions encoded: a body in the canton and another one there; a vacant employee post; a written agreement of the bodies; the
employee's consent or written request; a corresponding position. Allows: the take-over with no internal advertisement. The article has
its present content since 14/13 (1. 8. 2013). -/
def cantonal : Norm TakeOver Procedure :=
  { source := zzhSource "čl. 22 st. 1"
    enacted := 20130801
    scope := fun t => t.inCanton = true ∧ t.vacantEmployeePost = true ∧ t.writtenAgreement = true ∧ t.consentOrRequest = true ∧
      t.correspondingPosition = true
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

/-- Witness: a vacant employee post in a cantonal ministry, nobody in it moved there; a municipality agrees in writing to hand over an
employee from a corresponding position, who consents and is not redundant. -/
def witness : TakeOver :=
  { inCanton := true, vacantEmployeePost := true, filledInternally := false, writtenAgreement := true, consentOrRequest := true,
    correspondingPosition := true, redundant := false }

/-- In the witness the cantonal law lets the head take the employee over with nothing published; ZN asks for the internal
advertisement. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨rfl, rfl, rfl⟩, by simp [federal, redundancy, witness]⟩,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without the employee's consent or request čl. 22 st. 1 allows nothing. -/
theorem no_collision_without_consent (t : TakeOver) (h : t.consentOrRequest = false) : ¬ Collide cantonal federal t :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.2.1)

/-- Control: a redundant employee may be moved without an advertisement under ZN too. -/
theorem no_collision_redundant (t : TakeOver) (h : t.redundant = true) : ¬ Collide cantonal federal t :=
  not_collide_of_defeated_right ⟨redundancy, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1345
