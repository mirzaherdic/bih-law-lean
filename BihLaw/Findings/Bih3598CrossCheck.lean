import BihLaw.Defeasible

/-!
# BIH-3598, second formalization (MH-2527)

Written from the claim and the articles alone. RS Zakon o doprinosima čl. 26 has contributions paid by the seat of the payer in the
Republic (st. 1), and natural persons who are payers pay them by their place of residence (st. 4).

Readings, each with a control:

* **An entrepreneur is a payer.** The payer is "isplatilac prihoda (primanja)" (čl. 17); a natural person who carries on an independent
  activity is one (Zakon o porezu na dohodak čl. 61 st. 3). The witness pays the contributions of an employee.
* **An entrepreneur has a seat.** The contributions law does not define "sjedište". The Zakon o poreskom postupku Republike Srpske, whose
  taxes include contributions (čl. 2 tač. 1), speaks of the "registrovanom sjedištu" of taxpayers and there makes an exception only for natural
  persons with several shops (čl. 34 st. 3); the Zakon o porezu na dohodak čl. 64 st. 2 has them name a "poslovno sjedište". This is
  an inference. If only legal persons had a seat, nothing would collide: `no_collision_if_only_legal_persons_have_a_seat`.
* **St. 1 needs a seat in the Republic; st. 4 does not.** So a natural person without one (a farmer, a voluntary insured person: čl. 18) falls
  under st. 4 alone, a company under st. 1 alone, and the paragraphs cross. If st. 1 were the general rule for all payers, seat or none,
  st. 4 would be the special one and prevail: `settled_if_first_paragraph_covers_all_payers`.
* If st. 4 meant only those natural persons who have no seat, nothing would collide: `no_collision_if_residence_only_without_seat`.
* St. 5 excepts institutions and public companies of BiH from st. 1 to 3 and does not mention st. 4; nothing excepts st. 4 from st. 1.
-/

namespace BihLaw.Findings.Bih3598CrossCheck

/-- Two municipalities of the Republic. -/
inductive Municipality where
  | shopTown
  | homeTown
  deriving Repr, DecidableEq

/-- A person who has to pay contributions. -/
structure Situation where
  /-- A payer of contributions in the sense of čl. 17 to 19. -/
  payer : Bool
  /-- The payer is a natural person. -/
  naturalPerson : Bool
  /-- The payer's seat, if it has one in the Republic. -/
  seat : Option Municipality
  /-- Where the payer has their residence; read only for natural persons. -/
  residence : Municipality
  /-- The contributions are for pension insurance of persons liable from Brčko District (st. 3). -/
  forBrckoInsured : Bool
  /-- The payer is an institution or a public company of BiH (st. 5). -/
  stateInstitution : Bool
  deriving Repr, DecidableEq

def art (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o doprinosima"
    gazette := "Službeni glasnik Republike Srpske 114/17, 112/19, 49/21, 119/21, 56/22, 132/22, 112/23, 110/24, 114/25"
    article }

/-- čl. 26 st. 3: "Za uplatioca doprinosa koji vrši uplatu doprinosa za obveznike doprinosa za penzijsko i invalidsko osiguranje iz Brčko
Distrikta mjesto plaćanja doprinosa je Brčko Distrikt." Taken out of both paragraphs. -/
def brcko : Exception Situation := { source := art "čl. 26 st. 3", holds := fun s => s.forBrckoInsured = true }

/-- čl. 26 st. 5: "Izuzetno od st. 1, 2. i 3. ovog člana, uplatioci doprinosa institucije Bosne i Hercegovine i javna preduzeća Bosne i
Hercegovine vrše uplatu doprinosa prema prebivalištu obveznika doprinosa u Republici." -/
def institutions : Exception Situation := { source := art "čl. 26 st. 5", holds := fun s => s.stateInstitution = true }

/-- čl. 26 st. 1: "Uplata doprinosa vrši se prema sjedištu uplatioca doprinosa koje se nalazi u Republici". (Its second half, on payers with
their seat in the Federation or Brčko, is another case.) The conduct is the municipality by which the payment is made. -/
def bySeat : Norm Situation Municipality :=
  { source := art "čl. 26 st. 1", enacted := 20180101
    scope := fun s => s.payer = true ∧ s.seat.isSome = true
    exceptions := [brcko, institutions]
    deontic := .duty fun s m => s.seat = some m }

/-- čl. 26 st. 4: "Fizička lica koja su u smislu ovog zakona uplatioci doprinosa, uplatu doprinosa vrše prema mjestu prebivališta." -/
def byResidence : Norm Situation Municipality :=
  { source := art "čl. 26 st. 4", enacted := 20180101
    scope := fun s => s.payer = true ∧ s.naturalPerson = true
    exceptions := [brcko]
    deontic := .duty fun s m => m = s.residence }

/-- An entrepreneur with a registered shop in one municipality and a home in another pays the contributions of an employee. -/
def witness : Situation :=
  { payer := true, naturalPerson := true, seat := some .shopTown, residence := .homeTown, forBrckoInsured := false
    stateInstitution := false }

theorem collide : Collide bySeat byResidence witness := by
  refine ⟨⟨by simp [bySeat, witness], by simp [bySeat, brcko, institutions, witness]⟩,
    ⟨by simp [byResidence, witness], by simp [byResidence, brcko, witness]⟩, ?_⟩
  intro m ⟨h₁, h₂⟩
  have h₁' : some Municipality.shopTown = some m := h₁
  have h₂' : m = Municipality.homeTown := h₂
  subst h₂'
  cases h₁'

theorem unsettled : ¬ Settled bySeat byResidence ∧ ¬ Settled byResidence bySeat := by
  apply unsettled_within_act_of_incomparable (a := bySeat) (b := byResidence) rfl
  · exact not_moreSpecific_of (t := { witness with naturalPerson := false })
      (by simp [bySeat, witness]) (by simp [byResidence])
  · exact not_moreSpecific_of (t := { witness with seat := none })
      (by simp [byResidence, witness]) (by simp [bySeat])
  all_goals exact fun _ h => h

/-- The entrepreneur is a payer with a seat in the Republic (st. 1) and a natural person who is a payer (st. 4). The payment must be made by
the municipality of the shop and by that of the home. Neither paragraph is narrower and nothing in čl. 26 orders them. -/
theorem conflict : GenuineConflict bySeat byResidence := ⟨witness, collide, unsettled⟩

/-- Control: shop and home in one municipality, and the payment there meets both paragraphs. -/
theorem no_collision_if_same_municipality (s : Situation) (h : s.seat = some s.residence) : ¬ Collide bySeat byResidence s :=
  fun hc => hc.2.2 s.residence ⟨h, rfl⟩

/-- Control: if only legal persons had a "sjedište", no natural person would fall under st. 1. -/
theorem no_collision_if_only_legal_persons_have_a_seat (s : Situation) (h : s.naturalPerson = true → s.seat = none) :
    ¬ Collide bySeat byResidence s := by
  intro ⟨ha, hb, _⟩
  have h₁ : s.seat.isSome = true := ha.1.2
  rw [h hb.1.2] at h₁
  cases h₁

/-- Control: if st. 4 were only for natural persons without a seat in the Republic, nothing would collide. It does not say so. -/
theorem no_collision_if_residence_only_without_seat (s : Situation) :
    ¬ Collide bySeat { byResidence with scope := fun s => byResidence.scope s ∧ s.seat = none } s := by
  intro ⟨ha, hb, _⟩
  have h₁ : s.seat.isSome = true := ha.1.2
  have h₂ : s.seat = none := hb.1.2
  rw [h₂] at h₁
  cases h₁

/-- st. 1 read as the general rule for every payer, whether or not there is a seat. -/
def bySeatForAll : Norm Situation Municipality := { bySeat with scope := fun s => s.payer = true }

/-- Control: on that reading st. 4 is strictly narrower and prevails, and there is no genuine conflict. The words "sjedištu … koje se nalazi
u Republici" speak against it: they have nothing to apply to where there is no seat. -/
theorem settled_if_first_paragraph_covers_all_payers : Settled byResidence bySeatForAll := by
  apply settled_specialis_within_act (a := byResidence) (b := bySeatForAll) rfl rfl rfl
  · exact ⟨fun _ h => h.1, { witness with naturalPerson := false }, rfl, by simp [byResidence]⟩
  all_goals exact fun _ h => h

end BihLaw.Findings.Bih3598CrossCheck
