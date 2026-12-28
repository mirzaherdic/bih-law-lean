import BihLaw.Defeasible

/-!
# BIH-3664, cross-check (MH-2726)

A bankruptcy trustee who enters untrue data in the business books that the law orders the trustee to keep (Zakon o stečaju
čl. 78 st. 3 tač. a): prison from six months to five years (čl. 383 st. 1), or a fine or at most three years (čl. 255 st. 1).
-/

namespace BihLaw.Findings.Bih3664CrossCheck

/-- A provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article := article }

/-- The principal sentence for one offence: a fine, or prison in months. Čl. 41 st. 4: 'Ako je za jedno krivično
djelo propisano više kazni, samo se jedna može izreći kao glavna'. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison between two limits. Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su
zakonom propisane za to krivično djelo'. Čl. 43 st. 1: prison is never under 30 days (one month here) or over 20
years, which fills in a limit the article leaves out. Mitigation (čl. 50, 51) only lowers a sentence, so it does
not touch the ceilings the theorems below rest on. -/
def prisonFrom (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- A fine, or prison up to a limit. -/
def fineOrPrison (hi : Nat) : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- A forgery of records. -/
structure Case where
  /-- 'Službeno lice' (čl. 2 st. 3) -/
  official : Bool
  /-- 'odgovorno lice' (čl. 2 st. 5): entrusted in a company or other legal person with a circle of affairs -/
  responsible : Bool
  /-- an official document, book or file -/
  officialRecord : Bool
  /-- a business (commercial) document, book or file -/
  businessRecord : Bool
  /-- the offender must keep it 'na osnovu zakona ili drugog propisa' -/
  mustKeep : Bool
  /-- enters untrue data, or leaves out an important one -/
  falseEntry : Bool
  /-- certifies a false record by signature or seal, or so makes its drawing up possible -/
  certifiesFalse : Bool

/-- Čl. 383 st. 1: 'Službeno ili odgovorno lice u Brčko distriktu koje u službenu ili poslovnu ispravu, knjigu ili spis,
unese neistinite podatke …', six months to five years. St. 2 ('u službi ili pri poslovanju') shows that the article also
means the responsible person of a business. -/
def art383 : Norm Case Sentence :=
  { source := kz "čl. 383 st. 1"
    scope := fun s => (s.official = true ∨ s.responsible = true) ∧
      (s.officialRecord = true ∨ s.businessRecord = true) ∧ (s.falseEntry = true ∨ s.certifiesFalse = true)
    deontic := .permission fun _ => prisonFrom 6 60 }

/-- Čl. 255 st. 1: 'Ko u poslovne ili trgovačke knjige, isprave ili spise koje je dužan voditi na osnovu zakona ili drugog
propisa, unese neistinite podatke …', a fine or prison up to three years. The duty to keep the record belongs to the
entry only: the words on the signature ('ovjeri poslovnu ili trgovačku knjigu, ispravu ili spis') name none. Corrected in
the comparison with the first module; the blind version (first commit of MH-2726) asked for the duty in both. -/
def art255 : Norm Case Sentence :=
  { source := kz "čl. 255 st. 1"
    scope := fun s => s.businessRecord = true ∧
      ((s.falseEntry = true ∧ s.mustKeep = true) ∨ s.certifiesFalse = true)
    deontic := .duty fun _ => fineOrPrison 36 }

/-- The trustee, who manages the debtor's property (Zakon o stečaju čl. 77 st. 1, 78 st. 1 tač. a) and must keep its
books ('vodi poslovne knjige ili odredi lice koje će to činiti', čl. 78 st. 3 tač. a). -/
def witness : Case :=
  { official := false, responsible := true, officialRecord := false, businessRecord := true, mustKeep := true
    falseEntry := true, certifiesFalse := false }

/-- A responsible person falsifies a business document no regulation orders kept: only čl. 383. -/
def notRequired : Case := { witness with mustKeep := false }

/-- A self-employed person, in no legal person and entrusted by nobody, falsifies books they must keep (Zakon o porezu na dohodak čl.
43 st. 2, 3: taxpayers "dužni voditi poslovne knjige"): only čl. 255. -/
def selfEmployed : Case := { witness with responsible := false }

/-- Four years: allowed by čl. 383 st. 1, above the ceiling of čl. 255 st. 1. -/
theorem conflict : GenuineConflict art383 art255 := by
  refine ⟨witness, ⟨⟨by simp [art383, witness], by simp [art383]⟩, ⟨by simp [art255, witness], by simp [art255]⟩,
    .prison 48, by simp [prisonFrom], by simp [fineOrPrison]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := notRequired) (by simp [art383, notRequired, witness])
      (by simp [art255, notRequired, witness]))
    (not_moreSpecific_of (t := selfEmployed) (by simp [art255, selfEmployed, witness])
      (by simp [art383, selfEmployed, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the readings not taken -/

/-- Čl. 255 if everyone who must keep business books were a responsible person. -/
def art255Responsible : Norm Case Sentence :=
  { art255 with scope := fun s => art255.scope s ∧ s.responsible = true }

/-- Then čl. 255 is strictly narrower and its milder band prevails. The article says 'Ko', not that. -/
theorem settled_if_keepers_are_responsible : Settled art255Responsible art383 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, notRequired, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨hb, hf⟩, hr⟩
    exact ⟨Or.inr hr, Or.inr hb, hf.imp And.left id⟩
  · simp [art383, notRequired, witness]
  · simp [art255Responsible, art255, notRequired, witness]

/-- Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom … izvršio više krivičnih djela … sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. `which` says for which of the two the sentence is fixed. -/
def counted (n : Norm Case Sentence) (which : Bool) : Norm (Case × Bool) Sentence :=
  { source := n.source, scope := fun s => n.applies s.1 ∧ s.2 = which
    deontic := match n.deontic with
      | .duty f => .duty fun s => f s.1
      | .permission f => .permission fun s => f s.1 }

/-- Control: if the act were two offences, each band would bound its own sentence and nothing would collide. -/
theorem no_collision_if_two (a b : Norm Case Sentence) (s : Case × Bool) :
    ¬ Collide (counted a true) (counted b false) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.2 = true := ha.1.2
  have h2 : s.2 = false := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3664CrossCheck
