import BihLaw.Defeasible

/-!
# BIH-2407, cross-check (MH-2208)

Second formalization, written from the articles before the first one was opened.

* Zakon o veterinarstvu u Bosni i Hercegovini, čl. 93 st. 4: the competent veterinary inspector starts the proceedings for the
  misdemeanours and fines of that law 'kod nadležnog suda'.
* Zakon o prekršajima (state), čl. 26 st. 2: a request to the court 'može se podnijeti samo u slučajevima kada ne postoje uvjeti
  za izdavanje prekršajnog naloga'; čl. 27 st. 1, 2: when they exist, among them when the body decides on the lowest fine.

The result depends on what is compared (`conflict` and `settled_if_order_is_condition`).
-/

namespace BihLaw.Findings.Bih2407CrossCheck

/-- The act that lays the misdemeanour down. -/
inductive Law where
  | veterinary
  | otherStateLaw
  | otherLegalOrder
  deriving DecidableEq

inductive Body where
  | veterinaryInspector
  | otherAuthorised
  | notAuthorised
  deriving DecidableEq

/-- How the fine for the misdemeanour is laid down. -/
inductive FineKind where
  | fixed
  | formula
  | range
  deriving DecidableEq

/-- A misdemeanour a body has to deal with. -/
structure Case where
  law : Law
  body : Body
  fine : FineKind
  /-- One of the on-the-spot fines of čl. 94 and 96, which the inspector imposes without the court (čl. 94 st. 4). -/
  onTheSpot : Bool
  /-- Established in one of the ways of čl. 27 st. 1: direct observation, devices, inspection of papers, premises and goods or
  another lawful way, a confession in other proceedings. -/
  established : Bool
  /-- The body has decided that the lowest fine is enough. -/
  lowestFineEnough : Bool
  /-- A protective measure has to be imposed; for the veterinary law only the courts do so (čl. 97 st. 3). -/
  protectiveMeasure : Bool
  /-- An order cannot be issued against a minor (čl. 27 st. 5). -/
  minor : Bool

/-- How the body starts the proceedings (Zakon o prekršajima čl. 26 st. 1). -/
inductive Start where
  | order
  | requestToCourt
  deriving DecidableEq

def Body.authorised : Body → Prop
  | .notAuthorised => False
  | _ => True

/-- The conditions for an order, čl. 27: st. 1 'Ovlašteni organ izdat će prekršajni nalog ukoliko ustanovi da je prekršaj iz
njegove nadležnosti utvrđen na jedan od sljedećih načina'; st. 2 'samo u slučajevima kada odgovarajući zakon ili drugi propis
određuje fiksnu novčanu kaznu, kada novčana kazna može biti izračunata korištenjem matematičke formule, ili kada ovlašteni
organ odluči da izrekne minimalnu novčanu kaznu'; st. 5 no minors. Cases with a protective measure are left out, though st. 2
lets an order carry some. -/
def orderPossible (s : Case) : Prop :=
  s.established = true ∧ (s.fine = .fixed ∨ s.fine = .formula ∨ s.lowestFineEnough = true) ∧
    s.protectiveMeasure = false ∧ s.minor = false

def veterinarySource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 34/02", article := article }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- Čl. 94 st. 4: 'Mandatne kazne utvrđene ovim zakonom izriču i naplaćuju nadležni veterinarski inspektori'. -/
def spotFines : Exception Case :=
  { source := veterinarySource "čl. 94 st. 4", holds := fun s => s.onTheSpot = true }

/-- Čl. 93 st. 4: 'Postupak za utvrđivanje prekršaja i izricanja novčanih kazni propisanih ovim zakonom pokreće nadležni
veterinarski inspektor kod nadležnog suda prema teritorijalnoj pripadnosti.' No level of the fine is set apart. -/
def toCourt : Norm Case Start :=
  { source := veterinarySource "čl. 93 st. 4"
    enacted := 20021130
    scope := fun s => s.law = .veterinary ∧ s.body = .veterinaryInspector
    exceptions := [spotFines]
    deontic := .duty fun _ c => c = .requestToCourt }

/-- Čl. 26: 'Prekršajni postupak može pokrenuti ovlašteni organ na sljedeći način: a) izdavanjem prekršajnog naloga; ili b)
podnošenjem zahtjeva za pokretanje prekršajnog postupka nadležnom sudu' (st. 1). 'Zahtjev za pokretanje prekršajnog postupka
može se podnijeti samo u slučajevima kada ne postoje uvjeti za izdavanje prekršajnog naloga određeni u članu 27. ovog Zakona'
(st. 2; so also čl. 34). Read as one rule on how proceedings start for every misdemeanour of state law (čl. 1), with an answer
for each case: where an order is possible, no request. -/
def orderFirst : Norm Case Start :=
  { source := misdemeanourSource "čl. 26 st. 2; čl. 27 st. 1, 2"
    enacted := 20070612
    scope := fun s => s.law ≠ .otherLegalOrder ∧ s.body.authorised
    deontic := .duty fun s c => orderPossible s → c ≠ .requestToCourt }

/-- Prescribed records are not kept (čl. 93 st. 1 tač. 2, 4.350 KM to 87.000 KM); the inspector finds it by looking through the
papers and decides that 4.350 KM is enough. -/
def witness : Case :=
  { law := .veterinary, body := .veterinaryInspector, fine := .range, onTheSpot := false, established := true
    lowestFineEnough := true, protectiveMeasure := false, minor := false }

theorem toCourt_applies : toCourt.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp [toCourt] at he
  subst he
  simp [spotFines, witness]

theorem special_narrower : MoreSpecific toCourt orderFirst := by
  constructor
  · intro t ⟨hl, hb⟩
    exact ⟨by simp [hl], by simp [hb, Body.authorised]⟩
  · exact ⟨{ witness with law := .otherStateLaw }, ⟨by simp, trivial⟩, by simp [toCourt]⟩

theorem unsettled : ¬ Settled toCourt orderFirst ∧ ¬ Settled orderFirst toCourt :=
  unsettled_specialis_posterior ⟨rfl, rfl, special_narrower⟩
    ⟨rfl, rfl, by simp [orderFirst, toCourt, misdemeanourSource, veterinarySource], by decide, by decide⟩

theorem witness_orderPossible : orderPossible witness := by
  simp [orderPossible, witness]

/-- The veterinary law sends the inspector to the court; the misdemeanour law forbids a request there, since the lowest fine is
enough and an order can be issued. The veterinary law is earlier and special, the misdemeanour law later and general. -/
theorem conflict : GenuineConflict toCourt orderFirst := by
  refine ⟨witness, ⟨toCourt_applies, Norm.applies_of_no_exceptions rfl ⟨by decide, trivial⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact h2 witness_orderPossible h1

/-! ## Controls -/

/-- The other comparison: the ban on a request is taken by itself, and the conditions for an order are its conditions. -/
def noRequest : Norm Case Start :=
  { orderFirst with
    scope := fun s => orderFirst.scope s ∧ orderPossible s
    deontic := .duty fun _ c => c ≠ .requestToCourt }

/-- Then the conditions cross (the veterinary law also covers cases that call for more than the lowest fine) and the later law
prevails. -/
theorem settled_if_order_is_condition : Settled noRequest toCourt := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [noRequest, orderFirst, toCourt, misdemeanourSource, veterinarySource],
    by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 { witness with lowestFineEnough := false } ⟨rfl, rfl⟩) (by simp [noRequest, orderPossible, witness])
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Where more than the lowest fine of a range is called for, both laws lead to the court. -/
theorem no_collision_above_lowest_fine {s : Case} (hf : s.fine = .range) (hl : s.lowestFineEnough = false) :
    ¬ Collide toCourt orderFirst s := by
  intro ⟨_, _, h⟩
  exact h .requestToCourt ⟨rfl, fun ho => by simp [orderPossible, hf, hl] at ho⟩

/-- The reading not taken: čl. 93 st. 4 only says which inspector acts and which court has territorial jurisdiction once a court
is seised. -/
def whichCourt : Norm Case Start :=
  { toCourt with deontic := .duty fun s c => orderPossible s ∨ c = .requestToCourt }

theorem no_conflict_if_only_which_court : ¬ GenuineConflict whichCourt orderFirst := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  by_cases ho : orderPossible s
  · exact h .order ⟨Or.inl ho, fun _ => by decide⟩
  · exact h .requestToCourt ⟨Or.inr rfl, fun h' => absurd h' ho⟩

end BihLaw.Findings.Bih2407CrossCheck
