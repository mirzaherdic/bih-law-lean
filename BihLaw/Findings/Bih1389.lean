import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1389: national composition of the employees (namještenici) of the bodies of Unsko-sanski kanton: broadly by the last census (USK Zakon o državnoj službi čl. 4 st. 1) vs by the 1991 census until Annex 7 is fully implemented (FBiH Zakon o namještenicima čl. 4 st. 2)

Formalized in MH-1011.

USK Zakon o državnoj službi:
* čl. 4 st. 1: 'Struktura državnih službenika i namještenika u organima državne službe okvirno odražava nacionalnu strukturu stanovništva
  prema posljednjem popisu stanovništva.' St. 2: the Government of the canton and other competent bodies supervise it and take measures.
* čl. 94 tač. a: the head is fined for a staffing policy 'suprotno članu 4'.

FBiH Zakon o namještenicima (ZN):
* čl. 4 st. 1: 'U organima državne službe Federacije, kantona, grada i općine Bošnjaci, Hrvati i Srbi kao konstitutivni narodi zajedno sa
  ostalima i građani Bosne i Hercegovine bit će srazmjerno zastupljeni.' St. 2: 'Kao ustavno načelo proporcionalna zastupljenost bazirat
  će se na popisu stanovništva iz 1991.godine dok se Aneks 7. u potpunosti ne provede, izuzev u organima državne službe općina čiji su
  pojedini dijelovi, prema Dejtonskom sporazumu i prema odlukama Visokog predstavnika, pripali drugom entitetu ili drugoj općini.'
* čl. 20 st. 2: the head sees to it at every admission of employees, on the same census.

Ustav Federacije Bosne i Hercegovine čl. V.1: 'svaki kanton će: … c) osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu
proporcionalno zastupljeni u ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991.
godine do potpune provedbe Aneksa 7.' Čl. IX.11a states the principle for public institutions, cantonal ministries among them, and says
that it 'će se precizirati entitetskim zakonima': ZN čl. 4 is such a law.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.
For a cantonal ministry the same collision then remains with the Constitution (`conflict_constitution`), as in BIH-0390.

Modelling choices.
* Situation: one constituent people (or the Others), with its share of the canton's population, per mille, in the 1991 and in the last
  census. The census figures are not legal texts and are not in corpus/: the witness uses illustrative shares, and `conflict_of_shares`
  holds for any people whose 1991 share does not broadly reflect the last census.
* Conduct: that people's share among the employees, per mille. USK čl. 4 names civil servants and employees together; it is read as
  measuring each of the two groups. If only the whole staff counted, civil servants could make up for the employees
  (`apart_if_whole_staff`), unless they too are held to 1991 by the Constitution.
* 'okvirno' is an open term on the pair (share among the employees, share in the last census): nobody can say formally how far a composition may
  depart. The theorem assumes that the 1991 share departs too far.
* 'dok se Aneks 7. u potpunosti ne provede' is an open term, as in BIH-0390: no body is named that determines it.
* ZN's exception for divided municipalities concerns municipal bodies only and is encoded as an `Exception`.
* Bodies: the administration bodies of the canton itself (USK čl. 1), in both norms. Cities, municipalities and the services of čl. 93 are
  left out: there the cantonal law applies only 'ako posebnim zakonom nije drugačije propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1389

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)", article }

/-- One people in the staffing of a body. -/
structure Staffing where
  /-- An administration body or organisation of the canton (USK čl. 1, ZN čl. 1, 4 st. 1). -/
  cantonalBody : Bool
  /-- That body is a ministry (Ustav FBiH čl. V.1 tač. c). -/
  ministry : Bool
  /-- A body of a municipality parts of which went to the other entity or another municipality (ZN čl. 4 st. 2). -/
  dividedMunicipality : Bool
  /-- The people's share of the canton's population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

/-- A composition beside the structure it should reflect. -/
structure Match where
  /-- the people's share among the employees, per mille -/
  actual : Nat
  /-- its share in the last census, per mille -/
  census : Nat
  deriving DecidableEq, Repr

/-- USK čl. 4 st. 1: 'okvirno odražava'. -/
def broadly : OpenTerm Match :=
  { term := "okvirno odražava", source := uskSource "čl. 4 st. 1"
    decidedBy := "the Government of the canton and the other competent bodies that supervise the composition (USK čl. 4 st. 2)"
    why := "the law does not say how far the composition may depart from the census" }

/-- ZN čl. 4 st. 2: Annex 7 is not yet fully implemented. -/
def annex7Pending : OpenTerm Staffing :=
  { term := "dok se Aneks 7. u potpunosti ne provede", source := znSource "čl. 4 st. 2"
    decidedBy := "not named by the law; in a dispute, the Constitutional Court of the Federation"
    why := "neither the law nor the Constitution gives a criterion or a body for when Annex 7 is fully implemented" }

/-- USK čl. 4 st. 1 (quoted above).

Conditions encoded: a body of the canton. Compliant: the people's share among the employees broadly reflects its share in the last
census. -/
def lastCensus : Norm Staffing Nat :=
  { source := uskSource "čl. 4 st. 1"
    enacted := 20170816
    scope := fun s => s.cantonalBody = true
    deontic := .duty fun s target => broadly.Holds ⟨target, s.shareLast⟩ }

/-- ZN čl. 4 st. 2, 'izuzev u organima državne službe općina čiji su pojedini dijelovi … pripali drugom entitetu ili drugoj općini'. -/
def divided : Exception Staffing :=
  { source := znSource "čl. 4 st. 2", holds := fun s => s.dividedMunicipality = true }

/-- ZN čl. 4 st. 1 and 2 with čl. 1 (quoted above).

Conditions encoded: a body of the canton; Annex 7 not fully implemented (open term); not a divided municipality (exception).
Compliant: the people's share among the employees is its share in the 1991 census. -/
def census1991 : Norm Staffing Nat :=
  { source := znSource "čl. 4 st. 2"
    enacted := 20050816
    scope := fun s => s.cantonalBody = true ∧ annex7Pending.Holds s
    exceptions := [divided]
    deontic := .duty fun s target => target = s.share1991 }

/-- Outside a divided municipality the exception does not hold. -/
theorem applies_1991 (s : Staffing) (hb : s.cantonalBody = true) (hd : s.dividedMunicipality = false)
    (h7 : annex7Pending.Holds s) : census1991.applies s := by
  refine ⟨⟨hb, h7⟩, ?_⟩
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion (hd.symm.trans hh)
  | tail _ h => cases h

/-- For every people whose 1991 share does not broadly reflect the last census, the norms collide genuinely. -/
theorem conflict_of_shares (s : Staffing) (hb : s.cantonalBody = true) (hd : s.dividedMunicipality = false)
    (h7 : Determined [annex7Pending] s) (hn : ¬ broadly.Holds ⟨s.share1991, s.shareLast⟩) :
    GenuineConflictAt lastCensus census1991 s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hb, applies_1991 s hb hd (h7 _ (List.Mem.head _)), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : broadly.Holds ⟨c, s.shareLast⟩ := h₁
  have h₂ : c = s.share1991 := h₂
  exact hn (h₂ ▸ h₁)

/-- Witness (illustrative shares, not census figures): a people with 300 per mille of the canton's population in 1991 and 50 per mille
in the last census; a cantonal ministry employs. -/
def witness : Staffing :=
  { cantonalBody := true, ministry := true, dividedMunicipality := false, share1991 := 300, shareLast := 50 }

/-- While Annex 7 is not fully implemented, and if 300 per mille does not broadly reflect 50, no share among the employees meets both
laws. -/
theorem conflict (h7 : Determined [annex7Pending] witness) (hn : ¬ broadly.Holds ⟨300, 50⟩) :
    GenuineConflict lastCensus census1991 :=
  ⟨witness, conflict_of_shares witness rfl rfl h7 hn⟩

/-- Ustav FBiH čl. V.1 tač. c (quoted above). Priority over cantonal norms: čl. V.1 tač. a ('djelovat će u skladu sa ovim ustavom').

Conditions encoded: a ministry of the canton; Annex 7 not fully implemented. Compliant: the 1991 share. -/
def constitution : Norm Staffing Nat :=
  { source := constitutionSource "čl. V.1 tač. c"
    scope := fun s => s.ministry = true ∧ annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s target => target = s.share1991 }

/-- In a cantonal ministry the collision does not depend on ZN: the Constitution sets the same base. -/
theorem conflict_constitution (h7 : Determined [annex7Pending] witness) (hn : ¬ broadly.Holds ⟨300, 50⟩) :
    GenuineConflict lastCensus constitution := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : broadly.Holds ⟨c, 50⟩ := h₁
  have h₂ : c = 300 := h₂
  exact hn (h₂ ▸ h₁)

/-- Control: where the 1991 share does broadly reflect the last census, that share meets both laws. -/
theorem no_collision_if_broadly (s : Staffing) (h : broadly.Holds ⟨s.share1991, s.shareLast⟩) :
    ¬ Collide lastCensus census1991 s :=
  fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, rfl⟩

/-- The staff of a body with as many civil servants as employees: the people's share in each group, per mille. -/
structure Staff where
  employees : Nat
  civilServants : Nat
  deriving DecidableEq, Repr

/-- The reading not followed: USK čl. 4 st. 1 measures the whole staff only. With shares of 300 (1991) and 200 (last census), 300 among the
employees and 100 among the civil servants give exactly 200 in the whole staff: both laws are met. -/
theorem apart_if_whole_staff : ∃ x : Staff, x.employees = 300 ∧ (x.employees + x.civilServants) / 2 = 200 :=
  ⟨⟨300, 100⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1389
