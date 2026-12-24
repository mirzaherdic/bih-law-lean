import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1590: amendment of a planning document that does not essentially change its basic concept: allowed by a shortened procedure (USK Zakon o prostornom uređenju i građenju čl. 46 st. 6) vs made by the procedure provided for making and adopting that document (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 5)

Unsko-sanski kanton (USK): Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni
tekst, 8/26; the amending law 8/26 is applied in `corpus/` and does not touch the articles used here).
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
* The cantonal act says so itself: čl. 46 st. 5 has the words of the federal rule ('po postupku i na način predviđen za izradu i
  donošenje tog dokumenta'), and st. 6 allows the shortened procedure 'Izuzetno od odredbe stava (5) ovog člana'. The federal
  rule has no such exception.
* The ordinary procedure is that for cantonal laws or municipal decisions (čl. 51 st. 1 and 2), with a draft and its public
  debate (čl. 51 st. 3). Under čl. 46 st. 7 the holder of preparation, 'u smislu stava (6)', submits the proposal of the
  amendment to the Assembly or council. The act does not say in words what is left out, and čl. 51 st. 3 has no exception of its
  own. The proof does not claim that the debate is always left out: it rests only on the two procedures being different, which
  st. 6 says. For the same reason it does not matter whether a municipal statute has a shortened procedure for decisions.

Why FBiH čl. 29 st. 2 does not remove the collision: it leaves to the canton the 'postupak donošenja planskog dokumenta iz
nadležnosti kantona'. It does not speak of a municipal document, which is the witness (an urban plan, adopted by the municipal
council, USK čl. 37 st. 2), and čl. 23 st. 5 ties an amendment to whatever procedure was provided for the document.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. USK čl. 30 st. 1 and čl. 45 st. 2 have the documents made under the act, other laws and the federal
  methodology decree, whose čl. 9 repeats the federal rule, but čl. 45 st. 1 has preparation, making and adoption follow the USK
  act, and čl. 46 st. 6 is its special rule on this amendment; they are not read as making it yield (as for ZDK čl. 41 st. 2 in
  BIH-0722). FBiH čl. 116a obliges the assemblies to harmonise their laws and does not say which norm applies until they do.

Modelling choices.
* The situation: an amendment of an adopted planning document of the Canton or of one of its municipalities or cities. Joint
  plans of several municipalities or cantons (čl. 28 st. 2, čl. 31) are not modelled apart.
* The parcellation plan (čl. 27 st. 4) is not listed in FBiH čl. 6 st. 2, so the federal norm is not taken to cover it.
* 'Bitno ne mijenja temeljni koncept plana' is an open term, determined by the body that decides on the amendment.
* The decision to proceed: čl. 46 st. 1 asks for it before the making of a document; for an amendment only the article's heading
  ('… izradi ili izmjeni planskih dokumenata') and st. 5 say so. It is encoded as a condition of the permission, the narrower
  reading; without it the conflict would only cover more cases.
* When an amendment may be adopted (FBiH čl. 22 st. 4, five years) concerns when, not how, and is not modelled.
-/

namespace BihLaw.Findings.Bih1590

open BihLaw

/-- The body that adopts the planning document. -/
inductive Adopter where
  /-- Skupština Kantona. -/
  | assembly
  /-- Općinsko (gradsko) vijeće. -/
  | council
  deriving DecidableEq, Repr

/-- Kinds of planning documents (USK čl. 27; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  /-- Prostorni plan Kantona, prostorni plan općine. -/
  | spatialPlan
  /-- Prostorni plan područja posebnih obilježja Kantona. -/
  | specialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (USK čl. 27 st. 4 only). -/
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
  /-- The Assembly or council has adopted the decision to proceed to the amendment (USK čl. 46 st. 1 and heading). -/
  decided : Bool
  /-- The document covers a narrower area ('planski dokument užeg područja', čl. 46 st. 7). -/
  narrowerArea : Bool
  /-- The Ministry's prior consent on the amendment's conformity with the plan of the wider area was obtained (čl. 46 st. 7). -/
  ministryConsent : Bool
  deriving Repr

/-- The procedure by which the amendment is made. -/
inductive Procedure where
  /-- 'Postupak … predviđen za izradu i donošenje' of the document (USK čl. 46–51). -/
  | providedForDocument
  /-- 'Skraćeni postupak' (USK čl. 46 st. 6): an exception from the former by the act's own words. -/
  | shortened
  deriving DecidableEq, Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article := article }

/-- USK čl. 46 st. 6: 'ako se izmjenom i dopunom plana bitno ne mijenja temeljni koncept plana'. -/
def conceptKept : OpenTerm Amendment :=
  { term := "bitno ne mijenja temeljni koncept plana"
    source := cantonSource "čl. 46 st. 6"
    decidedBy := "the Assembly of the Canton or the municipal council that decides on the amendment, under court review"
    why := "the act does not define the basic concept of a plan or when a change of it is essential" }

/-- USK čl. 46 st. 6: "Izuzetno od odredbe stava (5) ovog člana izmjena i dopuna planskog dokumenta može se obavljati po skraćenom
postupku ako se izmjenom i dopunom plana bitno ne mijenja temeljni koncept plana." st. 7: "Ako se radi o planskom dokumentu
užeg područja nosilac pripreme mora prethodno pribaviti saglasnost Ministarstva o usklađenosti izmjene i dopune s planom šireg
područja."

Conditions encoded: a planning document of any kind of čl. 27; the decision of čl. 46 st. 1 (narrower reading); the basic concept
not essentially changed (open term); for a document of a narrower area, the Ministry's prior consent. Allowed: the shortened procedure. -/
def shortenedAllowed : Norm Amendment Procedure :=
  ({ source := cantonSource "čl. 46 st. 6"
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

/-- Every case of USK čl. 46 st. 6 on a planning document of FBiH čl. 6 st. 2 is a collision, whichever body adopts it. -/
theorem collide_of (s : Amendment) (h : shortenedAllowed.scope s) (hk : s.kind.federal = true) :
    Collide shortenedAllowed sameProcedure s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hk,
    ⟨.shortened, rfl, fun e => Procedure.noConfusion e⟩⟩

/-- Witness: the amendment of a municipal urban plan, decided by the council, with the Ministry's consent. -/
def witness : Amendment :=
  { adopter := .council, kind := .urbanPlan, decided := true, narrowerArea := true, ministryConsent := true }

/-- The witness in words: a municipal council in the Canton decides to amend its urban plan (USK čl. 37 st. 2) for one block.
The amendment does not essentially change the plan's basic concept (so determined by the council), and the Ministry has
consented. USK čl. 46 st. 6 allows the shortened procedure. FBiH čl. 23 st. 5 has every amendment follow the procedure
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

end BihLaw.Findings.Bih1590
