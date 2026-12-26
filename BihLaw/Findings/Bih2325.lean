import BihLaw.Defeasible

/-!
# BIH-2325: citizenship acquired or lost under an international agreement: decided by the Federal Ministry of the Interior (FBiH citizenship rulebook čl. 59, čl. 68 st. 1) vs by the Ministry of Civil Affairs (Zakon o državljanstvu BiH čl. 31 st. 1)

Formalized in MH-1758. Rulebook 85/16, 38/22, 26/25; federal law 34/16; state law in the official consolidated text 22/16.

* Rulebook čl. 59 st. 1 and 2: on a request under čl. 58 st. 1, which lists čl. 15 of the law (international agreement), 'Federalno ministarstvo donosi odgovarajuće
  rješenje kojim zahtjev može biti uvažen ili odbijen.' St. 5: a ruling under čl. 15 is **not** sent to the Ministry of Civil Affairs.
* Rulebook čl. 68 st. 1: 'Federalno ministarstvo je nadležno za rješavanje zahtjeva za prestanak državljanstva Federacije po osnovu otpusta i međunarodnog sporazuma'.
* Rulebook čl. 80 st. 1 tač. b, st. 2 tač. b: the Ministry's records of those who 'na osnovu rješenja Federalnog ministarstva' acquired 'državljanstvo Bosne i Hercegovine i
  državljanstvo Federacije po osnovu člana 15. Zakona', and of those for whom both ended under čl. 24.
* State law čl. 31 st. 1: 'Odluke o sticanju ili prestanku državljanstva BiH donosi Ministarstvo civilnih poslova …, osim odluka iz čl. 6., 7., 8., 9., 10., 11., 12., 13., 14., 15.,
  21., 22. i 42.' Acquisition and loss by international agreement (čl. 5 tač. e, čl. 16, čl. 18 tač. d) are not among them. Čl. 35 st. 1 tač. a has the same Ministry keep the
  record of those who acquired citizenship 'na osnovu međunarodnog sporazuma'.

**The ground.** A foreigner who naturalises under čl. 9 and only keeps the earlier citizenship thanks to a treaty (čl. 9 st. 1 tač. f) is decided on by the entity, and nothing
collides (`apart_for_naturalisation`). The treaties with Sweden (čl. 1) and Croatia (čl. 1) may be read so: they leave the acquisition to national law. The one with
SR Yugoslavia, applied to Serbia, sets conditions of its own (čl. 1 st. 2 to 4), so whoever acquires citizenship under them does so by the agreement. None names the body that decides.
None provides for a loss of citizenship, so that half (`conflict_loss`) has no case today.

**The federal law gives way, the rulebook does not.** Federal law čl. 33 tač. a gives the cases of čl. 15 and 24 to the Federal Ministry 'ako propisom Bosne i Hercegovine nije
drugačije određeno'; the state law does provide otherwise, so between the two laws the case is settled (`law_settled`). The rulebook leaves the reservation out. Reading it into
the rulebook would settle this pair too (`settled_if_reservation_read_in`); that reading is **not** taken: čl. 59, 60, 68, 69 and 80 build a whole procedure on the Federal Ministry's
own ruling, down to its record, and leave the Ministry of Civil Affairs out of it on purpose (čl. 59 st. 5).

**Two decisions?** If the federal ruling were on the citizenship of the Federation alone, each ministry could decide its own (`apart_if_two_decisions`). Čl. 80 says the opposite, and
whoever is a citizen of the Federation is 'samim tim' one of BiH (state law čl. 2 st. 1).

**Priority.** Two legal orders; rulebook čl. 2 ('u skladu sa Zakonom o državljanstvu Bosne i Hercegovine') and state law čl. 1 st. 2 name the law to follow and are no clause by which
the rule yields.
-/

namespace BihLaw.Findings.Bih2325

open BihLaw

inductive Change where
  | acquisition
  | loss
  deriving DecidableEq, Repr

/-- The ground of the change. -/
inductive Ground where
  /-- the conditions of an international agreement (state law čl. 5 tač. e, 18 tač. d; federal law čl. 15, 24) -/
  | agreement
  /-- naturalisation or release under the articles that čl. 31 st. 1 leaves to the entities -/
  | entityArticles
  deriving DecidableEq, Repr

structure Case where
  change : Change
  ground : Ground
  deriving Repr

inductive Body where
  | federalInterior
  | civilAffairs
  deriving DecidableEq, Repr

/-- Whose decision each citizenship rests on. -/
structure Decided where
  federation : Body
  bih : Body
  deriving Repr

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article }

/-- The rulebook (quoted above) for one kind of change. Condition encoded: the ground is an international agreement. Compliant: both citizenships
rest on the Federal Ministry's ruling. -/
def federalDecides (ch : Change) (article : String) : Norm Case Decided :=
  { source := rulebook article
    scope := fun c => c.change = ch ∧ c.ground = .agreement
    deontic := .duty fun _ d => d.federation = .federalInterior ∧ d.bih = .federalInterior }

def acquisitionRule : Norm Case Decided := federalDecides .acquisition "čl. 59 st. 1 i 2"

def lossRule : Norm Case Decided := federalDecides .loss "čl. 68 st. 1"

/-- State law čl. 31 st. 1 (quoted above). Scope: decisions on acquiring or losing citizenship of BiH. Exception: those under the listed articles. Compliant: the
Ministry of Civil Affairs decides. -/
def state : Norm Case Decided :=
  { source := stateLaw "čl. 31 st. 1"
    scope := fun _ => True
    exceptions := [{ source := stateLaw "čl. 31 st. 1 i 2", holds := fun c => c.ground = .entityArticles }]
    deontic := .duty fun _ d => d.bih = .civilAffairs }

theorem state_applies {c : Case} (h : c.ground = .agreement) : state.applies c := by
  refine ⟨trivial, fun e he hh => ?_⟩
  cases he with
  | head => exact Ground.noConfusion (h.symm.trans hh)
  | tail _ h' => cases h'

theorem genuine (ch : Change) (article : String) : GenuineConflict (federalDecides ch article) state :=
  ⟨⟨ch, .agreement⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, state_applies rfl,
    fun _ h => Body.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness: a citizen of Serbia who has lived in Tuzla for three years applies under čl. 1 st. 2 of the treaty. The rulebook has the Federal Ministry decide and record him
as having acquired both citizenships by its ruling; the state law has the Ministry of Civil Affairs decide. -/
theorem conflict : GenuineConflict acquisitionRule state := genuine _ _

/-- The same for loss under an agreement that provides for it. -/
theorem conflict_loss : GenuineConflict lossRule state := genuine _ _

/-- Control: naturalisation with the earlier citizenship kept is the entity's to decide. -/
theorem apart_for_naturalisation (c : Case) (h : c.ground = .entityArticles) : ¬ Collide acquisitionRule state c :=
  fun hc => not_collide_of_defeated_right (a := acquisitionRule) (b := state) ⟨_, List.Mem.head _, h⟩ hc

/-- The rulebook under a reading **not** taken: a ruling on the citizenship of the Federation alone. -/
def federationOnly : Norm Case Decided :=
  { acquisitionRule with deontic := .duty fun _ d => d.federation = .federalInterior }

theorem apart_if_two_decisions (c : Case) : ¬ Collide federationOnly state c :=
  fun h => h.2.2 ⟨.federalInterior, .civilAffairs⟩ ⟨rfl, rfl⟩

/-- A federal norm that gives way to regulations of BiH is settled: the state law prevails by the clause. -/
theorem settled_of_reservation {n : Norm Case Decided} (hj : n.source.jurisdiction = .fbih) (hy : n.yields state.source)
    (ho : ¬ n.outranks state.source) : Settled state n := by
  have hne : n.source.jurisdiction ≠ state.source.jurisdiction := by rw [hj]; exact fun h => Jurisdiction.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl hy⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · exact Jurisdiction.noConfusion (hj.symm.trans h.1)
    · exact ho h
  | express =>
    rcases hp with h | h
    · exact h
    · exact hne h.2.1

/-- Federal law čl. 33 tač. a (quoted above), with its reservation. -/
def lawRule : Norm Case Decided :=
  { source := federalLaw "čl. 33 tač. a"
    scope := fun c => c.ground = .agreement
    yields := fun src => src.jurisdiction = .state
    deontic := .duty fun _ d => d.federation = .federalInterior ∧ d.bih = .federalInterior }

theorem law_settled : Settled state lawRule := settled_of_reservation rfl rfl (fun h => h)

/-- The rulebook with the law's reservation read into it (**not** taken). -/
theorem settled_if_reservation_read_in :
    Settled state { acquisitionRule with yields := fun src => src.jurisdiction = .state } :=
  settled_of_reservation rfl rfl (fun h => h)

end BihLaw.Findings.Bih2325
