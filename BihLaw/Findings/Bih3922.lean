import BihLaw.Defeasible

/-!
# BIH-3922: a board member of a Brčko joint-stock company who breaches the standard of conduct by ordinary negligence: not liable (Zakon o preduzećima čl. 53 st. 4) vs liable for every breach (čl. 221 st. 2)

Zakon o preduzećima Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 49/11, 11/20. Formalized in MH-2603.

* čl. 53 st. 4: 'Odgovorno lice nije odgovorno za aktivnosti koje preduzima ili propušta da preduzme u svom svojstvu, osim: 1. ukoliko prekrši ili ne vrši svoje dužnosti u saglasnosti sa ovim članom i 2. ukoliko je kršenje ili nevršenje dužnosti učinjeno namjerno ili s grubom nepažnjom.' The two items
  are joined by 'i': both are needed for liability.
* čl. 221 st. 2: 'Pored lica navedenih u prethodnom stavu, članovi uprave i nadzornog odbora odgovaraju društvu i dioničarima za svako kršenje standarda ponašanja iz člana 53 ovog zakona.' The heading of the subsection is 'ODGOVORNOST ZA NAKNADU ŠTETE'. Čl. 199 st. 2 says the same of
  the management alone: 'solidarno odgovorni za štetu koju društvo pretrpi, postupanjem suprotno obavezama iz prethodnog stava', which are the standards of čl. 53.
* čl. 2 item 8: 'Odgovorno lice' is a person entrusted with work 'u vezi sa upravljanjem, vođenjem poslovanja ili rukovođenjem procesom rada'. A member of the management is one; that a member of the supervisory board is one too is not needed for the witness.
* čl. 53 st. 1: the duty is to act 'sa pažnjom dobrog privrednika', so ordinary negligence breaches it.

**Three readings, and the result turns on them.**
* Čl. 53 st. 4 frees from liability in the cases it leaves (no breach, or no gross fault). The conditions then cross with those of čl. 221 st. 2, and the conflict is genuine (`conflict`). For it: 'za svako kršenje', and no word of čl. 221 on the degree of fault.
* Čl. 53 st. 4 is the general rule for every responsible person, and its 'osim' an exception. Čl. 221 st. 2 is then the narrower rule, for the boards of a joint-stock company, and prevails (`settled_if_general_rule`).
* The 'standardi ponašanja iz člana 53' carry the threshold of st. 4 with them; nothing collides (`no_collision_if_threshold_included`). For it: the heading of čl. 53 is 'Standardi ponašanja odgovornog lica', and čl. 56 st. 1, 64 st. 2 and 159 st. 2 give claims for the breach of the same standards in the same words, so that
  without the threshold there st. 4 would have hardly any case left. Against it: 'svako'.
No words of the act choose between them (`docs/method/formalizing.md`, "A ban on acting only for a certain reason", asks the same question).
-/

namespace BihLaw.Findings.Bih3922

open BihLaw

/-- The degree of fault. -/
inductive Fault where
  | none
  | ordinary
  | gross
  | intent
  deriving DecidableEq

/-- 'namjerno ili s grubom nepažnjom' -/
def Fault.Grave : Fault → Prop
  | .gross | .intent => True
  | _ => False

/-- A responsible person (čl. 2 item 8) whose act or omission in that capacity caused the company damage. -/
structure Case where
  /-- the person is a member of the management of a joint-stock company -/
  management : Bool
  /-- the person is a member of its supervisory board -/
  supervisory : Bool
  /-- the act or omission breaches the standards of čl. 53 -/
  breach : Bool
  fault : Fault

/-- Whether the person makes good the damage. -/
inductive Act where
  | pays
  | doesNotPay
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

/-- Čl. 53 st. 4 for the cases it leaves free: not both a breach and intent or gross negligence. The person need not pay. -/
def notLiable : Norm Case Act :=
  { source := src "čl. 53 st. 4", scope := fun s => ¬ (s.breach = true ∧ s.fault.Grave), deontic := .permission fun _ a => a = .doesNotPay }

/-- Čl. 221 st. 2. Conditions: a member of the management or of the supervisory board of a joint-stock company; a breach of the standards of čl. 53. Compliant: the damage is paid. -/
def liable : Norm Case Act :=
  { source := src "čl. 221 st. 2", scope := fun s => (s.management = true ∨ s.supervisory = true) ∧ s.breach = true, deontic := .duty fun _ a => a = .pays }

/-- Čl. 199 st. 2: the same for the management. -/
def liableManagement : Norm Case Act :=
  { source := src "čl. 199 st. 2", scope := fun s => s.management = true ∧ s.breach = true, deontic := .duty fun _ a => a = .pays }

/-- A member of the management, a breach by ordinary negligence. -/
def careless : Case := ⟨true, false, true, .ordinary⟩

theorem careless_free : notLiable.scope careless := fun h => h.2

theorem collision : Collide notLiable liable careless :=
  ⟨Norm.applies_of_no_exceptions rfl careless_free, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    .doesNotPay, rfl, fun h => Act.noConfusion h⟩

/-- The witness in words: a member of the management of a joint-stock company signs a contract without checking the other side, carelessly but not with gross negligence, and the company loses money. By čl. 53 st. 4 the member is not liable; by čl. 221 st. 2 the member is, as for every breach. -/
theorem conflict : GenuineConflict notLiable liable :=
  ⟨careless, collision,
    unsettled_within_act_of_incomparable rfl
      -- a responsible person of another company
      (not_moreSpecific_of (t := ⟨false, false, true, .ordinary⟩) (fun h => h.2) (fun h => h.1.elim Bool.noConfusion Bool.noConfusion))
      -- a board member who acts with intent
      (not_moreSpecific_of (t := ⟨true, false, true, .intent⟩) ⟨Or.inl rfl, rfl⟩ (fun h => h ⟨rfl, trivial⟩))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 199 st. 2 collides in the same case. -/
theorem conflict_management : GenuineConflict notLiable liableManagement :=
  ⟨careless,
    ⟨Norm.applies_of_no_exceptions rfl careless_free, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .doesNotPay, rfl, fun h => Act.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, false, true, .ordinary⟩) (fun h => h.2) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨true, false, true, .intent⟩) ⟨rfl, rfl⟩ (fun h => h ⟨rfl, trivial⟩))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- Čl. 53 st. 4 as the general rule for every responsible person, 'osim' as its exception. -/
def generalRule : Norm Case Act :=
  { notLiable with scope := fun _ => True, exceptions := [{ source := src "čl. 53 st. 4 items 1 and 2", holds := fun s => s.breach = true ∧ s.fault.Grave }] }

/-- Then čl. 221 st. 2 is the special rule for the boards and prevails. -/
theorem settled_if_general_rule : Settled liable generalRule :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, false, true, .ordinary⟩, trivial, fun h => h.1.elim Bool.noConfusion Bool.noConfusion⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 221 st. 2 with the threshold of čl. 53 st. 4 taken over. -/
def liableAboveThreshold : Norm Case Act :=
  { liable with scope := fun s => (s.management = true ∨ s.supervisory = true) ∧ s.breach = true ∧ s.fault.Grave }

/-- Then the two norms govern different cases. -/
theorem no_collision_if_threshold_included (s : Case) : ¬ Collide notLiable liableAboveThreshold s :=
  fun h => h.1.1 h.2.1.1.2

end BihLaw.Findings.Bih3922
