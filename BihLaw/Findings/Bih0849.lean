import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0849: amendment of a detailed planning document that does not essentially change its basic concept: allowed by a shortened procedure (KS Zakon o prostornom uređenju čl. 39 st. 2) vs made by the procedure provided for making and adopting that document (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 5)

Kanton Sarajevo: Zakon o prostornom uređenju Kantona Sarajevo (Službene novine Kantona Sarajevo 24/17, 1/18). Federation:
Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine Federacije BiH
2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24). Amendments applied in `corpus/`, no official consolidations.
Formalized in MH-820, decided as its twins BIH-0722 (Zeničko-dobojski kanton) and BIH-0768 (Srednjobosanski kanton).

Why FBiH čl. 23 st. 5 reaches the plans of the Canton, the Grad and the municipalities, although čl. 1 speaks of planning 'na
nivou Federacije'.
* čl. 23 st. 1 names who decides on 'planski dokument': 'Parlament, zakonodavno tijelo kantona ili općinsko vijeće'. st. 5
  speaks of 'planski dokument' without a limit, while st. 6 limits itself to documents 'od značaja za Federaciju'.
* The planning documents of the act include the detailed ones: zoning plan, regulation plans, urban projects (čl. 6 st. 2).
* The Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata governs planning documents 'na svim nivoima
  prostornog planiranja u Federaciji' (čl. 1) and repeats the rule for them (čl. 9).

Why the shortened procedure is not 'the procedure provided for making and adopting that document'.
* The cantonal act says so itself: čl. 39 st. 1 has the words of the federal rule ('vrše se po postupku i na način predviđen
  za izradu i donošenje tog planskog dokumenta'), and st. 2 allows the shortened procedure 'Izuzetno od odredbe stava (1)'. The
  federal rule has no such exception.
* The ordinary procedure has a pre-draft and a draft (čl. 36), the draft's public inspection and debate (čl. 37) and a
  proposal made from the draft after the debate (čl. 38). In the shortened one the holder of preparation submits the proposal
  to the Assembly or council (čl. 39 st. 3). The act does not list what is left out, and the decision to proceed has provisions
  on public debate also for an amendment (čl. 34 st. 2 tač. h); the proof rests only on the two procedures being different.

Why FBiH čl. 29 st. 2 does not remove the collision: it leaves to the canton the 'postupak donošenja planskog dokumenta iz
nadležnosti kantona'. It does not speak of a municipal document, which is the witness, and čl. 23 st. 5 ties an amendment to
whatever procedure was provided for the document.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. čl. 17 st. 5 has planning documents made on the basis of 'ovog zakona, posebnih zakona' and the federal
  act on the methodology, but čl. 39 st. 2 is the act's special rule on this amendment, so čl. 17 st. 5 is not read as making it
  yield (the same reading as in BIH-0722 and BIH-0768). čl. 179 applies the federal bylaws only to what the act leaves
  unregulated and 'ukoliko nisu u suprotnosti sa ovim zakonom', which points away from yielding. FBiH čl. 116a obliges the
  assemblies to harmonise their laws and does not say which norm applies until they do.

Modelling choices.
* The situation: an amendment of an adopted planning document in the Canton.
* 'Bitno ne mijenja osnovna koncepcija' is an open term, determined by the body that decides on the amendment.
* 'Donosi se najkasnije u roku od 90 dana' limits what is allowed: the conduct carries the days the amendment took.
* When an amendment may be adopted (FBiH čl. 22 st. 4, five years after the plan) concerns when, not how, and is not
  modelled. So does the part of the Grad in a municipal plan (čl. 25 st. 5 and 7): it is a step of the making of the plan and
  no condition of čl. 39 st. 2.
-/

namespace BihLaw.Findings.Bih0849

open BihLaw

/-- The body that adopts the planning document (KS čl. 25, čl. 39 st. 3). -/
inductive Adopter where
  /-- Skupština Kantona. -/
  | assembly
  /-- Gradsko vijeće. -/
  | cityCouncil
  /-- Općinsko vijeće. -/
  | municipalCouncil
  deriving DecidableEq, Repr

/-- Kinds of planning documents (KS čl. 17; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  /-- Prostorni plan Kantona. -/
  | spatialPlan
  /-- Prostorni plan područja posebnih obilježja. -/
  | specialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (KS čl. 17 st. 4 only). -/
  | parcellationPlan
  deriving DecidableEq, Repr

/-- 'Detaljni planski dokumenti' of KS čl. 17 st. 3. -/
def PlanKind.detailed : PlanKind → Bool
  | .zoningPlan | .regulationPlan | .urbanProject => true
  | _ => false

/-- The planning documents FBiH čl. 6 st. 2 lists. -/
def PlanKind.federal : PlanKind → Bool
  | .parcellationPlan => false
  | _ => true

/-- An amendment of an adopted planning document in the Canton. -/
structure Amendment where
  adopter : Adopter
  kind : PlanKind
  /-- The Assembly or council has adopted the decision to proceed to the amendment (KS čl. 34 st. 1; čl. 39 st. 3 'po osnovu
  odluke o pristupanju'). -/
  decided : Bool
  deriving Repr

/-- The procedure by which the amendment is made. -/
inductive Procedure where
  /-- 'Postupak … predviđen za izradu i donošenje tog planskog dokumenta' (KS čl. 36–38). -/
  | providedForDocument
  /-- 'Skraćeni postupak' (KS čl. 39 st. 2–3): an exception from the former by the act's own words. -/
  | shortened
  deriving DecidableEq, Repr

/-- How the council makes the amendment. -/
structure Conduct where
  procedure : Procedure
  /-- days until the amendment is adopted ('u roku od 90 dana') -/
  days : Nat

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article := article }

/-- KS čl. 39 st. 2: 'ako se tom izmjenom i dopunom bitno ne mijenja osnovna koncepcija tog planskog dokumenta'. -/
def conceptKept : OpenTerm Amendment :=
  { term := "bitno ne mijenja osnovna koncepcija tog planskog dokumenta"
    source := ksSource "čl. 39 st. 2"
    decidedBy := "the Assembly of the Canton or the city or municipal council that decides on the amendment, under court review"
    why := "the act does not define the basic concept of a plan or when a change of it is essential" }

/-- KS čl. 39 st. 2: "Izuzetno od odredbe stava (1) ovog člana, izmjena i dopuna detaljnog planskog dokumenta može se vršiti po
skraćenom postupku, ako se tom izmjenom i dopunom bitno ne mijenja osnovna koncepcija tog planskog dokumenta, a donosi se
najkasnije u roku od 90 dana."

Conditions encoded: a detailed planning document (čl. 17 st. 3); the decision to proceed (čl. 34 st. 1, čl. 39 st. 3); the
basic concept not essentially changed (open term). Allowed: the shortened procedure, finished within 90 days. -/
def shortenedAllowed : Norm Amendment Conduct :=
  ({ source := ksSource "čl. 39 st. 2"
     applies := fun s => s.kind.detailed = true ∧ s.decided = true ∧ conceptKept.Holds s
     allows := fun _ c => c.procedure = .shortened ∧ c.days ≤ 90 } : Permission Amendment Conduct).toNorm

/-- FBiH čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
dokumenta."

Conditions encoded: a planning document of čl. 6 st. 2, whichever body adopts it. No exception for small amendments.
Compliant: the procedure provided for making and adopting the document. -/
def sameProcedure : Norm Amendment Conduct :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 23 st. 5" }
    scope := fun s => s.kind.federal = true
    deontic := .duty fun _ c => c.procedure = .providedForDocument }

/-- Every detailed planning document of the cantonal act is one of the federal law. -/
theorem detailed_federal (k : PlanKind) (h : k.detailed = true) : k.federal = true := by
  cases k <;> first | rfl | exact absurd h (by decide)

/-- Every case of KS čl. 39 st. 2 is a collision, whichever body adopts the document. -/
theorem collide_of (s : Amendment) (h : shortenedAllowed.scope s) : Collide shortenedAllowed sameProcedure s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (detailed_federal s.kind h.1),
    ⟨⟨.shortened, 60⟩, ⟨rfl, by decide⟩, fun e => Procedure.noConfusion e⟩⟩

/-- Witness: the amendment of a municipal regulation plan, decided by the council. -/
def witness : Amendment := { adopter := .municipalCouncil, kind := .regulationPlan, decided := true }

/-- The witness in words: the municipal council of Novi Grad decides to amend its regulation plan for one block. The amendment
does not essentially change the plan's basic concept (so determined by the council). KS čl. 39 st. 2 allows the shortened
procedure, finished within 90 days. FBiH čl. 23 st. 5 has every amendment follow the procedure provided for making and adopting
the plan, so the shortened one is unlawful. The norms are of two legal orders and neither yields, so no reconciling rule
decides. -/
theorem conflict (h : Determined [conceptKept] witness) : GenuineConflict shortenedAllowed sameProcedure :=
  ⟨witness, collide_of witness ⟨rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the amendment essentially changes the basic concept, the cantonal act does not allow the shortened
procedure. -/
theorem no_collision_concept_changed (s : Amendment) (h : ¬ conceptKept.Holds s) :
    ¬ Collide shortenedAllowed sameProcedure s :=
  fun hc => h hc.1.1.2.2

/-- Control: the spatial and urban plans are no detailed documents, so čl. 39 st. 1 keeps them on the ordinary procedure. -/
theorem no_collision_not_detailed (s : Amendment) (h : s.kind.detailed = false) :
    ¬ Collide shortenedAllowed sameProcedure s := by
  intro hc
  have hk : s.kind.detailed = true := hc.1.1.1
  rw [h] at hk
  exact Bool.noConfusion hk

end BihLaw.Findings.Bih0849
