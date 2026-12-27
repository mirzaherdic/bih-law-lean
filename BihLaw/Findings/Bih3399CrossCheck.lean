import BihLaw.Defeasible

/-!
# BIH-3399, second formalization (MH-2502)

Written from the claim and the articles alone.

Brčko čl. 79 gives a woman leave for the care of the child without asking whether the father works; the father has it after
the 42nd day only if both parents are employed and agree (st. 4), or in the cases of st. 5. An employer may therefore refuse
him where the mother has no job. The state law forbids worse treatment because of sex in working conditions.
-/

namespace BihLaw.Findings.Bih3399CrossCheck

/-- An employed parent in Brčko asks for the leave of čl. 79 st. 1 to care for the child. -/
structure Situation where
  /-- The parent is employed under a contract with an employer in Brčko (čl. 1, 2). -/
  worker : Bool
  /-- The parent is the father. -/
  father : Bool
  /-- Days since the birth. -/
  daysSinceBirth : Nat
  /-- Days the leave of st. 1 lasts: one year, or eighteen months for twins, the third and each further child. -/
  leaveDays : Nat
  /-- The other parent is employed (st. 4: 'oba roditelja u radnom odnosu'). -/
  otherEmployed : Bool
  /-- The parents agreed that the father takes the leave over (st. 4). -/
  agreed : Bool
  /-- The mother died (st. 5 tač. a). -/
  motherDead : Bool
  /-- The mother abandoned the child (st. 5 tač. b). -/
  motherLeft : Bool
  deriving Repr, DecidableEq

/-- What the employer does with the request. -/
structure Conduct where
  grants : Bool
  deriving Repr, DecidableEq

def labourSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)"
    article := "čl. 79 st. 1, 4 and 5" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. a" }

/-- St. 5 tač. c: the father may use the right "ako iz drugih opravdanih razloga ne može koristiti porođajno odsustvo". The
act does not say whether having no employment is such a reason. -/
def otherReason : OpenTerm Situation :=
  { term := "iz drugih opravdanih razloga ne može koristiti porođajno odsustvo"
    source := { labourSource with article := "čl. 79 st. 5 tač. c" }
    decidedBy := "the employer, and the court in a labour dispute"
    why := "the act names no reasons and does not say whether a mother without a job 'cannot use' the leave" }

/-- St. 5: three cases in which the father has the right whatever st. 4 asks. -/
def paragraph5 : Exception Situation :=
  { source := { labourSource with article := "čl. 79 st. 5" }
    holds := fun s => s.motherDead = true ∨ s.motherLeft = true ∨ otherReason.Holds s }

/-- St. 1: "žena ima pravo na porodiljsko odsustvo"; st. 4: "Ukoliko su oba roditelja u radnom odnosu, mogu se sporazumjeti
da odsustvo iz stava 1 ovog člana, nakon isteka četrdeset dva (42) dana od dana rođenja djeteta, umjesto majke nastavi
koristiti zaposleni otac". A father for whom a condition of st. 4 fails has no right to the leave, so the employer may refuse
it. The permission is drawn from the condition; no sentence says 'poslodavac može odbiti'. Only the time after the 42nd day
is modelled. St. 6 and 7 (parents with a lasting disability) change the length and leave the condition of st. 4 as it is. -/
def refusal : Norm Situation Conduct :=
  { source := labourSource
    enacted := 20200101
    scope := fun s => s.worker = true ∧ s.father = true ∧ 42 < s.daysSinceBirth ∧ s.daysSinceBirth < s.leaveDays ∧
      ¬ (s.otherEmployed = true ∧ s.agreed = true)
    exceptions := [paragraph5]
    deontic := .permission fun _ c => c.grants = false }

/-- Čl. 5: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje ili
različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti", and the listed measures (tač. a to h) "kada
se njima ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti". Tač. a (measures for women) and tač. g (rights and duties from family relations) belong to the same judgment. -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether an aim is legitimate and the means in proportion to it is a judgment on the reasons of the measure" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje … na osnovu … spola"; st. 2: the
ban binds "sva fizička ili pravna lica … u svim oblastima, a naročito: zaposlenja"; čl. 6 tač. a: "rada i radnih uslova …
naknade". A mother in the father's place (employed, the other parent without a job, after the 42nd day) has the leave under
čl. 79 st. 1, and the employer cannot level down by refusing her. So a refusal for the other parent's lack of a job treats
the father worse because of sex. Where the other parent is employed the ban is taken to ask nothing (st. 4 is then a
matter of agreement). Čl. 24 st. 1 holds 'u postupcima po ovom zakonu' only. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun s c =>
      s.worker = true → s.father = true → s.otherEmployed = false → 42 < s.daysSinceBirth →
        s.daysSinceBirth < s.leaveDays → c.grants = true }

/-- Two months after the birth of a first child an employed father asks for the leave; the mother is alive, lives with the
child, has no job, and agrees. -/
def witness : Situation :=
  { worker := true, father := true, daysSinceBirth := 60, leaveDays := 365, otherEmployed := false, agreed := true
    motherDead := false, motherLeft := false }

/-- **BIH-3399**, if the mother's lack of a job is not held to be a justified reason of st. 5 tač. c and a court finds no
objective and reasonable justification (čl. 5): the employer may refuse the father and may not treat him so. -/
theorem conflict (hr : ¬ otherReason.Holds witness) (h : ¬ justified.Holds witness) : GenuineConflict refusal ban := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide, by decide, by decide⟩, ?_⟩, ⟨trivial, ?_⟩, ⟨false⟩, rfl, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.brcko ≠ .state by decide) id id⟩
  · intro e he
    cases he with
    | head =>
      intro h'
      rcases h' with h' | h' | h'
      · cases h'
      · cases h'
      · exact hr h'
    | tail _ h' => cases h'
  · intro e he
    cases he with
    | head => exact h
    | tail _ h' => cases h'
  · intro hc
    have h2 : false = true := hc rfl rfl rfl (by decide) (by decide)
    cases h2

/-- Control: if the lack of a job is a justified reason (st. 5 tač. c), the father has the leave and nothing collides. -/
theorem no_collision_if_other_reason (s : Situation) (h : otherReason.Holds s) : ¬ GenuineConflictAt refusal ban s :=
  not_genuine_of_defeated (Or.inl ⟨paragraph5, List.mem_singleton.mpr rfl, Or.inr (Or.inr h)⟩)

/-- Control: if a court finds the difference justified (čl. 5), nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s) : ¬ GenuineConflictAt refusal ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- Čl. 1 of the labour law: "ako posebnim zakonom nije drugačije određeno". Not used above: the state law bans
discrimination in every area of life, so it is no special law on employment. Control: if it were one, the labour law would
give way. -/
def refusalYielding : Norm Situation Conduct :=
  { refusal with yields := fun src => src.act = "Zakon o zabrani diskriminacije" }

theorem settled_if_special_law : Settled ban refusalYielding := by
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

end BihLaw.Findings.Bih3399CrossCheck
