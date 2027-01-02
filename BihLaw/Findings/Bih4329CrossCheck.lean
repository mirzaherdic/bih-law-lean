import BihLaw.Defeasible

/-!
# BIH-4329, cross-check (MH-3961)

Second formalization, written from the claim and the articles' text only.

Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, čl. 106
st. 2: "Novčanu pomoć iz stava (1) ovog člana ostvaruje žena-majka koja ima prebivalište na području Kantona u periodu od
6 mjeseci prije podnošenja zahtjeva, ukoliko je prijavljena na evidenciji nadležne službe za zapošljavanje ili se nalazi
na redovnom školovanju, odnosno ukoliko se na evidenciji Porezne uprave ne vodi kao zaposleno lice."

FBiH Zakon o materijalnoj podršci porodicama s djecom: čl. 9 st. 1 "Prava iz ovog zakona pod uslovima utvrđenim ovim
zakonom ostvaruje lice koje je državljanin Bosne i Hercegovine i koje ima prebivalište na teritoriji Federacije."; čl. 17
st. 1 "Pravo na novčanu pomoć nezaposlenoj porodilji … ostvaruje porodilja koja nije u radnom odnosu, a radi porođaja i
njege svakog rođenog djeteta pod uslovima propisanim ovim zakonom."; čl. 18 (the same three cases of status as above).

Who decides and pays: the first-instance body of the mother's residence (čl. 22 st. 2), from the canton's budget (čl. 29
st. 2). Čl. 45 orders the cantons to bring their rules into line; čl. 10 st. 3 lets them add 'druga dodatna prava'.
-/

namespace BihLaw.Findings.Bih4329CrossCheck

/-- A mother who asks the first-instance body in Zeničko-dobojski kanton for the aid. -/
structure Situation where
  /-- Citizen of BiH (federal law čl. 9 st. 1). -/
  citizen : Bool
  /-- Has her residence (prebivalište) in the Canton, so in the Federation, on the day of the request. -/
  residesInCanton : Bool
  /-- Whole months of residence in the Canton before the request. -/
  monthsResident : Nat
  /-- Is in an employment relation ('u radnom odnosu'). -/
  employed : Bool
  /-- On the register of the employment service. -/
  registeredUnemployed : Bool
  /-- In regular schooling. -/
  inSchooling : Bool
  /-- Kept as an employed person in the records of the Tax Administration. -/
  taxRecordsEmployed : Bool
  /-- Months since the birth; the aid lasts 12 at most (federal čl. 20 st. 4, cantonal čl. 106 st. 1). -/
  monthsSinceBirth : Nat
  /-- A ground of federal čl. 21 b, d or e that ends the right: death of the child, loss of parental care, or a placement
  of the child at the cost of a budget. -/
  endingGround : Bool

/-- The status both laws ask for in the same words ('ili', 'odnosno': one case is enough). -/
def Situation.status (s : Situation) : Prop :=
  s.registeredUnemployed = true ∨ s.inSchooling = true ∨ s.taxRecordsEmployed = false

/-- What the mother is paid. -/
structure Payment where
  /-- The aid to an unemployed mother in the federal amount (čl. 19). -/
  basicAid : Bool
  /-- Anything above it that the Canton gives (čl. 106 st. 1: 1.000 KM a month in all). -/
  cantonalExcess : Bool

def cantonSource : Source where
  jurisdiction := .canton "Zeničko-dobojski"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
  article := "čl. 106 st. 2"

def fbihSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 52/22, 58/24"
  article := "čl. 9 st. 1, čl. 17 st. 1, čl. 18"

/-- Federal right. Conditions: citizen, residence in the Federation, not employed, the status of čl. 18, within twelve
months of the birth, no ground of čl. 21. 'Pod uslovima utvrđenim ovim zakonom': no length of residence is among them. -/
def right : Norm Situation Payment where
  source := fbihSource
  scope := fun s => s.citizen = true ∧ s.residesInCanton = true ∧ s.employed = false ∧ s.status ∧
    s.monthsSinceBirth < 12 ∧ s.endingGround = false
  deontic := .permission fun _ p => p.basicAid = true ∧ p.cantonalExcess = false

/-- Cantonal condition, read as what it says of a mother who does not meet it: no aid. It applies to a mother without
employment who does not have both six months of residence before the request and the status. -/
def refusal : Norm Situation Payment where
  source := cantonSource
  scope := fun s => s.employed = false ∧
    ¬ (s.residesInCanton = true ∧ 6 ≤ s.monthsResident ∧ s.status)
  deontic := .duty fun _ p => p.basicAid = false ∧ p.cantonalExcess = false

/-- A citizen without employment, on the register of the employment service, who moved to the Canton three months before
the request and has a one-month-old child. -/
def witness : Situation where
  citizen := true
  residesInCanton := true
  monthsResident := 3
  employed := false
  registeredUnemployed := true
  inSchooling := false
  taxRecordsEmployed := false
  monthsSinceBirth := 1
  endingGround := false

/-- The collision holds for every mother with the federal right and less than six months in the Canton. -/
theorem collide_of {s : Situation} (h : right.scope s) (hm : s.monthsResident < 6) : Collide right refusal s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.2.2.1, ?_⟩,
    ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩
  · intro ⟨_, h6, _⟩
    omega
  · intro hp
    cases hp.1

theorem unsettled : ¬ Settled right refusal ∧ ¬ Settled refusal right :=
  unsettled_of_order_ne (by simp [right, refusal, fbihSource, cantonSource]) (fun h => h) (fun h => h)

/-- **The conflict.** The witness meets every federal condition; the same body, deciding on the same aid, must refuse it
under the canton's law for want of three more months of residence. The laws are of different legal orders and neither
gives way to the other in its text. -/
theorem conflict : GenuineConflict right refusal :=
  ⟨witness, collide_of ⟨rfl, rfl, rfl, Or.inl rfl, by decide, rfl⟩ (by decide), unsettled⟩

/-! ## Controls -/

/-- With six months of residence nothing collides. -/
theorem no_collision_after_six_months {s : Situation} (h : 6 ≤ s.monthsResident) : ¬ Collide right refusal s :=
  fun ⟨⟨⟨_, hr, _, hst, _⟩, _⟩, ⟨⟨_, hn⟩, _⟩, _⟩ => hn ⟨hr, h, hst⟩

/-- The other reading: čl. 106 gives an aid of the Canton's own ('druga dodatna prava', federal čl. 10 st. 3), and its
condition of residence says nothing of the federal amount. -/
def refusalOfExcessOnly : Norm Situation Payment :=
  { refusal with deontic := .duty fun _ p => p.cantonalExcess = false }

/-- On that reading nothing collides: the mother gets the federal amount and no more. -/
theorem no_collision_if_own_aid (s : Situation) : ¬ Collide right refusalOfExcessOnly s :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp.2

end BihLaw.Findings.Bih4329CrossCheck
