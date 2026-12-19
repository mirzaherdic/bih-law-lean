import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0580: instructions for use of medical devices: required for every device on the market by the state Zakon o lijekovima i medicinskim sredstvima (čl. 113 st. 1), dispensed with by the Pravilnik o medicinskim sredstvima (čl. 53 st. 5)

Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; no amending act found, `meta.json`) and the
Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22; 21/22 applied in `corpus/`, it does not touch
čl. 53), adopted by the Minister of Civil Affairs on the Expert Council's proposal under, among others, law čl. 113
st. 4. Formalized in MH-648.

Law čl. 113 st. 1: "Svako medicinsko sredstvo koje je u prometu u BiH mora biti na vanjskom i unutrašnjem pakovanju
označeno kao takvo na jednom od jezika u službenoj upotrebi u BiH i imati priloženo uputstvo za upotrebu." St. 3 fixes
the minimum content of the instructions. St. 4: "Sadržaj i način označavanja vanjskog i unutrašnjeg pakovanja
medicinskog sredstva, kao i sadržaj uputstva za upotrebu, propisuje ministar civilnih poslova BiH, na prijedlog
Stručnog vijeća Agencije." (the content of the instructions, not whether they are attached). čl. 103: "Nije potrebno
označiti medicinska sredstva koja su: a) namijenjena kliničkom ispitivanju; b) izrađena po narudžbi za pojedinačnog
pacijenta ili korisnika." (the conformity marking of čl. 102; taken below as an exception to čl. 113 st. 1 too, to
stay on the safe side).

Rulebook čl. 53 st. 1 repeats the law's duty word for word; st. 5: "Iznimno, uputstvo nije potrebno za medicinske
proizvode klase I i IIa, ako je iste moguće sigurno upotrijebljavati bez upute. Uputstvo nije potrebno ni za
medicinska sredstva kojim rukuje stručno osoblje."

Modelling choices.
* Situation: a medical device on the market in BiH; its risk class (law čl. 99 st. 1; rulebook čl. 4 st. 1); whether
  it can be used safely without instructions (an open term, `safeUse`); whether only professional staff handle it; whether it is meant for a
  clinical trial or custom-made. Conduct: whether instructions for use are attached.
* Within the rulebook st. 5 is an exception to st. 1 ('Iznimno'); against the law it is a permission not to attach
  the instructions the law requires. The two sentences of st. 5 are alternatives; both are encoded.
* State bylaw against the state law it implements, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0580

/-- Risk classes (law čl. 99 st. 1; rulebook čl. 4 st. 1). -/
inductive RiskClass where
  | I | IIa | IIb | III
  deriving DecidableEq, Repr

/-- A medical device on the market. -/
structure Device where
  /-- The device is on the market in BiH ("koje je u prometu u BiH"). -/
  onMarket : Bool
  riskClass : RiskClass
  /-- Professional staff handle it (rulebook čl. 53 st. 5 second sentence). -/
  professionalStaff : Bool
  /-- It is meant for a clinical trial (law čl. 103 tač. a). -/
  clinicalTrial : Bool
  /-- It is custom-made for an individual patient or user (law čl. 103 tač. b). -/
  customMade : Bool
  deriving Repr

/-- Whether instructions for use are attached. -/
structure Conduct where
  instructionsAttached : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Law čl. 103: "Nije potrebno označiti medicinska sredstva koja su: a) namijenjena kliničkom ispitivanju; b) izrađena
po narudžbi za pojedinačnog pacijenta ili korisnika." Taken as an exception to čl. 113 st. 1 to stay on the safe side. -/
def trialOrCustom : Exception Device :=
  { source := lawSrc "čl. 103", holds := fun d => d.clinicalTrial = true ∨ d.customMade = true }

/-- Rulebook čl. 53 st. 5, first sentence: "ako je iste moguće sigurno upotrijebljavati bez upute". A judgement, not a
fact the model can set: an open term (corrected in the MH-652 cross-check, which found it written as a plain `Bool`). -/
def safeUse : OpenTerm Device :=
  { term := "ako je iste moguće sigurno upotrijebljavati bez upute"
    source := rulebookSrc "čl. 53 st. 5"
    decidedBy := "the manufacturer in the conformity assessment, and the Agency when it registers the device"
    why := "whether a device can be used safely without instructions is a technical and medical judgement" }

/-- Law čl. 113 st. 1 (quoted in the module header).

Conditions encoded: a medical device on the market in BiH. Exception: trial and custom-made devices (čl. 103, safe
side). Compliant: instructions for use attached. -/
def mustAttach : Norm Device Conduct :=
  { source := lawSrc "čl. 113 st. 1"
    scope := fun d => d.onMarket = true
    exceptions := [trialOrCustom]
    deontic := .duty fun _ c => c.instructionsAttached = true }

/-- Rulebook čl. 53 st. 5 (quoted in the module header).

Conditions encoded: a medical device on the market in BiH (st. 1, which st. 5 excepts from) that is of class I or IIa
and usable safely without instructions, or that professional staff handle. Allowed: no instructions attached. -/
def mayOmit : Norm Device Conduct :=
  { source := rulebookSrc "čl. 53 st. 5"
    scope := fun d => d.onMarket = true ∧
      (((d.riskClass = .I ∨ d.riskClass = .IIa) ∧ safeUse.Holds d) ∨ d.professionalStaff = true)
    deontic := .permission fun _ c => c.instructionsAttached = false }

/-- Witness: a class IIb infusion pump for hospitals, which only professional staff handle, placed on the market in
BiH; not meant for a clinical trial, not custom-made. -/
def witness : Device :=
  { onMarket := true, riskClass := .IIb, professionalStaff := true,
    clinicalTrial := false, customMade := false }

theorem law_applies : mustAttach.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [mustAttach, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  rintro (h | h) <;> exact Bool.noConfusion h

theorem collide : Collide mayOmit mustAttach witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr rfl⟩, law_applies, ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: an infusion pump of class IIb, handled only by professional staff, is on the market without
instructions for use. The rulebook says no instructions are needed for a device professional staff handle (čl. 53
st. 5, second sentence, with no class limit); the law requires every device on the market to have them attached
(čl. 113 st. 1) and lets the minister prescribe their content only (st. 4). The rulebook allows what its law forbids.
A state bylaw against the state law, neither yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict mayOmit mustAttach :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A second witness, under the first sentence of st. 5: walking aids, class I under Rule 1 (rulebook čl. 9 tač. 3
"pomagala za hodanje"), usable safely without instructions if the competent body so determines (`Determined [safeUse] crutches`, a hypothesis). -/
def crutches : Device :=
  { onMarket := true, riskClass := .I, professionalStaff := false,
    clinicalTrial := false, customMade := false }

theorem collide_first_sentence (hdet : Determined [safeUse] crutches) : Collide mayOmit mustAttach crutches := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inl ⟨.inl rfl, hdet _ (List.mem_singleton.2 rfl)⟩⟩, ⟨rfl, ?_⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩
  intro e he
  simp only [mustAttach, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  rintro (h | h) <;> exact Bool.noConfusion h

/-- Control: a class IIb device that lay users handle: the rulebook does not dispense with instructions; nothing
collides. -/
theorem no_collision_lay_IIb (d : Device) (hc : d.riskClass = .IIb) (hp : d.professionalStaff = false) :
    ¬ Collide mayOmit mustAttach d := by
  intro ⟨⟨⟨_, h⟩, _⟩, _, _⟩
  rcases h with ⟨hk, _⟩ | h
  · rw [hc] at hk
    rcases hk with h | h <;> exact RiskClass.noConfusion h
  · rw [hp] at h
    exact Bool.noConfusion h

end BihLaw.Findings.Bih0580
