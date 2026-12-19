import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0580, cross-check (MH-652)

Second formalization, written without reading `BihLaw.Findings.Bih0580` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-652 and the text in
`corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima/` (Službeni glasnik BiH 58/08, no amendment found, see its
`meta.json`) and `corpus/state/pravilnik-o-medicinskim-sredstvima/` (Službeni glasnik BiH 4/10 with 21/22 applied by
the project; 21/22 does not touch čl. 53).

**The texts.**

* Zakon čl. 113 st. 1: "Svako medicinsko sredstvo koje je u prometu u BiH mora biti na vanjskom i unutrašnjem
  pakovanju označeno kao takvo na jednom od jezika u službenoj upotrebi u BiH i imati priloženo uputstvo za
  upotrebu." st. 3 lists what the instructions must contain; st. 4: "Sadržaj i način označavanja vanjskog i
  unutrašnjeg pakovanja medicinskog sredstva, kao i sadržaj uputstva za upotrebu, propisuje ministar civilnih poslova
  BiH, na prijedlog Stručnog vijeća Agencije." The delegation covers the content of the instructions, not whether
  they are needed.
* Zakon čl. 103: "Nije potrebno označiti medicinska sredstva koja su: a) namijenjena kliničkom ispitivanju;
  b) izrađena po narudžbi za pojedinačnog pacijenta ili korisnika." Read generously as an exception to all of čl. 113
  st. 1 (labelling and instructions); the witness falls under neither case, so the narrower reading (labelling only)
  changes nothing.
* Zakon čl. 99 st. 1: classes I, II-a, II-b and III by risk.
* Pravilnik čl. 53 st. 1 repeats Zakon čl. 113 st. 1 word for word (with 'pakiranju', 'uporabi'). st. 5: "Iznimno,
  uputstvo nije potrebno za medicinske proizvode klase I i IIa, ako je iste moguće sigurno upotrijebljavati bez upute.
  Uputstvo nije potrebno ni za medicinska sredstva kojim rukuje stručno osoblje."
* Pravilnik čl. 3 st. 1 defines medical devices as the law does; st. 7 excludes products with blood preparations,
  transplants and tissues, and protective equipment. Its legal basis includes Zakon čl. 113 st. 4 (4/10 preamble).

**Reading of čl. 53 st. 5.** Two cases, joined by 'ni' ('nor'): (1) a class I or IIa device that can be used safely
without instructions, (2) any device handled by professional staff. Whether a device "je moguće sigurno
upotrijebljavati bez upute" is a judgement (of the manufacturer, and of the Agency when it registers the device), so
it is an `OpenTerm`; the witness falls under case (2) and does not use it. Case (2) is not limited to classes I and
IIa by its words; the witness is a class IIa device, so it falls under (2) on the narrower reading too (and under the
words of case (1)'s class condition). `collide_classIII` shows the wider reading reaches a class III device.

**The norms.** The Pravilnik permits a device on the market with its labels but without instructions for use in the
cases of čl. 53 st. 5; the law requires instructions for every device on the market.

**The witness.** A class IIa device on the market in BiH, labelled as čl. 113 st. 1 requires, handled by professional
staff, not for a clinical investigation and not custom-made, not one of the products Pravilnik čl. 3 st. 7 excludes,
put on the market without instructions for use.

**Priority.** A bylaw against its law of the same legal order: neither yields, so no reconciling rule decides it
(`unsettled_of_rank_ne`); the law prevails (superior).
-/

namespace BihLaw.Findings.Bih0580CrossCheck

open BihLaw

/-- Risk classes (Zakon čl. 99 st. 1). -/
inductive RiskClass where
  | I | IIa | IIb | III
  deriving Repr, DecidableEq

/-- A device placed or kept on the market. -/
structure Situation where
  /-- the product is a medical device (Zakon čl. 96 st. 1; Pravilnik čl. 3 st. 1) -/
  device : Bool
  /-- one of the products Pravilnik čl. 3 st. 7 excludes -/
  excludedByPravilnik : Bool
  /-- it is "u prometu u BiH" -/
  onMarket : Bool
  riskClass : RiskClass
  /-- it is handled by professional staff ("kojim rukuje stručno osoblje") -/
  professionalStaff : Bool
  /-- intended for a clinical investigation (Zakon čl. 103 tač. a) -/
  clinicalInvestigation : Bool
  /-- made to order for an individual patient or user (Zakon čl. 103 tač. b) -/
  customMade : Bool
  deriving Repr, DecidableEq

/-- How the device is supplied. -/
structure Conduct where
  /-- labelled on the outer and inner packaging in an official language -/
  labelled : Bool
  /-- instructions for use attached -/
  instructions : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- Pravilnik čl. 53 st. 5, first sentence: "ako je iste moguće sigurno upotrijebljavati bez upute". -/
def safeWithoutInstructions : OpenTerm Situation :=
  { term := "ako je iste moguće sigurno upotrijebljavati bez upute"
    source := pravilnik "čl. 53 st. 5"
    decidedBy := "the manufacturer in the conformity assessment, and the Agency when it registers the device"
    why := "whether a device can be used safely without instructions is a technical and medical judgement" }

/-- Pravilnik čl. 53 st. 5 (with st. 1). Conditions: a medical device in the Pravilnik's scope (čl. 3 st. 1, st. 7) on
the market in BiH, and either "klase I i IIa, ako je iste moguće sigurno upotrijebljavati bez upute", or "kojim rukuje
stručno osoblje". Permitted: supplying it labelled as st. 1 requires, without instructions for use ("uputstvo nije
potrebno"). -/
def pravilnikNoInstructions : Norm Situation Conduct :=
  { source := pravilnik "čl. 53 st. 5"
    enacted := 20100127
    scope := fun s => s.device = true ∧ s.excludedByPravilnik = false ∧ s.onMarket = true ∧
      (((s.riskClass = .I ∨ s.riskClass = .IIa) ∧ safeWithoutInstructions.Holds s) ∨
        s.professionalStaff = true)
    deontic := .permission fun _ c => c.labelled = true ∧ c.instructions = false }

/-- Zakon čl. 113 st. 1. Conditions: "Svako medicinsko sredstvo koje je u prometu u BiH". Exception: čl. 103
(clinical investigation, custom-made), read as covering the instructions too. Compliant: labelled "na vanjskom i
unutrašnjem pakovanju … na jednom od jezika u službenoj upotrebi u BiH" and "imati priloženo uputstvo za
upotrebu". -/
def zakonInstructions : Norm Situation Conduct :=
  { source := zakon "čl. 113 st. 1"
    enacted := 20080729
    scope := fun s => s.device = true ∧ s.onMarket = true
    exceptions := [{ source := zakon "čl. 103",
                     holds := fun s => s.clinicalInvestigation = true ∨ s.customMade = true }]
    deontic := .duty fun _ c => c.labelled = true ∧ c.instructions = true }

/-- The witness: a class IIa device on the market, handled by professional staff. -/
def witness : Situation :=
  { device := true, excludedByPravilnik := false, onMarket := true, riskClass := .IIa,
    professionalStaff := true, clinicalInvestigation := false, customMade := false }

/-- Any device on the market handled by professional staff, of any class, outside čl. 103 and čl. 3 st. 7, is a
collision. -/
theorem collide_of_staff (s : Situation) (hd : s.device = true) (hx : s.excludedByPravilnik = false)
    (hm : s.onMarket = true) (hp : s.professionalStaff = true) (hc : s.clinicalInvestigation = false)
    (hcm : s.customMade = false) : Collide pravilnikNoInstructions zakonInstructions s := by
  refine ⟨⟨⟨hd, hx, hm, Or.inr hp⟩, fun e he => by cases he⟩, ⟨⟨hd, hm⟩, ?_⟩,
    ⟨⟨true, false⟩, ⟨rfl, rfl⟩, fun h => by cases h.2⟩⟩
  intro e he
  simp [zakonInstructions] at he
  subst he
  intro h
  rcases h with h | h
  · rw [hc] at h; cases h
  · rw [hcm] at h; cases h

/-- In the witness the Pravilnik lets the device be supplied without instructions (čl. 53 st. 5, second sentence),
which Zakon čl. 113 st. 1 requires; a bylaw against its law, neither yielding: a genuine conflict. -/
theorem conflict : GenuineConflict pravilnikNoInstructions zakonInstructions :=
  ⟨witness, collide_of_staff witness rfl rfl rfl rfl rfl rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the wider reading of the second sentence (not limited to classes I and IIa), a class III device collides too. -/
theorem collide_classIII :
    Collide pravilnikNoInstructions zakonInstructions { witness with riskClass := .III } :=
  collide_of_staff _ rfl rfl rfl rfl rfl rfl

/-- The first sentence: a class I device the competent body determines safe without instructions collides as well,
on that determination. -/
theorem collide_safe_classI (s : Situation) (hd : s.device = true) (hx : s.excludedByPravilnik = false)
    (hm : s.onMarket = true) (hk : s.riskClass = .I) (hc : s.clinicalInvestigation = false)
    (hcm : s.customMade = false) (hdet : Determined [safeWithoutInstructions] s) :
    Collide pravilnikNoInstructions zakonInstructions s := by
  refine ⟨⟨⟨hd, hx, hm, Or.inl ⟨Or.inl hk, hdet _ (List.mem_singleton.2 rfl)⟩⟩, fun e he => by cases he⟩,
    ⟨⟨hd, hm⟩, ?_⟩, ⟨⟨true, false⟩, ⟨rfl, rfl⟩, fun h => by cases h.2⟩⟩
  intro e he
  simp [zakonInstructions] at he
  subst he
  intro h
  rcases h with h | h
  · rw [hc] at h; cases h
  · rw [hcm] at h; cases h

end BihLaw.Findings.Bih0580CrossCheck
