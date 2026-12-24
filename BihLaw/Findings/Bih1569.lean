import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1569: national composition of the civil servants of Zapadnohercegovački kanton: broadly by the last census (ŽZH Zakon o državnim službenicima čl. 2 st. 1) vs by the 1991 census until Annex 7 is fully implemented (Ustav ŽZH čl. 85b; Ustav FBiH čl. V.1 tač. c, VI.1 tač. c)

Formalized in MH-1085; the shape of BIH-1421 (Unsko-sanski kanton) and BIH-1449 (Posavina).

Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (ZDS):
* čl. 2 st. 1: 'Struktura državnih službenika u tijelima državne službe Županije, gradova i općina okvirno odražava nacionalnu
  strukturu stanovništva, prema posljednjem popisu stanovništva.' St. 2: the Government of the canton supervises the representation.
* čl. 1 st. 1: the bodies are 'tijela državne uprave' in the canton, 'grada i općine'.

Ustav Županije Zapadnohercegovačke:
* čl. 85b (Amendment XL, 1/03): 'Konstitutivni narodi i pripadnici ostalih bit će razmjerno zastupljeni u općinskim tijelima vlasti.
  Takva zastupljenost odražavat će popis pučanstva iz 1991. do potpune provedbe Aneksa 7. sukladno članku IX.11.a. Ustava Federacije.'

Ustav Federacije Bosne i Hercegovine:
* čl. V.1: 'svaki kanton će: … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u
  ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe
  Aneksa 7.'
* čl. VI.1 tač. c: the same for the 'općinski organi vlasti'. Čl. IX.11a states the principle for both; čl. IX.7 says the same of every
  calculation that needs demographic data, and Amendment CXXVIII (79/22) departs from it only for the House of Peoples.

Modelling choices.
* Situation: a cantonal ministry, a municipal body or another body, and one people (or the Others) with its share, per mille, of the
  population in 1991 and in the last census. The census figures are not in corpus/: the witnesses use illustrative shares, and
  `conflict_of_shares` holds for any people whose 1991 share does not broadly reflect the last census.
* Conduct: the people's share, per mille, of the civil servants of the body.
* 'okvirno odražava' is an open term on (share of the staff, share in the last census): a margin around the last census. It does not let
  a body take another census as its base. Where the 1991 share falls inside the margin nothing collides (`no_collision_if_broadly`).
* 'do potpune provedbe Aneksa 7.' is an open term.
* Čl. 2 st. 1 is read body by body. If only the civil servants of all bodies together counted, other bodies could make up for one.
* City bodies and other cantonal bodies are left out of the constitutional norms, whose texts name ministries and municipal bodies.
* Čl. 85 of the cantonal Constitution ('Objavljeni rezultati popisa pučanstva iz 1991. godine koristit će se u proračunima koji
  zahtijevaju podatke o pučanstvu') is not used: 'proračunima' can mean calculations or budgets.
* Priority: against čl. 85b the ranks differ, against the Constitution of the Federation the legal orders; no text yields. Both
  constitutions are the norm to apply (`prevails` for čl. 85b), which does not settle the collision.
-/

namespace BihLaw.Findings.Bih1569

open BihLaw

def zdsSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

def cantonConstitution : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article := "čl. 85b" }

def fbihConstitution (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)", article }

inductive Body where
  /-- A ministry of the canton (ZDS čl. 1; Ustav FBiH čl. V.1 tač. c). -/
  | ministry
  /-- A municipal body (ZDS čl. 1; Ustav ŽZH čl. 85b; Ustav FBiH čl. VI.1 tač. c). -/
  | municipal
  /-- Another body under the ZDS, for example an independent cantonal administration or a city body. -/
  | other
  deriving DecidableEq, Repr

/-- One people in the staffing of a body. -/
structure Staffing where
  body : Body
  /-- The people's share of the population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

/-- A composition beside the structure it should reflect. -/
structure Match where
  /-- the people's share of the civil servants, per mille -/
  actual : Nat
  /-- its share in the last census, per mille -/
  census : Nat
  deriving DecidableEq, Repr

/-- ZDS čl. 2 st. 1: 'okvirno odražava'. -/
def broadly : OpenTerm Match :=
  { term := "okvirno odražava", source := zdsSource "čl. 2 st. 1"
    decidedBy := "the Government of the canton, which supervises the representation (čl. 2 st. 2)"
    why := "the law does not say how far the composition may depart from the census" }

/-- Annex 7 is not yet fully implemented (Ustav ŽZH čl. 85b; Ustav FBiH čl. V.1 tač. c, VI.1 tač. c). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.", source := cantonConstitution
    decidedBy := "not named by either Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "neither Constitution gives a criterion or a body for when Annex 7 is fully implemented" }

/-- ZDS čl. 2 st. 1 with čl. 1 st. 1 (quoted above).

Conditions encoded: any body under the law (every situation). Compliant: the people's share of the civil servants broadly reflects its
share in the last census. In force 18. 11. 2008. -/
def lastCensus : Norm Staffing Nat :=
  { source := zdsSource "čl. 2 st. 1"
    enacted := 20081118
    scope := fun _ => True
    deontic := .duty fun s target => broadly.Holds ⟨target, s.shareLast⟩ }

/-- A constitution's rule for one kind of body: while Annex 7 is not fully implemented, the people's share of the staff is its share in
the 1991 census. -/
def census1991 (src : Source) (b : Body) : Norm Staffing Nat :=
  { source := src
    scope := fun s => s.body = b ∧ annex7Pending.Holds s
    deontic := .duty fun s target => target = s.share1991 }

/-- Ustav ŽZH čl. 85b (quoted above). Conditions encoded: a municipal body; Annex 7 not fully implemented. -/
def cantonMunicipal : Norm Staffing Nat := census1991 cantonConstitution .municipal

/-- Ustav FBiH čl. V.1 tač. c (quoted above). Conditions encoded: a cantonal ministry; Annex 7 not fully implemented. -/
def fbihMinistries : Norm Staffing Nat := census1991 (fbihConstitution "čl. V.1 tač. c") .ministry

/-- Ustav FBiH čl. VI.1 tač. c. Conditions encoded: a municipal body; Annex 7 not fully implemented. -/
def fbihMunicipal : Norm Staffing Nat := census1991 (fbihConstitution "čl. VI.1 tač. c") .municipal

/-- For every people whose 1991 share does not broadly reflect the last census, the law and a constitution collide genuinely. -/
theorem conflict_of_shares (src : Source) (hsrc : src.rank = .constitution) (s : Staffing)
    (h7 : Determined [annex7Pending] s) (hn : ¬ broadly.Holds ⟨s.share1991, s.shareLast⟩) :
    GenuineConflictAt lastCensus (census1991 src s.body) s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩, ?_⟩,
    unsettled_of_rank_ne ?_ (fun h => h) (fun h => h)⟩
  · intro c ⟨h₁, h₂⟩
    have h₁ : broadly.Holds ⟨c, s.shareLast⟩ := h₁
    have h₂ : c = s.share1991 := h₂
    exact hn (h₂ ▸ h₁)
  · intro h
    have h : Rank.law = src.rank := h
    rw [hsrc] at h
    exact Rank.noConfusion h

/-- Witness (illustrative shares, not census figures): a municipal body, and a people with 100 per mille of the population in 1991 and
10 per mille in the last census. -/
def municipalWitness : Staffing := { body := .municipal, share1991 := 100, shareLast := 10 }

/-- The municipal body is under the ZDS (čl. 1 st. 1) and is an 'općinsko tijelo vlasti' (Ustav ŽZH čl. 85b). While Annex 7 is not fully
implemented, and if 100 per mille does not broadly reflect 10, no composition of its civil servants meets both. -/
theorem conflict (h7 : Determined [annex7Pending] municipalWitness) (hn : ¬ broadly.Holds ⟨100, 10⟩) :
    GenuineConflict lastCensus cantonMunicipal :=
  ⟨municipalWitness, conflict_of_shares cantonConstitution rfl municipalWitness h7 hn⟩

/-- The same body against the Constitution of the Federation, čl. VI.1 tač. c. -/
theorem conflict_municipal_fbih (h7 : Determined [annex7Pending] municipalWitness) (hn : ¬ broadly.Holds ⟨100, 10⟩) :
    GenuineConflict lastCensus fbihMunicipal :=
  ⟨municipalWitness, conflict_of_shares (fbihConstitution "čl. VI.1 tač. c") rfl municipalWitness h7 hn⟩

def ministryWitness : Staffing := { municipalWitness with body := .ministry }

/-- The same people in a cantonal ministry, against the Constitution of the Federation, čl. V.1 tač. c. -/
theorem conflict_ministry (h7 : Determined [annex7Pending] ministryWitness) (hn : ¬ broadly.Holds ⟨100, 10⟩) :
    GenuineConflict lastCensus fbihMinistries :=
  ⟨ministryWitness, conflict_of_shares (fbihConstitution "čl. V.1 tač. c") rfl ministryWitness h7 hn⟩

/-- The canton's Constitution is the norm to apply; this decides which norm governs but does not settle the collision. -/
theorem prevails (h7 : Determined [annex7Pending] municipalWitness) :
    Prevails cantonMunicipal lastCensus municipalWitness :=
  (superior_beats_posterior (a := cantonMunicipal) (b := lastCensus) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩)
    (Norm.applies_of_no_exceptions rfl trivial)).2

/-- Control: where the 1991 share does broadly reflect the last census, that share meets both norms. -/
theorem no_collision_if_broadly (src : Source) (b : Body) (s : Staffing)
    (h : broadly.Holds ⟨s.share1991, s.shareLast⟩) : ¬ Collide lastCensus (census1991 src b) s :=
  fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, rfl⟩

end BihLaw.Findings.Bih1569
