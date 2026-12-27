import BihLaw.Patterns.Numeric

/-!
# BIH-3406, blind cross-check (MH-2509)

Written from the claim and the corpus text, before the first formalization was opened. Zakon o carinskim prekršajima BiH (28/22):

* Čl. 4 st. 1: 'Novčanom kaznom u iznosu od 10.000,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: … c) podnese nadležnom
  carinskom organu ispravu, informaciju, uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren u namjeri da izbjegne bilo kakvu zabranu ili
  ograničenje navedeno u stavu (1) tač. a) i b) ovog člana.' Tač. a names goods 'čiji je uvoz ili izvoz zabranjen, ograničen ili zahtijeva posjedovanje dozvole',
  tač. b things dangerous to health, life or public safety.
* Čl. 19 st. 1: 'Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako podnese nadležnom carinskom organu
  ispravu, informaciju, uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren, a koji nije imao za posljedicu izbjegavanje plaćanja dažbina
  odnosno njihovo plaćanje u manjem iznosu'.

The first asks for an aim and is silent on duties; the second asks that no duties were lost and is silent on the aim. The conditions cross. Neither article mentions the other.

One misdemeanour or two: the same person hands the same paper to the same authority, in nearly the same words; čl. 4 only adds an aim. It is read as one
misdemeanour described twice, with one fine. An inference: `no_collision_if_two` is the other reading (state Zakon o prekršajima čl. 21 st. 1).

Čl. 103 st. 3 of the Zakon o postupku indirektnog oporezivanja (89/05): 'U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija,
primjenjuje se propis za najveću sankciju.' If it governs customs misdemeanours, the lighter rule gives way and nothing collides (`no_conflict_if_gravest_rule`).
It is read as not governing them: its 'odgovorna lica' are those who commit what is laid down as a misdemeanour 'u ovom zakonu' (čl. 106 st. 1), čl. 108 st. 3 leaves
customs misdemeanours to a special law, and that law has the courts apply 'materijalnopravne odredbe ovog zakona' (28/22 čl. 43). An inference, and not a safe one:
čl. 103 st. 1 speaks of sanctions 'uključujući i carinska pitanja'.
-/

namespace BihLaw.Findings.Bih3406CrossCheck

open BihLaw BihLaw.Patterns

/-- The offenders the law tells apart (čl. 2 tač. g). -/
inductive Offender where
  | legalPerson
  /-- 'drugo lice': an association without legal personality -/
  | otherPerson
  | responsiblePerson
  | soleTrader
  | naturalPerson
  deriving DecidableEq, Repr

inductive Paper where
  | correct
  /-- 'netačan' -/
  | inaccurate
  /-- 'lažan' -/
  | false_
  /-- 'krivotvoren' -/
  | forged
  deriving DecidableEq, Repr

/-- Someone hands a paper to a customs authority and is fined for it. -/
structure Case where
  offender : Offender
  /-- 'podnese nadležnom carinskom organu' a document of any kind -/
  submitted : Bool
  paper : Paper
  /-- 'u namjeri da izbjegne bilo kakvu zabranu ili ograničenje' of čl. 4 st. 1 tač. a or b -/
  aimsToEvadeLimit : Bool
  /-- the paper led to duties not being paid, or being paid in a smaller amount -/
  dutiesLost : Bool
  /-- circumstances in which the court may go below the range (FBiH Zakon o prekršajima čl. 19, applied under the state law čl. 8 st. 2) -/
  mitigating : Bool
  deriving DecidableEq, Repr

def customs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 28/22", article }

/-- The least fine: that of the range, or with mitigating circumstances the 500 KM of the state Zakon o prekršajima čl. 19 st. 2 for a legal person. -/
def lowest (s : Case) (n : Nat) : Qty .fening := if s.mitigating then km 500 else km n

/-- Čl. 4 st. 1 tač. c: 'pravno lice ili drugo lice', 'podnese', 'netačan, lažan ili krivotvoren', 'u namjeri da izbjegne …'. 10.000 to 200.000 KM. -/
def evasionFine : Norm Case (Qty .fening) where
  source := customs "čl. 4 st. 1 tač. c"
  enacted := 20220514
  scope s := (s.offender = .legalPerson ∨ s.offender = .otherPerson) ∧ s.submitted = true ∧ s.paper ≠ .correct ∧
    s.aimsToEvadeLimit = true
  deontic := within (fun s => lowest s 10000) (fun _ => km 200000)

/-- Čl. 19 st. 1: the same persons, act and papers, 'a koji nije imao za posljedicu izbjegavanje plaćanja dažbina odnosno njihovo plaćanje u manjem iznosu'.
500 to 2.000 KM. -/
def paperFine : Norm Case (Qty .fening) where
  source := customs "čl. 19 st. 1"
  enacted := 20220514
  scope s := (s.offender = .legalPerson ∨ s.offender = .otherPerson) ∧ s.submitted = true ∧ s.paper ≠ .correct ∧
    s.dutiesLost = false
  deontic := within (fun s => lowest s 500) (fun _ => km 2000)

/-- A company hands customs a forged import licence; the duties are paid in full. -/
def witness : Case := ⟨.legalPerson, true, .forged, true, false, false⟩

theorem collide_each {s : Case} (ha : evasionFine.applies s) (hb : paperFine.applies s) (hm : s.mitigating = false) :
    Collide evasionFine paperFine s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨⟨h₁, _⟩, ⟨_, h₂⟩⟩
  have h₁' : (lowest s 10000).val ≤ c.val := h₁
  have h₂' : c.val ≤ (km 2000).val := h₂
  simp [lowest, hm, km] at h₁' h₂'
  omega

theorem evasion_applies : evasionFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, by decide, rfl⟩

theorem paper_applies : paperFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, by decide, rfl⟩

/-- The witness meets both articles: a forged paper, handed to customs by a legal person, to get past an import restriction, without any loss of duties. Čl. 4 asks
for at least 10.000 KM, čl. 19 allows at most 2.000 KM. A paper that also lowered the duties falls under čl. 4 alone, one handed in without that aim under čl. 19
alone, so neither rule is the special one. -/
theorem conflict : GenuineConflict evasionFine paperFine :=
  genuine_of_one_act (collide_each evasion_applies paper_applies rfl) rfl
    (t₁ := { witness with dutiesLost := true }) (t₂ := { witness with aimsToEvadeLimit := false })
    ⟨Or.inl rfl, rfl, by decide, rfl⟩ (fun h => absurd h.2.2.2 (by decide))
    ⟨Or.inl rfl, rfl, by decide, rfl⟩ (fun h => absurd h.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the other readings -/

/-- Were these two misdemeanours, each would have its own fine and both ranges could be kept. -/
theorem no_collision_if_two : ∃ f g : Qty .fening,
    (km 10000 ≤ f ∧ f ≤ km 200000) ∧ (km 500 ≤ g ∧ g ≤ km 2000) :=
  ⟨km 10000, km 500, by decide⟩

/-- Čl. 103 st. 3 of the procedure law, if it governs customs misdemeanours: the lighter rule is not applied to an act the graver one covers. -/
def gravestRule : Exception Case where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja"
              gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }
  holds := evasionFine.scope

theorem no_conflict_if_gravest_rule : ¬ GenuineConflict evasionFine { paperFine with exceptions := [gravestRule] } := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨gravestRule, by simp, h.1.1.1⟩) h

/-- With mitigating circumstances a fine of 2.000 KM fits both. -/
theorem no_collision_if_mitigating {s : Case} (h : s.mitigating = true) : ¬ Collide evasionFine paperFine s := by
  intro ⟨_, _, hc⟩
  refine hc (km 2000) ⟨⟨?_, (by decide : km 2000 ≤ km 200000)⟩, ⟨?_, (by decide : km 2000 ≤ km 2000)⟩⟩
  · show (lowest s 10000).val ≤ (km 2000).val
    simp [lowest, h, km]
  · show (lowest s 500).val ≤ (km 2000).val
    simp [lowest, h, km]

end BihLaw.Findings.Bih3406CrossCheck
