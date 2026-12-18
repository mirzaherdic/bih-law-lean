import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0459: the monthly fee of the management board members of a health institution owned by Županija Posavska: fixed by the cantonal Minister of Health (ŽP Zakon o zdravstvenoj zaštiti čl. 40 st. 4) vs by the cantonal government on the minister's proposal (FBiH Zakon o zdravstvenoj zaštiti čl. 64 st. 12; for a municipal institution, st. 13)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). The minister's Odluka o utvrđivanju visine
naknade upravnih vijeća zdravstvenih ustanova u Županiji Posavskoj (Narodne novine Županije Posavske 4/23), adopted 'Na
temelju članka 40. stavak 4.', shows the cantonal norm applied; the collision is between the two laws. Formalized in
MH-591.

Dates. Cantonal čl. 40 st. 4 is the text of 6/03 (in force on the eighth day after the issue of 3 December 2003,
čl. 136): the amending laws replaced or edited only st. 2 (1/13 čl. 1, 13/19 čl. 11, 7/26 čl. 14) and st. 3 (7/26
čl. 14), each as one paragraph, so st. 4 kept its number and words
(`scripts/corpus/amendments/canton-posavski-zakon-o-zdravstvenoj-zastiti.json`). The federal čl. 64 st. 12–13 are the
text of 46/10. Both govern from the entry into force of 46/10 in 2010; the Odluka 4/23 applies from 1.4.2023.

The norms.
* Cantonal čl. 40 st. 4: 'Visinu nadoknade za rad članova Upravnog vijeća utvrđuje Županijski ministar zdravstva, a
  isplaćuje se iz sredstava zdravstvene ustanove.' St. 1: 'Zdravstvenom ustanovom upravlja Upravno vijeće.' St. 2 covers
  institutions 'u nadležnosti Županije, Grada, odnosno Općine'.
* Federal čl. 64 st. 12: 'Mjesečnu naknadu za rad predsjednika i članova upravnog odbora zdravstvenih ustanova iz stava
  4. ovog člana utvrđuje vlada kantona, na prijedlog kantonalnog ministra.' St. 4: 'Upravni odbor zdravstvene ustanove u
  svojini kantona …'. St. 13: the same for institutions 'iz stava 5.' (owned by a municipality) by 'opštinsko vijeće, na
  prijedlog opštinskog načelnika'. St. 14: the fees are paid from the institution's funds.

Does the federal allocation exclude a ministerial act? Yes, on its words: st. 12 gives the cantonal minister one role,
the proposal, and the act that fixes the fee to the cantonal government ('utvrđuje vlada kantona, na prijedlog
kantonalnog ministra'); st. 11–13 assign the same act, for each kind of owner, to a collegial body on a proposal. A fee
fixed by the minister alone is not fixed by the government on the minister's proposal, and the minister's decision is a
final act, not a proposal. Cantonal st. 4 assigns the same act to the minister, with no government and no proposal. Both
are read as competence norms naming the one body that fixes the fee (a duty on who fixes it), so the kind is
`duty_conflict` (it was recorded as a `permission_conflict`). The 'Upravno vijeće' of the cantonal law and the 'upravni
odbor' of the federal one are the same body, the board that manages the institution (cantonal čl. 40 st. 1, federal
čl. 64 st. 1). Where the two texts agree (the fee is paid from the institution's funds) nothing collides.

Which law binds. The federal law governs health care in the whole Federation (čl. 1) and st. 12 names institutions
owned by a canton. Health is a competence shared by the Federation and the cantons (FBiH Constitution čl. III.2 tač. b).
Cantonal čl. 40 st. 3 has board members appointed 'sukladno važećim propisima Federacije Bosne i Hercegovine', but
st. 4 on the fee has no such words, and the federal st. 12 has no proviso for cantonal law. `yields` stays unset on all
norms; no constitutional priority clause is encoded (`outranks` unset), as in MH-588's BIH-0458 and BIH-0461.

Modelling choices.
* Situation: a health institution in Županija Posavska, by owner (the Županija, a municipality or city, other); whether
  its board members' monthly fee is fixed. Conduct: the body that fixes it and who proposed it.
* Two legal orders, neither yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0459

open BihLaw

/-- Who owns a health institution in Županija Posavska. -/
inductive Owner where
  /-- The Županija (founded by its Assembly, cantonal čl. 34 st. 1): 'u svojini kantona' (federal čl. 64 st. 4). -/
  | canton
  /-- A municipality (cantonal čl. 34 st. 3): 'u svojini opštine' (federal čl. 64 st. 5). -/
  | municipality
  | other
  deriving DecidableEq, Repr

/-- A health institution of Županija Posavska whose board members' fee is to be fixed. -/
structure Board where
  owner : Owner
  /-- The monthly fee of the board members is fixed. -/
  feeFixed : Bool
  deriving Repr

/-- The bodies that could fix or propose the fee. -/
inductive Body where
  | cantonalMinister
  | cantonalGovernment
  | municipalCouncil
  | municipalHead
  | none
  deriving DecidableEq, Repr

/-- The act fixing the fee: who fixes it and on whose proposal. -/
structure FeeAct where
  fixedBy : Body
  proposedBy : Body
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 40 st. 4: "Visinu nadoknade za rad članova Upravnog vijeća utvrđuje Županijski ministar zdravstva, a
isplaćuje se iz sredstava zdravstvene ustanove.", with st. 2 ("zdravstvene ustanove u nadležnosti Županije, Grada,
odnosno Općine").

Conditions encoded: a health institution of the Županija, a city or a municipality whose board fee is fixed.
Compliant: the cantonal minister fixes it. -/
def cantonalMinister : Norm Board FeeAct :=
  { source := cantonSrc "čl. 40 st. 4"
    scope := fun b => (b.owner = .canton ∨ b.owner = .municipality) ∧ b.feeFixed = true
    deontic := .duty fun _ a => a.fixedBy = .cantonalMinister }

/-- Federal čl. 64 st. 12: "Mjesečnu naknadu za rad predsjednika i članova upravnog odbora zdravstvenih ustanova iz
stava 4. ovog člana utvrđuje vlada kantona, na prijedlog kantonalnog ministra.", with st. 4 ("zdravstvene ustanove u
svojini kantona").

Conditions encoded: an institution owned by the canton whose board fee is fixed. Compliant: the cantonal government
fixes it on the cantonal minister's proposal. -/
def federalCanton : Norm Board FeeAct :=
  { source := federalSrc "čl. 64 st. 12"
    scope := fun b => b.owner = .canton ∧ b.feeFixed = true
    deontic := .duty fun _ a => a.fixedBy = .cantonalGovernment ∧ a.proposedBy = .cantonalMinister }

/-- Federal čl. 64 st. 13: "Mjesečnu naknadu za rad predsjednika i članova upravnog odbora zdravstvenih ustanova iz
stava 5. ovog člana utvrđuje opštinsko vijeće, na prijedlog opštinskog načelnika.", with st. 5 ("zdravstvene ustanove u
svojini opštine").

Conditions encoded: an institution owned by a municipality whose board fee is fixed. Compliant: the municipal council
fixes it on the municipal head's proposal. -/
def federalMunicipal : Norm Board FeeAct :=
  { source := federalSrc "čl. 64 st. 13"
    scope := fun b => b.owner = .municipality ∧ b.feeFixed = true
    deontic := .duty fun _ a => a.fixedBy = .municipalCouncil ∧ a.proposedBy = .municipalHead }

/-- Witness: the board fee of a health institution owned by the Županija is fixed. -/
def witness : Board := { owner := .canton, feeFixed := true }

theorem collide : Collide cantonalMinister federalCanton witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun a ⟨h1, h2, _⟩ => by
      have e : Body.cantonalMinister = Body.cantonalGovernment := h1.symm.trans h2
      exact Body.noConfusion e⟩

/-- The witness in words: the monthly fee of the board members of a health institution owned by Županija Posavska
(founded by the Assembly of the Županija, cantonal čl. 34 st. 1) is to be fixed, as the cantonal minister did for the
institutions of the Županija by the Odluka 4/23 'Na temelju članka 40. stavak 4.'. Cantonal čl. 40 st. 4 has the
cantonal Minister of Health fix it; federal čl. 64 st. 12 has the cantonal government fix it on the minister's
proposal. One act cannot be fixed both by the minister alone and by the government. The norms are of two legal orders
and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalMinister federalCanton :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision for an institution owned by a municipality: federal čl. 64 st. 13 has the municipal council fix
the fee on the municipal head's proposal. -/
theorem conflict_municipal : GenuineConflict cantonalMinister federalMunicipal :=
  ⟨{ owner := .municipality, feeFixed := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun a ⟨h1, h2, _⟩ => by
        have e : Body.cantonalMinister = Body.municipalCouncil := h1.symm.trans h2
        exact Body.noConfusion e⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the federal rule for canton-owned institutions does not reach a municipal one; there it does not collide
with the cantonal rule. -/
theorem no_collision_canton_rule_municipal (b : Board) (h : b.owner = .municipality) :
    ¬ Collide cantonalMinister federalCanton b := by
  intro ⟨_, ⟨⟨ho, _⟩, _⟩, _⟩
  rw [h] at ho
  exact Owner.noConfusion ho

/-- Control: within federal law the two allocations never govern the same institution. -/
theorem federal_rules_apart (b : Board) : ¬ (federalCanton.applies b ∧ federalMunicipal.applies b) := by
  intro ⟨⟨⟨h1, _⟩, _⟩, ⟨⟨h2, _⟩, _⟩⟩
  rw [h1] at h2
  exact Owner.noConfusion h2

end BihLaw.Findings.Bih0459
