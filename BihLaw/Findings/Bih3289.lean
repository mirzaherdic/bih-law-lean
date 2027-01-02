import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3289 (rejected): contract of a public health care institution with its former employees in private practice: 'oglašavanje … iz stava (2) ovog člana, nije potrebno' (FBiH private practice rulebook 104/13 čl. 57 st. 3) vs the procurement notice (state Zakon o javnim nabavkama čl. 88 st. 2; Pravilnik 2/23 čl. 3 st. 1)

Formalized in MH-3121. No collision: `not_genuine_law`, `not_genuine_annex`.

Rulebook (Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26) čl. 57:
* st. 2: 'Zdravstvena ustanova dužna je prethodno oglasiti zdravstvene usluge za koje traži ugovorni angažman sa privatnom praksom …'
* st. 3: 'Oglašavanje zdravstvenih usluga iz stava (2) ovog člana, nije potrebno ukoliko se zaključuje ugovor sa zaposlenicima javne
  zdravstvene ustanove koji su u ranijem periodu bili u radnom odnosu u javnoj zdravstvenoj ustanovi, a sada su osnovali privatnu
  praksu … te obavljaju poslove privatne prakse … u zakupljenom prostoru javne zdravstvene ustanove'.

State procurement rules:
* Zakon o javnim nabavkama (39/14, 59/22, 50/24) čl. 88 st. 2: in the competitive request 'objavljuje [se] obavještenje o nabavci na
  portalu javnih nabavki'; čl. 87 st. 2: that procedure below 50.000 KM; st. 3: a direct agreement up to 6.000 KM (10.000 KM a year);
  čl. 21: a negotiated procedure without a notice in listed cases.
* Pravilnik 2/23 čl. 3 st. 1: for services of Aneks II 'ugovorni organ objavljuje obavještenje o nabavci … na Portalu javnih nabavki'.

**What st. 3 waives.** The announcement 'iz stava (2) ovog člana': the rulebook's own duty and no other. It is an exception of st. 2,
so for former employees the rulebook asks for no announcement and says nothing on the notice of the procurement law. An institution
that publishes the notice on the portal breaches nothing in the rulebook. This is an inference from the reference to st. 2, not a
clause; read as a free permission to contract without any publication, st. 3 would collide with both state rules
(`genuine_if_free_law`, `genuine_if_free_annex`).
-/

namespace BihLaw.Findings.Bih3289

open BihLaw

/-- A public health care institution about to buy health services from a private practice. -/
structure Purchase where
  /-- The institution is a contracting authority (čl. 4 st. 1 tač. b) and pays for the services itself, so that the contract is a
  procurement (čl. 2 st. 1 tač. a) and not exempt (čl. 10). -/
  procurement : Bool
  /-- The services are on the list of Aneks II (not in `corpus/`; both cases are covered). -/
  annexII : Bool
  /-- Estimated value in KM, without tax. -/
  value : Nat
  /-- Estimated value of purchases of the same kind in the year, in KM. -/
  yearly : Nat
  /-- A case of čl. 21, in which a negotiated procedure without a notice is allowed. -/
  withoutNoticeCase : Bool
  /-- The practice belongs to former employees and works in premises let by the institution (čl. 57 st. 3). -/
  formerEmployees : Bool
  deriving DecidableEq, Repr

/-- What the institution publishes before the contract. -/
structure Publication where
  /-- The announcement of rulebook čl. 57 st. 2. -/
  announcement : Bool
  /-- The procurement notice on the portal. -/
  portalNotice : Bool
  deriving DecidableEq, Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article := article }

/-- Rulebook čl. 57 st. 2 with st. 3 as its exception (quoted above). Conditions encoded: every such purchase. Compliant: the
services are announced. -/
def announce : Norm Purchase Publication :=
  { source := rulebookSource "čl. 57 st. 2"
    enacted := 20140107
    scope := fun _ => True
    exceptions := [{ source := rulebookSource "čl. 57 st. 3", holds := fun p => p.formerEmployees = true }]
    deontic := .duty fun _ c => c.announcement = true }

/-- The other reading of st. 3: a free permission to contract with former employees without any publication. -/
def freePermission : Norm Purchase Publication :=
  { source := rulebookSource "čl. 57 st. 3"
    enacted := 20140107
    scope := fun p => p.formerEmployees = true
    deontic := .permission fun _ _ => True }

/-- Law čl. 88 st. 2 with čl. 87 st. 2 and 3 (quoted above). Conditions encoded: a procurement outside Aneks II, below 50.000 KM (the
year's purchases too), above the limits of the direct agreement, and no case of čl. 21. Compliant: the notice is on the portal. -/
def notice : Norm Purchase Publication :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
        gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article := "čl. 87 st. 2, čl. 88 st. 2" }
    scope := fun p => p.procurement = true ∧ p.annexII = false ∧ p.value < 50000 ∧ p.yearly < 50000 ∧
      ¬ (p.value ≤ 6000 ∧ p.yearly ≤ 10000) ∧ p.withoutNoticeCase = false
    deontic := .duty fun _ c => c.portalNotice = true }

/-- Pravilnik 2/23 čl. 3 st. 1 (quoted above). Conditions encoded: a procurement of services of Aneks II; no direct agreement and no
case of čl. 21, which čl. 3 st. 3 lets the authority use where the law's conditions are met. Compliant: the notice is on the
portal. -/
def noticeAnnex : Norm Purchase Publication :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o postupku dodjele ugovora o uslugama iz Aneksa II. Zakona o javnim nabavkama",
        gazette := "Službeni glasnik BiH 2/23", article := "čl. 3 st. 1" }
    scope := fun p => p.procurement = true ∧ p.annexII = true ∧
      ¬ (p.value ≤ 6000 ∧ p.yearly ≤ 10000) ∧ p.withoutNoticeCase = false
    deontic := .duty fun _ c => c.portalNotice = true }

/-- An institution that announces the services and publishes the notice honours both, whoever the contract is with. -/
theorem not_genuine_law : ¬ GenuineConflict announce notice :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

theorem not_genuine_annex : ¬ GenuineConflict announce noticeAnnex :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- For former employees the rulebook asks for no publication at all: only the state notice remains. -/
theorem rulebook_silent (p : Purchase) (h : p.formerEmployees = true) : ¬ announce.applies p :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_self .., h⟩

/-- A health centre buys a radiologist's services for 30.000 KM a year from a former employee in its leased rooms. -/
def purchase (annex : Bool) : Purchase :=
  { procurement := true, annexII := annex, value := 30000, yearly := 30000, withoutNoticeCase := false,
    formerEmployees := true }

/-- Control: read as a free permission, st. 3 collides with the law. -/
theorem genuine_if_free_law : GenuineConflict freePermission notice :=
  ⟨purchase false, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide, by decide, rfl⟩,
    ⟨false, false⟩, trivial, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: and with the rulebook on services of Aneks II. -/
theorem genuine_if_free_annex : GenuineConflict freePermission noticeAnnex :=
  ⟨purchase true, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
    ⟨false, false⟩, trivial, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3289
