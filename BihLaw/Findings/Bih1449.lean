import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1449: national composition of the civil servants of the ministries and municipal bodies of Županija Posavska: broadly by the last census (Zakon o državnim službenicima i namještenicima čl. 3 st. 1) vs by the 1991 census until Annex 7 is fully implemented (Ustav Federacije Bosne i Hercegovine čl. V.1 tač. c, VI.1 tač. c)

Formalized in MH-1033, in the shape of BIH-0390 and BIH-1390.

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (ZP; Narodne novine Županije
Posavske 9/13, 11/13, 2/14, 6/17; čl. 1 and 3 not amended):
* čl. 1 st. 2: the bodies of the civil service are 'županijska i općinska tijela uprave'.
* čl. 3 st. 1: 'Struktura državnih službenika i namještenika u tijelima državne službe okvirno odražava nacionalnu strukturu
  stanovništva prema posljednjem popisu stanovništva.' St. 2: the cantonal Government supervises the representation and takes
  measures.

Ustav Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/94 … 88/08, amendments I–CIX):
* čl. V.1: 'svaki kanton će: a) … djelovat će u skladu sa ovim ustavom; … c) osigurati da konstitutivni narodi i pripadnici
  grupe Ostalih budu proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa
  popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7.'
* čl. VI.1 tač. c: 'Konstitutivni narodi i pripadnici ostalih bit će proporcionalno zastupljeni u općinskim organima vlasti.
  Takva zastupljenost će odražavati popis stanovništva iz 1991. godine do potpune provedbe Aneksa 7. u skladu sa članom
  IX.11.a. ovog ustava.'
* čl. IX.11a and IX.7 repeat the 1991 basis. Amendment CXXVIII (79/22, correction 80/22) departs from it only for the election
  of delegates to the House of Peoples.

Modelling choices.
* Situation: one people (or the Others) among the civil servants of one body, with its share, per mille, of the population
  concerned in the 1991 and in the last census. Conduct: the target share of that people, as in BIH-0390.
* Čl. 3 st. 1 is read for each body. Its words, 'u tijelima državne službe', would also bear one measure over all the bodies
  together; then a ministry could keep the 1991 shares while others offset it. The finding rests on the first reading.
* 'okvirno' leaves room, and no number says how much: whether a target roughly reflects the last census is an open term for
  each target (`roughly`). The theorems take as given that the 1991 share does not; where it does, one target meets both
  (`no_collision_if_roughly`).
* 'do potpune provedbe Aneksa 7.' is an open term; no body is named to decide it.
* The independent administrations and expert services of the canton are neither ministries nor municipal bodies: čl. V.1 tač. c
  and VI.1 tač. c do not reach them (`no_collision_other_bodies`).
* 'proporcionalno zastupljeni' is read as the census share itself, without the rounding a small body needs. The witnesses'
  shares are illustrative, not census figures, which are not in `corpus/`.
* Priority: a cantonal law against the Constitution of the Federation, two legal orders, neither gives way, so nothing settles
  the pair (`unsettled_of_order_ne`). `outranks` records čl. V.1 tač. a.
-/

namespace BihLaw.Findings.Bih1449

open BihLaw

/-- The bodies of the civil service (ZP čl. 1 st. 2). -/
inductive Body where
  | ministry
  /-- an independent administration, administrative organisation or expert service of the canton -/
  | otherCantonal
  | municipal
  deriving DecidableEq, Repr

/-- One people among the civil servants of one body. -/
structure Staffing where
  body : Body
  /-- The people's share of the population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)", article }

/-- Annex 7 not yet fully implemented (čl. V.1 tač. c; the same words in čl. VI.1 tač. c). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.", source := constitutionSource "čl. V.1 tač. c"
    decidedBy := "not named by the Constitution; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- The target share `t` (per mille) 'okvirno odražava' the last census (ZP čl. 3 st. 1). -/
def roughly (_t : Nat) : OpenTerm Staffing :=
  { term := "okvirno odražava", source := zpSource "čl. 3 st. 1"
    decidedBy := "the cantonal Government, which supervises the representation (čl. 3 st. 2)"
    why := "the law sets no permitted departure from the census shares" }

/-- ZP čl. 3 st. 1 with čl. 1 st. 2 (quoted above).

Conditions encoded: a cantonal or municipal body of the civil service (every situation of the type). Compliant: the target
roughly reflects the last census (open term). -/
def lastCensus : Norm Staffing Nat :=
  { source := zpSource "čl. 3 st. 1"
    enacted := 20131128
    scope := fun _ => True
    deontic := .duty fun s t => (roughly t).Holds s }

/-- Ustav čl. V.1 tač. c (quoted above).

Conditions encoded: a ministry of the canton; Annex 7 not fully implemented (open term). Compliant: the target is the 1991
share. -/
def ministries1991 : Norm Staffing Nat :=
  { source := constitutionSource "čl. V.1 tač. c"
    scope := fun s => s.body = .ministry ∧ annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s t => t = s.share1991 }

/-- Ustav čl. VI.1 tač. c (quoted above).

Conditions encoded: a municipal body; Annex 7 not fully implemented (open term). Compliant: the target is the 1991 share. -/
def municipal1991 : Norm Staffing Nat :=
  { source := constitutionSource "čl. VI.1 tač. c"
    scope := fun s => s.body = .municipal ∧ annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s t => t = s.share1991 }

/-- In a ministry, while Annex 7 is not fully implemented, the norms collide wherever the 1991 share does not roughly reflect
the last census. -/
theorem collide_ministry (s : Staffing) (hb : s.body = .ministry) (ha : annex7Pending.Holds s)
    (hr : ¬ (roughly s.share1991).Holds s) : Collide lastCensus ministries1991 s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨hb, ha⟩, ?_⟩
  intro t ⟨h₁, h₂⟩
  have h₂ : t = s.share1991 := h₂
  subst h₂
  exact hr h₁

/-- The same in a municipal body. -/
theorem collide_municipal (s : Staffing) (hb : s.body = .municipal) (ha : annex7Pending.Holds s)
    (hr : ¬ (roughly s.share1991).Holds s) : Collide lastCensus municipal1991 s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨hb, ha⟩, ?_⟩
  intro t ⟨h₁, h₂⟩
  have h₂ : t = s.share1991 := h₂
  subst h₂
  exact hr h₁

/-- Witness (illustrative shares, not census figures): a cantonal ministry appoints civil servants; a people with 400 per mille
of the population in 1991 and 100 per mille in the last census. -/
def witness : Staffing := { body := .ministry, share1991 := 400, shareLast := 100 }

/-- The witness falls under čl. 3 st. 1 as a cantonal body of administration and under čl. V.1 tač. c as a ministry of the
canton. If Annex 7 is not fully implemented, and a share of 400 per mille does not roughly reflect one of 100, no target meets
both. -/
theorem conflict (ha : Determined [annex7Pending] witness) (hr : ¬ (roughly witness.share1991).Holds witness) :
    GenuineConflict lastCensus ministries1991 :=
  ⟨witness, collide_ministry witness rfl (ha _ (List.Mem.head _)) hr,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same people in a municipal body. -/
def municipalWitness : Staffing := { body := .municipal, share1991 := 400, shareLast := 100 }

/-- The same conflict for a municipal body, with čl. VI.1 tač. c. -/
theorem conflict_municipal (ha : Determined [annex7Pending] municipalWitness)
    (hr : ¬ (roughly municipalWitness.share1991).Holds municipalWitness) :
    GenuineConflict lastCensus municipal1991 :=
  ⟨municipalWitness, collide_municipal municipalWitness rfl (ha _ (List.Mem.head _)) hr,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the 1991 share does roughly reflect the last census, that target meets both. -/
theorem no_collision_if_roughly (s : Staffing) (h : (roughly s.share1991).Holds s) :
    ¬ Collide lastCensus ministries1991 s ∧ ¬ Collide lastCensus municipal1991 s :=
  ⟨fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, rfl⟩, fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, rfl⟩⟩

/-- Control: the other cantonal bodies are outside both provisions of the Constitution. -/
theorem no_collision_other_bodies (s : Staffing) (h : s.body = .otherCantonal) :
    ¬ Collide lastCensus ministries1991 s ∧ ¬ Collide lastCensus municipal1991 s := by
  constructor
  · intro ⟨_, hb, _⟩
    exact Body.noConfusion (h.symm.trans hb.1.1)
  · intro ⟨_, hb, _⟩
    exact Body.noConfusion (h.symm.trans hb.1.1)

end BihLaw.Findings.Bih1449
