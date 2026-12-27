import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3405, cross-check (MH-2508)

A forged document handed to customs to import restricted goods: the fine of the responsible person.

Second formalization, made from the claim and the articles in `corpus/`, without the first module.

One misdemeanour or two: both items rest on the same articles of the customs policy law ('čl. 48. i 202. ZCPBiH', for
čl. 4 through its tač. a and b), and here the same document handed over by the same person for the same goods is the whole
act. It is read as one misdemeanour described twice, so state Zakon o prekršajima čl. 21 (several misdemeanours) has
nothing to join; `no_collision_if_two` proves the other reading.
-/

namespace BihLaw.Findings.Bih3405CrossCheck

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

/-- Who is to be fined (čl. 4 and 9, st. 1 to 4; čl. 2 tač. g). -/
inductive Pocinilac where
  | pravnoIliDrugoLice
  | odgovornoLiceUPravnomLicu
  | samostalnaDjelatnost
  | fizickoLice
  deriving DecidableEq

/-- How the act was done towards customs. -/
inductive Nacin where
  /-- a document that is only inaccurate ('netačan') was submitted -/
  | netacnaIsprava
  /-- a false or forged document ('lažan ili krivotvoren') was submitted -/
  | laznaIsprava
  /-- facts were falsely presented without any document -/
  | lazniPrikazBezIsprave
  /-- nothing false was presented -/
  | bezLazi
  deriving DecidableEq

structure Slucaj where
  pocinilac : Pocinilac
  nacin : Nacin
  /-- import or export of the goods is prohibited ('zabranjen') -/
  zabranjena : Bool
  /-- … is restricted by special rules ('ograničen') -/
  ogranicena : Bool
  /-- … requires a licence ('zahtijeva posjedovanje dozvole') -/
  trebaDozvolu : Bool
  /-- an object or substance dangerous to health, life or public safety (čl. 4 st. 1 tač. b) -/
  opasna : Bool
  /-- aim: to evade a prohibition or restriction named in čl. 4 st. 1 tač. a and b -/
  namjeraIzbjegavanja : Bool
  /-- the import or export was achieved or attempted ('ostvari ili pokuša ostvariti') -/
  ostvarenIliPokusan : Bool
  /-- the court finds the conditions for a fine below the minimum (e.g. FBiH Zakon o prekršajima čl. 19) -/
  ublazavanje : Bool

/-- Čl. 4 st. 1 tač. c, st. 2: 'podnese nadležnom carinskom organu ispravu, informaciju, uvjerenje ili bilo koji drugi
dokument koji je netačan, lažan ili krivotvoren u namjeri da izbjegne bilo kakvu zabranu ili ograničenje navedeno u
stavu (1) tač. a) i b)'; the responsible person in a legal person, 5.000 to 20.000 KM. Mitigation lifts the floor only. -/
def cl4 : Norm Slucaj (Qty .fening) :=
  { source := zcp "čl. 4 st. 1 tač. c, st. 2", enacted := 20220514
    scope := fun s => s.pocinilac = .odgovornoLiceUPravnomLicu ∧
      (s.nacin = .netacnaIsprava ∨ s.nacin = .laznaIsprava) ∧ s.namjeraIzbjegavanja = true ∧
      (s.zabranjena = true ∨ s.ogranicena = true ∨ s.trebaDozvolu = true ∨ s.opasna = true)
    deontic := .duty fun s c => (km 5000 ≤ c ∨ s.ublazavanje = true) ∧ c ≤ km 20000 }

/-- Čl. 9 st. 1, 2: 'lažnim prikazivanjem činjenica ostvari ili pokuša ostvariti uvoz ili izvoz robe čiji je uvoz ili
izvoz zabranjen ili je ograničen posebnim propisima'; the responsible person in a legal person, 800 to 4.000 KM. -/
def cl9 : Norm Slucaj (Qty .fening) :=
  { source := zcp "čl. 9 st. 1, 2", enacted := 20220514
    scope := fun s => s.pocinilac = .odgovornoLiceUPravnomLicu ∧
      (s.nacin = .laznaIsprava ∨ s.nacin = .lazniPrikazBezIsprave) ∧ s.ostvarenIliPokusan = true ∧
      (s.zabranjena = true ∨ s.ogranicena = true)
    deontic := .duty fun s c => (km 800 ≤ c ∨ s.ublazavanje = true) ∧ c ≤ km 4000 }

/-- The responsible person of a company hands customs a forged certificate to get restricted goods in; no mitigation. -/
def witness : Slucaj := ⟨.odgovornoLiceUPravnomLicu, .laznaIsprava, false, true, false, false, true, true, false⟩

/-- Only čl. 4: a forged paper for dangerous goods that are neither prohibited nor restricted. -/
def samoCl4 : Slucaj := ⟨.odgovornoLiceUPravnomLicu, .laznaIsprava, false, false, false, true, true, true, false⟩

/-- Only čl. 9: a false statement without any document. -/
def samoCl9 : Slucaj := ⟨.odgovornoLiceUPravnomLicu, .lazniPrikazBezIsprave, false, true, false, false, true, true, false⟩

theorem collide : Collide cl4 cl9 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · simp [cl4, witness]
  · simp [cl9, witness]
  · intro c h
    simp [cl4, cl9, witness, km] at h
    omega

/-- **The conflict.** In the witness both articles fine the same person for handing over the same forged certificate:
at least 5.000 KM under čl. 4, at most 4.000 KM under čl. 9. Neither article is narrower (čl. 4 also covers inaccurate
papers, licensed and dangerous goods; čl. 9 also false statements without a paper), and no clause orders them. -/
theorem conflict : GenuineConflict cl4 cl9 :=
  genuine_of_one_act collide rfl (t₁ := samoCl4) (t₂ := samoCl9)
    (by simp [cl4, samoCl4]) (by simp [cl9, samoCl4]) (by simp [cl9, samoCl9]) (by simp [cl4, samoCl9])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The crossing does not depend on the dangerous goods or on oral statements alone: among forged documents for
restricted goods, čl. 4 also covers one that only prepares the import, čl. 9 one handed over without the aim of evasion. -/
theorem crossing_on_forged_documents :
    (∃ s, s.nacin = .laznaIsprava ∧ s.ogranicena = true ∧ cl4.scope s ∧ ¬ cl9.scope s) ∧
    (∃ s, s.nacin = .laznaIsprava ∧ s.ogranicena = true ∧ cl9.scope s ∧ ¬ cl4.scope s) :=
  ⟨⟨{ witness with ostvarenIliPokusan := false }, by simp [cl4, cl9, witness]⟩,
   ⟨{ witness with namjeraIzbjegavanja := false }, by simp [cl4, cl9, witness]⟩⟩

/-- Control: where a court may go below the minimum, a fine of 4.000 KM meets both. -/
theorem no_collision_if_mitigated {s : Slucaj} (h : s.ublazavanje = true) : ¬ Collide cl4 cl9 s := by
  intro hc
  exact hc.2.2 (km 4000) (by simp [h, km])

/-- Control: if the act were two misdemeanours, each range would bound its own fine (Zakon o prekršajima čl. 21). -/
theorem no_collision_if_two (s : Slucaj) :
    ∃ f₁ f₂ : Qty .fening, (km 5000 ≤ f₁ ∧ f₁ ≤ km 20000) ∧ (km 800 ≤ f₂ ∧ f₂ ≤ km 4000) :=
  let _ := s
  ⟨km 5000, km 800, by simp [km]⟩

/-! ## Čl. 103 st. 3 of the indirect tax procedure law

"U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za
najveću sankciju." If it bound the court, the lighter fine would give way. It is left out of the norms above:
'Odgovorna lica' are those who commit what is a misdemeanour 'u ovom zakonu' (čl. 106 st. 1), customs misdemeanours are
left to a special law (čl. 108 st. 3), and the later customs law has the courts apply 'materijalnopravne odredbe ovog
zakona' (28/22 čl. 43), which has no such rule. That is an inference, against the words 'uključujući i carinska
pitanja' of čl. 103 st. 1, so the other reading is proved here. -/

/-- Čl. 9 with čl. 103 st. 3 as an exception wherever the graver čl. 4 also covers the act. -/
def cl9Najveca : Norm Slucaj (Qty .fening) := { cl9 with exceptions := [⟨zpio, cl4.scope⟩] }

theorem no_conflict_if_gravest_rule_binds : ¬ GenuineConflict cl4 cl9Najveca := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, hc.1.1⟩ hc

/-! ## Added after the comparison with the first module

The first module proves that čl. 4 would prevail as the narrower rule if čl. 9 also covered goods that need a permit and
dangerous goods. It has one field for the aim of evasion and for the import achieved or attempted. The articles keep them
apart: čl. 4 st. 1 tač. c is complete when the paper is handed over with that aim, also when the import is long over (customs may
ask for documents after release, ZCPBiH čl. 92 st. 2), while čl. 9 needs an import or export achieved or attempted by the
false presentation. So the conditions cross on the wide reading of the goods too. -/

/-- Čl. 9 as if 'ograničen' covered goods that need a permit and dangerous goods too. -/
def cl9Siroko : Norm Slucaj (Qty .fening) :=
  { cl9 with scope := fun s => s.pocinilac = .odgovornoLiceUPravnomLicu ∧
      (s.nacin = .laznaIsprava ∨ s.nacin = .lazniPrikazBezIsprave) ∧ s.ostvarenIliPokusan = true ∧
      (s.zabranjena = true ∨ s.ogranicena = true ∨ s.trebaDozvolu = true ∨ s.opasna = true) }

/-- On the wide reading the conflict stands: `t₁` is a forged permit handed over at a check after release, when no import is
achieved or attempted by it any more. -/
theorem conflict_if_cl9_covers_all_goods : GenuineConflict cl4 cl9Siroko := by
  refine genuine_of_one_act (s := witness) ⟨collide.1, Norm.applies_of_no_exceptions rfl ?_, collide.2.2⟩ rfl
    (t₁ := { witness with ostvarenIliPokusan := false }) (t₂ := samoCl9) ?_ ?_ ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · simp [cl9Siroko, witness]
  · simp [cl4, witness]
  · simp [cl9Siroko, witness]
  · simp [cl9Siroko, samoCl9]
  · simp [cl4, samoCl9]

end BihLaw.Findings.Bih3405CrossCheck
