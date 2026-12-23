import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0899: amendment of a planning document that does not essentially change its basic concept: allowed by a shortened procedure (Kanton 10 Zakon o prostornom uređenju čl. 44 st. 2) vs made by the procedure provided for making and adopting that document (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 5)

Kanton 10 (Hercegbosanska županija): Zakon o prostornom uređenju (ZPU, Narodne novine Hercegbosanske županije 12/14, as published;
no amending act found). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24). The federal amendments are applied in
`corpus/`, no official consolidation. Formalized in MH-837, decided as its twins BIH-0722 (Zeničko-dobojski kanton), BIH-0768
(Srednjobosanski kanton) and BIH-0849 (Kanton Sarajevo).

Why FBiH čl. 23 st. 5 reaches the plans of the Canton and its municipalities, although čl. 1 st. 1 speaks of planning 'na nivou
Federacije'.
* čl. 23 st. 1 names who decides on 'planski dokument': 'Parlament, zakonodavno tijelo kantona ili općinsko vijeće'. st. 5
  speaks of 'planski dokument' without a limit, while st. 6 limits itself to documents 'od značaja za Federaciju'.
* The planning documents of the act include the cantonal and municipal ones (čl. 6 st. 2).
* The Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10)
  governs planning documents 'na svim nivoima prostornog planiranja u Federaciji' (čl. 1) and repeats the rule for them (čl. 9).

Why the shortened procedure is not 'the procedure provided for making and adopting that document'.
* The cantonal act says so itself: čl. 44 st. 1 has the words of the federal rule ('po postupku i na način predviđen za izradu i
  donošenje tog planskog dokumenta', repeated in čl. 36 st. 5), and st. 2 allows the shortened procedure 'Izuzetno od odredbe
  prethodnog stavka'. The federal rule has no such exception.
* The ordinary procedure has a pre-draft and a draft (čl. 40), the draft's public inspection and debate (čl. 42) and a proposal
  made from the draft that passed the debate (čl. 43). The act does not say what the shortened procedure
  leaves out. čl. 44 st. 3 has the proposal submitted to the Assembly or council, but, unlike the SBK act, does not say
  that it describes the shortened procedure; it may be about every amendment. The proof does not depend on that: it rests only on
  the two procedures being different, which st. 2 says.

Why FBiH čl. 29 st. 2 does not remove the collision: it leaves to the canton the 'postupak donošenja planskog dokumenta iz
nadležnosti kantona'. It does not speak of a municipal document, which is the witness (an urban plan, adopted by the municipal
council, ZPU čl. 28 st. 2), and čl. 23 st. 5 ties an amendment to
whatever procedure was provided for the document.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. ZPU čl. 35 has the documents made under the act and the federal methodology, whose čl. 9 repeats the federal
  rule, and čl. 32 st. 3 has the 'postupak i način donošenja regulacijskoga plana' set by the plans of the wider area, the act and
  that decree. čl. 44 st. 2 is the act's special rule on this amendment, so they are not read as making it yield (as for ZDK čl. 41
  st. 2 in BIH-0722). Since čl. 32 st. 3 might be read otherwise for a regulation plan, the witness is an urban plan, of which the
  act says nothing like it. FBiH čl. 116a obliges the assemblies to harmonise their laws and does not say which norm applies until
  they do.

Modelling choices.
* The situation: an amendment of an adopted planning document of the Canton or of one of its municipalities.
* The parcellation plan (ZPU čl. 16 tač. c) is not listed in FBiH čl. 6 st. 2, so the federal norm is not taken to cover it.
* 'Bitno ne mijenja osnovni koncept plana' is an open term, determined by the body that decides on the amendment.
* When an amendment may begin or be adopted (ZPU čl. 30 st. 3 and čl. 45 st. 3, three years; FBiH čl. 22 st. 4, five years)
  concerns when, not how, and is not modelled (BIH-0898).
* The second sentence of čl. 44 st. 2 (a detailed plan for urgent housing after a disaster, made by a shortened procedure under a
  rulebook) is about making a plan, not this permission; how such a plan is amended is not modelled. An urban plan is not one.
-/

namespace BihLaw.Findings.Bih0899

open BihLaw

/-- The body that adopts the planning document. -/
inductive Adopter where
  /-- Skupština Županije. -/
  | assembly
  /-- Općinsko vijeće. -/
  | council
  deriving DecidableEq, Repr

/-- Kinds of planning documents (ZPU čl. 16; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  /-- Prostorni plan Županije, prostorni plan općine. -/
  | spatialPlan
  /-- Prostorni plan područja s posebnim obilježjem. -/
  | specialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (ZPU čl. 16 tač. c only). -/
  | parcellationPlan
  deriving DecidableEq, Repr

/-- The planning documents FBiH čl. 6 st. 2 lists. -/
def PlanKind.federal : PlanKind → Bool
  | .parcellationPlan => false
  | _ => true

/-- An amendment of an adopted planning document in the Canton. -/
structure Amendment where
  adopter : Adopter
  kind : PlanKind
  /-- The Assembly or council has adopted the decision to proceed to the amendment (ZPU čl. 36 st. 1). -/
  decided : Bool
  /-- The document covers a narrower area ('planski dokument užeg područja', ZPU čl. 44 st. 3). -/
  narrowerArea : Bool
  /-- The Ministry's prior consent on the amendment's conformity with the plan of the wider area was obtained (čl. 44 st. 3). -/
  ministryConsent : Bool
  deriving Repr

/-- The procedure by which the amendment is made. -/
inductive Procedure where
  /-- 'Postupak … predviđen za izradu i donošenje tog planskog dokumenta' (ZPU čl. 40–43). -/
  | providedForDocument
  /-- 'Skraćeni postupak' (ZPU čl. 44 st. 2): an exception from the former by the act's own words. -/
  | shortened
  deriving DecidableEq, Repr

def zpuSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegbosanske županije 12/14", article := article }

/-- ZPU čl. 44 st. 2: 'ako se izmjenom i dopunom plana bitno ne mijenja osnovni koncept plana'. -/
def conceptKept : OpenTerm Amendment :=
  { term := "bitno ne mijenja osnovni koncept plana"
    source := zpuSource "čl. 44 st. 2"
    decidedBy := "the Assembly of the Canton or the municipal council that decides on the amendment, under court review"
    why := "the act does not define the basic concept of a plan or when a change of it is essential" }

/-- ZPU čl. 44 st. 2: "Izuzetno od odredbe prethodnog stavka, izmjena i dopuna planskog dokumenta može se vršiti po skraćenom
postupku, ako se izmjenom i dopunom plana bitno ne mijenja osnovni koncept plana." st. 3: "Ako se radi o planskom dokumentu užeg
područja, nositelj pripreme mora prethodno pribaviti suglasnost Ministarstva o usuglašenosti izmjene i dopune s planom šireg
područja."

Conditions encoded: a planning document of any kind of čl. 16; the decision of čl. 36 st. 1; the basic concept not essentially
changed (open term); for a document of a narrower area, the Ministry's prior consent. Allowed: the shortened procedure. -/
def shortenedAllowed : Norm Amendment Procedure :=
  ({ source := zpuSource "čl. 44 st. 2"
     applies := fun s => s.decided = true ∧ conceptKept.Holds s ∧ (s.narrowerArea = true → s.ministryConsent = true)
     allows := fun _ c => c = .shortened } : Permission Amendment Procedure).toNorm

/-- FBiH čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
dokumenta."

Conditions encoded: a planning document of čl. 6 st. 2, whichever body of čl. 23 st. 1 adopts it. No exception for small
amendments. Compliant: the procedure provided for making and adopting the document. -/
def sameProcedure : Norm Amendment Procedure :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 23 st. 5" }
    scope := fun s => s.kind.federal = true
    deontic := .duty fun _ c => c = .providedForDocument }

/-- Every case of ZPU čl. 44 st. 2 on a planning document of FBiH čl. 6 st. 2 is a collision, whichever body adopts it. -/
theorem collide_of (s : Amendment) (h : shortenedAllowed.scope s) (hk : s.kind.federal = true) :
    Collide shortenedAllowed sameProcedure s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hk,
    ⟨.shortened, rfl, fun e => Procedure.noConfusion e⟩⟩

/-- Witness: the amendment of a municipal urban plan, decided by the council, with the Ministry's consent. -/
def witness : Amendment :=
  { adopter := .council, kind := .urbanPlan, decided := true, narrowerArea := true, ministryConsent := true }

/-- The witness in words: a municipal council in the Canton decides to amend its urban plan (ZPU čl. 28) for one block. The amendment
does not essentially change the plan's basic concept (so determined by the council), and the Ministry has consented. ZPU čl. 44
st. 2 allows the shortened procedure. FBiH čl. 23 st. 5 has every amendment follow the procedure provided for making and
adopting the plan, so the shortened one is unlawful. The norms are of two legal orders and neither yields, so no reconciling
rule decides. -/
theorem conflict (h : Determined [conceptKept] witness) : GenuineConflict shortenedAllowed sameProcedure :=
  ⟨witness, collide_of witness ⟨rfl, h _ (List.mem_singleton.mpr rfl), fun _ => rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the amendment essentially changes the basic concept, the cantonal act does not allow the shortened
procedure. -/
theorem no_collision_concept_changed (s : Amendment) (h : ¬ conceptKept.Holds s) :
    ¬ Collide shortenedAllowed sameProcedure s :=
  fun ⟨⟨⟨_, hc, _⟩, _⟩, _, _⟩ => h hc

/-- Control: a document FBiH čl. 6 st. 2 does not list (a parcellation plan) is outside the federal norm. -/
theorem no_collision_not_federal (s : Amendment) (h : s.kind.federal = false) :
    ¬ Collide shortenedAllowed sameProcedure s := by
  intro ⟨_, ⟨hk, _⟩, _⟩
  have hk' : s.kind.federal = true := hk
  rw [h] at hk'
  exact Bool.noConfusion hk'

end BihLaw.Findings.Bih0899
