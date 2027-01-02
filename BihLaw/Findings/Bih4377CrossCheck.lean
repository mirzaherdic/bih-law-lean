import BihLaw.Defeasible

/-!
# BIH-4377, second formalization (MH-3964)

Written from the claim and the articles alone.

The FBiH labour law lets the mother of twins work half time after the maternity leave until the children are two, and gives her pay
compensation for the half she does not work, "u skladu sa posebnim zakonom". The social protection law of Srednjobosanski kanton,
which pays the compensation in the Canton, gives it for at most 12 months from the first day of absence, and to a mother who works
shorter hours "u trajanju od jedne godine". The conduct is what is paid for one month.
-/

namespace BihLaw.Findings.Bih4377CrossCheck

/-- An employed mother and one month for which she claims compensation. -/
structure Situation where
  /-- "u radnome odnosu" (čl. 150 st. 1); "zaposlena" (Zakon o radu čl. 6). -/
  employed : Bool
  /-- "uredno zdravstveno i penzijski osigurana" (čl. 150 st. 4). -/
  insured : Bool
  /-- The canton's centre is the one competent for the claim (čl. 165, 167). -/
  cantonCompetent : Bool
  /-- "za blizance, treće i svako slijedeće dijete" (Zakon o radu čl. 63 st. 1). -/
  twinsOrThird : Bool
  /-- Completed months of the children's life. -/
  childMonths : Nat
  /-- Completed months since the first day of absence for pregnancy, birth and care. -/
  monthsSinceAbsence : Nat
  /-- The maternity leave of čl. 62 has ended. -/
  leaveEnded : Bool
  /-- She works half of full working time in this month. -/
  halfTime : Bool
  deriving Repr, DecidableEq

/-- Whether compensation for the month is paid: by the centre, or by anybody else. -/
structure Conduct where
  centrePays : Bool
  otherPays : Bool
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
    article := "čl. 150 st. 1, 5" }

def labourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := "čl. 63 st. 1; čl. 68 st. 3" }

/-- Čl. 63 st. 1: "Nakon isteka porođajnog odsustva, žena sa djetetom najmanje do jedne godine života ima pravo da radi polovinu punog
radnog vremena, a za blizance, treće i svako slijedeće dijete … do navršene dvije godine života djeteta". The end of the sentence lets
a canton give longer; this one does not. -/
def HalfTimeRight (s : Situation) : Prop :=
  s.leaveEnded = true ∧ s.halfTime = true ∧
    (s.childMonths < 12 ∨ (s.twinsOrThird = true ∧ s.childMonths < 24))

/-- The cantonal time: st. 1 "najdulje 12 mjeseci od dana odsustvovanja s posla", and st. 5, for shorter hours, "u trajanju od jedne
godine". Both are read as the same year. -/
def CantonalRight (s : Situation) : Prop :=
  s.employed = true ∧ s.insured = true ∧ s.monthsSinceAbsence < 12

/-- Čl. 150 st. 1: compensation "ostvaruje se u vremenu regulisanom propisima o radu i radnim odnosima, a najdulje 12 mjeseci od dana
odsustvovanja s posla zbog trudnoće, rođenja i njege djeteta"; st. 5: a mother on shorter hours "u vrijeme porodiljskoga bolovanja
zadržava pravo na novčanu naknadu … u trajanju od jedne godine". Čl. 184 al. 5 fines the director of a centre that lets a person use a
right that does not belong to them. Reading taken: after the year the centre pays no mother compensation for her child's care, whether
she is absent or on shorter hours. It says nothing on other payers. -/
def canton : Norm Situation Conduct :=
  { source := cantonSource
    scope := fun s => s.cantonCompetent = true
    deontic := .duty fun s c => c.centrePays = true → CantonalRight s }

/-- Čl. 68 st. 3: "Za vrijeme rada sa polovinom punog radnog vremena iz čl. 63. i 64. ovog zakona, radnik ima za polovinu punog radnog
vremena za koje ne radi, pravo na naknadu plaće, u skladu sa posebnim zakonom." Reading taken: the special law settles amount, payer and
procedure, not how long the right lasts, and the payer in the Canton is the centre (čl. 150 st. 5). Čl. 1 ("ako drugim zakonom …
nije drugačije određeno") is read as on laws of the Federation: čl. 63 st. 1 itself calls the rules of a canton "propis kantona" and
lets them only lengthen the right. -/
def labour : Norm Situation Conduct :=
  { source := labourSource
    scope := fun s => s.employed = true ∧ HalfTimeRight s
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .permission fun _ c => c.centrePays = true }

/-- An employed, insured mother of twins of 18 months, back at work half time after a year of leave begun at the birth. -/
def witness : Situation :=
  { employed := true, insured := true, cantonCompetent := true, twinsOrThird := true, childMonths := 18, monthsSinceAbsence := 18
    leaveEnded := true, halfTime := true }

theorem year_over {s : Situation} (h : 12 ≤ s.monthsSinceAbsence) : ¬ CantonalRight s :=
  fun hc => absurd hc.2.2 (Nat.not_lt_of_le h)

/-- The collision in every month after the cantonal year in which the labour law still gives half-time work. -/
theorem genuine_after_year (s : Situation) (he : s.employed = true) (hc : s.cantonCompetent = true) (hh : HalfTimeRight s)
    (hy : 12 ≤ s.monthsSinceAbsence) : GenuineConflictAt labour canton s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨he, hh⟩, Norm.applies_of_no_exceptions rfl hc, ⟨true, false⟩, rfl, ?_⟩, ?_⟩
  · exact fun h => year_over hy (h rfl)
  · refine unsettled_of_order_ne (show Jurisdiction.fbih ≠ .canton "Srednjobosanski" by decide) ?_ id
    intro h
    exact absurd h.1 (by decide)

/-- **BIH-4377**, on the readings of the doc comments. A mother of twins of 18 months works half time. The labour law lets her have
compensation for the other half until they are two; the cantonal law ended it after twelve months. -/
theorem conflict : GenuineConflict labour canton :=
  ⟨witness, genuine_after_year witness rfl rfl ⟨rfl, rfl, Or.inr ⟨rfl, by decide⟩⟩ (by decide)⟩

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

/-- The labour law with "u skladu sa posebnim zakonom" read to leave also the length of the right to the special law. -/
def labourAsSpecialLawGives : Norm Situation Conduct :=
  { labour with deontic := .permission fun s c => c.centrePays = true ∧ CantonalRight s }

/-- Control: then nothing collides. -/
theorem no_collision_if_special_law_sets_length (s : Situation) : ¬ Collide labourAsSpecialLawGives canton s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn fun _ => hp.2

/-- The cantonal article with a field of its own only: the time of the maternity leave ("dok odsustvuje s posla", "u vrijeme
porodiljskoga bolovanja"). -/
def cantonOnLeaveOnly : Norm Situation Conduct :=
  { canton with scope := fun s => s.cantonCompetent = true ∧ s.leaveEnded = false }

/-- Control: if the article is silent on half-time work after the leave, the two never meet. -/
theorem no_collision_if_silent_after_leave (s : Situation) : ¬ Collide labour cantonOnLeaveOnly s := by
  intro hc
  have h1 := hc.2.1.1.2
  have h2 := hc.1.1.2.1
  rw [h1] at h2
  cases h2

/-- The labour law as an order that somebody, the centre or another, pays the worker. -/
def labourAnyPayer : Norm Situation Conduct :=
  { labour with deontic := .duty fun _ c => c.centrePays = true ∨ c.otherPays = true }

/-- Control: if another payer may owe the compensation (čl. 68 st. 3 names none), his payment honours both laws. -/
theorem no_collision_if_other_payer (s : Situation) : ¬ Collide labourAnyPayer canton s :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨Or.inr rfl, fun h => by cases h⟩

end BihLaw.Findings.Bih4377CrossCheck
