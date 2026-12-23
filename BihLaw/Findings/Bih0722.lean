import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0722: amendment of a planning document that does not essentially change its basic concept: allowed by a shortened procedure (ZDK Zakon o prostornom uređenju i građenju čl. 50 st. 2, čl. 42 st. 6) vs made by the procedure provided for making and adopting that document (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 5)

Zeničko-dobojski kanton: Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23, 12/26; the
amending law applied in `corpus/`, not an official consolidation; in force since 25 November 2023). Federation: Zakon o
prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine Federacije BiH 2/06,
72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in `corpus/`). Formalized in MH-756.

Why FBiH čl. 23 st. 5 reaches the plans of the Canton and its municipalities, although čl. 1 st. 1 speaks of planning 'na
nivou Federacije'.
* čl. 23 st. 1 names who decides on 'planski dokument': 'Parlament, zakonodavno tijelo kantona ili općinsko vijeće'. st. 5
  speaks of 'planski dokument' without a limit, while st. 6 limits itself to documents 'od značaja za Federaciju'.
* The planning documents of the act include the cantonal and municipal ones (čl. 6 st. 2).
* The Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10)
  governs planning documents 'na svim nivoima prostornog planiranja u Federaciji' (čl. 1) and repeats the rule for them:
  'U skladu sa članom 23. stav 5. Zakona …, izmjena planskog dokumenta vrši se po istom postupku i na način predviđen za
  pripremu i izradu tog dokumenta' (čl. 9).

Why the shortened procedure is not 'the procedure provided for making and adopting that document'.
* The ZDK act says so itself. čl. 50 st. 1 has the words of the federal rule ('vrše se po postupku i na način predviđen za
  izradu i donošenje tog planskog dokumenta'), and st. 2 allows the shortened procedure 'izuzetno od odredbe stava (1)'. So
  does čl. 42 st. 6 'izuzetno od stava (5)'. The federal rule has no such exception.
* The ordinary procedure has a pre-draft and a draft (čl. 46), the draft's adoption, public inspection and public debate
  (čl. 47) and a proposal made from the draft that passed the debate (čl. 48). In the shortened one the holder of
  preparation submits 'prijedlog izmjene i/ili dopune' (čl. 50 st. 3, čl. 42 st. 7). The act does not list what is left out,
  and the decision of čl. 42 st. 2 tač. h has provisions on public debate also for an amendment; the proof does not rest on
  the debate being left out, only on the two procedures being different.

Why FBiH čl. 29 st. 2 does not remove the collision: it leaves to the canton the 'postupak donošenja planskog dokumenta iz
nadležnosti kantona'. It does not speak of a municipal document, which is the witness, and čl. 23 st. 5 ties an amendment to
whatever procedure was provided for the document.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. ZDK čl. 41 st. 2 says the procedure of preparation 'utvrđen je federalnom Uredbom', but čl. 41 st. 1
  has preparation, making and adoption follow 'ovim zakonom', and čl. 50 st. 2 is its special rule on this amendment; so
  st. 2 is not read as making it yield (the same reading as for the Posavski act in BIH-0655). FBiH čl. 116a obliges the
  assemblies to harmonise their laws and does not say which norm applies until they do.

Modelling choices.
* The situation: an amendment of an adopted planning document of the Canton or of one of its cities or municipalities. A
  detailed plan first made by the shortened procedure for reconstruction after a disaster (ZDK čl. 49) is left out of the type.
* The parcellation plan is a planning document only of the ZDK act (čl. 24 st. 1 tač. c), not of FBiH čl. 6 st. 2, so the
  federal norm does not cover it.
* 'Bitno ne mijenja osnovna koncepcija' is an open term, determined by the body that decides on the amendment.
* The earliest date for amending a detailed plan (FBiH čl. 22 st. 4) concerns when, not how, and is not modelled.
-/

namespace BihLaw.Findings.Bih0722

open BihLaw

/-- The body that adopts the planning document. -/
inductive Adopter where
  /-- Skupština Kantona. -/
  | assembly
  /-- The city or municipal council. -/
  | council
  deriving DecidableEq, Repr

/-- Kinds of planning documents (ZDK čl. 24 st. 1; FBiH čl. 6 st. 2). -/
inductive PlanKind where
  | spatialPlan
  /-- Prostorni plan područja posebnih obilježja. -/
  | specialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  /-- Plan parcelacije (ZDK čl. 24 st. 1 tač. c only). -/
  | parcellationPlan
  deriving DecidableEq, Repr

/-- The planning documents of FBiH čl. 6 st. 2: spatial plans, urban plan, zoning plan, regulation plans, urban projects. -/
def PlanKind.federal : PlanKind → Bool
  | .parcellationPlan => false
  | _ => true

/-- An amendment of an adopted planning document in the Canton, the document made by the ordinary procedure. -/
structure Amendment where
  adopter : Adopter
  kind : PlanKind
  /-- The competent body has decided to draw up the amendment (ZDK čl. 42 st. 1; čl. 50 st. 2 'na osnovu odluke donesene
  shodno članu 42.'). -/
  decided : Bool
  /-- The document covers a narrower area, so that a document of a wider area stands above it (ZDK čl. 50 st. 3). -/
  narrowerArea : Bool
  /-- The Ministry's prior opinion on conformity with the document of the wider area was obtained (ZDK čl. 50 st. 3). -/
  ministryOpinion : Bool
  deriving Repr

/-- The procedure by which the amendment is made. -/
inductive Procedure where
  /-- 'Postupak predviđen za izradu i donošenje tog dokumenta' (ZDK čl. 46–48). -/
  | providedForDocument
  /-- 'Skraćeni postupak' (ZDK čl. 42 st. 6–7, čl. 50 st. 2–3): an exception from the former by the act's own words. -/
  | shortened
  deriving DecidableEq, Repr

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article := article }

/-- ZDK čl. 50 st. 2: 'ako se tom izmjenom i/ili dopunom bitno ne mijenja osnovna koncepcija tog planskog dokumenta'. -/
def conceptKept : OpenTerm Amendment :=
  { term := "bitno ne mijenja osnovna koncepcija tog planskog dokumenta"
    source := zdkSource "čl. 50 st. 2"
    decidedBy := "the Assembly of the Canton or the city or municipal council that decides on the amendment, under court review"
    why := "the act does not define the basic concept of a plan or when a change of it is essential" }

/-- ZDK čl. 50 st. 2: "Izuzetno od odredbe stava (1) ovog člana, izmjena i/ili dopuna planskog dokumenta može se vršiti po
skraćenom postupku, ako se tom izmjenom i/ili dopunom bitno ne mijenja osnovna koncepcija tog planskog dokumenta, a na osnovu
odluke donesene shodno članu 42. ovog zakona." The same in čl. 42 st. 6. čl. 50 st. 3: "Ako se radi o planskom dokumentu užeg
područja, nosilac pripreme mora prethodno pribaviti mišljenje Ministarstva …"

Conditions encoded: a planning document of any kind of ZDK čl. 24; a decision under čl. 42; the basic concept not essentially
changed (open term); for a document of a narrower area, the Ministry's prior opinion. Allowed: the shortened procedure. -/
def shortenedAllowed : Norm Amendment Procedure :=
  ({ source := zdkSource "čl. 50 st. 2"
     applies := fun s => s.decided = true ∧ conceptKept.Holds s ∧ (s.narrowerArea = true → s.ministryOpinion = true)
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

/-- Every case of ZDK čl. 50 st. 2 on a planning document of FBiH čl. 6 st. 2 is a collision, whichever body adopts it. -/
theorem collide_of (s : Amendment) (h : shortenedAllowed.scope s) (hk : s.kind.federal = true) :
    Collide shortenedAllowed sameProcedure s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hk,
    ⟨.shortened, rfl, fun e => Procedure.noConfusion e⟩⟩

/-- Witness: the amendment of a municipal regulation plan, decided by the council, with the Ministry's opinion. -/
def witness : Amendment :=
  { adopter := .council, kind := .regulationPlan, decided := true, narrowerArea := true, ministryOpinion := true }

/-- The witness in words: a municipal council in the Canton decides to amend its regulation plan for one block. The amendment
does not essentially change the plan's basic concept (so determined by the council), and the Ministry has given its opinion.
ZDK čl. 50 st. 2 allows the shortened procedure. FBiH čl. 23 st. 5 has every amendment follow the procedure provided for making
and adopting the plan, so the shortened one is unlawful. The norms are of two legal orders and neither yields, so no
reconciling rule decides. -/
theorem conflict (h : Determined [conceptKept] witness) : GenuineConflict shortenedAllowed sameProcedure :=
  ⟨witness, collide_of witness ⟨rfl, h _ (List.mem_singleton.mpr rfl), fun _ => rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the amendment essentially changes the basic concept, the ZDK act does not allow the shortened procedure. -/
theorem no_collision_concept_changed (s : Amendment) (h : ¬ conceptKept.Holds s) :
    ¬ Collide shortenedAllowed sameProcedure s :=
  fun ⟨⟨⟨_, hc, _⟩, _⟩, _, _⟩ => h hc

/-- Control: a parcellation plan is no planning document of the federal law. -/
theorem no_collision_parcellation (s : Amendment) (h : s.kind = .parcellationPlan) :
    ¬ Collide shortenedAllowed sameProcedure s := by
  intro ⟨_, ⟨hk, _⟩, _⟩
  have hk' : s.kind.federal = true := hk
  rw [h] at hk'
  exact Bool.noConfusion hk'

end BihLaw.Findings.Bih0722
