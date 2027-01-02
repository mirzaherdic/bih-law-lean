import BihLaw.Defeasible

/-!
# BIH-4052, cross-check (MH-3937)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

RS Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela, čl. 52 st. 5: the Agency itself evicts a
tenant who does not leave after the notice, within 72 hours. Ustav Republike Srpske čl. 24: the home is inviolable;
officials enter it against the holder's will on a court's order, or without one to catch an offender or save people and
property.
-/

namespace BihLaw.Findings.Bih4052CrossCheck

/-- Premises held by someone, when officials of the Agency want them vacated. -/
structure Situation where
  /-- 'Привремено одузета непокретна имовина' managed by the Agency (čl. 52 st. 1). -/
  temporarilyConfiscated : Bool
  /-- Let under a contract with the Agency (st. 1 to 3). -/
  leased : Bool
  /-- The Agency ended the lease and served the notice with the request to move out (st. 4). -/
  noticeWithRequest : Bool
  /-- 'по протеку отказног рока'. -/
  noticeExpired : Bool
  /-- 'закупац не поступи по захтјеву Агенције'. -/
  tenantStays : Bool
  /-- The premises are the home ('stan') of the person who holds them, or 'druge prostorije' (čl. 24 st. 2). -/
  homeOrPremises : Bool
  /-- The holder does not let the officials in ('protiv volje njihovog držaoca'). -/
  holderRefuses : Bool
  /-- A court has ordered entry into these premises ('na osnovu naloga suda', čl. 24 st. 2). -/
  orderToEnter : Bool
  /-- A court ruled on the temporary confiscation (čl. 18). It names the owner and the property, not the holder's home. -/
  confiscationRuling : Bool
  /-- Entry is necessary 'radi hvatanja učinioca krivičnog djela' (čl. 24 st. 3). -/
  catchingOffender : Bool
  /-- Entry is necessary 'radi spasavanja ljudi i imovine' (čl. 24 st. 3). -/
  savingPeopleOrProperty : Bool

/-- What the Agency's officials do. -/
structure Conduct where
  /-- The hour after the end of the notice at which the tenant is removed, if at all. -/
  evictedAtHour : Option Nat
  /-- They go into the premises against the holder's will. -/
  entersAgainstWill : Bool
  /-- They search them. Used only by the reading not taken. -/
  searches : Bool

def law : Source where
  jurisdiction := .rs
  rank := .law
  act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela"
  gazette := "Službeni glasnik Republike Srpske 65/18"
  article := "čl. 52 st. 5"

def ustav (article : String) : Source where
  jurisdiction := .rs
  rank := .constitution
  act := "Ustav Republike Srpske"
  gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11"
  article := article

/-- The eviction is carried out in time: 'најкасније у року од 72 часа од истека отказног рока'. -/
def InTime (c : Conduct) : Prop := ∃ h, c.evictedAtHour = some h ∧ h ≤ 72

/-- Čl. 52 st. 5: 'У случају да закупац не поступи по захтјеву Агенције из става 4. овог члана по протеку отказног рока,
исељење закупца непосредно спроводи Агенција, по потреби, уз асистенцију полицијских службеника …, а најкасније у року
од 72 часа од истека отказног рока.' 'Непосредно' and 'уз асистенцију' of the police: by its own force, with no court
asked. A holder who neither leaves nor opens cannot be removed without going in, which is a fact and not a word of the
article. -/
def eviction : Norm Situation Conduct where
  source := law
  enacted := 20180724
  scope := fun s => s.temporarilyConfiscated = true ∧ s.leased = true ∧ s.noticeWithRequest = true ∧
    s.noticeExpired = true ∧ s.tenantStays = true
  deontic := .duty fun s c => InTime c ∧ (s.holderRefuses = true → c.entersAgainstWill = true)

/-- Čl. 24 st. 2: 'Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u stan ili druge prostorije
protiv volje njihovog držaoca i izvršiti pretres.' -/
def courtOrder : Exception Situation where
  source := ustav "čl. 24 st. 2"
  holds := fun s => s.orderToEnter = true

/-- Čl. 24 st. 3: 'Službeno lice može, pod uslovima utvrđenim zakonom, ući u tuđi stan ili druge prostorije i bez odluke
suda izvršiti pretres ako je to neophodno radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine.' -/
def urgency : Exception Situation where
  source := ustav "čl. 24 st. 3"
  holds := fun s => s.catchingOffender = true ∨ s.savingPeopleOrProperty = true

/-- Čl. 24 st. 1: 'Stan je nepovrediv', with the two ways in that st. 2 and 3 open. 'Držalac' is whoever in fact holds the
premises, so also a tenant whose lease has ended. -/
def inviolable : Norm Situation Conduct where
  source := ustav "čl. 24 st. 1"
  scope := fun s => s.homeOrPremises = true ∧ s.holderRefuses = true
  exceptions := [courtOrder, urgency]
  deontic := .duty fun _ c => c.entersAgainstWill = false

/-- A person rents a flat from the Agency and lives there. It is temporarily confiscated from someone else. The Agency
ends the lease; the notice has run out; the tenant stays and lets nobody in. No court has ordered entry. The law gives the
Agency no way to ask for such an order (the code of criminal procedure, applied under čl. 3 st. 4, has orders to search
for evidence or persons only). Nobody is being caught or saved. -/
def witness : Situation where
  temporarilyConfiscated := true
  leased := true
  noticeWithRequest := true
  noticeExpired := true
  tenantStays := true
  homeOrPremises := true
  holderRefuses := true
  orderToEnter := false
  confiscationRuling := true
  catchingOffender := false
  savingPeopleOrProperty := false

theorem eviction_applies : eviction.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem inviolable_applies : inviolable.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  have : e = courtOrder ∨ e = urgency := by simpa [inviolable] using he
  rcases this with h | h <;> subst h <;> simp [courtOrder, urgency, witness]

/-- The Agency must remove the tenant within 72 hours and so go into their home against their will; the Constitution
closes the home to officials without a court's order. Ranks differ and neither text gives way. -/
theorem conflict : GenuineConflict eviction inviolable := by
  refine ⟨witness, ⟨eviction_applies, inviolable_applies, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨⟨_, h1⟩, h2⟩
  exact Bool.noConfusion ((h1 rfl).symm.trans h2)

/-- The Constitution is the norm to apply (čl. 108 st. 1). -/
theorem constitution_prevails : Prevails inviolable eviction witness :=
  (superior_beats_posterior (show SameOrder inviolable eviction from rfl) (by decide) id id inviolable_applies eviction_applies).2

/-! ## Controls -/

/-- With a court's order to enter, nothing collides. -/
theorem no_collision_with_order (s : Situation) (h : s.orderToEnter = true) : ¬ Collide eviction inviolable s :=
  not_collide_of_defeated_right ⟨courtOrder, List.Mem.head _, h⟩

/-- A tenant who lets the officials in: nothing collides. -/
theorem no_collision_if_let_in (s : Situation) (h : s.holderRefuses = false) : ¬ Collide eviction inviolable s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The reading not taken: the ruling on the temporary confiscation is the 'nalog suda'. Then every case of čl. 52 would be
covered. That ruling takes the property from the owner and says nothing of the later tenant or of entering their home. -/
theorem no_collision_if_ruling_is_order (s : Situation) (h : s.confiscationRuling = true) :
    ¬ Collide eviction
      { inviolable with exceptions := [{ courtOrder with holds := fun s => s.confiscationRuling = true }, urgency] } s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- The reading not taken: čl. 24 protects only from searches. Then an eviction without a search is free. But st. 1 makes
the home itself inviolable, and st. 2 names going in ('ući') before the search. -/
theorem no_clash_if_searches_only (s : Situation) :
    ¬ Collide eviction { inviolable with deontic := .duty fun _ c => c.searches = false } s :=
  fun hc => hc.2.2 ⟨some 1, true, false⟩ ⟨⟨⟨1, rfl, by decide⟩, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih4052CrossCheck
