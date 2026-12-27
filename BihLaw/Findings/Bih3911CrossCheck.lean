import BihLaw.Defeasible

/-!
# BIH-3911, blind cross-check (MH-2607)

Independent second formalization, from the claim and the corpus text only. The founder of a company with its seat in Republika Srpska
wants to hand the application for registration to a registration court. The state framework law allows any registration court; the RS law
has the application filed with the Agency (APIF).
-/

namespace BihLaw.Findings.Bih3911CrossCheck

/-- The state framework law, at the article given. -/
def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 42/04"
    article }

/-- The RS registration law, at the article given. -/
def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj"
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26"
    article }

/-- The part of the country a seat or a court is in (state čl. 2 st. 1). -/
inductive Part where
  | fbih | rs | brcko
  deriving DecidableEq

/-- One application for registration. -/
structure Situation where
  /-- the seat of the subject to be registered -/
  seat : Part
  /-- state čl. 3 tač. f, čl. 5: a company, cooperative or other legal person founded for profit -/
  businessForProfit : Bool
  /-- RS čl. 2 tač. b, čl. 4: a company or another subject whose entry this law or a special RS law orders -/
  rsSubject : Bool

/-- Where the application is handed in. -/
inductive Filing where
  /-- a registration court (state čl. 3 tač. b), in the part of the country given -/
  | court (inPart : Part)
  /-- the Agency or its units, directly, by post or electronically (RS čl. 6 st. 1, čl. 7 st. 1; the e-application of čl. 6 st. 3 too) -/
  | agency
  deriving DecidableEq

/-- State čl. 7 st. 4: 'Prijava za registraciju subjekta upisa može se predati bilo kojem registarskom sudu, nezavisno od sjedišta subjekta upisa.'
A court without jurisdiction sends it on. Čl. 17 st. 1 has the entities regulate the procedure 'poštujući odredbe iz člana 7. stava 4. ovog
zakona'. Condition: a subject of registration under this law, wherever its seat (čl. 2). -/
def anyCourt : Norm Situation Filing where
  source := framework "čl. 7 st. 4, čl. 17 st. 1"
  enacted := 20040918
  scope s := s.businessForProfit = true
  deontic := .permission fun _ c => ∃ p, c = .court p

/-- RS čl. 6 st. 1: 'Postupak registracije pokreće se podnošenjem prijave Agenciji ili njenim organizacionim jedinicama, nezavisno od sjedišta
subjekta upisa.' Čl. 7 st. 1: 'Prijava se podnosi Agenciji neposredno, poštom ili elektronskim putem.' Čl. 9 st. 1: the Agency passes it to
the court. Conditions: a subject of the RS register (čl. 1, 2 tač. a, b, g), so with its seat in RS. The indicative orders the way of filing. -/
def withAgency : Norm Situation Filing where
  source := rsLaw "čl. 6 st. 1, čl. 7 st. 1"
  scope s := s.seat = .rs ∧ s.rsSubject = true
  deontic := .duty fun _ c => c = .agency

/-- A limited liability company to be founded in Banja Luka. -/
def witness : Situation := { seat := .rs, businessForProfit := true, rsSubject := true }

/-- **The conflict.** The company is a subject of registration under both laws. The state law allows its founder to hand the application to the
registration court; the RS law has it filed with the Agency, and only that starts the procedure. The laws are of different legal orders
and neither gives way by a clause. -/
theorem conflict : GenuineConflict anyCourt withAgency := by
  refine ⟨witness, ⟨⟨by simp [anyCourt, witness], by simp [anyCourt]⟩,
    ⟨by simp [withAgency, witness], by simp [withAgency]⟩, .court .rs, ⟨.rs, rfl⟩, ?_⟩, ?_⟩
  · intro h; cases h
  · exact unsettled_of_order_ne (by simp [anyCourt, withAgency, framework, rsLaw]) (fun h => h) (fun h => h)

/-- The collision does not need a court of another entity or of RS in particular: every registration court will do. -/
theorem every_court_collides (p : Part) :
    (∃ q, Filing.court p = .court q) ∧ ¬ (Filing.court p = .agency) :=
  ⟨⟨p, rfl⟩, fun h => by cases h⟩

/-! ## Control -/

/-- The RS norm if it only added the Agency to the courts. -/
def agencyToo : Norm Situation Filing :=
  { withAgency with deontic := .permission fun _ c => c = .agency }

/-- Then nothing would collide. Not the reading taken: čl. 6 st. 1 says what starts the procedure, čl. 7 st. 2 counts time from the day the Agency
received the application, čl. 8 and 9 know only the Agency as its recipient. -/
theorem no_collision_if_agency_is_an_addition (s : Situation) : ¬ Collide anyCourt agencyToo s :=
  fun h => h.2.2

end BihLaw.Findings.Bih3911CrossCheck
