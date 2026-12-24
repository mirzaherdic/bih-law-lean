import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1391: national composition of the employees (namještenici) of the bodies of Zapadnohercegovački kanton: by the last census (ŽZH Zakon o namještenicima čl. 4 st. 1) vs by the 1991 census until Annex 7 is fully implemented (FBiH Zakon o namještenicima čl. 4)

Formalized in MH-1017. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH Zakon o
namještenicima u organima državne službe.

ŽZH:
* čl. 4 st. 1: 'Struktura namještenika u tijelima državne službe u Županiji okvirno odražava nacionalnu strukturu stanovništva Županije,
  prema posljednjem popisu stanovništva.' St. 2: the cantonal Government and the mayors supervise it.

ZN:
* čl. 4 st. 1: 'U organima državne službe Federacije, kantona, grada i općine Bošnjaci, Hrvati i Srbi kao konstitutivni narodi zajedno sa
  ostalima i građani Bosne i Hercegovine bit će srazmjerno zastupljeni.' St. 2: 'Kao ustavno načelo proporcionalna zastupljenost bazirat
  će se na popisu stanovništva iz 1991.godine dok se Aneks 7. u potpunosti ne provede, izuzev u organima državne službe općina čiji su
  pojedini dijelovi, prema Dejtonskom sporazumu i prema odlukama Visokog predstavnika, pripali drugom entitetu ili drugoj općini.'
* čl. 20 st. 2: when employing, the head must ensure that representation, by the 1991 census.

Ustav Federacije Bosne i Hercegovine:
* čl. V.1 tač. c: each canton will 'osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u
  ministarstvima kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe
  Aneksa 7.' Tač. a: the canton 'djelovat će u skladu sa ovim ustavom'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause by which
ZN gives way.

Modelling choices.
* For the cantonal ministries the pair does not hang on ZN: the Constitution sets the same basis itself (`conflict_constitution`).
* Situation: one people (or the Others) in one body, with its share of the canton's population in the 1991 and in the last census, per
  mille. Conduct: the target share of that people among the body's employees, as in BIH-0390.
* ZN does not say whose population is meant; it is read as the canton's, as ŽZH says. Were it another area, the 1991 share would be that
  area's, and the proof would be the same.
* The Constitution speaks of the ministries, not of the employees apart; it is read as holding for the employees too. If only the whole
  staff counted, civil servants could make up for them.
* 'okvirno' leaves room, and no number says how much: whether a target still roughly reflects the last census is an open term of its own
  for each target (`roughly`). The theorem takes as given that the 1991 share does not. Where it does, one target meets both
  (`no_collision_if_roughly`).
* 'dok se Aneks 7. u potpunosti ne provede' is an open term; no body is named to decide it.
* The exception for municipalities divided by the Dayton agreement is an `Exception` of ZN. The witness is a cantonal ministry.
* 'srazmjerno zastupljeni' is read as the census share itself, without the rounding a small body needs; the open term has to be judged with
  that in mind. The witness's shares are illustrative, not census figures.
* Against the Constitution, `outranks` records čl. V.1 tač. a.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`). ŽZH čl. 56 yields to special laws only for other bodies than those of čl. 1, which are left out.
-/

namespace BihLaw.Findings.Bih1391

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- One people of the canton among the employees of one body. -/
structure Staffing where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A ministry of the canton (Ustav čl. V.1 tač. c). -/
  ministry : Bool
  /-- A municipal body of a municipality parts of which went to the other entity or another municipality (ZN čl. 4 st. 2). -/
  dividedMunicipality : Bool
  /-- The people's share of the population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

def constitutionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08 (amendments I–CIX)", article }

/-- Annex 7 not yet fully implemented (ZN čl. 4 st. 2; the same condition in Ustav čl. V.1 tač. c). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "dok se Aneks 7. u potpunosti ne provede", source := znSource "čl. 4 st. 2"
    decidedBy := "not named by the law; in a dispute, the court"
    why := "neither the law nor the Constitution gives a criterion or a body for when Annex 7 is fully implemented" }

/-- The target share `t` (per mille) 'okvirno odražava' the last census (ŽZH čl. 4 st. 1). -/
def roughly (_t : Nat) : OpenTerm Staffing :=
  { term := "okvirno odražava", source := zzhSource "čl. 4 st. 1"
    decidedBy := "the cantonal Government and the mayors, who supervise the composition (čl. 4 st. 2)"
    why := "the law sets no permitted departure from the census shares" }

/-- ZN čl. 4 st. 2: 'izuzev u organima državne službe općina čiji su pojedini dijelovi … pripali drugom entitetu ili drugoj općini'. -/
def divided : Exception Staffing :=
  { source := znSource "čl. 4 st. 2", holds := fun s => s.dividedMunicipality = true }

/-- ŽZH čl. 4 st. 1 (quoted above).

Conditions encoded: a body in the canton. Compliant: the target roughly reflects the last census (open term). -/
def cantonal : Norm Staffing Nat :=
  { source := zzhSource "čl. 4 st. 1"
    enacted := 20081118
    scope := fun s => s.inCanton = true
    deontic := .duty fun s t => (roughly t).Holds s }

/-- ZN čl. 4 st. 1 and 2 with čl. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; Annex 7 not fully implemented (open term); exception: divided municipalities.
Compliant: the target is the 1991 share. -/
def federal : Norm Staffing Nat :=
  { source := znSource "čl. 4 st. 2"
    enacted := 20050816
    scope := fun s => s.inCanton = true ∧ annex7Pending.Holds s
    exceptions := [divided]
    deontic := .duty fun s t => t = s.share1991 }

/-- Ustav čl. V.1 tač. c (quoted above).

Conditions encoded: a ministry of the canton; Annex 7 not fully implemented (open term). Compliant: the target is the 1991 share. -/
def constitutional : Norm Staffing Nat :=
  { source := constitutionSource "čl. V.1 tač. c"
    scope := fun s => s.inCanton = true ∧ s.ministry = true ∧ annex7Pending.Holds s
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s t => t = s.share1991 }

/-- ZN governs a body outside its exception while Annex 7 is not fully implemented. -/
theorem federal_applies (s : Staffing) (hc : s.inCanton = true) (hd : s.dividedMunicipality = false)
    (ha : annex7Pending.Holds s) : federal.applies s := by
  refine ⟨⟨hc, ha⟩, fun e he hs => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hd.symm.trans hs)
  | tail _ h => cases h

/-- Where the 1991 share does not roughly reflect the last census, the norms collide. -/
theorem collide (s : Staffing) (hc : s.inCanton = true) (hd : s.dividedMunicipality = false)
    (ha : annex7Pending.Holds s) (hr : ¬ (roughly s.share1991).Holds s) : Collide cantonal federal s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, federal_applies s hc hd ha, ?_⟩
  intro t ⟨h₁, h₂⟩
  have h₂ : t = s.share1991 := h₂
  subst h₂
  exact hr h₁

/-- Witness (illustrative shares, not census figures): a people with 400 per mille of the population in 1991 and 100 per mille in the last
census; a cantonal ministry fills posts of employees. -/
def witness : Staffing :=
  { inCanton := true, ministry := true, dividedMunicipality := false, share1991 := 400, shareLast := 100 }

/-- If Annex 7 is not fully implemented, and a share of 400 per mille does not roughly reflect one of 100, no target meets both laws. -/
theorem conflict (ha : Determined [annex7Pending] witness) (hr : ¬ (roughly witness.share1991).Holds witness) :
    GenuineConflict cantonal federal :=
  ⟨witness, collide witness rfl rfl (ha _ (List.Mem.head _)) hr,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same conflict with the Constitution, which stands whether or not ZN binds the canton. -/
theorem conflict_constitution (ha : Determined [annex7Pending] witness) (hr : ¬ (roughly witness.share1991).Holds witness) :
    GenuineConflict cantonal constitutional := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ha _ (List.Mem.head _)⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro t ⟨h₁, h₂⟩
  have h₂ : t = witness.share1991 := h₂
  subst h₂
  exact hr h₁

/-- Control: where the 1991 share does roughly reflect the last census, that target meets both. -/
theorem no_collision_if_roughly (s : Staffing) (h : (roughly s.share1991).Holds s) : ¬ Collide cantonal federal s :=
  fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, rfl⟩

/-- Control: in a divided municipality ZN sets no 1991 basis. -/
theorem no_collision_divided (s : Staffing) (h : s.dividedMunicipality = true) : ¬ Collide cantonal federal s :=
  not_collide_of_defeated_right ⟨divided, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1391
