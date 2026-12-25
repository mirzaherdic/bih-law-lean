import BihLaw.Defeasible

/-!
# BIH-1589, cross-check (MH-1450)

Tuzlanski kanton, Zakon o prostornom uređenju i građenju čl. 49 st. 2–3 (an amendment of a planning document that
does not essentially change its basic concept may be made by a shortened procedure), against the FBiH Zakon o
prostornom planiranju i korištenju zemljišta čl. 23 st. 5 (an amendment is made by the procedure and in the manner
provided for making and adopting that document).

Written from the claim and the articles only, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih1589CrossCheck

open BihLaw

/-- Whose document it is: FBiH law čl. 23 st. 1 "Parlament, zakonodavno tijelo kantona ili općinsko vijeće". -/
inductive Adopter where
  | parliament
  | cantonAssembly
  | municipalCouncil
  deriving DecidableEq

/-- The planning documents of FBiH law čl. 6 st. 2, and the cantonal 'plan parcelacije' (TK čl. 25 st. 1 C), which
the federal list does not have. -/
inductive PlanKind where
  | spatialPlan
  | specialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulatoryPlan
  | urbanProject
  | parcellationPlan
  deriving DecidableEq

/-- A planning document that is being made or changed. -/
structure Situation where
  /-- it is made under the planning law of Tuzlanski kanton (TK čl. 1) -/
  inTuzlanskiKanton : Bool
  adopter : Adopter
  kind : PlanKind
  /-- 'izmjena (i dopuna) planskog dokumenta', not a new document -/
  isAmendment : Bool
  /-- 'planski dokument užeg područja' (TK čl. 49 st. 3, second sentence) -/
  narrowerArea : Bool

/-- The steps actually carried out before the amendment takes effect. -/
structure Procedure where
  /-- 'odluka o pristupanju izradi ili izmjeni' (TK čl. 41 st. 1; FBiH čl. 23 st. 1) -/
  startDecision : Bool
  /-- a draft ('nacrt') considered and adopted (TK čl. 45, čl. 46 st. 1–2; FBiH čl. 29 st. 3) -/
  draftAdopted : Bool
  /-- 'javna rasprava' on the draft (TK čl. 46 st. 2; FBiH čl. 29 st. 3) -/
  publicDebate : Bool
  /-- the proposal put before the Assembly or the council (TK čl. 47 st. 2, čl. 49 st. 3) -/
  proposalSubmitted : Bool
  /-- prior consent of the cantonal Ministry (TK čl. 49 st. 3) -/
  ministryConsent : Bool
  /-- adoption by the Assembly or the council (TK čl. 47 st. 3, čl. 49 st. 4) -/
  adopted : Bool

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o prostornom uređenju i građenju"
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26"
    article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
    article := article }

/-- The condition of TK čl. 49 st. 2 that only the deciding body can determine. -/
def conceptKept : OpenTerm Situation :=
  { term := "bitno ne mijenja osnovni koncept planskog dokumenta"
    source := cantonSource "čl. 49 st. 2"
    decidedBy := "Skupština Kantona, odnosno općinsko/gradsko vijeće, na prijedlog nosioca pripreme"
    why := "The law gives no measure of an essential change of a plan's basic concept." }

/-- TK čl. 49 st. 2: "Izuzetno od odredbe stavka (1) ovog članka, izmjena i dopuna planskog dokumenta može se vršiti po
skraćenom postupku, ako se tom izmjenom i dopunom bitno ne mijenja osnovni koncept planskog dokumenta."

Conditions: a document under this law, adopted by "Skupštini Kantona, odnosno općinskom/gradskom vijeću" (st. 3); an
amendment; the basic concept not essentially changed (open term).

What it allows, st. 3: "Nosilac pripreme … podnosi Skupštini Kantona, odnosno općinskom/gradskom vijeću, prijedlog
izmjene i dopune planskog dokumenta …", with the Ministry's prior consent "Ako se radi o planskom dokumentu užeg
područja". Neither a draft nor a public debate is asked for. The decision to start an amendment (čl. 41 st. 1) is kept
as a requirement: čl. 49 does not dispense with it. -/
def shortened : Norm Situation Procedure :=
  { source := cantonSource "čl. 49 st. 2–3"
    scope := fun s => s.inTuzlanskiKanton = true ∧ s.adopter ≠ .parliament ∧ s.isAmendment = true ∧
      conceptKept.Holds s
    deontic := .permission fun s p => p.startDecision = true ∧ p.proposalSubmitted = true ∧
      (s.narrowerArea = true → p.ministryConsent = true) ∧ p.adopted = true }

/-- FBiH čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
dokumenta."

Conditions: a planning document of čl. 6 st. 2 (so no 'plan parcelacije'), of any of the three adopters of čl. 23 st. 1;
an amendment. There is no exception for small changes, here or in Uredba o jedinstvenoj metodologiji čl. 9 st. 1.

The procedure provided for making and adopting a document: the decision to start (čl. 23 st. 1), the draft and, "Nakon
usvajanja nacrta svaki dokument prostornog uređenja stavlja se na javnu raspravu" (čl. 29 st. 3), then the proposal
and adoption. Čl. 29 st. 2 lets the canton lay down how its documents are adopted, and the canton did (TK čl. 41–47,
with the draft and the debate in čl. 46 st. 2); čl. 23 st. 5 then binds the amendment to that same procedure. No
clause of the federal law gives way to a cantonal one on this point, so `yields` keeps its default. -/
def sameProcedure : Norm Situation Procedure :=
  { source := fbihSource "čl. 23 st. 5, čl. 29 st. 3"
    scope := fun s => s.kind ≠ .parcellationPlan ∧ s.isAmendment = true
    deontic := .duty fun _ p => p.startDecision = true ∧ p.draftAdopted = true ∧ p.publicDebate = true ∧
      p.proposalSubmitted = true ∧ p.adopted = true }

/-- FBiH čl. 29 st. 3 alone, applied to an amendment through čl. 23 st. 5: only the draft and its public debate. For
the reading that čl. 29 st. 2 leaves every other step to the canton, for amendments too. -/
def debateOnly : Norm Situation Procedure :=
  { source := fbihSource "čl. 29 st. 3"
    scope := fun s => s.kind ≠ .parcellationPlan ∧ s.isAmendment = true
    deontic := .duty fun _ p => p.draftAdopted = true ∧ p.publicDebate = true }

/-- The Assembly amends the spatial plan of the canton. -/
def witness : Situation :=
  { inTuzlanskiKanton := true, adopter := .cantonAssembly, kind := .spatialPlan, isAmendment := true
    narrowerArea := false }

/-- A municipal council amends a regulatory plan, a document of a narrower area. -/
def municipalWitness : Situation :=
  { inTuzlanskiKanton := true, adopter := .municipalCouncil, kind := .regulatoryPlan, isAmendment := true
    narrowerArea := true }

/-- The shortened procedure as čl. 49 st. 3 describes it. -/
def straightToAssembly : Procedure :=
  { startDecision := true, draftAdopted := false, publicDebate := false, proposalSubmitted := true
    ministryConsent := true, adopted := true }

/-- **The conflict.** The Assembly of Tuzlanski kanton amends the canton's spatial plan and finds that the amendment
does not essentially change its basic concept (`h`, the open term). TK čl. 49 st. 2–3 lets the proposal go straight to
the Assembly; FBiH čl. 23 st. 5 demands the procedure of making and adopting the plan, with a draft and its public
debate. The plan is one of čl. 6 st. 2 of the federal law and its adopter one of čl. 23 st. 1, so both articles govern
it. The laws belong to two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict (h : Determined [conceptKept] witness) : GenuineConflict shortened sameProcedure := by
  refine ⟨witness, ⟨?_, ?_, straightToAssembly, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩
  · exact ⟨rfl, rfl, fun _ => rfl, rfl⟩
  · intro hp; exact absurd hp.2.1 (by decide)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The same for a municipal document, which čl. 29 st. 2 (documents "iz nadležnosti kantona") does not reach. -/
theorem conflict_municipal (h : Determined [conceptKept] municipalWitness) :
    GenuineConflict shortened sameProcedure := by
  refine ⟨municipalWitness, ⟨?_, ?_, straightToAssembly, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩
  · exact ⟨rfl, rfl, fun _ => rfl, rfl⟩
  · intro hp; exact absurd hp.2.1 (by decide)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The first module's witness: a municipal council amends its urban plan (TK čl. 35 st. 5), a document of a narrower area. -/
def urbanPlanWitness : Situation :=
  { municipalWitness with kind := .urbanPlan }

/-- Added after the comparison with the first module: the same norms, unchanged, collide on its witness too. -/
theorem conflict_urban_plan (h : Determined [conceptKept] urbanPlanWitness) :
    GenuineConflict shortened sameProcedure := by
  refine ⟨urbanPlanWitness, ⟨?_, ?_, straightToAssembly, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩
  · exact ⟨rfl, rfl, fun _ => rfl, rfl⟩
  · intro hp; exact absurd hp.2.1 (by decide)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: the conflict stays if the canton may order everything but the draft and its public debate. -/
theorem conflict_debate_only (h : Determined [conceptKept] witness) : GenuineConflict shortened debateOnly := by
  refine ⟨witness, ⟨?_, ?_, straightToAssembly, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, h _ (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩
  · exact ⟨rfl, rfl, fun _ => rfl, rfl⟩
  · intro hp; exact absurd hp.1 (by decide)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: nothing collides over a 'plan parcelacije', which the federal law does not know. -/
theorem no_collision_parcellation (s : Situation) (hk : s.kind = .parcellationPlan) :
    ¬ Collide shortened sameProcedure s :=
  fun hc => hc.2.1.1.1 hk

/-- Control: a body that keeps every step honours both laws. The conflict lies in what the canton allows to be left
out, not in a duty to leave it out. -/
theorem full_procedure_honours_both (s : Situation) :
    ∃ p : Procedure, (p.startDecision = true ∧ p.proposalSubmitted = true ∧
      (s.narrowerArea = true → p.ministryConsent = true) ∧ p.adopted = true) ∧
      p.draftAdopted = true ∧ p.publicDebate = true :=
  ⟨⟨true, true, true, true, true, true⟩, ⟨rfl, rfl, fun _ => rfl, rfl⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1589CrossCheck
