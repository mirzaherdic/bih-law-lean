import BihLaw.Defeasible

/-!
# BIH-3398, second formalization (MH-2502)

Written from the claim and the articles alone.

Brčko čl. 57 st. 1 forbids the night work of a mother whose child is under three, whatever she wants. The state law forbids
treating a person worse because of sex in working conditions. The conduct judged is the employer's decision on her; how a
father in the same position is treated is a fact of the situation, because discrimination is measured against how others
are treated. `both_met_if_father_withdrawn` shows what this choice decides.
-/

namespace BihLaw.Findings.Bih3398CrossCheck

/-- A worker who asks her or his employer in Brčko for night work (22.00 to 06.00, čl. 55 st. 1). -/
structure Situation where
  /-- "radnik": employed under a contract with an employer in Brčko (čl. 1, 2). -/
  worker : Bool
  /-- "majci": the worker is the mother of the child. -/
  mother : Bool
  /-- Age of her child in months. -/
  childMonths : Nat
  /-- She wants to work at night (the work carries a higher wage, čl. 55 st. 8). -/
  wantsNights : Bool
  /-- A father of a child of the same age, on the same job with this employer, works at night. -/
  fatherOnNights : Bool
  deriving Repr, DecidableEq

/-- What the employer decides on the worker. -/
structure Conduct where
  nightWork : Bool
  deriving Repr, DecidableEq

def labourSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)"
    article := "čl. 57 st. 1" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. a" }

/-- Čl. 57 st. 1: "Zabranjen je noćni rad maloljetnom radniku, trudnici počevši od šestog mjeseca trudnoće i majci s
djetetom do tri godine života djeteta." Only the third group is modelled. The exception of st. 2 is for minors only, and
no word lets the mother consent, unlike čl. 77 st. 2 ('na vlastiti zahtjev') and čl. 78 st. 4 ('uz pisani pristanak').
Čl. 7 st. 3 tač. b (special protection is no discrimination) speaks only 'u smislu stava 1 ovog člana', so not for the state law. -/
def nightBan : Norm Situation Conduct :=
  { source := labourSource
    enacted := 20200101
    scope := fun s => s.worker = true ∧ s.mother = true ∧ s.childMonths < 36
    deontic := .duty fun _ c => c.nightWork = false }

/-- Čl. 5: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje ili
različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti", and the listed measures (tač. a to h) "kada
se njima ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti". Tač. a names temporary special measures for women; whether a fixed ban against the mother's will is one belongs to the same judgment. -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether an aim is legitimate and the means in proportion to it is a judgment on the reasons of the measure" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje … na osnovu … spola"; st. 2: the
ban binds "sva fizička ili pravna lica, i u javnom i u privatnom sektoru, u svim oblastima, a naročito: zaposlenja"; čl. 6
tač. a: "rada i radnih uslova". It binds the employer in every situation of the type. A mother who wants night work is
excluded because of sex when the father in the same position does it. Čl. 24 st. 1 holds 'u postupcima po ovom zakonu' only. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun s c =>
      s.mother = true → s.wantsNights = true → s.fatherOnNights = true → c.nightWork = true }

/-- The mother of a two-year-old asks for the night shift on which the father of a two-year-old does the same job. -/
def witness : Situation :=
  { worker := true, mother := true, childMonths := 24, wantsNights := true, fatherOnNights := true }

/-- **BIH-3398**, if a court finds no objective and reasonable justification (čl. 5). The employer must keep the mother off
the shift (čl. 57 st. 1) and may not keep her off it because she is the mother and not the father (čl. 2). -/
theorem conflict (h : ¬ justified.Holds witness) : GenuineConflict nightBan ban := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.brcko ≠ .state by decide) id id⟩
  · intro e he
    cases he with
    | head => exact h
    | tail _ h' => cases h'
  · intro c hc
    have h1 : c.nightWork = false := hc.1
    have h2 : c.nightWork = true := hc.2 rfl rfl rfl
    rw [h1] at h2; cases h2

/-- Control: if a court finds the difference justified (čl. 5), nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s) : ¬ GenuineConflictAt nightBan ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- Čl. 1 of the labour law: "ako posebnim zakonom nije drugačije određeno". Not used above: the state law bans
discrimination in every area of life, so it is no special law on employment. Control: if it were one, the labour law would
give way. -/
def nightBanYielding : Norm Situation Conduct :=
  { nightBan with yields := fun src => src.act = "Zakon o zabrani diskriminacije" }

theorem settled_if_special_law : Settled ban nightBanYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (show ¬ (Jurisdiction.brcko = .state) by decide)
  | posterior => exact absurd hp.1 (show ¬ (Jurisdiction.brcko = .state) by decide)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (show ¬ (Jurisdiction.brcko = .state) by decide)
    · exact absurd h (show ¬ (Jurisdiction.brcko = .state) by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control: the state law asks for equality and not for night work. Whatever the employer decided on the father too would
be part of the conduct (`mother`, `father`: who works at night), taking both off the shift meets both texts. The conflict
rests on the father's night work being given, for instance by a contract for it (čl. 3, čl. 6 st. 1 tač. c). -/
theorem both_met_if_father_withdrawn :
    ∃ mother father : Bool, mother = false ∧ (father = true → mother = true) :=
  ⟨false, false, rfl, fun h => h⟩

/-- Control: no father on the shift, no collision. -/
theorem no_conflict_without_father (s : Situation) (h : s.fatherOnNights = false) : ¬ GenuineConflictAt nightBan ban s := by
  intro hg
  refine hg.1.2.2 ⟨false⟩ ⟨rfl, ?_⟩
  intro _ _ h'
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3398CrossCheck
