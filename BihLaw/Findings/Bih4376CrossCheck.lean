import BihLaw.Defeasible

/-!
# BIH-4376, second formalization (MH-3964)

Written from the claim and the articles alone.

The FBiH labour law lets the father take the maternity leave after the 42nd day by agreement with the mother, and gives the
"radnik" on that leave pay compensation "u skladu sa posebnim zakonom". In Srednjobosanski kanton that law is the cantonal social
protection law (FBiH Zakon o materijalnoj podršci porodicama s djecom, 52/22, čl. 46, leaves the payment to cantonal rules), and its
čl. 150 gives the compensation to the "žena-majka". The conduct is what is paid to the father for the time of the leave.
-/

namespace BihLaw.Findings.Bih4376CrossCheck

inductive Parent where
  | mother
  | father
  deriving Repr, DecidableEq

/-- A parent who claims pay compensation for the leave. -/
structure Situation where
  /-- Who uses the leave and claims. -/
  parent : Parent
  /-- Employed on a contract of employment (Zakon o radu čl. 6; cantonal čl. 150 st. 1 "u radnome odnosu"). -/
  employed : Bool
  /-- "uredno zdravstveno i penzijski osigurana" (cantonal čl. 150 st. 4). -/
  insured : Bool
  /-- The canton's centre is the one competent for the claim (čl. 165, 167). -/
  cantonCompetent : Bool
  /-- Days since the birth. -/
  daysSinceBirth : Nat
  /-- Days since the leave began, whoever used it. -/
  daysOfLeave : Nat
  /-- "ako se roditelji tako sporazumiju" (Zakon o radu čl. 62 st. 4). -/
  agreement : Bool
  /-- The mother died, left the child or cannot use the leave for other justified reasons (čl. 62 st. 5). -/
  motherUnavailable : Bool
  deriving Repr, DecidableEq

/-- Whether compensation is paid for the leave: by the centre out of the cantonal budget, or by anybody else. -/
structure Conduct where
  centrePays : Bool
  otherPays : Bool
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
    article := "čl. 150 st. 1, 7" }

def labourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := "čl. 62 st. 4, 5; čl. 68 st. 1" }

/-- Lawful use of the leave: the mother within one year (čl. 62 st. 1); the father "Nakon 42 dana poslije porođaja … ako se roditelji tako
sporazumiju" (st. 4), or where the mother is not there to use it (st. 5). The year is one and runs "neprekidno". -/
def OnLeave (s : Situation) : Prop :=
  s.daysOfLeave ≤ 365 ∧
    (s.parent = .mother ∨ (s.parent = .father ∧ ((42 < s.daysSinceBirth ∧ s.agreement = true) ∨ s.motherUnavailable = true)))

/-- The cantonal conditions: čl. 150 st. 1 "ženi-majci u radnome odnosu", "a najdulje 12 mjeseci", and the insurance of st. 4. -/
def CantonalRight (s : Situation) : Prop :=
  s.parent = .mother ∧ s.employed = true ∧ s.insured = true ∧ s.daysOfLeave ≤ 365

/-- Čl. 150 st. 1: "Naknada umjesto plaće ženi-majci u radnome odnosu za vrijeme dok odsustvuje s posla zbog trudnoće, porođaja i njege
djeteta". Every further paragraph speaks of her too (st. 3, 4 "žena-majka", 5, 6, 7 "porodilja"), and st. 7 gives her 40 days from the
birth for the claim, which end before a father can begin the leave by agreement (after the 42nd day). Čl. 184 al. 5 fines the director
of a centre that lets a person use a right "kojem ne pripada pravo na osnovu ovoga zakona". Reading taken: the article governs all
claims for compensation for this leave and refuses those of anybody but the mother. It says nothing on other payers. -/
def canton : Norm Situation Conduct :=
  { source := cantonSource
    scope := fun s => s.cantonCompetent = true
    deontic := .duty fun s c => c.centrePays = true → CantonalRight s }

/-- Čl. 68 st. 1: "Za vrijeme korištenja porođajnog odsustva, radnik ima pravo na naknadu plaće, u skladu sa posebnim zakonom." The
father of čl. 62 st. 4 is a "radnik" who uses that leave. Reading taken of "u skladu sa posebnim zakonom": the other law settles amount,
payer and procedure, not whether there is a right; and the payer in the Canton is the centre (52/22 čl. 46). The clause of čl. 1 ("ako
drugim zakonom ili međunarodnim ugovorom nije drugačije određeno") is read as on laws of the Federation: the labour law itself calls
the rules of a canton "propis kantona" (čl. 63 st. 1, 81). -/
def labour : Norm Situation Conduct :=
  { source := labourSource
    scope := fun s => s.employed = true ∧ OnLeave s
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .permission fun _ c => c.centrePays = true }

/-- An employed, insured father in the 100th day after the birth uses the leave by agreement with the mother. -/
def witness : Situation :=
  { parent := .father, employed := true, insured := true, cantonCompetent := true, daysSinceBirth := 100, daysOfLeave := 100
    agreement := true, motherUnavailable := false }

theorem not_cantonal_right_of_father {s : Situation} (h : s.parent = .father) : ¬ CantonalRight s := by
  intro hc
  have := hc.1
  rw [h] at this
  cases this

theorem labour_applies : labour.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, by decide, Or.inr ⟨rfl, Or.inl ⟨by decide, rfl⟩⟩⟩

theorem canton_applies : canton.applies witness := Norm.applies_of_no_exceptions rfl rfl

/-- **BIH-4376**, on the readings of the doc comments. A father uses the leave from the 43rd day by agreement with the mother. The
labour law lets him have pay compensation from the centre; the cantonal law gives it to the mother alone. -/
theorem conflict : GenuineConflict labour canton := by
  refine ⟨witness, ⟨labour_applies, canton_applies, ⟨true, false⟩, rfl, ?_⟩, ?_⟩
  · exact fun h => not_cantonal_right_of_father rfl (h rfl)
  · refine unsettled_of_order_ne (show Jurisdiction.fbih ≠ .canton "Srednjobosanski" by decide) ?_ id
    intro h
    exact absurd h.1 (by decide)

/-! ## The readings not taken -/

/-- The labour law with čl. 1 read to cover the law of a canton. -/
def labourYieldingToCanton : Norm Situation Conduct :=
  { labour with yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu" }

/-- Control: if a cantonal law is a "drugi zakon" of čl. 1, the cantonal rule prevails and the pair is settled. -/
theorem settled_if_cantonal_law_counts : Settled canton labourYieldingToCanton := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (show Jurisdiction.fbih ≠ .canton "Srednjobosanski" by decide)
  | posterior => exact absurd hp.1 (show Jurisdiction.fbih ≠ .canton "Srednjobosanski" by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (show Jurisdiction.fbih ≠ .canton "Srednjobosanski" by decide)
    · exact absurd h.1 (show Jurisdiction.fbih ≠ .state by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The labour law with "u skladu sa posebnim zakonom" read to leave also the conditions of the right to the special law. -/
def labourAsSpecialLawGives : Norm Situation Conduct :=
  { labour with deontic := .permission fun s c => c.centrePays = true ∧ CantonalRight s }

/-- Control: then nothing collides. -/
theorem no_collision_if_special_law_sets_conditions (s : Situation) : ¬ Collide labourAsSpecialLawGives canton s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn fun _ => hp.2

/-- The cantonal article with a field of its own only: the claims of mothers. -/
def cantonOnMothersOnly : Norm Situation Conduct :=
  { canton with scope := fun s => s.cantonCompetent = true ∧ s.parent = .mother }

/-- Control: if the article is merely silent on fathers, no father's case falls under it. His right is then not carried out, which
is no collision. -/
theorem no_collision_if_silent_on_fathers (s : Situation) (h : s.parent = .father) :
    ¬ Collide labour cantonOnMothersOnly s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

/-- The labour law as an order that somebody, the centre or another, pays the worker. -/
def labourAnyPayer : Norm Situation Conduct :=
  { labour with deontic := .duty fun _ c => c.centrePays = true ∨ c.otherPays = true }

/-- Control: if another payer may owe the compensation (čl. 68 st. 1 names none), his payment honours both laws. -/
theorem no_collision_if_other_payer (s : Situation) : ¬ Collide labourAnyPayer canton s :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h => by cases h⟩

end BihLaw.Findings.Bih4376CrossCheck
