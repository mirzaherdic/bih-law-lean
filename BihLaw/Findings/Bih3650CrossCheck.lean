import BihLaw.Defeasible

/-!
# BIH-3650, cross-check (MH-2726)

One company manager who grossly exceeds the powers over the company's property, with the aim of an unlawful gain
for the company, and gains it more than 50.000 KM: prison up to five years (čl. 241 st. 1 tač. e), or from three years
up (čl. 377 st. 3). Controls: the attempt, the words 'službenog položaja', and two offences instead of one.
-/

namespace BihLaw.Findings.Bih3650CrossCheck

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

/-- An abuse of powers. `companyPerson`: čl. 2 st. 5, first sentence, a person in a company or other legal person
entrusted with a circle of affairs in managing its property. `official`: čl. 2 st. 3. -/
structure Case where
  companyPerson : Bool
  official : Bool
  /-- 's ciljem pribavljanja protivpravne imovinske koristi za to pravno lice' -/
  aimGainForCompany : Bool
  /-- one of the ways of čl. 241 st. 1 tač. a) to d) -/
  listedWay : Bool
  /-- tač. e): 'na drugi način grubo povrijedi ovlasti raspolaganja, korištenja ili upravljanja imovinom' -/
  grossBreach : Bool
  /-- čl. 377: 'iskorištavanjem svog službenog položaja ili ovlasti, prekoračivši granice svoje službene ovlasti ili
  ne obavivši svoje službene dužnosti' -/
  abusesPosition : Bool
  /-- the gain obtained for oneself or another, in KM -/
  gain : Nat
  /-- 'drugome nanese kakvu štetu ili teže povrijedi prava drugoga' -/
  harmsOther : Bool

/-- The offence of čl. 377 st. 1. -/
def Basic377 (s : Case) : Prop :=
  (s.official = true ∨ s.companyPerson = true) ∧ s.abusesPosition = true ∧ (0 < s.gain ∨ s.harmsOther = true)

/-- 'Odgovorno lice u pravnom licu' of čl. 241. Čl. 2 st. 5, second sentence: an official counts as a responsible
person only for acts 'nisu propisane kao krivično djelo odredbama glave o krivičnim djelima protiv službene i druge
odgovorne dužnosti', so not for what čl. 377 punishes. -/
def Responsible241 (s : Case) : Prop :=
  s.companyPerson = true ∨ (s.official = true ∧ ¬ Basic377 s)

/-- Čl. 241 st. 1: the aim and one of the ways; no result is asked for. -/
def Scope241 (s : Case) : Prop :=
  Responsible241 s ∧ s.aimGainForCompany = true ∧ (s.listedWay = true ∨ s.grossBreach = true)

/-- Čl. 241 st. 1: six months to five years. St. 2 takes a gain over 200.000 KM. -/
def art241 : Norm Case Sentence :=
  { source := kz "čl. 241 st. 1"
    scope := Scope241
    exceptions := [⟨kz "čl. 241 st. 2", fun s => 200000 < s.gain⟩]
    deontic := .duty fun _ => prisonFrom 6 60 }

/-- Čl. 377 st. 3: 'Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi
50.000 KM … najmanje tri godine'. -/
def art377 : Norm Case Sentence :=
  { source := kz "čl. 377 st. 3"
    scope := fun s => Basic377 s ∧ 50000 < s.gain
    deontic := .permission fun _ => prisonFrom 36 240 }

/-- A manager of a company, no official, sells its property outside the powers given and gains it 60.000 KM. -/
def witness : Case :=
  { companyPerson := true, official := false, aimGainForCompany := true, listedWay := false, grossBreach := true
    abusesPosition := true, gain := 60000, harmsOther := false }

/-- The same breach without any gain: only čl. 241. -/
def noGain : Case := { witness with gain := 0 }

/-- An official outside any company who takes 60.000 KM: only čl. 377. -/
def officialOnly : Case :=
  { witness with companyPerson := false, official := true, aimGainForCompany := false, grossBreach := false }

/-- In the witness čl. 377 st. 3 allows ten years and čl. 241 st. 1 at most five. The conditions cross (`noGain`,
`officialOnly`), so *lex specialis* on the articles' own words decides nothing. -/
theorem conflict : GenuineConflict art377 art241 := by
  refine ⟨witness, ⟨⟨by simp [art377, Basic377, witness], by simp [art377]⟩,
    ⟨by simp [art241, Scope241, Responsible241, witness], by simp [art241, witness]⟩,
    .prison 120, by simp [prisonFrom], by simp [prisonFrom]⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := officialOnly) (by simp [art377, Basic377, officialOnly, witness])
      (by simp [art241, Scope241, officialOnly, witness]))
    (not_moreSpecific_of (t := noGain)
      (by simp [art241, Scope241, Responsible241, noGain, witness]) (by simp [art377, noGain]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the readings not taken -/

/-- Čl. 377 as a whole article with its attempt (čl. 28 st. 1: punishable where three years of prison can be
imposed), and every way of čl. 241 read as an abuse of position. -/
def art377Whole : Norm Case Sentence :=
  { art377 with
    source := kz "čl. 377, čl. 28 st. 1"
    scope := fun s => (s.official = true ∨ s.companyPerson = true) ∧
      (s.abusesPosition = true ∨ s.listedWay = true ∨ s.grossBreach = true) ∧
      (0 < s.gain ∨ s.harmsOther = true ∨ s.aimGainForCompany = true) }

/-- If the attempt counts, čl. 241 has nothing of its own: whoever acts with its aim already attempts čl. 377. It
is then strictly narrower and prevails. The conditions cross on the side of čl. 241 by the result alone. -/
theorem settled_if_attempt_counts : Settled art241 art377Whole := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, officialOnly, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨hp, ha, hw⟩
    exact ⟨hp.elim Or.inr (fun h => Or.inl h.1), Or.inr hw, Or.inr (Or.inr ha)⟩
  · simp [art377Whole, officialOnly, witness]
  · simp [art241, Scope241, officialOnly, witness]

/-- Čl. 377 if 'službenog položaja', 'službene ovlasti' leave out whoever holds no office. -/
def art377OfficialsOnly : Norm Case Sentence :=
  { art377 with scope := fun s => s.official = true ∧ Basic377 s ∧ 50000 < s.gain }

/-- On that reading nothing collides for a person of a company who is no official. -/
theorem no_collision_if_officials_only (s : Case) (h : s.official = false) :
    ¬ Collide art377OfficialsOnly art241 s := by
  intro ⟨ha, _⟩
  have := ha.1.1
  simp [h] at this

/-- Čl. 54 st. 1: if the act were two offences, a sentence is fixed for each (`true`: that of čl. 377). -/
def counted (n : Norm Case Sentence) (w : Case → Prop) (which : Bool) : Norm (Case × Bool) Sentence :=
  { source := n.source, scope := fun s => w s.1 ∧ s.2 = which
    deontic := match n.deontic with
      | .duty f => .duty fun s => f s.1
      | .permission f => .permission fun s => f s.1 }

theorem no_collision_if_two (s : Case × Bool) :
    ¬ Collide (counted art377 art377.applies true) (counted art241 art241.applies false) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.2 = true := ha.1.2
  have h2 : s.2 = false := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3650CrossCheck
