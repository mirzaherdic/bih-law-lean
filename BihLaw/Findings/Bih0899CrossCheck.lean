import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0899, cross-check (MH-1164)

Second formalization, written without reading `BihLaw.Findings.Bih0899` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1164 and the texts in `corpus/canton-10/zakon-o-prostornom-uredjenju/`
(Narodne novine Hercegbosanske županije 12/14) and
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24).

**The texts.**

* Cantonal čl. 44 st. 1: "Izmjena i dopuna planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
  planskog dokumenta." St. 2, first sentence: "Izuzetno od odredbe prethodnog stavka, izmjena i dopuna planskog dokumenta može se
  vršiti po skraćenom postupku, ako se izmjenom i dopunom plana bitno ne mijenja osnovni koncept plana."
* Cantonal čl. 44 st. 3: "Nositelj pripreme plana podnosi Skupštini Županije, odnosno općinskom vijeću, prijedlog izmjene i dopune
  plana koji čini tekstualno obrazloženje s grafičkim prikazom … Ako se radi o planskom dokumentu užeg područja, nositelj pripreme
  mora prethodno pribaviti suglasnost Ministarstva o usuglašenosti izmjene i dopune s planom šireg područja."
* Federal čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog dokumenta."
* Federal čl. 29 st. 3: "Nakon usvajanja nacrta svaki dokument prostornog uređenja stavlja se na javnu raspravu …".

**Reading.** The full procedure for a planning document has a draft put to a public debate (federal čl. 29 st. 3; cantonal
čl. 40 to 42) and then the proposal (cantonal čl. 43). The shortened one is written as an exception to that very procedure
(čl. 44 st. 1, the same words as federal čl. 23 st. 5) and begins with the proposal, so it needs neither a draft nor a public
debate. Federal čl. 23 st. 5 has no such exception. The second sentence of čl. 44 st. 2 (new detailed plans for housing people
from destroyed or flooded areas) is another rule and is not modelled.

**Federal čl. 29 st. 2** leaves the procedure for adopting a planning document 'iz nadležnosti kantona' to the canton. That is
the procedure for the document; čl. 23 st. 5 then ties its amendment to the same one, and čl. 29 st. 3 asks a public debate of
'svaki' document. The clause so does not let the canton give the amendment a different procedure. The witness is moreover a municipal
plan, which st. 2 does not name.

**Open term.** Whether the amendment 'bitno ne mijenja osnovni koncept plana' is for the body that adopts it to judge; the
theorem takes it as a hypothesis.

**Why the federal law governs cantonal and municipal plans.** Its čl. 6 lists the cantonal, municipal and detailed plans among
the planning documents, čl. 5 st. 1 has the cantons and the municipalities plan by adopting them, and čl. 116a obliges the cantonal
assemblies to align their spatial-planning laws with it. The cantonal law has no clause that yields to the federal one, nor the
federal law one that yields to the cantonal on this question.

**The witness.** The council of a municipality in Kanton 10 amends its urban plan, five years in force, without essentially changing
its basic concept. The Ministry has consented; there was no draft and no public debate. (An urban plan, so that the limits on
amending detailed plans in cantonal čl. 30 st. 3 and federal čl. 22 st. 4 play no part.)
-/

namespace BihLaw.Findings.Bih0899CrossCheck

open BihLaw

/-- Who is competent to adopt the plan. -/
inductive Body where
  | parliament
  | cantonalAssembly
  | municipalCouncil
  deriving DecidableEq, Repr

/-- The planning documents: cantonal čl. 16, federal čl. 6. `parcellation` ('plan parcelacije') is the canton's auxiliary
plan, which the federal list does not have. -/
inductive Plan where
  | spatial
  | urban
  | zoning
  | regulation
  | urbanProject
  | parcellation
  deriving DecidableEq, Repr

/-- 'detaljni planovi prostornog uređenja' (cantonal čl. 16 tač. b), 'detaljni planski dokumenti' (federal čl. 6 tač. 3):
the same three. -/
def Plan.Detailed (p : Plan) : Prop := p = .zoning ∨ p = .regulation ∨ p = .urbanProject

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegbosanske županije 12/14", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
    article }

/-- An amendment of an adopted planning document. -/
structure Situation where
  inCanton10 : Bool
  plan : Plan
  body : Body
  /-- 'planski dokument užeg područja' (a plan for an area within that of a wider plan) -/
  narrowerArea : Bool
  /-- full years from the plan's entry into force to the initiative -/
  yearsInForce : Nat
  deriving DecidableEq, Repr

/-- The steps taken before the Assembly or the council adopts the amendment. -/
structure Procedure where
  /-- a draft ('nacrt') was made and accepted -/
  draft : Bool
  /-- the draft was put to a public debate ('javna rasprava') -/
  publicDebate : Bool
  /-- the holder of preparation submitted the proposal, with explanation and maps -/
  proposal : Bool
  /-- the Ministry consented that the amendment agrees with the wider plan -/
  ministryConsent : Bool
  deriving DecidableEq, Repr

def basicConcept : OpenTerm Situation :=
  { term := "bitno ne mijenja osnovni koncept plana"
    source := cantonSrc "čl. 44 st. 2"
    decidedBy := "Skupština Županije, odnosno općinsko vijeće, na prijedlog nositelja pripreme plana"
    why := "no article says which changes touch the basic concept of a plan, or when they do so essentially" }

/-- Cantonal čl. 44 st. 2 (first sentence) and st. 3, with the earliest time for an initiative of čl. 45 st. 3. -/
def cantonShortened : Norm Situation Procedure where
  source := cantonSrc "čl. 44 st. 2"
  enacted := 20140802
  scope s := s.inCanton10 = true ∧ (s.body = .cantonalAssembly ∨ s.body = .municipalCouncil) ∧ 3 ≤ s.yearsInForce ∧
    basicConcept.Holds s
  deontic := .permission fun s c => c.proposal = true ∧ (s.narrowerArea = true → c.ministryConsent = true)

/-- Federal čl. 23 st. 5 with čl. 29 st. 3, for every planning document of čl. 6: the amendment goes through the document's own
procedure, a draft and its public debate included. -/
def fbihFullProcedure : Norm Situation Procedure where
  source := fbihSrc "čl. 23 st. 5"
  enacted := 20060126
  scope s := s.plan ≠ .parcellation
  deontic := .duty fun _ c => c.draft = true ∧ c.publicDebate = true ∧ c.proposal = true

def urbanPlan : Situation :=
  { inCanton10 := true, plan := .urban, body := .municipalCouncil, narrowerArea := true, yearsInForce := 5 }

/-- If the amendment of the municipality's urban plan does not essentially change its basic concept, the cantonal law allows the
council to adopt it straight from the proposal, with the Ministry's consent; the federal law asks for the draft and the
public debate as for the plan itself. Two legal orders, neither yields. -/
theorem conflict (h : Determined [basicConcept] urbanPlan) : GenuineConflict cantonShortened fbihFullProcedure :=
  ⟨urbanPlan, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, by decide, h _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl (by simp [fbihFullProcedure, urbanPlan]),
    { draft := false, publicDebate := false, proposal := true, ministryConsent := true },
    ⟨rfl, fun _ => rfl⟩, fun hd => Bool.noConfusion hd.1⟩,
    unsettled_of_order_ne (by simp [cantonShortened, fbihFullProcedure, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0899CrossCheck
