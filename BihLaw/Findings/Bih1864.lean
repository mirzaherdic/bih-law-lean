import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1864: official documents of the HNK Ministry of Internal Affairs asked for by an ombudsman: kept secret (Zakon o unutrašnjim poslovima čl. 60 st. 1) vs opened to the ombudsman (Ustav HNK čl. 14 st. 1)

Rejected candidate, proved here (MH-1366): both duties can be met.

HNK Zakon o unutrašnjim poslovima:
* čl. 60 st. 1: 'Službenik i namještenik Ministarstva dužan je da službene dokumente i radnje drži u tajnosti.' St. 3 calls the object
  'službena tajna' and leaves the details to the minister.
* čl. 2 item 1 has the Ministry carry out the canton's Constitution. Čl. 79 st. 4: 'Pitanja koja nisu regulisana ovim Zakonom
  regulisaju se odgovarajućim odredbama važećih federalnih ili kantonalnih zakona …'.

Ustav HNK čl. 14 st. 1: 'Organi Kantona grad i općina će ombudsmanima, na njihov zahtjev, omogućiti ispitivanje djelatnosti bilo koje
institucije Kantona …, omogućiti i istraživanja svih službenih dokumenata uključujući tajne, kao i sudske i upravne spise i omogućiti
saradnju svake osobe uključujući bilo kog službenika …'.

Ustav Federacije BiH čl. II.B.7 st. 2: 'Ombudsmen, njegovi zamjenici i svaka osoba koja provodi istragu …, dužni su čuvati tajnost
dobivenih informacija …'.

**Reading.** To keep a document 'u tajnosti' is not to disclose it to those with no right to it. Čl. 60 names no recipient who has such
a right. The Constitution names one, and calls the documents 'tajne' although the ombudsman examines them: their secrecy goes on, and
the ombudsman is bound by it. Read as forbidding every disclosure, čl. 60 would also keep a file from the prosecutor and
the court. The findings on police secrecy (BIH-1753 to BIH-1758) read the duty the same way.

So: read as secrecy from everybody, čl. 60 st. 1 collides with čl. 14 st. 1 and the higher rank would not settle it
(`literal_genuine`); read as above, nothing collides in any situation (`compatible`).

Modelling choice, in the conflict's favour: the duty of čl. 14 st. 1, which binds the canton's bodies, is taken as binding the
official who holds the document.
-/

namespace BihLaw.Findings.Bih1864

/-- A document in the hands of a civil servant or employee of the Ministry. -/
structure Case where
  /-- one of the Ministry's 'službeni dokumenti' -/
  officialDocument : Bool
  /-- an ombudsman asked to examine it -/
  ombudsmanRequest : Bool
  deriving DecidableEq, Repr

/-- To whom the official opens the document. -/
structure Conduct where
  toOmbudsman : Bool
  /-- to anyone with no right to it -/
  toUnauthorised : Bool
  deriving DecidableEq, Repr

/-- What 'drži u tajnosti' asks. -/
inductive Reading where
  /-- no disclosure to those with no right to the document -/
  | fromUnauthorised
  /-- no disclosure to anybody -/
  | fromEverybody
  deriving DecidableEq, Repr

def Reading.Kept : Reading → Conduct → Prop
  | .fromUnauthorised, c => c.toUnauthorised = false
  | .fromEverybody, c => c.toUnauthorised = false ∧ c.toOmbudsman = false

/-- čl. 60 st. 1 (quoted above). Conditions encoded: an official document of the Ministry, held by its civil servant or employee (the
situation type). Compliant: it is kept secret. -/
def secrecy (ρ : Reading) : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
        article := "čl. 60 st. 1" }
    scope := fun s => s.officialDocument = true
    deontic := .duty fun _ c => ρ.Kept c }

/-- Ustav HNK čl. 14 st. 1 (quoted above). Conditions encoded: an official document, secret or not; the ombudsman's request. Compliant:
the ombudsman may examine it. -/
def ombudsmanAccess : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
        act := "Ustav Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04; Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)",
        article := "čl. 14 st. 1" }
    scope := fun s => s.officialDocument = true ∧ s.ombudsmanRequest = true
    deontic := .duty fun _ c => c.toOmbudsman = true }

/-- The official opens the document to the ombudsman and to nobody without a right to it: both duties are met, in every situation. -/
theorem compatible (s : Case) : ¬ Collide (secrecy .fromUnauthorised) ombudsmanAccess s :=
  fun ⟨_, _, h⟩ => h { toOmbudsman := true, toUnauthorised := false } ⟨rfl, rfl⟩

/-- The rejection of BIH-1864, proved. -/
theorem not_genuine : ¬ GenuineConflict (secrecy .fromUnauthorised) ombudsmanAccess :=
  fun ⟨s, h⟩ => compatible s h.1

/-- The candidate's reading: secrecy from everybody. An ombudsman examining a complaint of ill-treatment asks for the file; the official
cannot both open it and keep it from everybody. The Constitution's higher rank would name the norm to apply without settling the
pair. -/
theorem literal_genuine : GenuineConflict (secrecy .fromEverybody) ombudsmanAccess :=
  ⟨{ officialDocument := true, ombudsmanRequest := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1864
