import BihLaw.Defeasible

/-!
# BIH-2066: a company passing on undeveloped town building land the municipality declined (FBiH Zakon o građevinskom zemljištu čl. 25 st. 2 with čl. 43, čl. 18)

* Čl. 43: 'Na neizgrađenom građevinskom zemljištu koje koriste privredno društvo i druga pravna lica, shodno se primjenjuju čl. 21., 24., 25. i
  42. ovog zakona.' Čl. 25 st. 2: 'Ukoliko općinsko vijeće ne prihvati ponudu iz prethodnog stava, raniji vlasnik može prenijeti pravo korištenja
  na treća lica ali ne po nižoj cijeni od one koja je ponuđena općini.'
* Čl. 18 st. 1: 'Privredno društvo i drugo pravno lice može prenijeti neizgrađeno gradsko građevinsko zemljište radi privođenja trajnoj namjeni
  predviđenoj odgovarajućim planom …, samo na općinu.'

Formalized in MH-1492.

**One thing passes.** Čl. 18 speaks of the land, čl. 25 of the right of use. The company has only a right of use of state-owned land, and the penal
rule for čl. 18 says so: 'ako kao korisnik … prenese korištenje tog zemljišta na drugo lice protivno odredbi člana 18.' (čl. 85 st. 1 item 1).

**The reading the result rests on.** Čl. 43 applies čl. 25 whole. 'Shodno' may mean less: čl. 25 without its st. 2, because čl. 18 already says to whom a
company may transfer. Then nothing collides (`no_collision_without_st2`). For the reading taken: čl. 43 names čl. 25 without leaving out a
paragraph, and without st. 2 a company whose offer was declined could pass the land to nobody.

**Priority.** One act, no clause. The conditions cross: čl. 18 covers a transfer for the permanent purpose, offered or not; čl. 25 st. 2 with čl. 43
covers a transfer after a declined offer, for whatever use (a neighbour who goes on farming it). If only transfers for the permanent purpose are compared,
the declined offer makes čl. 25 st. 2 the special rule (`settled_if_purpose_given`); but purpose is no alternative that čl. 25 lists, it is a condition
of čl. 18, so the articles are compared as written.
-/

namespace BihLaw.Findings.Bih2066

/-- A transfer of the use of undeveloped state-owned town building land. -/
structure Case where
  /-- 'privredno društvo i drugo pravno lice' -/
  legalPerson : Bool
  /-- 'radi privođenja trajnoj namjeni predviđenoj odgovarajućim planom' -/
  forPermanentPurpose : Bool
  /-- the land was offered to the municipality and the council did not accept -/
  offerDeclined : Bool
  /-- the price at which it was offered, KM -/
  offeredPrice : Nat
  /-- the Zakon o stvarnim pravima is applied already -/
  realRightsLawApplies : Bool
  deriving Repr

inductive Acquirer where
  | municipality
  | thirdPerson
  deriving DecidableEq, Repr

structure Transfer where
  to : Acquirer
  /-- KM -/
  price : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- Zakon o stvarnim pravima (66/13) čl. 371 st. 3: "U slučaju kolizije odredbi ovog zakona sa odredbama drugog propisa primjenjivat
će se odredbe ovog zakona." Applied from six months after its entry into force (čl. 374). From then on that law decides the matter;
the exception stands in both norms alike. -/
def realRightsLaw : Exception Case :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o stvarnim pravima",
                gazette := "Službene novine Federacije BiH 66/13, 100/13, 32/19 (presuda Ustavnog suda FBiH)", article := "čl. 371 st. 3" }
    holds := fun s => s.realRightsLawApplies = true }

/-- Čl. 25 st. 2, applied to companies by čl. 43 (quoted above). Conditions: a legal person using undeveloped land; the council declined the offer. -/
def afterDeclined : Norm Case Transfer :=
  { source := src "čl. 25 st. 2 (čl. 43)"
    scope := fun s => s.legalPerson = true ∧ s.offerDeclined = true
    exceptions := [realRightsLaw]
    deontic := .permission fun s t => t.to = .thirdPerson ∧ s.offeredPrice ≤ t.price }

/-- Čl. 18 st. 1 (quoted above). Conditions: a legal person; undeveloped land; a transfer for the permanent purpose. The limit of the fee in
st. 2 is not needed. -/
def onlyMunicipality : Norm Case Transfer :=
  { source := src "čl. 18 st. 1"
    scope := fun s => s.legalPerson = true ∧ s.forPermanentPurpose = true
    exceptions := [realRightsLaw]
    deontic := .duty fun _ t => t.to = .municipality }

/-- A company whose offer at 50.000 KM was declined passes the land to a builder, before the Zakon o stvarnim pravima. -/
def witness : Case := ⟨true, true, true, 50000, false⟩

theorem notDefeated {s : Case} (h : s.realRightsLawApplies = false) : ∀ e ∈ [realRightsLaw], ¬ e.holds s := by
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  exact Bool.noConfusion (h.symm.trans hh)

theorem clash (s : Case) : Deontic.Clash afterDeclined.deontic onlyMunicipality.deontic s :=
  ⟨⟨.thirdPerson, s.offeredPrice⟩, ⟨rfl, Nat.le_refl _⟩, fun h => Acquirer.noConfusion h⟩

theorem collide : Collide afterDeclined onlyMunicipality witness :=
  ⟨⟨⟨rfl, rfl⟩, notDefeated rfl⟩, ⟨⟨rfl, rfl⟩, notDefeated rfl⟩, clash witness⟩

/-- The witness in words: a company offers the municipality the undeveloped land it uses for 50.000 KM; the council declines; the company passes
its right for the same price to a builder who will build what the plan foresees. Čl. 25 st. 2 with čl. 43 allows it, čl. 18 st. 1 allows a
transfer for that purpose to the municipality only. One act, crossing conditions, no clause of priority. -/
theorem conflict : GenuineConflict afterDeclined onlyMunicipality :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, false, true, 50000, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := ⟨true, true, false, 50000, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Once the Zakon o stvarnim pravima is applied the pair no longer decides anything. -/
theorem no_collision_later (s : Case) (h : s.realRightsLawApplies = true) : ¬ Collide afterDeclined onlyMunicipality s :=
  not_collide_of_defeated_left ⟨realRightsLaw, List.mem_singleton.mpr rfl, h⟩

/-- The other reading of 'shodno': čl. 43 takes over čl. 25 without st. 2, which then governs former owners only. -/
def formerOwnersOnly : Norm Case Transfer :=
  { afterDeclined with scope := fun s => s.legalPerson = false ∧ s.offerDeclined = true }

theorem no_collision_without_st2 (s : Case) : ¬ Collide formerOwnersOnly onlyMunicipality s :=
  fun h => Bool.noConfusion (h.1.1.1.symm.trans h.2.1.1.1)

/-- Only transfers for the permanent purpose compared. -/
def declinedForPurpose : Norm Case Transfer :=
  { afterDeclined with scope := fun s => (s.legalPerson = true ∧ s.forPermanentPurpose = true) ∧ s.offerDeclined = true }

theorem settled_if_purpose_given : Settled declinedForPurpose onlyMunicipality :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, true, false, 50000, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2066
