import BihLaw.Defeasible

/-!
# BIH-1814, second formalization (MH-1693): who selects and appoints the judges in Hercegovačko-neretvanski kanton

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Hercegovačko-neretvanskog kantona (HNK) čl. 39, 54–64, 82–86; Ustav Federacije BiH čl. IV.C.4, V.1, V.4, V.11,
VI.7; Zakon o Visokom sudskom i tužilačkom vijeću BiH čl. 17, 33, 48.

The Federation text still says 'Visoko sudsko i tužilačko vijeće Federacije'; its čl. IV.C.4 (4) names the Council of
BiH as the body that appoints, disciplines and dismisses the judges in the Federation, except those of its Constitutional
Court. It is one body here (`council`).

**Reading.** Each text gives the deciding act to one named body: 'bira ih Skupština', 'imenuje predsjednik suda
Kantona', 'odabira, imenuje … Vijeće'. A provision that allots a public power to a body is met only when that body
exercises it, so `selectedBy` and `appointedBy` have one value each. Election by the Assembly (čl. 62, 39 d)) is
the selection of the judge, 'odabira' in the Federation's text.
-/

namespace BihLaw.Findings.Bih1814CrossCheck

/-- The level of the court. -/
inductive Court where
  | cantonal
  | municipal
  | other
  deriving DecidableEq

/-- A body, or office holder, that may act in filling a judge's post. -/
inductive Body where
  | governor
  | assembly
  | presidentOfCantonalCourt
  | council
  | other
  deriving DecidableEq

/-- A judge's post that is being filled. -/
structure Vacancy where
  /-- the court is in Hercegovačko-neretvanski kanton -/
  hnk : Bool
  court : Court
  /-- the post is that of a reserve judge ('sudije u rezervi'); no provision used here turns on it -/
  reserve : Bool

/-- How the post is filled. -/
structure Procedure where
  proposedBy : Body
  /-- the deputy governor agrees with the proposal -/
  deputyGovernorAgrees : Bool
  /-- the candidate is one of the 'ugledni pravnici' -/
  distinguishedLawyer : Bool
  selectedBy : Body
  appointedBy : Body
  /-- the Assembly voted for the judge by a majority -/
  assemblyMajority : Bool
  /-- the municipal mayor was consulted -/
  mayorConsulted : Bool
  /-- the Assembly confirmed the appointment -/
  assemblyConfirms : Bool
  /-- the national structure or proportional representation the article asks for is respected -/
  nationalStructure : Bool

/-! ## Sources and priority data -/

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution
    act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

def federationSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Svaki kanton ima ustav … Ustavi kantona moraju biti u skladu sa ovim ustavom." The
Constitution of the Federation has priority over the canton's. That says which norm to apply; it does not reconcile
the two (*lex superior*). -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Hercegovačko-neretvanski" ∧ src.act = "Ustav Hercegovačko-neretvanskog kantona"

/-- The canton's Constitution has no clause giving way to the Federation's in this matter, and the two are of
different legal orders: no reconciling rule decides. -/
theorem unsettled {S C : Type} {a b : Norm S C}
    (ha : a.source.jurisdiction = .canton "Hercegovačko-neretvanski") (hb : b.source.jurisdiction = .fbih)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne (by rw [ha, hb]; decide) hya hyb

/-! ## The canton's Constitution -/

/-- HNK čl. 62: "Sudije kantonalnih sudova predlaže guverner Kantona u saglasnosti sa zamjenikom guvernera, iz redova
uglednih pravnika, a bira ih Skupština Kantona većinom glasova, s tim da nacionalna struktura kantonalnih sudija sudstva
u cjelini odražava nacionalnu strukturu stanovništva Kantona." Čl. 39 d): the Assembly "bira sudije kantonalnih
sudova". Condition: a post of a judge of a cantonal court of the canton; no exception. -/
def cantonCantonal : Norm Vacancy Procedure :=
  { source := cantonSource "čl. 62; čl. 39 tač. d"
    scope := fun s => s.hnk = true ∧ s.court = .cantonal
    deontic := .duty fun _ c => c.proposedBy = .governor ∧ c.deputyGovernorAgrees = true ∧
      c.distinguishedLawyer = true ∧ c.selectedBy = .assembly ∧ c.assemblyMajority = true ∧
      c.nationalStructure = true }

/-- HNK čl. 82: "Sudije općinskih sudova imenuje predsjednik suda Kantona, nakon konsultacije sa općinskim načelnikom,
vodeći računa o srazmjernoj nacionalnoj zastupljenosti uz potvrdu Skupštine Kantona." -/
def cantonMunicipal : Norm Vacancy Procedure :=
  { source := cantonSource "čl. 82"
    scope := fun s => s.hnk = true ∧ s.court = .municipal
    deontic := .duty fun _ c => c.appointedBy = .presidentOfCantonalCourt ∧ c.mayorConsulted = true ∧
      c.nationalStructure = true ∧ c.assemblyConfirms = true }

/-! ## The Constitution of the Federation -/

/-- Čl. V.11 tač. 2: "Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski
postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom."
Condition: a judge of a cantonal court, in any canton; reserve judges are not excepted (tač. 3 excepts them only from
life tenure). 'U skladu sa zakonom' governs how the Council acts, not whether it does. -/
def federationCantonal : Norm Vacancy Procedure :=
  { source := federationSource "čl. V.11 tač. 2"
    scope := fun s => s.court = .cantonal
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.selectedBy = .council ∧ c.appointedBy = .council }

/-- Čl. VI.7 tač. 3: "Sudije općinskih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski
postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom." -/
def federationMunicipal : Norm Vacancy Procedure :=
  { source := federationSource "čl. VI.7 tač. 3"
    scope := fun s => s.court = .municipal
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.selectedBy = .council ∧ c.appointedBy = .council }

/-! ## The conflict -/

/-- An ordinary judge's post at the cantonal court in Mostar. -/
def cantonalPost : Vacancy := { hnk := true, court := .cantonal, reserve := false }

/-- An ordinary judge's post at a municipal court of the canton. -/
def municipalPost : Vacancy := { hnk := true, court := .municipal, reserve := false }

/-- Witness: a post of a judge of the canton's cantonal court is filled. Čl. 62 has the Assembly elect the judge, čl.
V.11 tač. 2 has the Council select them. -/
theorem conflict : GenuineConflict cantonCantonal federationCantonal := by
  refine ⟨cantonalPost, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled rfl rfl id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.2.2.2.1.symm.trans h'.1) (by decide)

/-- Witness: a post at a municipal court of the canton. Čl. 82 has the president of the cantonal court appoint, čl. VI.7
tač. 3 the Council. -/
theorem conflict_municipal : GenuineConflict cantonMunicipal federationMunicipal := by
  refine ⟨municipalPost, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled rfl rfl id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.1.symm.trans h'.2) (by decide)

/-- The norm to apply is the Federation's (čl. V.4). -/
theorem federation_superior : PrevailsBy .superior federationCantonal cantonCantonal ∧
    PrevailsBy .superior federationMunicipal cantonMunicipal :=
  ⟨⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩⟩

end BihLaw.Findings.Bih1814CrossCheck
