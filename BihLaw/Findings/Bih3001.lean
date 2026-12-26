import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3001: new municipal revenue in Kanton Sarajevo: none without a referendum (Ustav KS čl. 38 st. 6) vs the municipal council secures by regulation the financing the canton and the Federation have not secured (Ustav FBiH čl. VI.4 tač. b)

Formalized in MH-2087.

Ustav Kantona Sarajevo, čl. 38:
* st. 3: 'Općina i Grad ostvaruju prihode oporezivanjem, zaduživanjem i na drugi način, u skladu sa zakonom.'
* st. 4: '… kantonalnim zakonom se utvrđuju vrste poreza, naknada, doprinosa i taksi koji u cijelosti ili djelimično pripadaju općini i Gradu
  kao izvorni prihodi.'
* st. 5: 'Jedan dio finansijskih izvora općina i Grad ostvaruju od lokalnih taksi i naknada čiju stopu samostalno utvrđuju u okviru zakona.'
* st. 6: 'Općine ne mogu uvoditi nikakve druge poreze ili druge izvore prihoda, izuzev ako se radi o projektima za čije finansiranje se građani
  na području općine izjasne posebno, putem referenduma.'

Ustav Federacije BiH, čl. VI.4 tač. b: 'Općinsko vijeće: … usvaja općinski budžet i donosi propise o oporezivanju i na druge načine osigurava
potrebno finansiranje koje nisu osigurali kantonalna ili federalna vlast'.

Text: st. 6 is read in the Assembly's retyped copy of the canton's Constitution, st. 3 to 5 on the gazette page (Amendment LV, 31/17).

Modelling choices.
* Situation: a municipal council of the canton and one possible source of revenue. Conduct: whether the council introduces it by regulation.
* **'Druge' (st. 6)**: other than those the canton's own rules name (st. 4, 5). The paragraph stood in 1996 after one on the canton's system of
  public revenue, which Amendment LV replaced by st. 2 to 5. Read more narrowly, as other than everything st. 3 lets a municipality raise 'na
  drugi način, u skladu sa zakonom', a source a federal law allows is not 'other' and nothing collides (`no_collision_if_law_suffices`).
* **The referendum** is the exception st. 6 itself makes.
* **Čl. VI.4 b)** is a power of the council where the canton and the Federation have not secured the financing needed. It has no words 'u skladu
  sa zakonom', which čl. VI.A st. 7 has for the revenue of a city. Read as only naming the body that adopts such regulations, within what the
  canton allows, it permits nothing against st. 6 (`no_collision_if_body_only`).
* **The federal law on local self-government** (49/06) čl. 13 st. 2 is not used: its čl. 60 st. 2 leaves the way of financing in this canton to the
  canton's constitution, laws and statutes. With that clause the pair is settled for the canton (`settled_local_government_law`).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). Čl. V.4 of the federal Constitution ('Ustavi kantona moraju biti u skladu sa
  ovim ustavom') names the norm to apply and does not remove the collision: it is `outranks` (`prevails`).
-/

namespace BihLaw.Findings.Bih3001

/-- A municipal council of the canton facing one possible source of revenue. -/
structure Revenue where
  /-- The canton and the Federation have not secured the financing the municipality needs. -/
  shortfall : Bool
  /-- The canton's law names the source among the municipality's own revenue or local fees (čl. 38 st. 4, 5). -/
  namedByCanton : Bool
  /-- A federal law lets the municipality have revenue of this kind. -/
  allowedByFederalLaw : Bool
  /-- It finances a project for which the citizens declared themselves in a referendum. -/
  referendum : Bool
  deriving Repr, DecidableEq

/-- The council introduces the source by regulation, or does not. -/
structure Step where
  introduces : Bool
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution,
    act := "Ustav Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
    article }

/-- A provision of the federal Constitution. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Ustav KS čl. 38 st. 6 (quoted above). Condition encoded: the source is not one the canton's rules name ('druge'). Exception: the referendum
('izuzev ako se radi o projektima …'). Compliant: the council does not introduce it. -/
def noOtherRevenue : Norm Revenue Step :=
  { source := cantonal "čl. 38 st. 6"
    scope := fun s => s.namedByCanton = false
    exceptions := [{ source := cantonal "čl. 38 st. 6", holds := fun s => s.referendum = true }]
    deontic := .duty fun _ c => c.introduces = false }

/-- Ustav FBiH čl. VI.4 tač. b (quoted above). Condition encoded: financing the canton and the Federation have not secured. Allowed: the council
introduces the source. `outranks`: čl. V.4, 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' -/
def councilSecuresFinancing : Norm Revenue Step :=
  { source := federal "čl. VI.4 tač. b"
    scope := fun s => s.shortfall = true
    outranks := fun src => src.act = "Ustav Kantona Sarajevo"
    deontic := .permission fun _ c => c.introduces = true }

/-- Witness: the money secured does not cover the budget; the source is one a federal law allows and the canton's law does not name; there was
no referendum. -/
def unnamedCharge : Revenue :=
  { shortfall := true, namedByCanton := false, allowedByFederalLaw := true, referendum := false }

theorem unnamedCharge_banned : noOtherRevenue.applies unnamedCharge := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- The federal Constitution lets the council introduce the charge of the witness; the canton's forbids it. -/
theorem conflict : GenuineConflict councilSecuresFinancing noOtherRevenue :=
  ⟨unnamedCharge,
    ⟨Norm.applies_of_no_exceptions rfl rfl, unnamedCharge_banned, ⟨{ introduces := true }, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. V.4: the federal Constitution is the one to apply in the witness. -/
theorem prevails : Prevails councilSecuresFinancing noOtherRevenue unnamedCharge := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, unnamedCharge_banned, ⟨.superior, Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- Control: after a referendum nothing collides. -/
theorem no_collision_after_referendum (s : Revenue) (h : s.referendum = true) :
    ¬ Collide councilSecuresFinancing noOtherRevenue s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- 'Druge' read as other than everything st. 3 allows 'u skladu sa zakonom', a federal law included. -/
def noRevenueOutsideTheLaw : Norm Revenue Step :=
  { noOtherRevenue with scope := fun s => s.namedByCanton = false ∧ s.allowedByFederalLaw = false }

/-- Control: on that reading no source a federal law allows is touched, the witness included. -/
theorem no_collision_if_law_suffices (s : Revenue) (h : s.allowedByFederalLaw = true) :
    ¬ Collide councilSecuresFinancing noRevenueOutsideTheLaw s :=
  fun ⟨_, ⟨⟨_, hn⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hn)

/-- A source that no law allows either, with everything else as in the witness (added in the cross-check, MH-2374). -/
def unnamedByAnyLaw : Revenue := { unnamedCharge with allowedByFederalLaw := false }

/-- On that source the conflict stands on the narrow reading of 'druge' too, so it does not depend on how 'druge' is read (MH-2374). -/
theorem conflict_on_narrow_reading : GenuineConflictAt councilSecuresFinancing noRevenueOutsideTheLaw unnamedByAnyLaw := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨{ introduces := true }, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- Čl. VI.4 b) read as naming the body only: the council may introduce what the canton's Constitution lets a municipality introduce. -/
def bodyOnly : Norm Revenue Step :=
  { councilSecuresFinancing with
    deontic := .permission fun s c => c.introduces = true ∧ (s.namedByCanton = true ∨ s.referendum = true) }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_body_only (s : Revenue) : ¬ Collide bodyOnly noOtherRevenue s := by
  intro ⟨_, ⟨hn, hex⟩, c, ⟨_, hor⟩, _⟩
  cases hor with
  | inl h => exact Bool.noConfusion (h.symm.trans hn)
  | inr h => exact hex _ (List.Mem.head _) h

/-- Zakon o principima lokalne samouprave u FBiH (49/06, 51/09) čl. 13 st. 2: the council 'donosi propise o porezima, taksama, naknadama i
doprinosima jedinice lokalne samouprave u skladu sa zakonom'. `yields`: čl. 60 st. 2, 'U Kantonu Sarajevo, ustavom, zakonom i statutom, uredit će
se pitanja … i način finansiranja'. Allowed: what a law allows. -/
def localGovernmentLaw : Norm Revenue Step :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 13 st. 2" }
    scope := fun s => s.allowedByFederalLaw = true
    yields := fun src => src.act = "Ustav Kantona Sarajevo"
    deontic := .permission fun _ c => c.introduces = true }

/-- The federal law gives way to the canton's Constitution here: no conflict with that law is claimed. -/
theorem settled_local_government_law : Settled noOtherRevenue localGovernmentLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior => exact hp.2 rfl

end BihLaw.Findings.Bih3001
