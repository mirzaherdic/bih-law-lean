import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1512: Reports and plans of city and municipal inspections in Zapadnohercegovački kanton: the 'legal person' that does not submit them shall be fined 2,000–15,000 KM (Zakon o inspekcijama čl. 177 st. 4) vs a city or municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-1063. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZoP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25.

ZIŽ čl. 177 st. 4: 'Novčanom kaznom od 2.000,00 KM do 15.000,00 KM kaznit će se za prekršaj pravna osoba ako: a) ne podnosi redovita
izvješća o obavljenom inspekcijskom nadzoru Županijskoj upravi (članak 173. stavak (1)); b) na zahtjev Županijske uprave ne dostavi
posebno izvješće … (članak 173. stavak (2)); c) ne dostavi Županijskoj upravi mjesečni, tromjesečni i godišnji plan vršenja inspekcijskih
nadzora (članak 173a.).'

ZoP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.'

**The legal person is the city or municipality.** The duties cited bind only 'gradska i općinska inspekcijska tijela' (čl. 173 st. 1,
173a) and 'općinska odnosno gradska inspekcija' (čl. 173 st. 2). ZIŽ čl. 2 tač. i: 'inspekcijsko tijelo-Županijska uprava i jedinica
lokalne samouprave unutar koje su organizirane pojedine inspekcije.' The unit of local self-government has legal personality (canton's
Zakon o lokalnoj samoupravi čl. 4; FBiH Zakon o principima lokalne samouprave čl. 6). Were an inspection body a legal person of its
own, ZoP čl. 10 would not name it and nothing would collide (`no_collision_separate_body`), but čl. 2 tač. i does not know such a body.

**ZoP binds the misdemeanours of cantonal laws**: čl. 12 st. 1, čl. 15 st. 1. Čl. 10 has no exception.

**Kind.** ZIŽ čl. 177 st. 4 orders the court (or the body issuing the misdemeanour order) to fine; ZoP čl. 10 forbids to hold the
municipality liable, and a fine presupposes liability (ZoP čl. 2 st. 2, čl. 21 st. 1). Two duties on one decision. The same defect can
be described as a rule that never lawfully applies. Čl. 177 st. 4 cannot be read down to other legal persons: it cites only duties of
cities and municipalities. The fine of the responsible person (čl. 177 st. 5) is not affected.

**Priority.** ZoP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
It names the norm to apply. Across legal orders this shows that the cantonal provision is unlawful and does not settle the pair
(`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law"): `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih1512

/-- Which legal person is before the court. -/
inductive Person where
  /-- A city or municipality within which inspections are organised (ZIŽ čl. 2 tač. i). -/
  | cityOrMunicipality
  /-- A city or municipal inspection body that would be a legal person of its own; the ZIŽ does not know one. -/
  | separateBody
  /-- Any other legal person. -/
  | other
  deriving DecidableEq, Repr

/-- The duties of ZIŽ čl. 173 and 173a towards the Županijska uprava. -/
inductive Omission where
  /-- The monthly report (čl. 173 st. 1; čl. 177 st. 4 tač. a). -/
  | regularReport
  /-- The special report asked for (čl. 173 st. 2; čl. 177 st. 4 tač. b). -/
  | specialReport
  /-- The monthly, quarterly or yearly plan (čl. 173a; čl. 177 st. 4 tač. c). -/
  | plan
  deriving DecidableEq, Repr

structure Case where
  person : Person
  /-- What it culpably did not submit, if anything (ZoP čl. 2 st. 2). -/
  omitted : Option Omission
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- Held liable and fined this amount, in KM. -/
  | fined (amount : Nat)
  /-- Not held liable. -/
  | notLiable
  deriving DecidableEq, Repr

/-- ZIŽ čl. 177 st. 4 with čl. 173, 173a and čl. 2 tač. i (quoted above). Conditions: a legal person bound by those duties did not fulfil
one. Compliant: a fine of 2.000 to 15.000 KM. -/
def fineOwed : Norm Case Decision :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
        gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 177 st. 4, čl. 173, čl. 173a, čl. 2 tač. i" }
    scope := fun c => (c.person = .cityOrMunicipality ∨ c.person = .separateBody) ∧ ∃ o, c.omitted = some o
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 2000 ≤ x ∧ x ≤ 15000 }

/-- ZoP čl. 10 (quoted above). Condition: the person is a city or municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
        article := "čl. 10" }
    scope := fun c => c.person = .cityOrMunicipality
    deontic := .duty fun _ d => d = .notLiable }

/-- Every omission of a city or municipality. -/
theorem collide_of (o : Omission) : Collide fineOwed notLiable ⟨.cityOrMunicipality, some o⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, o, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩

/-- A municipality in the canton with its own inspectors sends the Županijska uprava no monthly report. ZIŽ čl. 177 st. 4 tač. a has the
legal person fined; the only legal person bound is the municipality, which ZoP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable :=
  ⟨⟨.cityOrMunicipality, some .regularReport⟩, collide_of .regularReport,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a body that is a legal person of its own is not named in ZoP čl. 10. -/
theorem no_collision_separate_body (o : Option Omission) : ¬ Collide fineOwed notLiable ⟨.separateBody, o⟩ :=
  fun ⟨_, h, _⟩ => Person.noConfusion h.1

end BihLaw.Findings.Bih1512
