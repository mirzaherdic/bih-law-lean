import BihLaw.Defeasible

/-!
# BIH-3756: the prosecutor orders a suspect's letters seized (RS Zakon o krivičnom postupku čl. 131 st. 4) vs the secrecy of letters may be departed from only on a court decision (Ustav Republike Srpske čl. 22 st. 2)

Formalized in MH-2479. This module also holds the sources and the two lemmas on rank that `Bih3757` to `Bih3763` use.

**The code** ("ZKP"), čl. 131:
* st. 1, 2: letters, telegrams and other items sent to or by a suspect or accused, held by a postal or telecommunications undertaking, may be seized 'ако постоје околности због којих се са основом може очекивати да ће ове пошиљке послужити као
  доказ у поступку'.
* st. 3: the order is the judge's. St. 4: 'Наредбу за привремено одузимање пошиљки може издати и тужилац, ако постоји опасност од одгађања, с тим да о њеном потврђивању одлучује судија за претходни поступак у року од 48 часова од привременог
  одузимања пошиљки.' St. 5: without confirmation the items are no evidence.
* st. 6: the measures do not apply to items between the suspect and counsel (an `Exception`).
* st. 9: 'Издате пошиљке отвара тужилац у присуству два свједока': nothing says that confirmation must come first. Compare čl. 137 st. 2 on telecommunications data, which stay sealed until the court's order.

**The Constitution**, čl. 22: st. 1 'Sloboda i tajnost dopisivanja i drugih oblika opštenja su nepovredivi.' St. 2 'Zakonom se može propisati da se samo na osnovu odluke suda može odstupiti od načela nepovredivosti slobode i tajnosti dopisivanja …,
ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike.' St. 2 speaks of what a law may lay down, but st. 1 binds everyone, rights are exercised directly on the basis of the Constitution (čl. 49 st. 1) and may not
be limited (čl. 48 st. 1); so a departure without a court decision stays forbidden.

**Readings** (`Reading`):
* `.beforehand`, the theorem's: 'na osnovu odluke suda' means a decision that exists when the letters are taken. The Constitution writes an exception for urgent cases where it wants one (detention, čl. 15 st. 4; search, čl. 24 st. 3); čl. 22 has none.
* `.confirmation`: a later confirmation is enough. Then a confirmed seizure collides with nothing (`no_collision_if_confirmed`), but one the judge refuses to confirm still does (`conflict_if_refused`).
* `.convention`: čl. 49 st. 5 and 6 (one sentence in the source) has čl. 22 exercised 'u skladu sa odgovarajućim odredbama članova 8. do 11 … Evropske konvencije', and čl. 8 st. 2 asks for a law and necessity, not for a court. If that replaced the
  court decision, nothing would collide (`no_collision_if_convention_standard`). Not taken: the Convention is no ground for limiting wider rights (Convention čl. 53), and čl. 49 st. 3 prefers the rule more favourable to the individual.

**Priority.** Čl. 108 st. 1: 'Zakoni … moraju biti u saglasnosti sa Ustavom.' The Constitution is applied (`constitution_prevails`); that names the rule and does not cure the law.
-/

namespace BihLaw.Findings.Bih3756

/-! ## Shared by BIH-3756 to 3763 -/

/-- The RS code of criminal procedure, as consolidated in `corpus/`. -/
def zkpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The Constitution of Republika Srpska. -/
def ustavSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05", article }

/-- A law and the Constitution, neither giving way to the other: no reconciling rule decides. -/
theorem unsettled {S C : Type} {law const : Norm S C} (hl : law.source.rank = .law) (hc : const.source.rank = .constitution)
    (hyl : ¬ law.yields const.source) (hyc : ¬ const.yields law.source) : ¬ Settled law const ∧ ¬ Settled const law :=
  unsettled_of_rank_ne (by rw [hl, hc]; exact fun h => Rank.noConfusion h) hyl hyc

/-- In one legal order the Constitution is the norm to apply. -/
theorem prevails {S C : Type} {law const : Norm S C} {s : S} (hj : const.source.jurisdiction = law.source.jurisdiction)
    (hl : law.source.rank = .law) (hc : const.source.rank = .constitution) (hyc : ¬ const.yields law.source)
    (hol : ¬ law.outranks const.source) (ac : const.applies s) (al : law.applies s) : Prevails const law s :=
  (superior_beats_posterior hj (by rw [hl, hc]; decide) hyc hol ac al).2

/-! ## BIH-3756 -/

/-- Letters of a suspect that the prosecutor would like to have seized. -/
structure Mail where
  /-- sent to or by the suspect or accused, and held by a postal or telecommunications undertaking (st. 1) -/
  suspectsMailAtPost : Bool
  /-- circumstances give ground to expect that the items will serve as evidence (st. 2) -/
  expectedEvidence : Bool
  /-- there is a danger in delay (st. 4) -/
  dangerInDelay : Bool
  /-- exchanged between the suspect and counsel (st. 6) -/
  withCounsel : Bool
  /-- the seizure is necessary for the conduct of criminal proceedings (Constitution čl. 22 st. 2) -/
  necessary : Bool
  /-- a court has already decided on the seizure -/
  courtDecided : Bool
  /-- the judge will confirm the order within 48 hours (st. 4) -/
  confirmedLater : Bool
  deriving Repr

/-- Whether the prosecutor orders the seizure. -/
abbrev Seized := Bool

inductive Reading where
  | beforehand
  | confirmation
  | convention
  deriving Repr, DecidableEq

/-- What 'samo na osnovu odluke suda' asks for on each reading. -/
def Reading.basis : Reading → Mail → Prop
  | .beforehand, s => s.courtDecided = true
  | .confirmation, s => s.courtDecided = true ∨ s.confirmedLater = true
  | .convention, _ => True

/-- ZKP čl. 131 st. 4 with st. 1 and 2 (quoted above); st. 6 is an exception. Allowed: the prosecutor's order. -/
def prosecutorMay : Norm Mail Seized :=
  { source := zkpSource "čl. 131 st. 4"
    scope := fun s => s.suspectsMailAtPost = true ∧ s.expectedEvidence = true ∧ s.dangerInDelay = true
    exceptions := [{ source := zkpSource "čl. 131 st. 6", holds := fun s => s.withCounsel = true }]
    deontic := .permission fun _ c => c = true }

/-- Constitution čl. 22 (quoted above). It covers all correspondence, so there is no further condition. Compliant: no seizure, or one that is necessary and has the basis the reading asks for. -/
def secrecy (r : Reading) : Norm Mail Seized :=
  { source := ustavSource "čl. 22 st. 2"
    scope := fun _ => True
    deontic := .duty fun s c => c = true → s.necessary = true ∧ r.basis s }

/-- An urgent case; no judge has decided yet; the judge will confirm. -/
def witness : Mail := ⟨true, true, true, false, true, false, true⟩

/-- The same, but the judge will refuse to confirm. -/
def refused : Mail := ⟨true, true, true, false, true, false, false⟩

theorem may_applies (s : Mail) (h : s = witness ∨ s = refused) : prosecutorMay.applies s := by
  rcases h with rfl | rfl <;> exact ⟨⟨rfl, rfl, rfl⟩, by simp [prosecutorMay, witness, refused]⟩

theorem secrecy_applies (r : Reading) (s : Mail) : (secrecy r).applies s := Norm.applies_of_no_exceptions rfl trivial

/-- The witness in words: a letter to a person suspected of extortion lies at the post office and would be handed over within the hour; it is expected to hold the demand for money. No judge has been reached. The prosecutor orders its seizure.
ZKP čl. 131 st. 4 allows that. The Constitution allows a departure from the freedom and secrecy of letters only on the basis of a court decision, and there is none. -/
theorem conflict : GenuineConflict prosecutorMay (secrecy .beforehand) :=
  ⟨witness, ⟨may_applies _ (.inl rfl), secrecy_applies _ _, true, rfl, fun h => Bool.noConfusion (h rfl).2⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (secrecy .beforehand) prosecutorMay witness :=
  prevails rfl rfl rfl id id (secrecy_applies _ _) (may_applies _ (.inl rfl))

/-- Even if a later confirmation were enough: where the judge refuses it, the letters were taken and may have been opened (st. 9) without any court decision. -/
theorem conflict_if_refused : GenuineConflict prosecutorMay (secrecy .confirmation) :=
  ⟨refused, ⟨may_applies _ (.inr rfl), secrecy_applies _ _, true, rfl,
    fun h => (h rfl).2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩, unsettled rfl rfl id id⟩

/-! ## Controls -/

/-- A later confirmation, if it is enough, removes the collision for a necessary seizure. -/
theorem no_collision_if_confirmed (s : Mail) (hn : s.necessary = true) (hc : s.confirmedLater = true) : ¬ Collide prosecutorMay (secrecy .confirmation) s := by
  rintro ⟨_, _, c, _, h⟩
  exact h fun _ => ⟨hn, .inr hc⟩

/-- If the standard of the Convention's čl. 8 st. 2 replaced the court decision, a necessary seizure would collide with nothing. -/
theorem no_collision_if_convention_standard (s : Mail) (hn : s.necessary = true) : ¬ Collide prosecutorMay (secrecy .convention) s := by
  rintro ⟨_, _, c, _, h⟩
  exact h fun _ => ⟨hn, trivial⟩

/-- Where a court has decided first, nothing collides. -/
theorem no_collision_if_court_decided (s : Mail) (hn : s.necessary = true) (hc : s.courtDecided = true) : ¬ Collide prosecutorMay (secrecy .beforehand) s := by
  rintro ⟨_, _, c, _, h⟩
  exact h fun _ => ⟨hn, hc⟩

end BihLaw.Findings.Bih3756
