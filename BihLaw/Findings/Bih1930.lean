import BihLaw.Defeasible

/-!
# BIH-1930: late documents for an archived file in Zapadnohercegovački kanton: the file is issued without a receipt (FBiH Pravilnik o kancelarijskom poslovanju čl. 85 st. 4) vs only against a receipt (ŽZH Pravilnik o uredskom poslovanju čl. 94 st. 2)

Proved in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: a file already in the archive is issued from it to an employee of the same body. Issuing to other bodies needs the head's approval
  (federal čl. 85 st. 5, cantonal čl. 94 st. 4) and is left out. Conduct: whether a receipt ('revers', 'priznanica') is made out.
* 'Izdaje se bez reversa' is read in its weaker sense, that no receipt is needed: leave to issue the file without one. The cantonal 'samo uz izdavanje priznanice'
  forbids that. If the words rule the receipt out, the two are opposite duties and collide as well (`conflict_if_receipt_ruled_out`).
* The federal rule speaks of 'izdaje se' and 'ponovo vraća u arhivu', so the file does leave the archive, as in the cantonal 'izdaju se iz pismohrane'. If the
  documents are added inside the archive and nothing is issued, neither rule applies (`no_collision_if_not_issued`).
* The cantonal rulebook has no exception for late documents; inside the federal one st. 4 is the exception to the receipt of st. 2.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1930

open BihLaw

/-- An archived file of an administrative body in the canton, wanted by an employee of that body. -/
structure ArchivedFile where
  /-- it is taken out of the archive ('izdaje se', 'izdaju se iz pismohrane') -/
  issued : Bool
  /-- to have documents joined to it that came after it was archived ('radi združivanja (kompletiranja) priključiti akte primljene poslije njegovog arhiviranja') -/
  forLateDocuments : Bool
  deriving DecidableEq, Repr

/-- How the file is issued. -/
structure Issue where
  receipt : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 85 st. 4: "Ako predmetu koji je stavljen u arhivu treba radi združivanja (kompletiranja) priključiti akte primljene poslije njegovog arhiviranja, taj
predmet izdaje se bez reversa i nakon združivanja ponovo vraća u arhivu." -/
def fbihWithoutReceipt : Norm ArchivedFile Issue :=
  { source := fbih "čl. 85 st. 4"
    enacted := 20191228
    scope := fun f => f.issued = true ∧ f.forLateDocuments = true
    deontic := .permission fun _ i => i.receipt = false }

/-- Cantonal čl. 94 st. 2: "Predmeti odloženi u pismohrani izdaju se iz pismohrane samo uz izdavanje priznanice …" -/
def cantonReceipt : Norm ArchivedFile Issue :=
  { source := canton "čl. 94 st. 2"
    enacted := 20210214
    scope := fun f => f.issued = true
    deontic := .duty fun _ i => i.receipt = true }

/-- The rules collide exactly where an archived file is issued for late documents. -/
theorem collide_iff (f : ArchivedFile) :
    Collide fbihWithoutReceipt cantonReceipt f ↔ f.issued = true ∧ f.forLateDocuments = true :=
  ⟨fun h => h.1.1, fun h => ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.1,
    ⟨false⟩, rfl, fun hr => Bool.noConfusion hr⟩⟩

/-- The witness in words: a delivery slip reaches a municipality a week after the file was archived, and the file is issued to the case officer to have it joined. The
federal rulebook has it issued without a receipt; the cantonal one lets no archived file out without one. The rulebooks belong to two legal orders and
neither yields to the other. -/
theorem conflict : GenuineConflict fbihWithoutReceipt cantonReceipt :=
  ⟨⟨true, true⟩, (collide_iff _).mpr ⟨rfl, rfl⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The stronger reading: 'bez reversa' rules the receipt out. -/
def fbihNoReceipt : Norm ArchivedFile Issue :=
  { fbihWithoutReceipt with deontic := .duty fun _ i => i.receipt = false }

theorem conflict_if_receipt_ruled_out : GenuineConflict fbihNoReceipt cantonReceipt :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: documents added inside the archive, with nothing issued. -/
theorem no_collision_if_not_issued (b : Bool) : ¬ Collide fbihWithoutReceipt cantonReceipt ⟨false, b⟩ :=
  fun h => Bool.noConfusion ((collide_iff _).mp h).1

end BihLaw.Findings.Bih1930
