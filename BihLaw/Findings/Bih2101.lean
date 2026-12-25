import BihLaw.Definitions

/-!
# BIH-2101: "vanbračna zajednica" (FBiH Porodični zakon čl. 3)

`definition_defect`, failure `indeterminate`. Text: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05 with 31/14
and the judgment U-22/16 (32/19) applied in the corpus; the correction 41/05 was not read.

čl. 3: "Vanbračna zajednica, u smislu ovog Zakona, jeste zajednica života žene i muškarca koji nisu u braku ili vanbračnoj zajednici sa drugom osobom,
koja traje najmanje tri godine ili kraće ako je u njoj rođeno zajedničko dijete."

It is the law's only definition of the term. The other provisions that use it refer to čl. 3 (čl. 230, 263) or presume it (čl. 1, 2, 229, 233).

**The witness.** A man lives in a community of life with two unmarried women, each for more than three years. 'The first union is a vanbračna zajednica
and the second is not' satisfies čl. 3, and so does the opposite. There is no least meaning: 'neither is' fails, since each then meets every condition.

**The readings** (`Citanje`). The theorem `defect` rests on `definisano`: the inner 'vanbračnoj zajednici' has the sense čl. 3 gives the term 'u smislu
ovog Zakona'. Two other readings:

* `faktickaZajednica`: any community of life with another person bars the union, whether or not it meets čl. 3. The definition then fixes its meaning
  (`fakticka_determined`): neither union qualifies.
* `ranijaIskljucuje`: a union that met the conditions earlier bars the later one, as an existing marriage bars a new one (čl. 10). Čl. 3 has no such
  rule. It would decide every case but that of two unions which met the conditions on the same day (`ranija_decides`, `ranija_tie`).
-/

namespace BihLaw.Findings.Bih2101

open BihLaw BihLaw.Definitions

def pz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

inductive Term where
  | vanbracnaZajednica
  deriving DecidableEq, Repr

/-- The facts of one union of a woman and a man. -/
structure Veza where
  /-- "zajednica života žene i muškarca" -/
  zajednicaZivota : Bool
  /-- "traje najmanje tri godine" -/
  triGodine : Bool
  /-- "u njoj rođeno zajedničko dijete" -/
  zajednickoDijete : Bool
  /-- one of the two is "u braku … sa drugom osobom" -/
  brakSaDrugom : Bool
  /-- the day on which the conditions on duration or child were met; čl. 3 does not ask about it -/
  ispunjenoDana : Nat
  deriving DecidableEq, Repr

/-- A union (`ova`) seen together with the union one of its partners has with another person (`druga`; no community of life if there is none). -/
structure Slucaj where
  ova : Veza
  druga : Veza
  /-- which of the two is looked at, so that the pair can be told apart when the facts are alike -/
  prva : Bool
  deriving DecidableEq, Repr

/-- The same pair, looked at from the other union. -/
def Slucaj.obrnuto (x : Slucaj) : Slucaj := ⟨x.druga, x.ova, !x.prva⟩

/-- Every condition of čl. 3 but the one on another vanbračna zajednica. -/
def ostaliUvjeti (v : Veza) : Bool :=
  v.zajednicaZivota && (v.triGodine || v.zajednickoDijete) && !v.brakSaDrugom

inductive Citanje where
  | definisano
  | faktickaZajednica
  | ranijaIskljucuje
  deriving DecidableEq, Repr

def cl3 (r : Citanje) : Definition Term Slucaj :=
  { term := .vanbracnaZajednica, source := pz "čl. 3", scope := "u smislu ovog Zakona",
    quote := "Vanbračna zajednica, u smislu ovog Zakona, jeste zajednica života žene i muškarca koji nisu u braku ili vanbračnoj zajednici sa drugom osobom, koja traje najmanje tri godine ili kraće ako je u njoj rođeno zajedničko dijete.",
    meaning := fun m x => ostaliUvjeti x.ova && !(match r with
      | .definisano => m .vanbracnaZajednica x.obrnuto
      | .faktickaZajednica => x.druga.zajednicaZivota
      | .ranijaIskljucuje => m .vanbracnaZajednica x.obrnuto && decide (x.druga.ispunjenoDana ≤ x.ova.ispunjenoDana)) }

def vanbracna (r : Citanje) : DefinitionSet Term Slucaj :=
  { defs := [cl3 r],
    defined := fun t => ⟨cl3 r, List.mem_singleton.2 rfl, by cases t; rfl⟩,
    readings := [
      { words := "vanbračnoj zajednici sa drugom osobom", source := pz "čl. 3",
        taken := match r with
          | .definisano => "the term in the sense čl. 3 itself gives it"
          | .faktickaZajednica => "any community of life with another person, also one that does not meet čl. 3"
          | .ranijaIskljucuje => "the defined term, but only a union that met the conditions no later bars this one",
        why := "'u smislu ovog Zakona' fixes the term for the whole law, čl. 3 included. The factual reading would let a union of a few weeks end one of many years, and the law has other words for a bare union ('zajednica života'). A priority of the earlier union is natural (čl. 10 has it for marriage, čl. 233 speaks of founding a 'novu' union), but čl. 3 does not state it." },
      { words := "zajednica života žene i muškarca", source := pz "čl. 3",
        taken := "a fact of each union; a person can have two at once",
        why := "a court may hold that parallel relationships are no community of life; the law does not say so, and by excluding who is in another vanbračna zajednica čl. 3 supposes that a second community of life can exist" },
      { words := "nisu u braku", source := pz "čl. 3",
        taken := "a fact: a marriage concluded before the registrar (čl. 6, 7)",
        why := "none of the persons of the witness is married, so its meaning does not affect the result" }] }

/-- Two unions of one man, each of more than three years, no marriage; the first met the three years earlier. -/
def prvaVeza : Veza := ⟨true, true, false, false, 100⟩
def drugaVeza : Veza := ⟨true, true, false, false, 200⟩
def slucajPrve : Slucaj := ⟨prvaVeza, drugaVeza, true⟩
def slucajDruge : Slucaj := ⟨drugaVeza, prvaVeza, false⟩

/-- Where both unions meet the other conditions, the one marked `p` is the vanbračna zajednica. -/
def prednost (p : Bool) : Term → Slucaj → Bool :=
  fun _ x => ostaliUvjeti x.ova && !(ostaliUvjeti x.druga && (x.prva != p))

theorem prednost_ok (p : Bool) : (vanbracna .definisano).Satisfied (prednost p) := by
  intro d hd
  rw [List.mem_singleton.1 hd]
  funext x
  show prednost p _ x = (ostaliUvjeti x.ova && !(prednost p _ x.obrnuto))
  simp only [prednost, Slucaj.obrnuto]
  cases ostaliUvjeti x.ova <;> cases ostaliUvjeti x.druga <;> cases x.prva <;> cases p <;> rfl

/-- **The defect.** Two meanings satisfy čl. 3 and differ on the man's first union. -/
theorem defect : DefinitionIndeterminate (vanbracna .definisano) :=
  indeterminate_of (prednost_ok true) (prednost_ok false) .vanbracnaZajednica slucajPrve (by decide)

/-- There is no least meaning to fall back on. -/
theorem no_least : NoLeastMeaning (vanbracna .definisano) := by
  refine noLeastMeaning_of (prednost_ok true) (prednost_ok false) ?_
  intro m hm h1 h2
  have e := congrFun (hm (cl3 .definisano) (List.mem_singleton.2 rfl)) slucajPrve
  have hp : m .vanbracnaZajednica slucajPrve = false := by
    cases h : m .vanbracnaZajednica slucajPrve with
    | false => rfl
    | true => exact absurd (h2 _ _ h) (by decide)
  have hd : m .vanbracnaZajednica slucajDruge = false := by
    cases h : m .vanbracnaZajednica slucajDruge with
    | false => rfl
    | true => exact absurd (h1 _ _ h) (by decide)
  have e' : m .vanbracnaZajednica slucajPrve = (ostaliUvjeti prvaVeza && !(m .vanbracnaZajednica slucajDruge)) := e
  rw [hp, hd] at e'
  exact absurd e' (by decide)

/-! ## The other readings -/

/-- If any community of life with another person bars the union, čl. 3 fixes its meaning. -/
theorem fakticka_determined : (vanbracna .faktickaZajednica).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ (cl3 .faktickaZajednica) (List.mem_singleton.2 rfl)).trans (h₂ (cl3 .faktickaZajednica) (List.mem_singleton.2 rfl)).symm

/-- With a priority of the earlier union, any two meanings agree on every pair that met the conditions on different days. -/
theorem ranija_decides {m₁ m₂ : Term → Slucaj → Bool} (h₁ : (vanbracna .ranijaIskljucuje).Satisfied m₁)
    (h₂ : (vanbracna .ranijaIskljucuje).Satisfied m₂) (x : Slucaj) (hx : x.ova.ispunjenoDana ≠ x.druga.ispunjenoDana) :
    m₁ .vanbracnaZajednica x = m₂ .vanbracnaZajednica x := by
  have key : ∀ {m : Term → Slucaj → Bool}, (vanbracna .ranijaIskljucuje).Satisfied m → ∀ y : Slucaj,
      m .vanbracnaZajednica y = (ostaliUvjeti y.ova &&
        !(m .vanbracnaZajednica y.obrnuto && decide (y.druga.ispunjenoDana ≤ y.ova.ispunjenoDana))) :=
    fun hm y => congrFun (hm (cl3 .ranijaIskljucuje) (List.mem_singleton.2 rfl)) y
  have earlier : ∀ {m : Term → Slucaj → Bool}, (vanbracna .ranijaIskljucuje).Satisfied m → ∀ y : Slucaj,
      y.ova.ispunjenoDana < y.druga.ispunjenoDana → m .vanbracnaZajednica y = ostaliUvjeti y.ova := by
    intro m hm y hy
    rw [key hm y, decide_eq_false (Nat.not_le_of_lt hy)]
    simp
  by_cases hlt : x.ova.ispunjenoDana < x.druga.ispunjenoDana
  · rw [earlier h₁ x hlt, earlier h₂ x hlt]
  · have hgt : x.obrnuto.ova.ispunjenoDana < x.obrnuto.druga.ispunjenoDana := by
      show x.druga.ispunjenoDana < x.ova.ispunjenoDana
      omega
    rw [key h₁ x, key h₂ x, earlier h₁ _ hgt, earlier h₂ _ hgt]

/-- The earlier union prevails, and of two that met the conditions on one day the one marked `p`. -/
def ranijaPa (p : Bool) : Term → Slucaj → Bool :=
  fun _ x => ostaliUvjeti x.ova && !(ostaliUvjeti x.druga &&
    (decide (x.druga.ispunjenoDana < x.ova.ispunjenoDana) ||
      (decide (x.druga.ispunjenoDana = x.ova.ispunjenoDana) && (x.prva != p))))

theorem ranijaPa_ok (p : Bool) : (vanbracna .ranijaIskljucuje).Satisfied (ranijaPa p) := by
  intro d hd
  rw [List.mem_singleton.1 hd]
  funext x
  show ranijaPa p _ x = (ostaliUvjeti x.ova && !(ranijaPa p _ x.obrnuto && decide (x.druga.ispunjenoDana ≤ x.ova.ispunjenoDana)))
  simp only [ranijaPa, Slucaj.obrnuto]
  rcases Nat.lt_trichotomy x.ova.ispunjenoDana x.druga.ispunjenoDana with h | h | h
  · have a : ¬ x.druga.ispunjenoDana < x.ova.ispunjenoDana := by omega
    have b : ¬ x.druga.ispunjenoDana = x.ova.ispunjenoDana := by omega
    have c : ¬ x.druga.ispunjenoDana ≤ x.ova.ispunjenoDana := by omega
    simp [a, b, c]
  · have a : ¬ x.druga.ispunjenoDana < x.ova.ispunjenoDana := by omega
    have a' : ¬ x.ova.ispunjenoDana < x.druga.ispunjenoDana := by omega
    have c : x.druga.ispunjenoDana ≤ x.ova.ispunjenoDana := by omega
    rw [decide_eq_false a, decide_eq_false a', decide_eq_true h, decide_eq_true h.symm, decide_eq_true c]
    cases ostaliUvjeti x.ova <;> cases ostaliUvjeti x.druga <;> cases x.prva <;> cases p <;> rfl
  · have a' : ¬ x.ova.ispunjenoDana < x.druga.ispunjenoDana := by omega
    have b' : ¬ x.ova.ispunjenoDana = x.druga.ispunjenoDana := by omega
    have c : x.druga.ispunjenoDana ≤ x.ova.ispunjenoDana := by omega
    rw [decide_eq_true h, decide_eq_false a', decide_eq_false b', decide_eq_true c]
    cases ostaliUvjeti x.ova <;> cases ostaliUvjeti x.druga <;> rfl

/-- Two unions that met the conditions on the same day stay undecided even then. -/
theorem ranija_tie : DefinitionIndeterminate (vanbracna .ranijaIskljucuje) :=
  indeterminate_of (ranijaPa_ok true) (ranijaPa_ok false) .vanbracnaZajednica ⟨prvaVeza, prvaVeza, true⟩ (by decide)

end BihLaw.Findings.Bih2101
