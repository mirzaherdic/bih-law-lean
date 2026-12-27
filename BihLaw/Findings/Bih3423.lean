import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3423: branch agreement for budget-funded institutions of a town or municipality: concluded by the founders (FBiH čl. 138a st. 2) vs by ministries or governments (čl. 138 st. 3)

Formalized in MH-2425. Act: Federation of BiH, Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH),
44/22, 39/24; the corpus's consolidation, not an official one). Čl. 138 st. 3 has its text from 26/16; čl. 138a was inserted by 89/18 čl. 11,
whose čl. 10 changed st. 1 and 4 of čl. 138 and left st. 3 as it was.

* čl. 138a st. 2: 'Granske kolektivne ugovore za javna preduzeća i javne ustanove čiji je osnivač Federacija, kanton, grad ili općina, zaključuju
  reprezentativni sindikati i osnivači.'
* čl. 138 st. 3: 'Granske kolektivne ugovore za zaposlene u organima državne službe, sudske vlasti, javnih ustanova i drugih budžetskih korisnika
  zaključuju nadležna ministarstva, odnosno Vlada Federacije i nadležna ministarstva i vlade kantona s jedne strane i reprezentativni sindikati
  državnih službenika i namještenika, javnih ustanova i drugih budžetskih korisnika s druge strane.'
* čl. 138a st. 1: 'Granski kolektivni ugovor za područja djelatnosti koja se finansiraju iz budžeta ili vanbudžetskih fondova, zaključuju Vlada
  Federacije, odnosno nadležna ministarstva i vlade kantona, odnosno nadležna ministarstva s jedne strane i reprezentativni sindikati tih područja
  djelatnosti s druge strane.'

**Who is a budget user?** 'Javnih ustanova i drugih budžetskih korisnika': 'drugih' makes the institutions named before it budget users too. The
Zakon o budžetima u Federaciji Bosne i Hercegovine regulates also the budgets 'kantona, gradova i općina' (čl. 1); budget users are 'ministarstva i
ostali organi uprave, te ostali koji su u budžet uvršteni kao budžetski korisnici' (čl. 2 tač. 9), and their register lists those 'federalnog,
kantonalnog, općinskog i gradskog budžeta' (tač. 47). So an institution entered in a municipal budget is one.

**Is there a public institution outside čl. 138a st. 2?** Yes. The Uredba sa zakonskom snagom o ustanovama (Službeni list Republike Bosne i
Hercegovine 6/92, 8/93, 13/94) čl. 3 st. 3: 'Javnu ustanovu može osnovati Skupština Republike Bosne i Hercegovine …, skupština opštine, skupština
gradske zajednice i vjerska zajednica, samostalno ili sa drugim pravnim odnosno fizičkim licem'. A religious community alone can found a public
institution; čl. 138a st. 2 does not name it.

**What collides.** An agreement is free ('može se zaključiti', čl. 137 st. 1), so čl. 138a st. 2 is read as a power of the founders and the union.
Čl. 138 st. 3 makes a ministry or a government of the Federation or a canton the other side. Where the Federation or a canton is the founder nothing
collides (`no_collision_if_higher_founder`). If the municipalities and a ministry sign together, both rules are met; the clash is about the
agreement the founders and the union conclude alone.

**Priority.** One act, amendments included: no *posterior*. The clash stands also inside čl. 138a, whose st. 1 and 2 are of one date
(`conflict_138a`). The conditions cross, also for public institutions alone (`conflict_institutions`). No clause orders the rules. Two readings not
taken would settle the pair, in opposite directions: `settled_if_every_institution` and `settled_if_public_founders_only`.
-/

namespace BihLaw.Findings.Bih3423

/-- For whose staff the branch agreement is concluded. -/
inductive Kind where
  | stateService
  | judiciary
  | institution
  | enterprise
  | other
  deriving Repr, DecidableEq

inductive Founder where
  | federation
  | canton
  | town
  | municipality
  | religiousCommunity
  | other
  deriving Repr, DecidableEq

/-- Whose budget the employer is entered in as a budget user. -/
inductive Budget where
  | none
  | federal
  | cantonal
  | local
  deriving Repr, DecidableEq

/-- The employers for whose staff a branch agreement is concluded. -/
structure Case where
  kind : Kind
  founder : Founder
  budget : Budget
  deriving Repr

/-- Who signs: a ministry or the Government of the Federation, a ministry or the government of a canton, the town, the municipality, the
representative union. -/
structure Signatories where
  federal : Bool
  cantonal : Bool
  town : Bool
  municipality : Bool
  union : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- The founder signs; for the Federation and a canton their government or ministry does. Čl. 138a st. 2 gives other founders nothing. -/
def FounderSigns (s : Case) (c : Signatories) : Prop :=
  match s.founder with
  | .federation => c.federal = true
  | .canton => c.cantonal = true
  | .town => c.town = true
  | .municipality => c.municipality = true
  | .religiousCommunity => False
  | .other => False

/-- 'čiji je osnivač Federacija, kanton, grad ili općina' -/
def PublicFounder (s : Case) : Prop :=
  s.founder = .federation ∨ s.founder = .canton ∨ s.founder = .town ∨ s.founder = .municipality

/-- A ministry or a government, of the Federation or a canton, and the union. Which level is the competent one is left open: either is enough. -/
def MinistrySigns (c : Signatories) : Prop := (c.federal = true ∨ c.cantonal = true) ∧ c.union = true

/-- Čl. 138a st. 2 (quoted above). Conduct: by whom the agreement is concluded.

Conditions encoded: a public enterprise or institution; the Federation, a canton, a town or a municipality as its founder. Allowed: a conclusion by
the founder and the union, whoever else signs or not. -/
def founders : Norm Case Signatories :=
  { source := src "čl. 138a st. 2"
    scope := fun s => (s.kind = .enterprise ∨ s.kind = .institution) ∧ PublicFounder s
    deontic := .permission fun s c => FounderSigns s c ∧ c.union = true }

/-- Čl. 138 st. 3 (quoted above).

Conditions encoded: bodies of the state service or the judiciary, or a public institution or another employer that is a budget user. Compliant: a
conclusion by a ministry or a government of the Federation or a canton and the union. -/
def ministries : Norm Case Signatories :=
  { source := src "čl. 138 st. 3"
    scope := fun s => s.kind = .stateService ∨ s.kind = .judiciary ∨ ((s.kind = .institution ∨ s.kind = .other) ∧ s.budget ≠ .none)
    deontic := .duty fun _ c => MinistrySigns c }

/-- Čl. 138a st. 1 (quoted above), for employers paid from a budget (funds outside the budget are not modelled). -/
def budgetActivities : Norm Case Signatories :=
  { source := src "čl. 138a st. 1"
    scope := fun s => s.budget ≠ .none
    deontic := .duty fun _ c => MinistrySigns c }

/-- The public libraries of the municipalities, paid from the municipal budgets. -/
def witness : Case := { kind := .institution, founder := .municipality, budget := .local }

/-- The municipalities and the union sign. -/
def foundersAlone : Signatories := { federal := false, cantonal := false, town := false, municipality := true, union := true }

/-- A municipal institution that no budget pays: only čl. 138a st. 2. -/
def unbudgeted : Case := { kind := .institution, founder := .municipality, budget := .none }

/-- A public institution founded by a religious community and entered in a budget: not čl. 138a st. 2. -/
def religious : Case := { kind := .institution, founder := .religiousCommunity, budget := .cantonal }

theorem religious_not_public : ¬ PublicFounder religious := by
  simp [PublicFounder, religious]

theorem ministries_not_unbudgeted : ¬ ministries.scope unbudgeted := by
  simp [ministries, unbudgeted]

theorem not_ministrySigns : ¬ MinistrySigns foundersAlone := by
  simp [MinistrySigns, foundersAlone]

theorem collision : Collide founders ministries witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, Or.inr (Or.inr (Or.inr rfl))⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr ⟨Or.inl rfl, fun h => Budget.noConfusion h⟩)),
    foundersAlone, ⟨rfl, rfl⟩, not_ministrySigns⟩

/-- The municipalities of a canton and the representative union conclude a branch agreement for the municipal public libraries, which are paid from
the municipal budgets; no ministry and no government signs. Čl. 138a st. 2 lets the founders conclude it; čl. 138 st. 3 has the ministries or
governments of the Federation or the cantons conclude it. -/
theorem conflict : GenuineConflict founders ministries :=
  ⟨witness, collision, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := unbudgeted) ⟨Or.inr rfl, Or.inr (Or.inr (Or.inr rfl))⟩ ministries_not_unbudgeted)
    (not_moreSpecific_of (t := religious) (Or.inr (Or.inr ⟨Or.inl rfl, fun h => Budget.noConfusion h⟩)) (fun h => religious_not_public h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same clash within čl. 138a, between st. 2 and st. 1, both inserted by 89/18. -/
theorem conflict_138a : GenuineConflict founders budgetActivities :=
  ⟨witness, ⟨collision.1, Norm.applies_of_no_exceptions rfl (fun h => Budget.noConfusion h),
      foundersAlone, ⟨rfl, rfl⟩, not_ministrySigns⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unbudgeted) ⟨Or.inr rfl, Or.inr (Or.inr (Or.inr rfl))⟩ (fun h => h rfl))
      (not_moreSpecific_of (t := religious) (fun h => Budget.noConfusion h) (fun h => religious_not_public h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 138a st. 2 read for public institutions alone. -/
def foundersInstitutions : Norm Case Signatories :=
  { founders with scope := fun s => s.kind = .institution ∧ PublicFounder s }

/-- Čl. 138 st. 3 read for public institutions alone. -/
def ministriesInstitutions : Norm Case Signatories :=
  { ministries with scope := fun s => s.kind = .institution ∧ s.budget ≠ .none }

/-- The limbs on public institutions, compared with each other, cross as well: neither is special. -/
theorem conflict_institutions : GenuineConflict foundersInstitutions ministriesInstitutions :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inr rfl))⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Budget.noConfusion h⟩,
      foundersAlone, ⟨rfl, rfl⟩, not_ministrySigns⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unbudgeted) ⟨rfl, Or.inr (Or.inr (Or.inr rfl))⟩ (fun h => h.2 rfl))
      (not_moreSpecific_of (t := religious) ⟨rfl, fun h => Budget.noConfusion h⟩ (fun h => religious_not_public h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the Federation or a canton is the founder, both rules lead to the same side. -/
theorem no_collision_if_higher_founder (s : Case) (h : s.founder = .federation ∨ s.founder = .canton) :
    ¬ Collide founders ministries s := by
  rintro ⟨_, _, c, ⟨hf, hu⟩, hn⟩
  unfold FounderSigns at hf
  rcases h with h | h <;> rw [h] at hf
  · exact hn ⟨Or.inl hf, hu⟩
  · exact hn ⟨Or.inr hf, hu⟩

/-- The reading not taken: čl. 138 st. 3 means only users of the budgets of the Federation and the cantons. -/
def ministriesHigherBudgets : Norm Case Signatories :=
  { ministries with
    scope := fun s => s.kind = .stateService ∨ s.kind = .judiciary ∨
      ((s.kind = .institution ∨ s.kind = .other) ∧ (s.budget = .federal ∨ s.budget = .cantonal)) }

theorem no_collision_if_higher_budgets_only (s : Case) (h : s.budget = .local) : ¬ Collide founders ministriesHigherBudgets s := by
  rintro ⟨⟨⟨hk, _⟩, _⟩, ⟨hb, _⟩, _⟩
  rcases hb with hb | hb | ⟨_, hb⟩
  · rw [hb] at hk; rcases hk with hk | hk <;> cases hk
  · rw [hb] at hk; rcases hk with hk | hk <;> cases hk
  · rw [h] at hb; rcases hb with hb | hb <;> cases hb

/-- The second reading not taken: čl. 138 st. 3 means every public institution, budget user or not. For institutions alone čl. 138a st. 2 is then
strictly narrower and prevails. -/
theorem settled_if_every_institution :
    Settled foundersInstitutions { ministries with scope := fun s => s.kind = .institution } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, religious, rfl, fun h => religious_not_public h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The third reading not taken: every public institution has a founder named in čl. 138a st. 2 (against čl. 3 st. 3 of the decree on institutions).
For institutions alone čl. 138 st. 3 (budget users only) is then strictly narrower and prevails. -/
theorem settled_if_public_founders_only :
    Settled { ministries with scope := fun s => s.kind = .institution ∧ PublicFounder s ∧ s.budget ≠ .none } foundersInstitutions :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, unbudgeted, ⟨rfl, Or.inr (Or.inr (Or.inr rfl))⟩, fun h => h.2.2 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3423
