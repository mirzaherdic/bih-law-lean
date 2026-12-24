import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1589: amendment of a planning document that does not essentially change its basic concept: allowed by a shortened procedure (TK Zakon o prostornom uređenju i građenju čl. 49 st. 2) vs made by the procedure provided for making and adopting that document (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 5)

Tuzlanski kanton (TK): Zakon o prostornom uređenju i građenju (Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16,
4/17, 22/22, 20/23, 7/26; the amending laws are applied in `corpus/`, no official consolidation).
Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; the amendments are applied in `corpus/`, no official
consolidation). Formalized in MH-1120, decided as the twins BIH-0722 (Zeničko-dobojski kanton), BIH-0768 (Srednjobosanski
kanton), BIH-0849 (Kanton Sarajevo) and BIH-0899 (Kanton 10).

Why FBiH čl. 23 st. 5 reaches the plans of the Canton and its municipalities, although čl. 1 st. 1 speaks of planning 'na nivou
Federacije'.
* čl. 23 st. 1 names who decides on 'planski dokument': 'Parlament, zakonodavno tijelo kantona ili općinsko vijeće'. st. 5
  speaks of 'planski dokument' without a limit, while st. 6 limits itself to documents 'od značaja za Federaciju'.
* The planning documents of the act include the cantonal and municipal ones (čl. 6 st. 2).
* The Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10)
  governs planning documents 'na svim nivoima prostornog planiranja u Federaciji' (čl. 1) and, citing čl. 23 st. 5, repeats the
  rule for them (čl. 9 st. 1).

Why the shortened procedure is not 'the procedure provided for making and adopting that document'.
* The cantonal act says so itself: čl. 49 st. 1 has the words of the federal rule ('po postupku i na način predviđen za izradu i
  donošenje tog planskog dokumenta'), and st. 2 allows the shortened procedure 'Izuzetno od odredbe stavka (1) ovog članka'.
  The federal rule has no such exception.
* The ordinary procedure has a pre-draft and a draft (čl. 45), the draft's public inspection and debate (čl. 46) and a proposal
  made from the draft that passed the inspection (čl. 47). Under čl. 49 st. 3 the holder of preparation, 'u smislu stavka (2)',
  submits the proposal of the amendment to the Assembly or council. The act does not say in words what is left out, and the
  decision on an amendment has provisions on public debate (čl. 41 st. 2). The proof does not claim that the debate is always
  left out: it rests only on the two procedures being different, which st. 2 says.

Why FBiH čl. 29 st. 2 does not remove the collision: it leaves to the canton the 'postupak donošenja planskog dokumenta iz
nadležnosti kantona'. It does not speak of a municipal document, which is the witness (an urban plan, adopted by the municipal
council, TK čl. 35 st. 5), and čl. 23 st. 5 ties an amendment to whatever procedure was provided for the document.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. TK čl. 28 st. 2 and čl. 40 st. 2 have the documents prepared and made under the federal methodology
  decree, whose čl. 9 repeats the federal rule, but čl. 40 st. 1 has preparation, making and adoption follow the TK act, and
  čl. 49 st. 2 is its special rule on this amendment; they are not read as making it yield (as for ZDK čl. 41 st. 2 in BIH-0722).
  čl. 37 st. 4 goes further and has the 'postupak i način donošenja' of a regulation plan and an urban project set by that
  decree, which might be read otherwise, so the witness is an urban plan. FBiH čl. 116a obliges the assemblies to harmonise
  their laws and does not say which norm applies until they do.

Modelling choices.
* The situation: an amendment of an adopted planning document of the Canton or of one of its municipalities or cities. Joint
  plans of several municipalities or cantons (čl. 26 st. 2) are not modelled apart.
* The parcellation plan (čl. 25 st. 1 tač. C) is not listed in FBiH čl. 6 st. 2, so the federal norm is not taken to cover it.
* 'Bitno ne mijenja osnovni koncept planskog dokumenta' is an open term, determined by the body that decides on the amendment.
* When an amendment may be initiated or adopted (TK čl. 50 st. 3, two years; FBiH čl. 22 st. 4, five years) concerns when, not
  how, and is not modelled. Nor is a detailed plan first made by a shortened procedure in an emergency (TK čl. 48).
-/

namespace BihLaw.Findings.Bih1589

open BihLaw

/-- The body that adopts the planning document. -/
inductive Adopter where
  /-- Skupština Kantona. -/
  | assembly
  /-- Općinsko/gradsko vijeće. -/
  | council
  deriving DecidableEq, Repr

/-- Kinds of planning documents (TK čl. 25 st. 1; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  /-- Prostorni plan Kantona, prostorni plan općine/grada. -/
  | spatialPlan
  /-- Prostorni plan područja posebnih obilježja Kantona. -/
  | specialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (TK čl. 25 st. 1 tač. C only). -/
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
  /-- The Assembly or council has adopted the decision to proceed to the amendment (TK čl. 41 st. 1). -/
  decided : Bool
  /-- The document covers a narrower area ('planski dokument užeg područja', čl. 49 st. 3). -/
  narrowerArea : Bool
  /-- The Ministry's prior consent on the amendment's conformity with the plan of the wider area was obtained (čl. 49 st. 3). -/
  ministryConsent : Bool
  deriving Repr

/-- The procedure by which the amendment is made. -/
inductive Procedure where
  /-- 'Postupak … predviđen za izradu i donošenje' of the document (TK čl. 45–47). -/
  | providedForDocument
  /-- 'Skraćeni postupak' (TK čl. 49 st. 2): an exception from the former by the act's own words. -/
  | shortened
  deriving DecidableEq, Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article := article }

/-- TK čl. 49 st. 2: 'ako se tom izmjenom i dopunom bitno ne mijenja osnovni koncept planskog dokumenta'. -/
def conceptKept : OpenTerm Amendment :=
  { term := "bitno ne mijenja osnovni koncept planskog dokumenta"
    source := cantonSource "čl. 49 st. 2"
    decidedBy := "the Assembly of the Canton or the municipal or city council that decides on the amendment, under court review"
    why := "the act does not define the basic concept of a plan or when a change of it is essential" }

/-- TK čl. 49 st. 2: "Izuzetno od odredbe stavka (1) ovog članka, izmjena i dopuna planskog dokumenta može se vršiti po skraćenom
postupku, ako se tom izmjenom i dopunom bitno ne mijenja osnovni koncept planskog dokumenta." st. 3: "Ako se radi o planskom
dokumentu užeg područja, nosilac pripreme mora prethodno pribaviti suglasnost Ministarstva o usuglašenosti izmjene i dopune sa
planskim dokumentom šireg područja."

Conditions encoded: a planning document of any kind of čl. 25 st. 1; the decision of čl. 41 st. 1; the basic concept not essentially
changed (open term); for a document of a narrower area, the Ministry's prior consent. Allowed: the shortened procedure. -/
def shortenedAllowed : Norm Amendment Procedure :=
  ({ source := cantonSource "čl. 49 st. 2"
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

/-- Every case of TK čl. 49 st. 2 on a planning document of FBiH čl. 6 st. 2 is a collision, whichever body adopts it. -/
theorem collide_of (s : Amendment) (h : shortenedAllowed.scope s) (hk : s.kind.federal = true) :
    Collide shortenedAllowed sameProcedure s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hk,
    ⟨.shortened, rfl, fun e => Procedure.noConfusion e⟩⟩

/-- Witness: the amendment of a municipal urban plan, decided by the council, with the Ministry's consent. -/
def witness : Amendment :=
  { adopter := .council, kind := .urbanPlan, decided := true, narrowerArea := true, ministryConsent := true }

/-- The witness in words: a municipal council in the Canton decides to amend its urban plan (TK čl. 35 st. 5) for one block.
The amendment does not essentially change the plan's basic concept (so determined by the council), and the Ministry has
consented. TK čl. 49 st. 2 allows the shortened procedure. FBiH čl. 23 st. 5 has every amendment follow the procedure
provided for making and adopting the plan, so the shortened one is unlawful. The norms are of two legal orders and neither
yields, so no reconciling rule decides. -/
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

end BihLaw.Findings.Bih1589
