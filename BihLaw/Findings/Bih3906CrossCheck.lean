import BihLaw.Defeasible

/-!
# BIH-3906, blind cross-check (MH-2607)

Independent second formalization, from the claim and the corpus text only. An orderly, documented application to register a company in
the Federation is filed; the court itself asks the tax authority for the tax number, and none arrives within seven days. The FBiH law
tells the court to dismiss the application. The state framework law says that the court cannot refuse it.
-/

namespace BihLaw.Findings.Bih3906CrossCheck

/-- The state framework law, at the article given. -/
def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 42/04"
    article }

/-- The FBiH registration law, at the article given. -/
def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21"
    article }

/-- What the application asks to have registered. -/
inductive Request where
  | founding | part | change
  deriving DecidableEq

/-- One application before the competent registration court, on the day the court decides. -/
structure Situation where
  /-- the court competent by the seat (state čl. 3 tač. c) is a court of the Federation (FBiH čl. 1, 3 tač. 3) -/
  courtInFBiH : Bool
  /-- a company or another legal person founded for profit (state čl. 3 tač. f; FBiH čl. 3 tač. 9) -/
  businessForProfit : Bool
  request : Request
  /-- state čl. 4 st. 1 tač. c 'uredno podnesenu': the form is filled in (čl. 16), identity, the name's exclusivity and the fee are in
  order (čl. 17 st. 2) -/
  orderly : Bool
  /-- state čl. 4 st. 1 tač. c 'dokumentiranu': all documents the applicant must attach are attached (čl. 14; FBiH čl. 22, 53) -/
  documented : Bool
  /-- the tax authority has sent the number (FBiH čl. 74 st. 3, 6) -/
  numberSent : Bool
  /-- whole days since the application was filed with the court -/
  days : Nat

/-- What the court does with the application. -/
inductive Conduct where
  | register
  /-- 'odbiti': refuse on the merits -/
  | refuse
  /-- 'odbaciti': dismiss without a decision on the merits -/
  | dismiss
  /-- go on with it: ask the tax authority again, wait for the number -/
  | proceed
  deriving DecidableEq

/-- State čl. 4 st. 1 tač. c: 'oficijelnosti - nadležni registarski sud ne može odbiti uredno podnesenu i dokumentiranu prijavu podnosioca
prijave, i po prijemu prijave, po istoj postupa po službenoj dužnosti'. Conditions: a subject of registration (čl. 3 tač. f, čl. 5), the
competent court (čl. 3 tač. c), an orderly and documented application. The sentence has two limbs: no refusal, and work on the application
of the court's own motion. Čl. 17 st. 3 makes the tax number something the court gets, not a document of the applicant. A dismissal ends the
application unregistered: it is read as 'odbiti', and it fails the second limb whatever 'odbiti' means. -/
def noRefusal : Norm Situation Conduct where
  source := framework "čl. 4 st. 1 tač. c"
  enacted := 20040918
  scope s := s.businessForProfit = true ∧ s.orderly = true ∧ s.documented = true
  deontic := .duty fun _ c => c = .register ∨ c = .proceed

/-- FBiH čl. 74 st. 6: 'U slučaju da se porezni identifikacioni broj ne dostavi u roku od sedam dana od dana podnošenja prijave sudu, sud će
odbaciti prijavu.' With st. 1 the procedure is that of an application to register the founding of a subject or a part of it. The sentence
does not ask why the number is missing, nor whether the application is in order. -/
def dismissal : Norm Situation Conduct where
  source := fbihLaw "čl. 74 st. 6, čl. 74 st. 1"
  scope s := s.courtInFBiH = true ∧ s.businessForProfit = true ∧ (s.request = .founding ∨ s.request = .part) ∧
    s.numberSent = false ∧ 7 < s.days
  deontic := .duty fun _ c => c = .dismiss

/-- A company in Sarajevo, everything filed and paid; on the eighth day the tax authority has still sent nothing. -/
def witness : Situation :=
  { courtInFBiH := true, businessForProfit := true, request := .founding, orderly := true, documented := true,
    numberSent := false, days := 8 }

/-- **The conflict.** The founders have done all the law asks of them, so the state law forbids the court to turn the application away and
tells it to go on; the number is missing after seven days, so the FBiH law orders it dismissed. No act of the court does both. The laws are
of different legal orders, so neither *specialis* nor *posterior* reaches across, and neither gives way by a clause. -/
theorem conflict : GenuineConflict noRefusal dismissal := by
  refine ⟨witness, ⟨⟨by simp [noRefusal, witness], by simp [noRefusal]⟩,
    ⟨by simp [dismissal, witness], by simp [dismissal]⟩, ?_⟩, ?_⟩
  · intro c ⟨h, h'⟩
    cases h' ; rcases h with h | h <;> cases h
  · exact unsettled_of_order_ne (by simp [noRefusal, dismissal, framework, fbihLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- The first limb alone, with 'odbiti' in its narrow sense (a refusal on the merits only). -/
def noRefusalOnMerits : Norm Situation Conduct :=
  { noRefusal with deontic := .duty fun _ c => c ≠ .refuse }

/-- If the state law forbade only a refusal on the merits and its second limb asked nothing after the dismissal, nothing would collide. Not the
reading taken: the FBiH law itself uses the two words for one failure (čl. 54 st. 3 'odbiti', čl. 81 st. 2 'odbacivanju', both for
defects not put right), and the second limb would be empty. -/
theorem no_collision_if_only_merits (s : Situation) : ¬ Collide noRefusalOnMerits dismissal s :=
  fun h => h.2.2 .dismiss ⟨by simp, rfl⟩

/-- The state norm if an application were orderly only once the tax number is there. -/
def noRefusalWithNumber : Norm Situation Conduct :=
  { noRefusal with scope := fun s => noRefusal.scope s ∧ s.numberSent = true }

/-- If the number were part of an orderly application, the two norms would never meet. Not the reading taken: the court gets the number
(state čl. 17 st. 3; FBiH čl. 74 st. 1), after the application is received. -/
theorem no_collision_if_number_makes_orderly (s : Situation) : ¬ Collide noRefusalWithNumber dismissal s := by
  intro h
  have h1 := h.1.1.2
  have h2 := h.2.1.1.2.2.2.1
  rw [h2] at h1
  cases h1

/-- The FBiH norm if čl. 1 ('u skladu sa Okvirnim zakonom') were a clause that gives way. -/
def dismissalYielding : Norm Situation Conduct :=
  { dismissal with yields := fun src => src.act = "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini" }

/-- Then the state law would prevail by an express clause. Not the reading taken: čl. 1 names the law's basis and has no words that set its own
articles aside. -/
theorem settled_if_clause_yields : Settled noRefusal dismissalYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, noRefusal, dismissalYielding, dismissal, framework, fbihLaw])
  | posterior => exact absurd h.1 (by simp [SameOrder, noRefusal, dismissalYielding, dismissal, framework, fbihLaw])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, noRefusal, dismissalYielding, dismissal, framework, fbihLaw])
    · exact absurd h.1 (by simp [dismissalYielding, dismissal, fbihLaw])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3906CrossCheck
