import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3408, cross-check (MH-2508)

A licensed weapon, ammunition or drug for personal use, not declared at the border by a natural person.

Second formalization, made from the claim and the articles in `corpus/`, without the first module.

One misdemeanour or two: čl. 5 cites čl. 48 and 202 of the customs policy law, čl. 24 cites čl. 48.
The same carrying of the same goods over the same line is the whole act, so it is read as one misdemeanour described
twice; state Zakon o prekršajima čl. 21 then has nothing to join. `no_collision_if_two` proves the other reading.
-/

namespace BihLaw.Findings.Bih3408CrossCheck

open BihLaw BihLaw.Patterns

/-- State Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22. -/
def zcp (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o carinskim prekršajima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 28/22", article := article }

/-- State Zakon o postupku indirektnog oporezivanja, Službeni glasnik BiH 89/05, 100/13. -/
def zpio : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }

inductive Roba where
  /-- a narcotic drug or raw material (čl. 5 st. 1 tač. a) -/
  | opojnaDroga
  /-- a weapon, ammunition or explosive (tač. b) -/
  | oruzjeMunicijaEksploziv
  | drugaRoba
  deriving DecidableEq

structure Slucaj where
  /-- a natural person who does not act in an independent business (čl. 5 st. 4 against st. 3) -/
  fizickoLice : Bool
  roba : Roba
  /-- the goods enter the customs territory (otherwise they leave it) -/
  unos : Bool
  prijavljena : Bool
  /-- the drug has a proper import or export licence (tač. a) -/
  dozvolaUvozIzvoz : Bool
  /-- a permit of the competent authority to possess and carry the weapon was obtained (tač. b) -/
  dozvolaPosjedovanje : Bool
  /-- import of the goods is prohibited -/
  uvozZabranjen : Bool
  /-- meant for personal use or the needs of the household -/
  licnaUpotreba : Bool

/-- Čl. 5 st. 1, 4: 'ne prijavi carinskom organu opojnu drogu ili sirovinu … za koju posjeduje urednu dozvolu za uvoz ili
izvoz' (tač. a) or 'oružje, municiju ili eksploziv koje unosi ili iznosi preko carinske linije, za koje je pribavio
dozvolu nadležnog organa za posjedovanje i prenošenje' (tač. b); a natural person, 3.000 to 10.000 KM. The court may
choose any fine in the range. -/
def cl5 : Norm Slucaj (Qty .fening) :=
  { source := zcp "čl. 5 st. 1, 4", enacted := 20220514
    scope := fun s => s.fizickoLice = true ∧ s.prijavljena = false ∧
      ((s.roba = .opojnaDroga ∧ s.dozvolaUvozIzvoz = true) ∨
        (s.roba = .oruzjeMunicijaEksploziv ∧ s.dozvolaPosjedovanje = true))
    deontic := .permission fun _ c => km 3000 ≤ c ∧ c ≤ km 10000 }

/-- Čl. 24: 'fizičko lice ako carinskom organu ne prijavi robu čiji uvoz nije zabranjen koju prenosi preko carinske linije,
a koja je namijenjena za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva (član 48. ZCPBiH)';
200 to 3.000 KM. It cites only čl. 48 (goods entering), so it is read for entry alone, the narrower reading. A
weapon that needs a permit is not one whose import is prohibited: čl. 4 st. 1 tač. a keeps 'zabranjen', 'ograničen' and
'zahtijeva posjedovanje dozvole' apart. -/
def cl24 : Norm Slucaj (Qty .fening) :=
  { source := zcp "čl. 24", enacted := 20220514
    scope := fun s => s.fizickoLice = true ∧ s.unos = true ∧ s.prijavljena = false ∧ s.uvozZabranjen = false ∧
      s.licnaUpotreba = true
    deontic := .duty fun _ c => km 200 ≤ c ∧ c ≤ km 3000 }

/-- A hunter brings in, undeclared, a rifle for personal use, with a permit to possess and carry it. -/
def witness : Slucaj := ⟨true, .oruzjeMunicijaEksploziv, true, false, false, true, false, true⟩

/-- The same with a drug under a proper import licence. -/
def witnessDroga : Slucaj := ⟨true, .opojnaDroga, true, false, true, false, false, true⟩

theorem collide : Collide cl5 cl24 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, km 5000, ?_, ?_⟩
  · simp [cl5, witness]
  · simp [cl24, witness]
  · simp [km]
  · simp [km]

/-- The collision is the same for a drug (tač. a). -/
theorem collide_droga : Collide cl5 cl24 witnessDroga := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, km 5000, ?_, ?_⟩
  · simp [cl5, witnessDroga]
  · simp [cl24, witnessDroga]
  · simp [km]
  · simp [km]

/-- **The conflict.** For the witness čl. 5 lets the court fine 5.000 KM, čl. 24 allows at most 3.000 KM. Neither is
narrower: čl. 5 also covers a weapon not for personal use or taken out, čl. 24 also every other kind of goods. -/
theorem conflict : GenuineConflict cl5 cl24 :=
  genuine_of_one_act collide rfl (t₁ := { witness with licnaUpotreba := false }) (t₂ := { witness with roba := .drugaRoba })
    (by simp [cl5, witness]) (by simp [cl24, witness]) (by simp [cl24, witness]) (by simp [cl5, witness])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two ranges meet in one figure: 3.000 KM satisfies both. The conflict is about what čl. 5 allows above it. -/
theorem ranges_meet_only_at_3000 (c : Qty .fening) :
    ((km 3000 ≤ c ∧ c ≤ km 10000) ∧ (km 200 ≤ c ∧ c ≤ km 3000)) ↔ c = km 3000 := by
  rw [Qty.ext_iff']
  simp [km]
  omega

/-- Control: if a weapon or drug that needs a permit counted as goods whose import is prohibited, čl. 24 would not
cover it and nothing would collide. -/
theorem no_collision_if_import_prohibited {s : Slucaj} (h : s.uvozZabranjen = true) : ¬ Collide cl5 cl24 s := by
  intro hc
  have h' : s.uvozZabranjen = false := hc.2.1.1.2.2.2.1
  rw [h] at h'
  exact absurd h' (by decide)

/-- Control: if the act were two misdemeanours, each range would bound its own fine (Zakon o prekršajima čl. 21). -/
theorem no_collision_if_two (f₁ : Qty .fening) (_ : km 3000 ≤ f₁ ∧ f₁ ≤ km 10000) :
    ∃ f₂ : Qty .fening, km 200 ≤ f₂ ∧ f₂ ≤ km 3000 := ⟨km 200, by simp [km]⟩

/-! ## Čl. 103 st. 3 of the indirect tax procedure law

"U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju." If it bound the court, the lighter fine would give way. It is left out of the norms above:
'Odgovorna lica' are those who commit what is a misdemeanour 'u ovom zakonu' (čl. 106 st. 1), customs misdemeanours are
left to a special law (čl. 108 st. 3), and the later customs law has the courts apply 'materijalnopravne odredbe ovog
zakona' (28/22 čl. 43), which has no such rule. That is an inference, against the words 'uključujući i carinska
pitanja' of čl. 103 st. 1, so the other reading is proved here. -/

/-- Čl. 24 with čl. 103 st. 3 as an exception wherever the graver čl. 5 also covers the act. -/
def cl24Najveca : Norm Slucaj (Qty .fening) := { cl24 with exceptions := [⟨zpio, cl5.scope⟩] }

theorem no_conflict_if_gravest_rule_binds : ¬ GenuineConflict cl5 cl24Najveca := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, hc.1.1⟩ hc

end BihLaw.Findings.Bih3408CrossCheck
