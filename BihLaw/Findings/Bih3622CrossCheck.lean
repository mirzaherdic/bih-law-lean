import BihLaw.Defects

/-!
# BIH-3622, cross-check (MH-2719)

Krivični zakon Brčko distrikta BiH (19/20 consolidated, 3/24, 14/24): the single sentence of long-term imprisonment for
joined offences (čl. 54 st. 2 tač. a) and the longest such sentence (čl. 43b tač. 1). Written from the articles only,
before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih3622CrossCheck

/-- One sentence determined for one offence (čl. 54 st. 1). Months; long-term imprisonment in full years. -/
inductive Determined where
  | longTerm (years : Nat)
  | prison (months : Nat)

def Determined.months : Determined → Nat
  | .longTerm y => 12 * y
  | .prison m => m

/-- Čl. 43b tač. 1: 'kazna dugotrajnog zatvora u trajanju od 21 do 45 godina', tač. 4: 'izriče se samo na pune godine';
čl. 43 st. 1: prison is at least 30 days and at most 20 years (sentences in days are left out here). -/
def Determined.Lawful : Determined → Prop
  | .longTerm y => 21 ≤ y ∧ y ≤ 45
  | .prison m => 1 ≤ m ∧ m ≤ 240

def Determined.isLongTerm : Determined → Bool
  | .longTerm _ => true
  | .prison _ => false

structure Case where
  determined : List Determined
  /-- 'za koja mu se istovremeno sudi', or čl. 56 st. 1. -/
  triedTogether : Bool
  /-- The offender was 21 at the time of the offence: otherwise no long-term sentence (čl. 43b tač. 3). -/
  offenderIs21 : Bool
  /-- One continued offence (čl. 55). -/
  continued : Bool

/-- Čl. 55 st. 1: 'Odredbe ovoga zakona o sticaju krivičnih djela neće se primijeniti kada učinilac učini produženo
krivično djelo.' -/
def continuedOffence : Exception Case where
  source := { jurisdiction := .brcko, rank := .law,
              act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
              gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
              article := "čl. 55 st. 1" }
  holds s := s.continued = true

/-- Čl. 54 st. 2 tač. a: 'ako je za krivična djela u sticaju sud utvrdio kazne dugotrajnog zatvora ili dugotrajnog
zatvora i zatvora, jedinstvena kazna dugotrajnog zatvora mora biti veća od svake pojedine utvrđene kazne, ali ne smije
preći 45 godina'. The conduct is the length of the single long-term sentence in full years (čl. 43b tač. 4); st. 1
orders the court to impose one, and no other item covers a long-term sentence. -/
def singleSentence : Norm Case Nat where
  source := { jurisdiction := .brcko, rank := .law,
              act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
              gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
              article := "čl. 54 st. 2 tač. a" }
  scope s := 2 ≤ s.determined.length ∧ s.triedTogether = true ∧ s.offenderIs21 = true ∧
    (∃ d ∈ s.determined, d.isLongTerm = true) ∧ ∀ d ∈ s.determined, d.Lawful
  exceptions := [continuedOffence]
  deontic := .duty fun s years => (∀ d ∈ s.determined, d.months < 12 * years) ∧ 21 ≤ years ∧ years ≤ 45

/-- 45 years of long-term imprisonment for one offence, five years of prison for the other. -/
def witness : Case :=
  { determined := [.longTerm 45, .prison 60], triedTogether := true, offenderIs21 := true, continued := false }

/-- One person of full age is tried for two offences; the court determines the longest sentence there is, 45 years, for
the first and five years of prison for the second. The single sentence must exceed 45 years and may not. -/
theorem defect : ImpossibleDuty singleSentence := by
  refine ⟨witness, ?_, ?_⟩
  · simp [Norm.applies, singleSentence, witness, continuedOffence, Determined.isLongTerm, Determined.Lawful]
  · intro years h
    simp [witness, Determined.months] at h
    omega

/-- Whatever the other sentences are, 45 years for one of them leaves no single sentence. -/
theorem impossible_whenever_45 (s : Case) (h : singleSentence.applies s) (h45 : .longTerm 45 ∈ s.determined) :
    ImpossibleDutyAt singleSentence s := by
  refine ⟨h, fun years hc => ?_⟩
  have h1 := hc.1 _ h45
  have h2 := hc.2.2
  simp only [Determined.months] at h1
  omega

/-- Control: with 44 years and five years the court can impose 45. -/
theorem meetable_44 :
    ∃ years, (∀ d ∈ [Determined.longTerm 44, .prison 60], d.months < 12 * years) ∧ 21 ≤ years ∧ years ≤ 45 :=
  ⟨45, by simp [Determined.months]⟩

/-- Control: if the ceiling prevailed over 'mora biti veća' (the single sentence may equal the highest), 45 years would
do. The article does not say so. -/
theorem met_if_ceiling_prevails :
    ∃ years, (∀ d ∈ witness.determined, d.months ≤ 12 * years) ∧ 21 ≤ years ∧ years ≤ 45 :=
  ⟨45, by simp [witness, Determined.months]⟩

end BihLaw.Findings.Bih3622CrossCheck
