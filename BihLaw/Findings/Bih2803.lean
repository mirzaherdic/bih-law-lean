import BihLaw.Defeasible

/-!
# BIH-2803 (rejected): import of a veterinary medicine with the state permit, and the fine for importing it without the federal Ministry's consent

Examined in MH-1992. Zakon o lijekovima koji se upotrebljavaju u veterinarstvu, Službene novine Federacije BiH 15/98, 70/08 (amendments applied in `corpus/`, no official consolidated text).
* čl. 44: 'Pravna lica mogu uvoziti lijekove i veterinarsko-medicinska sredstva samo na osnovu dozvole Ministarstva za vanjsku trgovinu i ekonomske odnose Bosne i Hercegovine - Ureda za veterinarstvo.'
  70/08 čl. 16 wrote this paragraph and deleted st. 2.
* čl. 58 st. 1: 'Novčanom kaznom … kaznit će se za prekršaj pravno lice ako: … 8. uvozi lijek bez saglasnosti Ministarstva (član 44. stav 1.)'. 70/08 čl. 19 changed the opening words and other items, not item 8.
* čl. 2 st. 2 item 9: 'ministarstvo' is the Federal Ministry of Agriculture, Water Management and Forestry.
* čl. 45: that Ministry only proposes import permits to the state Office. No article of the law asks for its consent to an import.

**The fine is the sanction of čl. 44 st. 1.** Item 8 names that paragraph in brackets, as the other items name theirs. It punishes a breach of that paragraph, and who imports on the basis of the state permit has committed none (Zakon o prekršajima,
Službene novine Federacije BiH 63/14, 19/25, čl. 2 st. 2: 'protivpravnu skrivljenu radnju'). So nothing collides (`not_genuine`). This is an inference from the bracket, as in BIH-3825; no clause says so. Item 8 keeps a case: an import with neither
the permit nor the consent (`still_punishes`), so it is no dead rule either.

**The reading not taken**: item 8 as a ban of its own beside a free permission of čl. 44. Even then the result depends on how the two are compared:
* genuine only if item 8 leaves out devices ('lijek') and the permit is a condition of the permission (`genuine_if_own_ban`);
* if čl. 1 st. 2 ('Odredbe ovog zakona odnose se i na veterinarsko-medicinska sredstva') carries item 8 over to devices, čl. 44 is the narrower rule and prevails (`settled_if_devices_too`);
* if the permit belongs to the conduct allowed, item 8 is the narrower rule and prevails (`settled_if_permit_in_conduct`).

**What remains** is a slip of drafting: 70/08 left in item 8 the consent that čl. 44 no longer asks for.
-/

namespace BihLaw.Findings.Bih2803

/-- A planned import. -/
structure Import where
  /-- 'Pravna lica' / 'pravno lice' -/
  legalPerson : Bool
  /-- A medicine; otherwise a veterinary medical device. -/
  medicine : Bool
  /-- The permit of the state Veterinary Office (čl. 44). -/
  statePermit : Bool
  /-- The consent of the Federal Ministry (čl. 58 st. 1 item 8). -/
  federalConsent : Bool
  deriving Repr, DecidableEq

/-- Whether item 8 punishes the breach of čl. 44 st. 1 (the bracket), or sets a ban of its own. -/
inductive Role where
  | sanction
  | ownBan
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lijekovima koji se upotrebljavaju u veterinarstvu",
    gazette := "Službene novine Federacije BiH 15/98, 70/08", article := article }

/-- Čl. 44 (quoted above), read as a permission. Conditions: a legal person, with the state permit ('samo na osnovu dozvole'). Conduct: whether it imports (`true`). -/
def mayImport : Norm Import Bool :=
  { source := src "čl. 44"
    scope := fun s => s.legalPerson = true ∧ s.statePermit = true
    deontic := .permission fun _ imports => imports = true }

/-- The same with the permit in the conduct allowed instead of the conditions. -/
def mayImportWithPermit : Norm Import Bool :=
  { mayImport with
    scope := fun s => s.legalPerson = true
    deontic := .permission fun s imports => imports = true ∧ s.statePermit = true }

/-- Čl. 58 st. 1 item 8 (quoted above), as what a legal person must do to stay free of the fine. Conditions: a legal person and a medicine, or also a device (`devices`, čl. 1 st. 2).
An import keeps to it with the Ministry's consent; where the item is the sanction of čl. 44 st. 1, also with what that paragraph asks for. -/
def fine (o : Role) (devices : Bool) : Norm Import Bool :=
  { source := src "čl. 58 st. 1"
    scope := fun s => s.legalPerson = true ∧ (s.medicine = true ∨ devices = true)
    deontic := .duty fun s imports =>
      imports = true → s.federalConsent = true ∨ (o = .sanction ∧ s.statePermit = true) }

/-- The rejection: the fine punishes the breach of čl. 44 st. 1, so an import that paragraph allows is never fined. It holds wherever the permit is placed and whether or not devices are covered. -/
theorem not_genuine (devices : Bool) :
    ¬ GenuineConflict mayImport (fine .sanction devices) ∧
      ¬ GenuineConflict mayImportWithPermit (fine .sanction devices) := by
  constructor
  · intro ⟨_, ⟨ha, _, _, _, hn⟩, _⟩
    exact hn fun _ => .inr ⟨rfl, ha.1.2⟩
  · intro ⟨_, ⟨_, _, _, hc, hn⟩, _⟩
    exact hn fun _ => .inr ⟨rfl, hc.2⟩

/-- Item 8 is not emptied by this: a medicine imported with neither document is fined. -/
theorem still_punishes (devices : Bool) :
    ∃ s, (fine .sanction devices).applies s ∧
      ¬ (true = true → s.federalConsent = true ∨ (Role.sanction = .sanction ∧ s.statePermit = true)) := by
  refine ⟨⟨true, true, false, false⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl⟩, ?_⟩
  intro h
  cases h rfl with
  | inl h => exact Bool.noConfusion h
  | inr h => exact Bool.noConfusion h.2

/-- A company imports a medicine with the state permit and without the Ministry's consent. -/
def company : Import := { legalPerson := true, medicine := true, statePermit := true, federalConsent := false }

/-- Control, the reading not taken: item 8 as a ban of its own on medicines only. The conditions cross (a device with a permit, a medicine without one) and the conflict would be genuine. -/
theorem genuine_if_own_ban : GenuineConflict mayImport (fine .ownBan false) := by
  refine ⟨company, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl⟩,
    true, rfl, ?_⟩, ?_⟩
  · intro h
    cases h rfl with
    | inl h => exact Bool.noConfusion h
    | inr h => exact Role.noConfusion h.1
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, true, false⟩) ⟨rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := ⟨true, true, false, false⟩) ⟨rfl, .inl rfl⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      cases h.2 with
      | inl h => exact Bool.noConfusion h
      | inr h => exact Bool.noConfusion h
    · intro h
      exact Bool.noConfusion h.2

/-- Control: if čl. 1 st. 2 carries the ban over to devices, čl. 44 is strictly narrower (only imports with a permit) and prevails. -/
theorem settled_if_devices_too : Settled mayImport (fine .ownBan true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, .inr rfl⟩, ⟨true, true, false, false⟩, ⟨rfl, .inl rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with the permit in the conduct, the ban (medicines only) is strictly narrower than the permission (medicines and devices) and prevails. -/
theorem settled_if_permit_in_conduct : Settled (fine .ownBan false) mayImportWithPermit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false, true, false⟩, rfl, fun h => by
      cases h.2 with
      | inl h => exact Bool.noConfusion h
      | inr h => exact Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2803
