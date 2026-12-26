import BihLaw.Defeasible

/-!
# BIH-3133: release of a child whose other parent is a citizen of the Federation and agrees: not among the cases (Zakon o državljanstvu RS čl. 22 st. 1 tač. v) vs citizenship ends (Zakon o državljanstvu BiH čl. 22 st. 1 tač. c)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 22 st. 1: 'Djetetu mlađem od 18 godina koje je steklo ili kojem je zagarantovano državljanstvo druge države i koje još uvijek živi na teritoriji Republike Srpske, prestaje
  državljanstvo Republike Srpske otpustom na zahtjev: a) oba roditelja čije je državljanstvo Republike Srpske prestalo otpustom, b) jednog roditelja čije je državljanstvo Republike
  Srpske prestalo otpustom, ako drugi roditelj nije živ ili su mu oduzeta roditeljska prava, ili je strani državljanin ili lice bez državljanstva, v) jednog roditelja, koji izvršava
  roditeljske dužnosti i čije je državljanstvo Republike Srpske prestalo otpustom, a drugi roditelj, koji je državljanin Republike Srpske, saglasan je, g) usvojioca …'. St. 2: 'Ako je
  dijete starije od 14 godina, potreban je njegov pristanak u slučajevima navedenim u stavu 1. ovog člana.'
* State law čl. 22 st. 1: the same child, living in BiH, 'prestaje državljanstvo BiH otpustom na zahtjev: … c) jednog roditelja, koji izvršava roditeljske dužnosti i čije
  državljanstvo BiH je izgubljeno otpustom a drugi roditelj, koji je državljanin Bosne i Hercegovine, se slaže'. St. 2: over 14 the child agrees 'u slučajevima iz tač. a), b) i c)'.

**A citizen of the Federation** is a citizen of BiH (state law čl. 2 st. 1), so tač. c of the state law takes that parent and tač. v of the RS law does not. Nor is that parent a 'strani
državljanin' for tač. b. The same holds for a citizen of BiH living in Brčko who has declared no entity citizenship (state law čl. 30 st. 2; `conflict_without_entity`).

**The RS list is closed.** It names on whose request citizenship ends and who must agree; the ministry refuses the rest with reasons (čl. 32 st. 1). Unlike in the twin BIH-2329, no
rulebook repeats the words. Read as satisfied by a parent who is a citizen of BiH, nothing collides here (`apart_if_read_with_state_law`); the words 'državljanin Republike Srpske' speak against
it.

**A second difference**, not in the claim: the RS law asks for the consent of a child over 14 in every case, the state law not where an adopter asks (`conflict_adopted_child`).

**No statelessness.** RS law čl. 18 and state law čl. 17 bar the end of citizenship if the child is left with none. The state norm carries it as an exception; the child of the witness
already has another citizenship.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the child's citizenship ends by release. The RS ruling ends both citizenships (RS law čl. 2 st. 2, state law čl. 27).
-/

namespace BihLaw.Findings.Bih3133

open BihLaw

/-- The other parent, where one parent asks. -/
inductive OtherParent where
  | citizenOfRepublikaSrpska
  | citizenOfFederation
  /-- a citizen of BiH without a declared entity citizenship (state law čl. 30 st. 2) -/
  | citizenWithoutEntity
  | foreignOrStateless
  | deadOrWithoutParentalRights
  deriving DecidableEq, Repr

inductive Request where
  /-- both parents, released themselves -/
  | bothReleased
  /-- one parent, released, who performs the parental duties (asked for by RS tač. v and state tač. c only; left out of the model for tač. b, in both laws alike); the other parent, and
  whether they agree -/
  | oneReleased (other : OtherParent) (agrees : Bool)
  /-- a released adopter by full adoption -/
  | adopterReleased
  /-- anyone else -/
  | other
  deriving DecidableEq, Repr

/-- A child who is a citizen of Republika Srpska and lives there. Those who ask were citizens of Republika Srpska. -/
structure Child where
  under18 : Bool
  over14 : Bool
  /-- the child agrees -/
  consents : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  request : Request
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The child's own conditions but for consent, the same in both laws. -/
def ChildReady (c : Child) : Prop :=
  c.under18 = true ∧ (c.holdsForeign = true ∨ c.guaranteedForeign = true)

/-- The four cases, `consenting` saying who is the parent of RS tač. v and state tač. c. -/
def Listed (consenting : OtherParent → Prop) : Request → Prop
  | .bothReleased => True
  | .oneReleased o agrees => o = .foreignOrStateless ∨ o = .deadOrWithoutParentalRights ∨ (consenting o ∧ agrees = true)
  | .adopterReleased => True
  | .other => False

def CitizenOfBih (o : OtherParent) : Prop := o = .citizenOfRepublikaSrpska ∨ o = .citizenOfFederation ∨ o = .citizenWithoutEntity

/-- State law čl. 22 (quoted above). Conditions encoded: under 18; another citizenship acquired or guaranteed; one of tač. a to d; over 14 the child's consent, except where an adopter
asks. Exception: čl. 17. Compliant: citizenship ends by release. -/
def state : Norm Child Bool :=
  { source := stateLaw "čl. 22 st. 1 tač. c"
    scope := fun c => ChildReady c ∧ (c.over14 = true → c.request ≠ .adopterReleased → c.consents = true) ∧ Listed CitizenOfBih c.request
    exceptions := [{ source := stateLaw "čl. 17", holds := fun c => c.holdsForeign = false }]
    deontic := .duty fun _ ends => ends = true }

/-- RS law čl. 22 (quoted above), `consenting` for the parent of tač. v. Scope: every request for the release of such a child. Compliant: released only in the listed cases, over 14 with
the child's consent. -/
def rsWith (consenting : OtherParent → Prop) : Norm Child Bool :=
  { source := rsLaw "čl. 22 st. 1 tač. v"
    scope := fun _ => True
    deontic := .duty fun c ends => ends = true → ChildReady c ∧ (c.over14 = true → c.consents = true) ∧ Listed consenting c.request }

/-- As written: a parent who is a citizen of Republika Srpska. -/
def rs : Norm Child Bool := rsWith fun o => o = .citizenOfRepublikaSrpska

/-- A child of ten in Trebinje with Serbian citizenship. The father, released and now a citizen of Serbia, asks; the other parent, `o`, agrees. -/
def child (o : OtherParent) : Child := ⟨true, false, false, true, false, .oneReleased o true⟩

theorem not_stateless {c : Child} (h : c.holdsForeign = true) : ∀ e ∈ state.exceptions, ¬ e.holds c := by
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans hh)
  | tail _ h' => cases h'

theorem collide {o : OtherParent} (h : o = .citizenOfFederation ∨ o = .citizenWithoutEntity) : Collide state rs (child o) := by
  refine ⟨⟨⟨⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h, Or.inr (Or.inr ⟨Or.inr h, rfl⟩)⟩, not_stateless rfl⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro ends ⟨h₁, h₂⟩
  have hl := (h₂ h₁).2.2
  rcases h with rfl | rfl <;> rcases hl with hl | hl | hl
  all_goals first | exact OtherParent.noConfusion hl | exact OtherParent.noConfusion hl.1

/-- Witness: the mother is a citizen of the Federation. By the state law the child's citizenship ends on the father's request; by the RS law the request is refused. -/
theorem conflict : GenuineConflict state rs :=
  ⟨child .citizenOfFederation, collide (Or.inl rfl), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same where the mother has declared no entity citizenship. -/
theorem conflict_without_entity : GenuineConflictAt state rs (child .citizenWithoutEntity) :=
  ⟨collide (Or.inr rfl), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A child of fifteen who does not agree, on the request of a released adopter: by the state law citizenship ends, by the RS law it does not. -/
theorem conflict_adopted_child : GenuineConflictAt state rs ⟨true, true, false, true, false, .adopterReleased⟩ :=
  ⟨⟨⟨⟨⟨rfl, Or.inl rfl⟩, fun _ h => absurd rfl h, trivial⟩, not_stateless rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h₁, h₂⟩ => Bool.noConfusion ((h₂ h₁).2.1 rfl)⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where neither such parent has to agree nor an adopter asks, the laws agree. -/
theorem apart_otherwise (c : Child) (ha : c.request ≠ .adopterReleased)
    (h : ∀ b, c.request ≠ .oneReleased .citizenOfFederation b ∧ c.request ≠ .oneReleased .citizenWithoutEntity b) : ¬ Collide state rs c := by
  intro ⟨hs, _, hc⟩
  refine hc true ⟨rfl, fun _ => ⟨hs.1.1, fun ho => hs.1.2.1 ho ha, ?_⟩⟩
  have hl := hs.1.2.2
  revert hl h
  cases c.request with
  | bothReleased => exact fun _ _ => trivial
  | adopterReleased => exact fun _ _ => trivial
  | other => exact fun _ hl => hl
  | oneReleased o b =>
    intro h hl
    rcases hl with hl | hl | ⟨hl | hl | hl, hb⟩
    · exact Or.inl hl
    · exact Or.inr (Or.inl hl)
    · exact Or.inr (Or.inr ⟨hl, hb⟩)
    · exact absurd (by rw [hl]) (h b).1
    · exact absurd (by rw [hl]) (h b).2

/-- The RS law read with the state law's words for the other parent (**not** taken). -/
theorem apart_if_read_with_state_law (c : Child) (ha : c.request ≠ .adopterReleased) : ¬ Collide state (rsWith CitizenOfBih) c :=
  fun ⟨hs, _, hc⟩ => hc true ⟨rfl, fun _ => ⟨hs.1.1, fun ho => hs.1.2.1 ho ha, hs.1.2.2⟩⟩

end BihLaw.Findings.Bih3133
