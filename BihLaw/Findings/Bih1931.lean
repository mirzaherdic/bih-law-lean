import BihLaw.Defeasible

/-!
# BIH-1931: where the receipt for a file taken out of the archive is kept in Zapadnohercegovački kanton: in a separate folder (FBiH Pravilnik o kancelarijskom poslovanju čl. 85 st. 3) vs in the place of the file (ŽZH Pravilnik o uredskom poslovanju čl. 94 st. 2)

Proved in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: a file is issued from the archive to an employee of the body against a signed receipt and has not come back. Conduct: the place of that receipt.
* There is one receipt ('revers', 'priznanica'), signed by the employee and given back when the file returns (both paragraphs). Neither rulebook has it
  made out in two copies; the only copy named is the cantonal 'preslika', left in the file after its return.
* The federal 'poseban fascikl' holds all receipts ('Reversi se čuvaju'); the gap left by one file in its own folder is another place.
* Exception to the federal rule, čl. 85 st. 4: a file issued to have late documents joined has no receipt (BIH-1930).
* If a second copy were kept, both would be met (`no_collision_if_two_copies`); the texts do not provide for one.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1931

open BihLaw

/-- A file issued from the archive to an employee and not yet returned. -/
structure IssuedFile where
  /-- issued to have documents joined that came after it was archived (federal čl. 85 st. 4) -/
  forLateDocuments : Bool
  deriving DecidableEq, Repr

/-- Where the receipt is kept while the file is out. -/
inductive Place where
  /-- 'u posebnom fasciklu' -/
  | separateFolder
  /-- 'na mjesto gdje bi se trebao nalaziti izdani predmet' -/
  | placeOfFile
  | elsewhere
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 85 st. 4: "… taj predmet izdaje se bez reversa …" -/
def noReceipt : Exception IssuedFile :=
  { source := fbih "čl. 85 st. 4", holds := fun f => f.forLateDocuments = true }

/-- Federal čl. 85 st. 3: "Reversi se čuvaju u posebnom fasciklu, a po povratku predmeta, odnosno akta, revers se poništava i vraća službeniku koji ga je
potpisao." -/
def fbihFolder : Norm IssuedFile Place :=
  { source := fbih "čl. 85 st. 3"
    enacted := 20191228
    scope := fun _ => True
    exceptions := [noReceipt]
    deontic := .duty fun _ p => p = .separateFolder }

/-- Cantonal čl. 94 st. 2: "Predmeti odloženi u pismohrani izdaju se iz pismohrane samo uz izdavanje priznanice, koja se nakon izdavanja ulaže na mjesto gdje bi se
trebao nalaziti izdani predmet …" -/
def cantonPlace : Norm IssuedFile Place :=
  { source := canton "čl. 94 st. 2"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun _ p => p = .placeOfFile }

/-- The rules collide for every file issued against a receipt. -/
theorem collide_iff (f : IssuedFile) : Collide fbihFolder cantonPlace f ↔ f.forLateDocuments = false := by
  constructor
  · intro h
    exact Bool.eq_false_iff.mpr fun ht => h.1.2 noReceipt (List.mem_singleton.mpr rfl) ht
  · intro h
    refine ⟨⟨trivial, fun e he hs => ?_⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ hc => Place.noConfusion (hc.1.symm.trans hc.2)⟩
    cases List.mem_singleton.mp he
    exact Bool.false_ne_true (h.symm.trans hs)

/-- The witness in words: a case officer of a cantonal ministry takes an archived file to use it in a new case and signs the receipt. The federal rulebook has the
receipt put in the separate folder for receipts, the cantonal one in the gap left by the file. The rulebooks belong to two legal orders and neither yields to
the other. -/
theorem conflict : GenuineConflict fbihFolder cantonPlace :=
  ⟨⟨false⟩, (collide_iff _).mpr rfl, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## The reading not taken: the receipt may be made out in several copies -/

/-- The places where a copy is kept. -/
abbrev Copies := Place → Prop

def fbihCopy : Norm IssuedFile Copies :=
  { source := fbihFolder.source, scope := fbihFolder.scope, exceptions := fbihFolder.exceptions, deontic := .duty fun _ k => k .separateFolder }

def cantonCopy : Norm IssuedFile Copies :=
  { source := cantonPlace.source, scope := cantonPlace.scope, deontic := .duty fun _ k => k .placeOfFile }

theorem no_collision_if_two_copies (f : IssuedFile) : ¬ Collide fbihCopy cantonCopy f :=
  fun h => h.2.2 (fun _ => True) ⟨trivial, trivial⟩

end BihLaw.Findings.Bih1931
