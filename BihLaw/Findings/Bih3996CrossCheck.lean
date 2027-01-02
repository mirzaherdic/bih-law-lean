import BihLaw.Defeasible

/-!
# BIH-3996, cross-check (MH-3938)

Second formalization, written without reading `BihLaw.Findings.Bih3996` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3938 and the texts in `corpus/`.

**FBiH Zakon o radu, čl. 69.** St. 1: "Jedan od roditelja djeteta sa težim smetnjama u razvoju (teže hendikepiranog
djeteta) ima pravo da radi polovinu punog radnog vremena, u slučaju da se radi o samohranom roditelju ili da su oba
roditelja zaposlena, pod uvjetom da dijete nije smješteno u ustanovu socijalno - zdravstvenog zbrinjavanja, na osnovu
nalaza nadležne zdravstvene ustanove." St. 2: "Roditelju, koji koristi pravo iz stava 1. ovog člana, pripada pravo na
naknadu plaće, u skladu sa zakonom." No age of the child is named, unlike čl. 63 (one or two years) and čl. 64 (three).

**Kanton Sarajevo, social protection law, čl. 153.** St. 1: "Ženi - majci koja u skladu sa propisima o radu ima pravo na
rad sa polovinom punog radnog vremena, naknada plaće za polovinu radnog vremena kada ne radi, utvrđuje se u iznosu od 30%
prosječne plaće." St. 3: "Žena-majka iz stava 1. ovog člana pravo na naknadu plaće ženi-majci i dodatnu pomoć … ostvaruje
najduže do navršene treće godine djeteta." St. 1 refers to the labour rules as a whole, so to čl. 69 as well as čl. 63, 64.
Čl. 6 and 7 add citizenship and a year's residence in the canton.

Three questions the words leave open are proved as controls at the end.
-/

namespace BihLaw.Findings.Bih3996CrossCheck

open BihLaw

/-- The article of the Zakon o radu under which the mother works half of full time. -/
inductive Basis where
  | art63 | art64 | art69
  deriving DecidableEq

/-- An employed mother in Kanton Sarajevo. -/
structure Situation where
  /-- "radnik": employed under a contract (Zakon o radu čl. 6) -/
  employed : Bool
  /-- "žena - majka" (čl. 153), one of the parents (čl. 69) -/
  mother : Bool
  /-- she works half of full time -/
  worksHalf : Bool
  /-- the right she works half time under -/
  basis : Basis
  /-- "težim smetnjama u razvoju", "na osnovu nalaza nadležne zdravstvene ustanove" -/
  severeDifficultiesFound : Bool
  singleParent : Bool
  bothParentsEmployed : Bool
  /-- "smješteno u ustanovu socijalno - zdravstvenog zbrinjavanja" -/
  childInInstitution : Bool
  /-- completed months of the child's life -/
  childMonths : Nat
  /-- canton law čl. 6 -/
  citizen : Bool
  /-- canton law čl. 7 st. 1: a year's residence in the canton -/
  residentOneYear : Bool

/-- Who pays. -/
inductive Payer where
  | canton | other
  deriving DecidableEq

/-- Compensation for the half of the working time not worked. -/
structure Payment where
  received : Bool
  payer : Payer

/-- čl. 69 st. 1, all its conditions, and its use. -/
def UsesArt69 (s : Situation) : Prop :=
  s.employed = true ∧ s.mother = true ∧ s.worksHalf = true ∧ s.basis = .art69 ∧ s.severeDifficultiesFound = true ∧
    (s.singleParent = true ∨ s.bothParentsEmployed = true) ∧ s.childInInstitution = false

/-- čl. 153 st. 1 ("u skladu sa propisima o radu ima pravo na rad sa polovinom punog radnog vremena") with čl. 6 and 7,
after the day of st. 3 ("do navršene treće godine djeteta"). -/
def PastThird (s : Situation) : Prop :=
  s.employed = true ∧ s.mother = true ∧ s.worksHalf = true ∧ s.citizen = true ∧ s.residentOneYear = true ∧
    36 ≤ s.childMonths

def labourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article := "čl. 69 st. 1, 2" }

def cantonSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
    article := "čl. 153 st. 1, 3" }

/-- čl. 69 st. 2: whoever uses the right of st. 1 has the right to compensation, for as long as she uses it. "U skladu sa
zakonom" is read as leaving the amount, the payer and the procedure to a law, not whether there is a right. -/
def compensationWithRight : Norm Situation Payment :=
  { source := labourSource, scope := UsesArt69, deontic := .permission fun _ c => c.received = true }

/-- čl. 153 st. 3: "najduže do navršene treće godine djeteta". After it no compensation is received from the canton. -/
def endsAtThree : Norm Situation Payment :=
  { source := cantonSource, scope := PastThird,
    deontic := .duty fun _ c => ¬ (c.received = true ∧ c.payer = .canton) }

/-- A child of five with severe difficulties, living at home; both parents employed, the mother in a private firm, half time
under čl. 69, is a citizen and has long lived in Sarajevo. -/
def witness : Situation :=
  { employed := true, mother := true, worksHalf := true, basis := .art69, severeDifficultiesFound := true,
    singleParent := false, bothParentsEmployed := true, childInInstitution := false, childMonths := 60,
    citizen := true, residentOneYear := true }

theorem witness_federal : UsesArt69 witness := by unfold UsesArt69 witness; decide

theorem witness_canton : PastThird witness := by unfold PastThird witness; decide

theorem collide : Collide compensationWithRight endsAtThree witness :=
  ⟨Norm.applies_of_no_exceptions rfl witness_federal, Norm.applies_of_no_exceptions rfl witness_canton,
    ⟨true, .canton⟩, rfl, fun h => h ⟨rfl, rfl⟩⟩

/-- The mother of the five-year-old meets every condition of čl. 69 st. 1, so compensation belongs to her (st. 2). The
canton's law covers her too, as a mother who works half time under the labour rules, and ended her compensation two
years ago. Neither law has a clause on the other, and they belong to different legal orders. -/
theorem conflict : GenuineConflict compensationWithRight endsAtThree :=
  ⟨witness, collide, unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Before the child's third birthday nothing collides. -/
theorem none_before_three (s : Situation) (h : s.childMonths < 36) :
    ¬ GenuineConflictAt compensationWithRight endsAtThree s := by
  intro hg
  have h36 := hg.1.2.1.1.2.2.2.2.2
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h36)

/-- First open question: if "u skladu sa zakonom" lets the other law also say how long compensation lasts, čl. 69 st. 2
gives way to it and the pair is settled. -/
theorem settled_if_law_may_limit :
    Settled endsAtThree { compensationWithRight with yields := fun src => src = cantonSource } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => cases hp.1
  | posterior => cases hp.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · cases h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Second: if čl. 153 speaks only of the half time for care of a small child (čl. 63, 64), which itself ends at three at
the latest, it says nothing of čl. 69. -/
theorem none_if_only_small_children :
    ¬ GenuineConflict compensationWithRight
      { endsAtThree with scope := fun s => PastThird s ∧ s.basis ≠ .art69 } := by
  intro ⟨_, hc, _⟩
  exact hc.2.1.1.2 hc.1.1.2.2.2.1

/-- Third: if čl. 69 st. 2 leaves open who pays, and after three another payer owes it (the employer, as the canton's pay
law čl. 35 provides for its own bodies), both can be honoured. -/
theorem none_if_other_payer :
    ¬ GenuineConflict
      { compensationWithRight with deontic := .permission fun s c =>
          c.received = true ∧ (36 ≤ s.childMonths → c.payer = .other) } endsAtThree := by
  intro ⟨s, ⟨_, hb, c, ⟨_, hp⟩, hn⟩, _⟩
  apply hn
  intro ⟨_, h⟩
  rw [hp hb.1.2.2.2.2.2] at h
  cases h

end BihLaw.Findings.Bih3996CrossCheck
