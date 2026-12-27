import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3407, cross-check (MH-2508)

A traveller who hides goods for personal use at a border crossing.

Second formalization, made from the claim and the articles in `corpus/`, without the first module.

One misdemeanour or two: čl. 7 cites čl. 48 (and 202, 3) of the customs policy law, čl. 24 cites čl. 48.
The same carrying of the same goods over the same line is the whole act, so it is read as one misdemeanour described
twice; state Zakon o prekršajima čl. 21 then has nothing to join. `no_collision_if_two` proves the other reading.
-/

namespace BihLaw.Findings.Bih3407CrossCheck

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

/-- What the court orders for the act: the fine, and whether the goods are taken. -/
structure Sankcija where
  kazna : Qty .fening
  oduzimanje : Bool

structure Slucaj where
  /-- a natural person who does not act in an independent business (čl. 7 st. 4 against st. 3) -/
  fizickoLice : Bool
  /-- brought in or taken out, or attempted, over a border crossing ('preko graničnog prijelaza') -/
  prekoPrijelaza : Bool
  /-- the goods enter the customs territory (otherwise they leave it) -/
  unos : Bool
  /-- the goods are hidden ('skrivenu robu') -/
  skrivena : Bool
  /-- the goods were declared to customs -/
  prijavljena : Bool
  /-- import of the goods is prohibited -/
  uvozZabranjen : Bool
  /-- meant for personal use or the needs of the household -/
  licnaUpotreba : Bool

/-- Čl. 7 st. 1, 4 with čl. 34 st. 1: 'preko graničnog prijelaza unese ili iznese, odnosno pokuša unijeti ili iznijeti
skrivenu robu'; a natural person, 200 to 5.000 KM, and the goods 'bit će oduzeta'. The court may choose any fine in the
range, always with the taking of the goods. -/
def cl7 : Norm Slucaj Sankcija :=
  { source := zcp "čl. 7 st. 1, 4; čl. 34 st. 1", enacted := 20220514
    scope := fun s => s.fizickoLice = true ∧ s.prekoPrijelaza = true ∧ s.skrivena = true
    deontic := .permission fun _ c => km 200 ≤ c.kazna ∧ c.kazna ≤ km 5000 ∧ c.oduzimanje = true }

/-- Čl. 24: 'fizičko lice ako carinskom organu ne prijavi robu čiji uvoz nije zabranjen koju prenosi preko carinske linije,
a koja je namijenjena za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva (član 48. ZCPBiH)';
200 to 3.000 KM. It cites only čl. 48 (goods entering), so it is read for entry alone, the narrower reading. Čl. 34 does not name čl. 24, so
nothing is said here on taking the goods: only the fine is limited, and the conflict does not rest on that silence. -/
def cl24 : Norm Slucaj Sankcija :=
  { source := zcp "čl. 24", enacted := 20220514
    scope := fun s => s.fizickoLice = true ∧ s.unos = true ∧ s.prijavljena = false ∧ s.uvozZabranjen = false ∧
      s.licnaUpotreba = true
    deontic := .duty fun _ c => km 200 ≤ c.kazna ∧ c.kazna ≤ km 3000 }

/-- A traveller brings in, hidden in the car and undeclared, goods of free import for personal use at a crossing. -/
def witness : Slucaj := ⟨true, true, true, true, false, false, true⟩

theorem collide : Collide cl7 cl24 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ⟨km 4000, true⟩, ?_, ?_⟩
  · simp [cl7, witness]
  · simp [cl24, witness]
  · simp [km]
  · simp [km]

/-- **The conflict.** For the witness čl. 7 lets the court fine 4.000 KM, čl. 24 allows at most 3.000 KM. Neither is
narrower: čl. 7 also covers hidden goods for sale, čl. 24 also goods carried openly and not declared. -/
theorem conflict : GenuineConflict cl7 cl24 :=
  genuine_of_one_act collide rfl (t₁ := { witness with licnaUpotreba := false }) (t₂ := { witness with skrivena := false })
    (by simp [cl7, witness]) (by simp [cl24, witness]) (by simp [cl24, witness]) (by simp [cl7, witness])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 24 read with the inference that what čl. 34 does not list is not taken (Zakon o prekršajima čl. 20 st. 1:
protective measures are laid down only by a law). -/
def cl24BezOduzimanja : Norm Slucaj Sankcija :=
  { cl24 with deontic := .duty fun _ c => km 200 ≤ c.kazna ∧ c.kazna ≤ km 3000 ∧ c.oduzimanje = false }

/-- On that reading no order at all that čl. 7 allows is lawful under čl. 24, whatever the fine. -/
theorem every_order_clashes_if_no_taking (c : Sankcija) :
    (km 200 ≤ c.kazna ∧ c.kazna ≤ km 5000 ∧ c.oduzimanje = true) →
    ¬ (km 200 ≤ c.kazna ∧ c.kazna ≤ km 3000 ∧ c.oduzimanje = false) := by
  intro h h'
  rw [h.2.2] at h'
  exact absurd h'.2.2 (by decide)

/-- Control: if the act were two misdemeanours, each range would bound its own fine (Zakon o prekršajima čl. 21). -/
theorem no_collision_if_two (f₁ : Qty .fening) (_ : km 200 ≤ f₁ ∧ f₁ ≤ km 5000) :
    ∃ f₂ : Qty .fening, km 200 ≤ f₂ ∧ f₂ ≤ km 3000 := ⟨km 200, by simp [km]⟩

/-- Control: read as a rule for goods not hidden, čl. 24 never meets čl. 7. Its words have no such limit. -/
def cl24Otvoreno : Norm Slucaj Sankcija := { cl24 with scope := fun s => cl24.scope s ∧ s.skrivena = false }

theorem no_conflict_if_only_open_goods : ¬ GenuineConflict cl7 cl24Otvoreno := by
  intro ⟨s, hc, _⟩
  have h₁ : s.skrivena = true := hc.1.1.2.2
  have h₂ : s.skrivena = false := hc.2.1.1.2
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

/-! ## Čl. 103 st. 3 of the indirect tax procedure law

"U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju." If it bound the court, the lighter fine would give way. It is left out of the norms above:
'Odgovorna lica' are those who commit what is a misdemeanour 'u ovom zakonu' (čl. 106 st. 1), customs misdemeanours are
left to a special law (čl. 108 st. 3), and the later customs law has the courts apply 'materijalnopravne odredbe ovog
zakona' (28/22 čl. 43), which has no such rule. That is an inference, against the words 'uključujući i carinska
pitanja' of čl. 103 st. 1, so the other reading is proved here. -/

/-- Čl. 24 with čl. 103 st. 3 as an exception wherever the graver čl. 7 also covers the act. -/
def cl24Najveca : Norm Slucaj Sankcija := { cl24 with exceptions := [⟨zpio, cl7.scope⟩] }

theorem no_conflict_if_gravest_rule_binds : ¬ GenuineConflict cl7 cl24Najveca := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, hc.1.1⟩ hc

end BihLaw.Findings.Bih3407CrossCheck
