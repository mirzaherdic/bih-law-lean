import BihLaw.Defeasible

/-!
# BIH-3514: new municipal revenue in Bosansko-podrinjski kanton: none without a referendum (Constitution of the canton čl. 58 st. 2) vs the municipal council secures by regulation the financing the canton and the Federation have not secured (FBiH Constitution čl. VI.4 tač. b)

Formalized in MH-2428; the twin of BIH-3001 (Kanton Sarajevo), decided alike.

Modelling choices.
* Situation: a municipal council of the canton and one possible source of revenue. Conduct: whether the council introduces it.
* **'Druge' (čl. 58 st. 2)**: other than the sources of the 'jedinstven' system of public revenue in the canton, the sentence before. Whether a source that
  only a federal law provides for belongs to that system is left open: the witness is a source no law provides for, 'other' on both readings
  (`conflict`, `conflict_on_narrow_reading`). Unlike in the present text of Sarajevo's čl. 38, no paragraph here lets municipalities raise revenue 'u skladu
  sa zakonom'.
* **The referendum** is the exception čl. 58 st. 2 makes.
* **Čl. VI.4 b)** is a power where the canton and the Federation have not secured the financing. It has no words 'u skladu sa zakonom', which čl. VI.A st. 7
  has for the revenue of a city. Read as naming only the body, within what the canton allows, it permits nothing against čl. 58 st. 2
  (`no_collision_if_body_only`).
* **The federal law on local self-government** (49/06) čl. 13 st. 2 gives way to the constitution of Kanton Sarajevo only (čl. 60 st. 2). In this canton it
  collides too, over a source a law allows (`conflict_local_government_law`), if such a source is 'other'.
* **The canton's own čl. 54 tač. c** repeats čl. VI.4 b). Whether čl. 58 st. 2 limits it is open: side by side the two collide
  (`conflict_within_constitution`), with čl. 58 st. 2 as its exception they do not (`no_collision_if_limit`). The finding rests on the federal text.
* Two legal orders, neither text yields. Čl. V.4 of the federal Constitution ('Ustavi kantona moraju biti u skladu sa ovim ustavom') is `outranks`: it
  names the norm to apply (`prevails`) and does not remove the collision.
-/

namespace BihLaw.Findings.Bih3514

/-- A municipal council of the canton facing one possible source of revenue. -/
structure Revenue where
  /-- The canton and the Federation have not secured the financing the municipality needs. -/
  shortfall : Bool
  /-- The canton's regulations provide for the source: it belongs to the canton's system of public revenue. -/
  inCantonSystem : Bool
  /-- A federal law lets the municipality have revenue of this kind. -/
  allowedByFederalLaw : Bool
  /-- It finances a project for which the citizens declared themselves separately in a referendum. -/
  referendum : Bool
  deriving Repr, DecidableEq

/-- The council introduces the source by regulation, or does not. -/
structure Step where
  introduces : Bool
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution,
    act := "Ustav Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
    article }

/-- Constitution of the canton čl. 58 st. 2: 'Sistem javnih prihoda na području Kantona je jedinstven. Općine ne mogu uvoditi nikakve druge poreze ili
druge izvore prihoda, izuzev ako se radi o projektima za čije finansiranje se građani na području općine izjasne posebno putem referenduma.' Condition: the
source is not one of the canton's system. Exception: the referendum. Compliant: the council does not introduce it. -/
def noOtherRevenue : Norm Revenue Step :=
  { source := cantonal "čl. 58 st. 2"
    scope := fun s => s.inCantonSystem = false
    exceptions := [{ source := cantonal "čl. 58 st. 2", holds := fun s => s.referendum = true }]
    deontic := .duty fun _ c => c.introduces = false }

/-- FBiH Constitution čl. VI.4 tač. b: 'Općinsko vijeće: … usvaja općinski budžet i donosi propise o oporezivanju i na druge načine osigurava potrebno
finansiranje koje nisu osigurali kantonalna ili federalna vlast'. Condition: financing the canton and the Federation have not secured. Allowed: the
council introduces the source. `outranks`: čl. V.4, 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' -/
def councilSecuresFinancing : Norm Revenue Step :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
        article := "čl. VI.4 tač. b" }
    scope := fun s => s.shortfall = true
    outranks := fun src => src.act = "Ustav Bosansko-podrinjskog kantona Goražde"
    deontic := .permission fun _ c => c.introduces = true }

/-- Witness: the money secured does not cover the budget; no law, cantonal or federal, provides for the source; there was no referendum. -/
def newCharge : Revenue :=
  { shortfall := true, inCantonSystem := false, allowedByFederalLaw := false, referendum := false }

/-- Without a referendum the exception of čl. 58 st. 2 does not help. -/
theorem banned {s : Revenue} (hs : s.inCantonSystem = false) (hr : s.referendum = false) : noOtherRevenue.applies s := by
  refine ⟨hs, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion (hr.symm.trans h)
  | tail _ h => cases h

/-- The witness in words: what the canton and the Federation secure does not cover the budget of a municipality, and its council introduces by regulation
a new charge no law provides for, without a referendum. The federal Constitution gives the council that power, the canton's forbids it. -/
theorem conflict : GenuineConflict councilSecuresFinancing noOtherRevenue :=
  ⟨newCharge,
    ⟨Norm.applies_of_no_exceptions rfl rfl, banned rfl rfl, ⟨{ introduces := true }, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 'Druge' read as other than everything a law, a federal one included, provides for. -/
def noRevenueOutsideTheLaw : Norm Revenue Step :=
  { noOtherRevenue with scope := fun s => s.inCantonSystem = false ∧ s.allowedByFederalLaw = false }

/-- On that narrower reading the conflict stands in the same witness. -/
theorem conflict_on_narrow_reading : GenuineConflictAt councilSecuresFinancing noRevenueOutsideTheLaw newCharge := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨{ introduces := true }, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- Čl. V.4: the federal Constitution is the one to apply in the witness. -/
theorem prevails : Prevails councilSecuresFinancing noOtherRevenue newCharge := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, banned rfl rfl, ⟨.superior, Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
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

/-- Čl. VI.4 b) read as naming the body only: the council may introduce what the canton's Constitution lets a municipality introduce. -/
def bodyOnly : Norm Revenue Step :=
  { councilSecuresFinancing with
    deontic := .permission fun s c => c.introduces = true ∧ (s.inCantonSystem = true ∨ s.referendum = true) }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_body_only (s : Revenue) : ¬ Collide bodyOnly noOtherRevenue s := by
  intro ⟨_, ⟨hn, hex⟩, c, ⟨_, hor⟩, _⟩
  cases hor with
  | inl h => exact Bool.noConfusion (h.symm.trans hn)
  | inr h => exact hex _ (List.Mem.head _) h

/-- Zakon o principima lokalne samouprave u FBiH (49/06, 51/09) čl. 13 st. 2: the council 'donosi propise o porezima, taksama, naknadama i doprinosima
jedinice lokalne samouprave u skladu sa zakonom'. Condition: a law allows the source. No clause gives way to this canton's Constitution. -/
def localGovernmentLaw : Norm Revenue Step :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 13 st. 2" }
    scope := fun s => s.allowedByFederalLaw = true
    deontic := .permission fun _ c => c.introduces = true }

/-- A source a federal law allows and the canton's regulations do not provide for, without a referendum. -/
def federalLawCharge : Revenue := { newCharge with allowedByFederalLaw := true }

/-- On the wider reading of 'druge' the federal law collides with čl. 58 st. 2 as well. -/
theorem conflict_local_government_law : GenuineConflictAt localGovernmentLaw noOtherRevenue federalLawCharge :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, banned rfl rfl, ⟨{ introduces := true }, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Constitution of the canton čl. 54 tač. c: the council 'usvaja općinski budžet i donosi propise o oporezivanju i na druge načine osigurava potrebno
finansiranje koje nisu osigurali kantonalne ili federalna vlast'. The same condition as čl. VI.4 b). -/
def cantonalPower : Norm Revenue Step :=
  { source := cantonal "čl. 54 tač. c"
    scope := fun s => s.shortfall = true
    deontic := .permission fun _ c => c.introduces = true }

/-- Side by side the canton's own two articles collide in the witness: their conditions cross and neither text yields. -/
theorem conflict_within_constitution : GenuineConflictAt cantonalPower noOtherRevenue newCharge := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, banned rfl rfl, ⟨{ introduces := true }, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro h
    exact Bool.noConfusion (h.1 { newCharge with inCantonSystem := true } rfl)
  · intro h
    exact Bool.noConfusion (h.1 { newCharge with shortfall := false } rfl)

/-- Čl. 58 st. 2 read as a limit on the power of čl. 54 tač. c. -/
def cantonalPowerLimited : Norm Revenue Step :=
  { cantonalPower with
    exceptions := [{ source := cantonal "čl. 58 st. 2", holds := fun s => s.inCantonSystem = false ∧ s.referendum = false }] }

/-- Control: on that reading the canton's Constitution does not contradict itself. -/
theorem no_collision_if_limit (s : Revenue) : ¬ Collide cantonalPowerLimited noOtherRevenue s := by
  intro ⟨⟨_, hp⟩, ⟨hn, hex⟩, _⟩
  cases hr : s.referendum with
  | true => exact hex _ (List.Mem.head _) hr
  | false => exact hp _ (List.Mem.head _) ⟨hn, hr⟩

end BihLaw.Findings.Bih3514
