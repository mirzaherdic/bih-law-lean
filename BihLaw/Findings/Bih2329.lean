import BihLaw.Defeasible

/-!
# BIH-2329: release of a child whose other parent is a citizen of Republika Srpska and agrees: not among the cases (FBiH Zakon o državljanstvu čl. 21 st. 1 tač. c) vs citizenship ends (Zakon o državljanstvu BiH čl. 22 st. 1 tač. c)

Drafted in MH-1758, reread and completed in MH-2156. Federal law 34/16; rulebook 85/16, 38/22, 26/25; state law in the official consolidated text 22/16.

* Federal law čl. 21 st. 1: 'Djetetu mlađem od 18 godina koje je steklo ili kojem je zagarantirano sticanje državljanstva druge države i koje još živi na teritoriji Federacije prestaje
  državljanstvo Federacije otpustom, na zahtjev: a) oba roditelja čije je državljanstvo Federacije prestalo otpustom ili b) jednog roditelja čije je državljanstvo Federacije prestalo
  otpustom, ako drugi roditelj nije živ ili mu je oduzeto roditeljsko staranje ili je stranac ili lice bez državljanstva ili c) jednog roditelja koji izvršava roditeljske dužnosti i čije
  je državljanstvo Federacije prestalo otpustom, a drugi roditelj koji je državljanin Federacije se s tim složi ili d) usvojioca …'. St. 2: over 14 the child agrees in writing.
* Rulebook čl. 69 st. 2: the request is granted or refused depending on 'ispunjenja uvjeta utvrđenih u članu 20. ili članu 21.'; čl. 36 st. 2 tač. c asks for the statement of
  'drugog roditelja koji je državljanin Federacije'.
* State law čl. 22 st. 1: the same child, living in BiH, 'prestaje državljanstvo BiH otpustom na zahtjev: … c) jednog roditelja, koji izvršava roditeljske dužnosti i čije
  državljanstvo BiH je izgubljeno otpustom a drugi roditelj, koji je državljanin Bosne i Hercegovine, se slaže'. St. 2: over 14 the child agrees.

**A citizen of Republika Srpska** is a citizen of BiH (state law čl. 2 st. 1), so tač. c of the state law takes that parent and tač. c of the federal law does not. Nor is that parent a
'stranac' for tač. b. The same holds for a citizen of BiH living in Brčko who has declared no entity citizenship (state law čl. 30 st. 2; `conflict_without_entity`).

**No statelessness.** Čl. 17 of both laws bars the end of citizenship if the child is left with none. The state norm carries it as an exception; the child of the witness
already has another citizenship.

**The federal list is closed.** It names who may ask and who must agree, and the rulebook refuses the rest. Read as satisfied by a parent who is a citizen of BiH, nothing collides
(`apart_if_read_with_state_law`); the words 'državljanin Federacije', repeated in the rulebook, speak against it.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the child's citizenship ends by release. The federal ruling ends both citizenships (federal law čl. 2 st. 2, state law čl. 27).
-/

namespace BihLaw.Findings.Bih2329

open BihLaw

/-- The other parent, where one parent asks. -/
inductive OtherParent where
  | citizenOfFederation
  | citizenOfRepublikaSrpska
  /-- a citizen of BiH without a declared entity citizenship (state law čl. 30 st. 2) -/
  | citizenWithoutEntity
  | foreignOrStateless
  | deadOrWithoutParentalCare
  deriving DecidableEq, Repr

inductive Request where
  /-- both parents, released themselves -/
  | bothReleased
  /-- one parent, released, who performs the parental duties (asked for by tač. c only; left out of the model for tač. b, in both laws alike); the other parent, and whether they agree -/
  | oneReleased (other : OtherParent) (agrees : Bool)
  /-- a released adopter by full adoption -/
  | adopterReleased
  /-- anyone else -/
  | other
  deriving DecidableEq, Repr

/-- A child who is a citizen of the Federation and lives there. Those who ask were citizens of the Federation. -/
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

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The child's own conditions, the same in both laws; an adopted child is not asked. -/
def ChildReady (c : Child) : Prop :=
  c.under18 = true ∧ (c.holdsForeign = true ∨ c.guaranteedForeign = true) ∧
    (c.over14 = true → c.request ≠ .adopterReleased → c.consents = true)

/-- The four cases, `consenting` saying who is the parent of tač. c. -/
def Listed (consenting : OtherParent → Prop) : Request → Prop
  | .bothReleased => True
  | .oneReleased o agrees => o = .foreignOrStateless ∨ o = .deadOrWithoutParentalCare ∨ (consenting o ∧ agrees = true)
  | .adopterReleased => True
  | .other => False

def CitizenOfBih (o : OtherParent) : Prop := o = .citizenOfFederation ∨ o = .citizenOfRepublikaSrpska ∨ o = .citizenWithoutEntity

/-- State law čl. 22 (quoted above). Conditions encoded: under 18; another citizenship acquired or guaranteed; one of tač. a to d; the child's consent. Exception: čl. 17.
Compliant: citizenship ends by release. -/
def state : Norm Child Bool :=
  { source := stateLaw "čl. 22 st. 1 tač. c"
    scope := fun c => ChildReady c ∧ Listed CitizenOfBih c.request
    exceptions := [{ source := stateLaw "čl. 17", holds := fun c => c.holdsForeign = false }]
    deontic := .duty fun _ ends => ends = true }

/-- Federal law čl. 21 with rulebook čl. 69 st. 2 (quoted above), `consenting` for the parent of tač. c. Scope: every request for the release of such a child. Compliant: released
only in the listed cases. -/
def federalWith (consenting : OtherParent → Prop) : Norm Child Bool :=
  { source := federalLaw "čl. 21 st. 1 tač. c"
    scope := fun _ => True
    deontic := .duty fun c ends => ends = true → ChildReady c ∧ Listed consenting c.request }

/-- As written: a parent who is a citizen of the Federation. -/
def federal : Norm Child Bool := federalWith fun o => o = .citizenOfFederation

/-- A child of ten in Mostar with Croatian citizenship. The father, released and now a citizen of Croatia, asks; the other parent, `o`, agrees. -/
def child (o : OtherParent) : Child := ⟨true, false, false, true, false, .oneReleased o true⟩

theorem ready (o : OtherParent) : ChildReady (child o) := ⟨rfl, Or.inl rfl, fun h => Bool.noConfusion h⟩

theorem collide {o : OtherParent} (h : o = .citizenOfRepublikaSrpska ∨ o = .citizenWithoutEntity) : Collide state federal (child o) := by
  refine ⟨⟨⟨ready o, Or.inr (Or.inr ⟨Or.inr h, rfl⟩)⟩, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'
  · intro ends ⟨h₁, h₂⟩
    have hl := (h₂ h₁).2
    rcases h with rfl | rfl <;> rcases hl with hl | hl | hl
    all_goals first | exact OtherParent.noConfusion hl | exact OtherParent.noConfusion hl.1

/-- Witness: the mother is a citizen of Republika Srpska. By the state law the child's citizenship ends on the father's request; by the federal law the request is refused. -/
theorem conflict : GenuineConflict state federal :=
  ⟨child .citizenOfRepublikaSrpska, collide (Or.inl rfl), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same where the mother has declared no entity citizenship. -/
theorem conflict_without_entity : GenuineConflictAt state federal (child .citizenWithoutEntity) :=
  ⟨collide (Or.inr rfl), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where no such parent has to agree, the laws agree. -/
theorem apart_otherwise (c : Child) (h : ∀ b, c.request ≠ .oneReleased .citizenOfRepublikaSrpska b ∧ c.request ≠ .oneReleased .citizenWithoutEntity b) :
    ¬ Collide state federal c := by
  intro ⟨hs, _, hc⟩
  refine hc true ⟨rfl, fun _ => ⟨hs.1.1, ?_⟩⟩
  have hl := hs.1.2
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

/-- The federal law read with the state law's words (**not** taken). -/
theorem apart_if_read_with_state_law (c : Child) : ¬ Collide state (federalWith CitizenOfBih) c :=
  fun ⟨hs, _, hc⟩ => hc true ⟨rfl, fun _ => hs.1⟩

end BihLaw.Findings.Bih2329
