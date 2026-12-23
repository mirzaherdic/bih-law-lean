import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0655: maker of an implementing planning document the investor finances: chosen by the investor (ŽP Zakon o prostornom uređenju i građenju čl. 22 st. 2) vs by the holder of preparation under the public procurement law (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 26 st. 2)

Županija Posavska: Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19,
9/24; the amending laws applied in `corpus/`, not an official consolidation; in force since 26 July 2016). Federation:
Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine Federacije BiH
2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in `corpus/`). Formalized in MH-729.

Why FBiH čl. 26 st. 2 reaches a municipal plan, although čl. 1 st. 1 speaks of planning 'na nivou Federacije'.
* The planning documents of the act include the detailed ones, 'zoning plan, regulacioni planovi, urbanistički projekti'
  (čl. 6 st. 2 tač. 3).
* čl. 26 st. 2 gives the choice to the 'nosilac pripreme za izradu planskog dokumenta', and čl. 24 says who that is for each
  level: the federal Ministry (st. 2), the body several cantons agree on (st. 3), and for a plan 'za čije je donošenje
  nadležan kanton ili općina' the body cantonal law names (st. 4). čl. 23 st. 1 likewise names 'općinsko vijeće'.
* The Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10)
  governs planning documents 'na svim nivoima prostornog planiranja u Federaciji' (čl. 1), has the maker chosen 'u skladu sa
  odredbama člana 26.' of the law (čl. 4), has the holder of preparation contract with the maker (čl. 8 st. 1), and applies
  čl. 3–8 to the regulation plan (čl. 62 st. 1). The Posavski act itself sends the procedure of preparation to that
  decree (čl. 39 st. 2).

Why it reaches a plan an investor pays for.
* čl. 22 st. 5 has detailed plans funded from the budgets 'i iz drugih izvora', and čl. 23 st. 2 tač. 6 leaves the 'način
  osiguranja sredstava' to the decision to draw up the plan: the act knows plans not paid from a budget, and čl. 26 st. 2
  makes no exception for them. 'U skladu sa Zakonom o javnim nabavkama' says how the holder chooses, not that somebody
  else chooses where that law asks for no procedure. The narrower reading (čl. 26 st. 2 only for a making paid from public
  funds) is stated in the finding's `explanation`; the text has no words for it.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. ŽP čl. 4 tač. a names the shared legislative competence as a principle, without a rule of priority;
  ŽP čl. 39 st. 2 says where the procedure is laid down, and čl. 39 st. 1 that preparation and making follow 'ovim
  Zakonom', so čl. 22 st. 2 is not made subject to the decree. FBiH čl. 24 st. 4 leaves to cantonal law who the holder of
  preparation is, not who chooses the maker; čl. 116a obliges the assemblies to harmonise their laws and does not say which
  norm applies until they do.
* Within the Posavski act, čl. 22 st. 2 is the special rule against čl. 22 st. 1 and čl. 43 st. 1–2 (the holder entrusts
  the making after a public tender); that pair is not the finding.

Modelling choices.
* The situation: a planning document of the Županija or of one of its cities or municipalities whose making is entrusted to a
  registered legal person. A document two municipalities adopt together (ŽP čl. 41 st. 2) is left out of the type.
* The conduct: whose decision picks the maker. Each text names one ('izvršit će investitor'; 'izvršit će nosilac pripreme'),
  so each is a duty on who decides. The investor is a person other than the holder of preparation.
-/

namespace BihLaw.Findings.Bih0655

open BihLaw

/-- The body that adopts the planning document. -/
inductive Adopter where
  /-- Skupština Županije Posavske. -/
  | assembly
  /-- The city or municipal council. -/
  | council
  deriving DecidableEq, Repr

/-- Kinds of planning documents (ŽP čl. 26, 35, 36; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  | spatialPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  deriving DecidableEq, Repr

/-- 'Provedbeni planski dokument': the zoning plan (ŽP čl. 35 st. 1 'provedbeni plan'), the regulation plan and the
urban project (ŽP čl. 36 st. 1 'Oni predstavljaju provedbene planske dokumente'). -/
def PlanKind.implementing : PlanKind → Bool
  | .zoningPlan | .regulationPlan | .urbanProject => true
  | .spatialPlan | .urbanPlan => false

/-- A planning document on the territory of the Županija whose maker is to be chosen. -/
structure Case where
  adopter : Adopter
  kind : PlanKind
  /-- The competent body has decided to draw up the plan (ŽP čl. 40 st. 1; FBiH čl. 23 st. 1). -/
  decidedToDrawUp : Bool
  /-- The making is entrusted to a legal person registered for it (ŽP čl. 22 st. 3; FBiH čl. 26 st. 1). -/
  entrusted : Bool
  /-- An investor finances the document (ŽP čl. 22 st. 2, čl. 37 st. 2). -/
  investorFinances : Bool
  /-- The investor wants to build within the area the document covers (ŽP čl. 22 st. 2). -/
  investorBuildsInArea : Bool
  deriving Repr

/-- Who could choose the maker. -/
inductive Chooser where
  | investor
  /-- The cantonal Ministry competent for spatial planning. -/
  | ministry
  /-- The city or municipal service for spatial planning. -/
  | localService
  deriving DecidableEq, Repr

/-- Who chose the maker of the document ('nosilac izrade'). -/
structure Choice where
  madeBy : Chooser
  /-- The choice was made under the public procurement law. -/
  underProcurementLaw : Bool
  deriving DecidableEq, Repr

/-- The holder of preparation. FBiH čl. 24 st. 4: for a plan the canton or municipality adopts it 'utvrđuje se kantonalnim
zakonom'; ŽP čl. 41 st. 1: the Ministry where the Skupština adopts, the city or municipal service where the council does. -/
def holder : Adopter → Chooser
  | .assembly => .ministry
  | .council => .localService

/-- ŽP čl. 22 st. 2: "Izbor nosioca izrade provedbenog planskog dokumenta financiranog od strane investitora koji želi da
gradi u granicama obuhvata planirane prostorne cjeline, izvršit će investitor."

Conditions encoded: an implementing planning document; the decision to draw it up; its making entrusted to a maker;
financed by an investor; the investor wants to build within the area. Compliant: the investor chooses. -/
def investorChooses : Norm Case Choice :=
  { source := { jurisdiction := .canton "Posavski", rank := .law,
                act := "Zakon o prostornom uređenju i građenju Županije Posavske",
                gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article := "čl. 22 st. 2" }
    scope := fun s => s.kind.implementing = true ∧ s.decidedToDrawUp = true ∧ s.entrusted = true ∧
      s.investorFinances = true ∧ s.investorBuildsInArea = true
    deontic := .duty fun _ c => c.madeBy = .investor }

/-- FBiH čl. 26 st. 2: "Izbor nosioca izrade planskog dokumenta izvršit će nosilac pripreme za izradu planskog dokumenta u
skladu sa Zakonom o javnim nabavkama Bosne i Hercegovine («Službeni glasnik BiH», br. 9/04)."

Conditions encoded: a planning document of any kind of čl. 6 st. 2; the decision to draw it up (čl. 23 st. 1); its making
entrusted to a registered legal person (čl. 26 st. 1 'može se povjeriti'). No condition on who pays. Compliant: the holder of
preparation (čl. 24 st. 4 with ŽP čl. 41 st. 1) chooses, under the procurement law. -/
def holderChooses : Norm Case Choice :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 26 st. 2" }
    scope := fun s => s.decidedToDrawUp = true ∧ s.entrusted = true
    deontic := .duty fun s c => c.madeBy = holder s.adopter ∧ c.underProcurementLaw = true }

/-- The holder of preparation is never the investor. -/
theorem holder_ne_investor (a : Adopter) : holder a ≠ .investor := by
  cases a <;> decide

/-- Every case of ŽP čl. 22 st. 2 is a collision, whichever body adopts the document. -/
theorem collide_of (s : Case) (h : investorChooses.scope s) : Collide investorChooses holderChooses s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.2.1, h.2.2.1⟩,
    fun c ⟨h1, h2⟩ => by
      have h1' : c.madeBy = .investor := h1
      have h2' : c.madeBy = holder s.adopter := h2.1
      exact holder_ne_investor s.adopter (h2'.symm.trans h1')⟩

/-- Witness: a regulation plan of a municipality, financed by an investor who wants to build in its area. -/
def witness : Case :=
  { adopter := .council, kind := .regulationPlan, decidedToDrawUp := true, entrusted := true,
    investorFinances := true, investorBuildsInArea := true }

/-- The witness in words: the municipal council of Odžak decides to draw up a regulation plan. An investor who wants to build
in the area finances it (ŽP čl. 37 st. 2), and the making goes to a registered firm. Under ŽP čl. 22 st. 2 the investor
chooses the firm. Under FBiH čl. 26 st. 2 the holder of preparation, here the municipal service (FBiH čl. 24 st. 4, ŽP čl. 41
st. 1), chooses it under the procurement law. One choice cannot be made by both. The norms are of two legal orders and neither
yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict investorChooses holderChooses :=
  ⟨witness, collide_of witness ⟨rfl, rfl, rfl, rfl, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a document no investor finances is outside ŽP čl. 22 st. 2, so there is no collision. -/
theorem no_collision_not_financed (s : Case) (h : s.investorFinances = false) :
    ¬ Collide investorChooses holderChooses s := by
  intro ⟨⟨⟨_, _, _, hf, _⟩, _⟩, _, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

/-- Control: neither is there one for a spatial or urban plan, which is no implementing document. -/
theorem no_collision_not_implementing (s : Case) (h : s.kind.implementing = false) :
    ¬ Collide investorChooses holderChooses s := by
  intro ⟨⟨⟨hk, _⟩, _⟩, _, _⟩
  rw [h] at hk
  exact Bool.noConfusion hk

end BihLaw.Findings.Bih0655
