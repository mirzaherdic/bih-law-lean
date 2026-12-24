import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1421: national composition of the staff of the ministries and municipal bodies of Unsko-sanski kanton: broadly by the last census (USK Zakon o državnoj službi čl. 4 st. 1) vs by the 1991 census until Annex 7 is fully implemented (Ustav FBiH čl. V.1 tač. c, VI.1 tač. c)

Formalized in MH-1030. Compare BIH-0390 (the interior law of the same canton) and BIH-1389 (the same čl. 4 against the federal employees
law).

USK Zakon o državnoj službi:
* čl. 4 st. 1: 'Struktura državnih službenika i namještenika u organima državne službe okvirno odražava nacionalnu strukturu stanovništva
  prema posljednjem popisu stanovništva.' St. 2: the Government of the canton and the other competent bodies supervise it and take
  measures 'da se ostvari poštivanje principa proporcionalne zastupljenosti'. Čl. 94 tač. a fines the head for a policy against čl. 4.
* čl. 1: the administration bodies of the canton. Čl. 93: also civil servants and employees 'u gradskim i općinskim organima uprave',
  'ako posebnim zakonom nije drugačije propisano'.

Ustav Federacije Bosne i Hercegovine:
* čl. V.1: 'svaki kanton će: … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u
  ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe
  Aneksa 7.' Tač. a: the canton 'djelovat će u skladu sa ovim ustavom'.
* čl. VI.1 tač. c: 'Konstitutivni narodi i pripadnici ostalih bit će proporcionalno zastupljeni u općinskim organima vlasti. Takva
  zastupljenost će odražavati popis stanovništva iz 1991. godine do potpune provedbe Aneksa 7. u skladu sa članom IX.11.a.'
* čl. IX.11a states the principle for both kinds of body; čl. IX.7 says the same of every calculation that needs demographic data, and
  Amendment CXXVIII (79/22) departs from it only for the election of delegates to the House of Peoples.

Modelling choices.
* Situation: a cantonal ministry or a municipal body, and one constituent people (or the Others) with its share, per mille, of the
  population concerned in the 1991 census and in the last census. The population is the same for both norms (none of the texts names
  another). The census figures are not legal texts and are not in corpus/: the witness uses illustrative shares, and
  `conflict_of_shares` holds for any people whose 1991 share does not broadly reflect the last census.
* Conduct: that people's share, per mille, of the staff of the body, civil servants and employees together, as čl. 4 st. 1 names them and
  as the Constitution measures the ministry or the municipal body.
* 'okvirno' is an open term on the pair (share of the staff, share in the last census). It gives a margin around the last census; it does
  not let a body take another census as its base. How wide the margin is the law does not say, so the theorem assumes that the 1991 share
  falls outside it. Where it falls inside, nothing collides (`no_collision_if_broadly`).
* 'do potpune provedbe Aneksa 7.' is an open term, as in BIH-0390.
* Čl. 4 st. 1 is read body by body, as the fine of the head in čl. 94 tač. a supposes. If only the staff of all bodies together counted,
  other bodies could make up for one ministry; the text does not say so.
* Čl. 93 yields to a 'poseban zakon'. The Constitution is not one, so no `yields` is set.
* Priority: two legal orders, neither norm yields, so nothing settles the collision (`unsettled_of_order_ne`). The Constitution binds
  the canton (čl. V.1 tač. a) and is the norm to apply (`outranks`, `prevails`), which leaves the collision a defect of the lower law.
-/

namespace BihLaw.Findings.Bih1421

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)", article }

inductive Body where
  /-- A ministry of the canton (USK čl. 1; Ustav FBiH čl. V.1 tač. c). -/
  | ministry
  /-- A municipal administration body (USK čl. 93; Ustav FBiH čl. VI.1 tač. c). -/
  | municipal
  /-- Another body under the cantonal law, for example an independent cantonal administration. -/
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
  /-- the people's share of the staff, per mille -/
  actual : Nat
  /-- its share in the last census, per mille -/
  census : Nat
  deriving DecidableEq, Repr

/-- USK čl. 4 st. 1: 'okvirno odražava'. -/
def broadly : OpenTerm Match :=
  { term := "okvirno odražava", source := uskSource "čl. 4 st. 1"
    decidedBy := "the Government of the canton and the other competent bodies that supervise the composition (čl. 4 st. 2)"
    why := "the law does not say how far the composition may depart from the census" }

/-- Annex 7 is not yet fully implemented (čl. V.1 tač. c, VI.1 tač. c, IX.7, IX.11a). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.", source := constitutionSource "čl. V.1 tač. c"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- USK čl. 4 st. 1 with čl. 1 and 93 (quoted above).

Conditions encoded: any body under the law (every situation). Compliant: the people's share of the staff broadly reflects its share in
the last census. -/
def lastCensus : Norm Staffing Nat :=
  { source := uskSource "čl. 4 st. 1"
    enacted := 20170816
    scope := fun _ => True
    deontic := .duty fun s target => broadly.Holds ⟨target, s.shareLast⟩ }

/-- The Constitution's rule for one kind of body: while Annex 7 is not fully implemented, the people's share of the staff is its share in
the 1991 census. Priority over cantonal norms: čl. V.1 tač. a. -/
def census1991 (article : String) (b : Body) : Norm Staffing Nat :=
  { source := constitutionSource article
    scope := fun s => s.body = b ∧ annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s target => target = s.share1991 }

/-- Ustav FBiH čl. V.1 tač. c (quoted above). Conditions encoded: a ministry of the canton; Annex 7 not fully implemented. -/
def ministries : Norm Staffing Nat := census1991 "čl. V.1 tač. c" .ministry

/-- Ustav FBiH čl. VI.1 tač. c (quoted above). Conditions encoded: a municipal body; Annex 7 not fully implemented. -/
def municipalBodies : Norm Staffing Nat := census1991 "čl. VI.1 tač. c" .municipal

/-- For every people whose 1991 share does not broadly reflect the last census, the norms collide genuinely. -/
theorem conflict_of_shares (article : String) (s : Staffing) (h7 : Determined [annex7Pending] s)
    (hn : ¬ broadly.Holds ⟨s.share1991, s.shareLast⟩) :
    GenuineConflictAt lastCensus (census1991 article s.body) s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : broadly.Holds ⟨c, s.shareLast⟩ := h₁
  have h₂ : c = s.share1991 := h₂
  exact hn (h₂ ▸ h₁)

/-- Witness (illustrative shares, not census figures): a cantonal ministry, and a people with 300 per mille of the population in 1991 and
50 per mille in the last census. -/
def witness : Staffing := { body := .ministry, share1991 := 300, shareLast := 50 }

/-- The ministry is under the cantonal law (čl. 1) and is a 'ministarstvo kantona' (čl. V.1 tač. c). While Annex 7 is not fully
implemented, and if 300 per mille does not broadly reflect 50, no composition of its staff meets both. -/
theorem conflict (h7 : Determined [annex7Pending] witness) (hn : ¬ broadly.Holds ⟨300, 50⟩) :
    GenuineConflict lastCensus ministries :=
  ⟨witness, conflict_of_shares "čl. V.1 tač. c" witness h7 hn⟩

/-- The same people in a municipal body (USK čl. 93; Ustav FBiH čl. VI.1 tač. c). -/
def municipalWitness : Staffing := { witness with body := .municipal }

theorem conflict_municipal (h7 : Determined [annex7Pending] municipalWitness) (hn : ¬ broadly.Holds ⟨300, 50⟩) :
    GenuineConflict lastCensus municipalBodies :=
  ⟨municipalWitness, conflict_of_shares "čl. VI.1 tač. c" municipalWitness h7 hn⟩

/-- The Constitution is the norm to apply; this decides which norm governs but does not settle the collision. -/
theorem prevails (h7 : Determined [annex7Pending] witness) : Prevails ministries lastCensus witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    ⟨.superior, Or.inr (Or.inr ⟨"Unsko-sanski", rfl⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact Jurisdiction.noConfusion h.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Control: what 'okvirno' allows. Where the 1991 share does broadly reflect the last census, that share meets both norms. -/
theorem no_collision_if_broadly (article : String) (b : Body) (s : Staffing)
    (h : broadly.Holds ⟨s.share1991, s.shareLast⟩) : ¬ Collide lastCensus (census1991 article b) s :=
  fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, rfl⟩

end BihLaw.Findings.Bih1421
