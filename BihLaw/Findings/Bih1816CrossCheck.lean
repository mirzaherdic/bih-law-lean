import BihLaw.Defeasible

/-!
# BIH-1816, second formalization (MH-1693): who chooses the president of the cantonal court of Hercegovačko-neretvanski kanton

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Hercegovačko-neretvanskog kantona (HNK) čl. 54–64, 82–86; Ustav Federacije BiH čl. IV.C.4, V.4, V.11;
Zakon o Visokom sudskom i tužilačkom vijeću BiH čl. 17, 88.

The Federation text still says 'Visoko sudsko i tužilačko vijeće Federacije'; its čl. IV.C.4 (4) names the Council of
BiH as the body that appoints, disciplines and dismisses the judges in the Federation, except those of its Constitutional
Court. It is one body here (`council`).

**Reading.** 'Biraju predsjednika suda' is the choice of the president, 'odabira' in čl. V.11 tač. 2, which includes the
presidents expressly. 'Sukladno zakonu' (čl. 64) sets how the judges elect; it does not let a law give the choice to another
body, and is no clause giving way to the Constitution of the Federation.
-/

namespace BihLaw.Findings.Bih1816CrossCheck

/-- Who chooses or appoints. -/
inductive Body where
  | judgesOfThatCourt
  | council
  | other
  deriving DecidableEq

/-- An office that is being filled. -/
structure Office where
  /-- the court is in Hercegovačko-neretvanski kanton -/
  hnk : Bool
  cantonalCourt : Bool
  /-- the office is that of the president of the court (otherwise that of a judge) -/
  president : Bool

/-- How the office is filled. -/
structure Procedure where
  selectedBy : Body
  appointedBy : Body
  /-- the person chosen is one of the judges of that court -/
  fromJudgesOfThatCourt : Bool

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

/-! ## The norms -/

/-- HNK čl. 64: "Suci kantonalnih sudova biraju predsjednika suda iz reda sudaca tog suda sukladno zakonu." Condition: the
office of president of a cantonal court of the canton. -/
def canton : Norm Office Procedure :=
  { source := cantonSource "čl. 64"
    scope := fun s => s.hnk = true ∧ s.cantonalCourt = true ∧ s.president = true
    deontic := .duty fun _ c => c.selectedBy = .judgesOfThatCourt ∧ c.fromJudgesOfThatCourt = true }

/-- Ustav FBiH čl. V.11 tač. 2: "Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski
postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom."
Condition: a judge or the president of a cantonal court, in any canton. -/
def federation : Norm Office Procedure :=
  { source := federationSource "čl. V.11 tač. 2"
    scope := fun s => s.cantonalCourt = true
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.selectedBy = .council ∧ c.appointedBy = .council }

/-- Witness: the office of president of the canton's cantonal court is filled. Its judges elect the president under čl.
64; the Council selects them under čl. V.11 tač. 2. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨{ hnk := true, cantonalCourt := true, president := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled rfl rfl id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.1.symm.trans h'.1) (by decide)

/-- The norm to apply is the Federation's (čl. V.4). -/
theorem federation_superior : PrevailsBy .superior federation canton :=
  ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩

end BihLaw.Findings.Bih1816CrossCheck
