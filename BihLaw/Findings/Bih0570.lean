import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0570: the Sarajevo branch of a foreign company, managed in Sarajevo, earns revenue from a job in Banja Luka: it is a taxpayer 'samo za dobit koju je ona ostvarila poslovanjem na teritoriju Federacije' (FBiH Pravilnik o primjeni Zakona o porezu na dobit čl. 6 st. 2) vs every revenue of such a taxpayer enters the base (Zakon o porezu na dobit čl. 7 st. 3 with čl. 3 st. 3)

Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22,
36/24, 84/24, 101/24, 43/25, 75/25, 39/26), issued under čl. 60 st. 1 of the Zakon o porezu na dobit (Službene novine
Federacije BiH 15/16, 15/20). Both read in the Tax Administration's unofficial consolidations in `corpus/`. Formalized in
MH-2663. No amending act wrote the provisions used here. The dates of entry into force are not set: the two acts differ in
rank, so *posterior* does not apply between them.

The texts.
* Law čl. 3 st. 3: 'Obveznik poreza na dobit je i poslovna jedinica nerezidentnog pravnog lica koja posluje putem stalnog
  mjesta poslovanja na teritoriji Federacije i koja je rezident Federacije.' St. 2, on the RS or Brčko branch, has the words
  'za dobit koju ostvari poslovanjem u Federaciji'; st. 3 has none like them.
* Law čl. 5 st. 1: resident is who has the seat registered in the Federation (tač. 1) or whose 'mjesto stvarne uprave i
  nadzor poslovanja' is there (tač. 2). Čl. 6 st. 1, 2: the business unit is the permanent establishment, a branch included.
* Law čl. 7 st. 3: 'Svaki prihod i kapitalna dobit koju ostvari porezni obveznik uključuje se u poreznu osnovicu osim
  stavki koje se, u skladu sa ovim zakonom, ne uključuju.' St. 8: the unit's profit is the one it would make as an
  independent person; that attributes profit between unit and company and names no territory.
* Law čl. 35 st. 1: treaties on double taxation have priority over the law when a non-resident is taxed.
* Rulebook čl. 6 st. 2: below. Its heading is 'Ograničeni porezni obveznik'; čl. 4 tač. f ties 'ograničena porezna obaveza'
  to the state 'na čijem teritoriju je ostvaren prihod', tač. e the unlimited one to residence 'neovisno o teritoriju'.
* Rulebook čl. 45 st. 1 taxes the unit's revenue 'ostvarene izvan teritorija Federacije' (BIH-0480), and čl. 54 st. 1
  gives the taxpayer of law čl. 3 st. 3 credit for tax withheld abroad on revenue that st. 2 tač. a wants in the base.

Readings the proof rests on.
* **'Poslovanjem na teritoriju Federacije' is territorial** (`Reading.territorial`), as in BIH-0480: heading and čl. 4 tač. f.
  Read as the unit's own operations wherever the revenue arises, nothing collides (`no_collision_on_unitOperations`).
  Čl. 45 st. 1 and 54 st. 1 of the rulebook speak for that second reading; it leaves the heading and tač. f without effect.
* **Residence is the unit's own** (`Management.unit`): 'koja' agrees with 'poslovna jedinica'. If the management meant is the
  whole company's (rulebook čl. 14 st. 1, 'pravne osobe u cijelini'), the witness is outside both provisions
  (`witness_outside_if_company`), and a company seated abroad but managed from the Federation meets both
  (`conflict_if_company`). It is then a resident itself, to which rulebook čl. 5 st. 1 gives unlimited liability: whether čl. 6
  st. 2 still speaks to it is not decided here.
* **Čl. 3 st. 3 is not limited by implication**: st. 2 writes the limit, st. 3 does not. With it, nothing collides
  (`no_collision_if_law_limited`).
* 'Samo' is read as a permission to leave the other revenue out.

Priority. A bylaw against its law: *lex superior* names the law (`law_prevails`) and does not settle the collision. Čl. 60
st. 1 lets the minister regulate 'utvrđivanje porezne osnovice'; it does not say that a rulebook may take out of the base what
čl. 7 st. 3 puts in, and that paragraph allows only exclusions 'u skladu sa ovim zakonom'. Neither provision yields.
-/

namespace BihLaw.Findings.Bih0570

/-- How 'poslovanjem na teritoriju Federacije' in rulebook čl. 6 st. 2 is read. -/
inductive Reading where
  /-- Operations carried out in the Federation's territory. -/
  | territorial
  /-- All operations of the unit, which sits in the Federation, wherever the revenue arises. -/
  | unitOperations
  deriving Repr, DecidableEq

/-- Whose 'mjesto stvarne uprave i nadzora poslovanja' counts for a business unit. -/
inductive Management where
  /-- The unit's own. -/
  | unit
  /-- That of the foreign legal person as a whole. -/
  | company
  deriving Repr, DecidableEq

/-- One item of revenue of a unit through which a foreign company does business. -/
structure Revenue where
  /-- The company is a non-resident legal person (law čl. 5 st. 2). -/
  nonResidentCompany : Bool
  /-- The unit is a permanent establishment in the Federation (law čl. 6). -/
  establishmentInFBiH : Bool
  /-- The seat is entered in the court register in the Federation (law čl. 5 st. 1 tač. 1). -/
  seatRegisteredInFBiH : Bool
  /-- The unit is effectively managed and supervised in the Federation. -/
  unitManagedInFBiH : Bool
  /-- The company as a whole is effectively managed and supervised in the Federation. -/
  companyManagedInFBiH : Bool
  /-- The revenue comes from operations the unit carries out outside the Federation's territory. -/
  operationsOutsideFBiH : Bool
  /-- A provision of the law leaves the item out of the base (law čl. 7 st. 3, 'osim stavki …'). -/
  excludedByLaw : Bool
  /-- A treaty on double taxation takes the item from the Federation's tax (law čl. 35 st. 1). -/
  exemptByTreaty : Bool
  deriving Repr, DecidableEq

/-- What the unit does with the item. -/
structure Treatment where
  /-- The item is included in the unit's tax base. -/
  included : Bool
  deriving Repr, DecidableEq

/-- The place of effective management and supervision is in the Federation, on the reading `m`. -/
def ManagedInFBiH (m : Management) (s : Revenue) : Prop :=
  match m with
  | .unit => s.unitManagedInFBiH = true
  | .company => s.companyManagedInFBiH = true

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

/-- Rulebook čl. 6 st. 2: "Poslovna jedinica nerezidenta prema članu 6. Zakona je porezni obveznik, ukoliko se mjesto
stvarne uprave i nadzora poslovanja nalazi na teritoriju Federacije, samo za dobit koju je ona ostvarila poslovanjem na
teritoriju Federacije."

Conditions encoded: a non-resident's business unit under law čl. 6; the place of management in the Federation. Allowed, on
`Reading.territorial`: an item from operations outside the Federation is left out of the base. On `Reading.unitOperations`
no revenue of the unit may be left out. -/
def onlyFBiHProfit (r : Reading) (m : Management) : Norm Revenue Treatment :=
  { source := rulebookSrc "čl. 6 st. 2"
    scope := fun s => s.nonResidentCompany = true ∧ s.establishmentInFBiH = true ∧ ManagedInFBiH m s
    deontic := .permission fun s a =>
      r = .territorial ∧ s.operationsOutsideFBiH = true ∧ a.included = false }

/-- Law čl. 7 st. 3: "Svaki prihod i kapitalna dobit koju ostvari porezni obveznik uključuje se u poreznu osnovicu osim
stavki koje se, u skladu sa ovim zakonom, ne uključuju."

Conditions encoded: the taxpayer of čl. 3 st. 3 (a non-resident's unit operating through a permanent establishment in the
Federation "i koja je rezident Federacije", by čl. 5 st. 1 tač. 1 or 2). Exceptions: items the law itself leaves out (čl. 7
st. 3, 'osim'), and a treaty (čl. 35 st. 1, "imaju prioritet u odnosu na odredbe ovog zakona"). Compliant: the item is
included. -/
def everyRevenue (m : Management) : Norm Revenue Treatment :=
  { source := lawSrc "čl. 7 st. 3 (with čl. 3 st. 3)"
    scope := fun s => s.nonResidentCompany = true ∧ s.establishmentInFBiH = true ∧
      (s.seatRegisteredInFBiH = true ∨ ManagedInFBiH m s)
    exceptions := [
      { source := lawSrc "čl. 7 st. 3", holds := fun s => s.excludedByLaw = true },
      { source := lawSrc "čl. 35 st. 1", holds := fun s => s.exemptByTreaty = true }]
    deontic := .duty fun _ a => a.included = true }

/-- The Sarajevo branch of a company seated and managed in Vienna, managed from Sarajevo by its own management; revenue
from an installation job its own fitters do in Banja Luka. No provision of the law leaves it out, and a treaty with
another state does not reach revenue earned inside BiH. -/
def witness : Revenue :=
  { nonResidentCompany := true, establishmentInFBiH := true, seatRegisteredInFBiH := false, unitManagedInFBiH := true,
    companyManagedInFBiH := false, operationsOutsideFBiH := true, excludedByLaw := false, exemptByTreaty := false }

theorem law_applies {m : Management} {s : Revenue} (h : (everyRevenue m).scope s)
    (he : s.excludedByLaw = false) (ht : s.exemptByTreaty = false) : (everyRevenue m).applies s := by
  refine ⟨h, ?_⟩
  intro e hmem
  simp only [everyRevenue, List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with rfl | rfl
  · simp [he]
  · simp [ht]

theorem collide : Collide (onlyFBiHProfit .territorial .unit) (everyRevenue .unit) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, law_applies ⟨rfl, rfl, Or.inr rfl⟩ rfl rfl,
    ⟨false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- A rulebook and its law, neither yielding: no reconciling rule decides. -/
theorem unsettled (r : Reading) (m : Management) :
    ¬ Settled (onlyFBiHProfit r m) (everyRevenue m) ∧ ¬ Settled (everyRevenue m) (onlyFBiHProfit r m) :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: in 2026 the Sarajevo branch of a Vienna company, managed from Sarajevo, sends its own fitters to
Banja Luka for a two-month job and invoices 200.000 KM. The branch is a non-resident's unit with its management in the
Federation, so both provisions speak to it. The rulebook makes it a taxpayer only for profit from operations in the
Federation's territory, so it may leave the 200.000 KM out; the law puts every revenue of this taxpayer into its base. -/
theorem conflict : GenuineConflict (onlyFBiHProfit .territorial .unit) (everyRevenue .unit) :=
  ⟨witness, collide, unsettled _ _⟩

/-- *Lex superior*: in the witness the law is to be applied. The rulebook's provision is unlawful there, not reconciled. -/
theorem law_prevails : Prevails (everyRevenue .unit) (onlyFBiHProfit .territorial .unit) witness :=
  (superior_beats_posterior (a := everyRevenue .unit) (b := onlyFBiHProfit .territorial .unit) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-! ## Controls: the other readings -/

/-- If čl. 6 st. 2 means the unit's own operations wherever the revenue arises, nothing collides. -/
theorem no_collision_on_unitOperations (m : Management) (s : Revenue) :
    ¬ Collide (onlyFBiHProfit .unitOperations m) (everyRevenue m) s := by
  intro ⟨_, _, _, ⟨hr, _⟩, _⟩
  exact Reading.noConfusion hr

/-- Revenue from operations in the Federation: both tax it. -/
theorem no_collision_inside (r : Reading) (m : Management) (s : Revenue) (h : s.operationsOutsideFBiH = false) :
    ¬ Collide (onlyFBiHProfit r m) (everyRevenue m) s := by
  intro ⟨_, _, _, ⟨_, ho, _⟩, _⟩
  rw [h] at ho
  exact Bool.noConfusion ho

/-- If the management of the whole company counts, the witness falls under neither provision. -/
theorem witness_outside_if_company (r : Reading) :
    ¬ (onlyFBiHProfit r .company).scope witness ∧ ¬ (everyRevenue .company).scope witness :=
  ⟨fun h => Bool.noConfusion h.2.2, fun h => h.2.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩

/-- On that reading a company seated abroad and managed from the Federation meets both provisions, and they collide. -/
theorem conflict_if_company : GenuineConflict (onlyFBiHProfit .territorial .company) (everyRevenue .company) :=
  ⟨{ witness with companyManagedInFBiH := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, law_applies ⟨rfl, rfl, Or.inr rfl⟩ rfl rfl,
      ⟨false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled _ _⟩

/-- The law read as if čl. 3 st. 3 had the territorial limit that st. 2 writes for the RS or Brčko branch. -/
def everyRevenueLimited (m : Management) : Norm Revenue Treatment :=
  { everyRevenue m with scope := fun s => (everyRevenue m).scope s ∧ s.operationsOutsideFBiH = false }

/-- With that limit nothing collides. -/
theorem no_collision_if_law_limited (r : Reading) (m : Management) (s : Revenue) :
    ¬ Collide (onlyFBiHProfit r m) (everyRevenueLimited m) s := by
  intro ⟨_, ⟨⟨_, hin⟩, _⟩, _, ⟨_, hout, _⟩, _⟩
  rw [hin] at hout
  exact Bool.noConfusion hout

/-- Where a treaty takes the revenue from the Federation's tax, the law does not ask for it. -/
theorem no_collision_if_treaty (r : Reading) (m : Management) (s : Revenue) (h : s.exemptByTreaty = true) :
    ¬ Collide (onlyFBiHProfit r m) (everyRevenue m) s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

end BihLaw.Findings.Bih0570
