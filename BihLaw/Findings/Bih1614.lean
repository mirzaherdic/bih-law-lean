import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1614: remark on the pre-draft of a spatial plan that the holder of preparation accepted and the maker does not consider justified: must go into the draft (FBiH decree on the methodology čl. 10 st. 3–4) vs may be left out by the maker (Zeničko-dobojski kanton, čl. 46 st. 4)

Federation: Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10; the amendments are applied in `corpus/`, no official
consolidation). Zeničko-dobojski kanton: Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23, 12/26). Formalized in MH-1173 with BIH-1613 to BIH-1615, on the model of BIH-1609 to BIH-1612 (MH-1172).

Why both rules govern the same remarks.
* Decree čl. 10 st. 4 has the accepted remarks entered in the 'nacrta, odnosno prijedloga Prostornog plana'. The making of a
  spatial plan runs pre-draft, draft, proposal (čl. 11 tač. b), so what goes into the draft includes remarks on the version before
  it, the pre-draft. The general rule for all documents speaks only of the proposal and of remarks 'na nacrt' (čl. 8 st. 7);
  čl. 10 st. 4 names the draft too.
* The public takes part 'u svim fazama pripreme i izrade' (čl. 7 st. 1, 4), so remarks reach the holder on the pre-draft too.
* The step is the same in both texts. Decree čl. 10 st. 3: the holder 'zauzima stav' on the remarks and sends it to the maker.
  The cantonal act (čl. 46 st. 3): "Na prednacrt plana nosilac pripreme plana i članovi Savjeta plana daju eventualne primjedbe, prijedloge i sugestije na predloženi dokument, zauzima se stav i formulišu zaključci sa preporukama koji se dostavljaju nosiocu izrade."
  The decree then binds the maker to what was accepted; the cantonal act calls it recommendations and leaves the choice to the maker.
* The decree governs planning documents at every level in the Federation (čl. 1).

Whose remarks. The cantonal čl. 46 st. 4 says 'primjedbe, mišljenja i sugestije na prednacrt' without naming authors; the paragraph
before it names the holder and members of the council. The decree says 'dostavljenih primjedbi i sugestija' without naming authors; čl. 10 st. 2, on the
council's tasks, mentions remarks from communication with the public. The main theorem reads both as written. It also holds when
only the cantonal rule is narrowed (`conflict_canton_narrow`) or only the decree's (`conflict_decree_narrow`). If both are
narrowed the remarks are different ones and nothing collides (`no_collision_both_narrow`): this is the doubt the finding keeps.

Why the cantonal rule is a permission. It orders the maker to enter the changes 'koje smatra opravdanim', and to explain the draft.
It has no express words 'may leave out': that the maker may leave out the others is read from the choice it is given.

Why no reconciling rule decides: two legal orders (`unsettled_of_order_ne`) and neither text yields. The cantonal act refers to
the decree in čl. 27 st. 2 (documents are made on the basis of the federal decree), čl. 41 st. 2 (the procedure of preparation 'utvrđen je federalnom Uredbom', beside st. 1, by which preparation, making and adoption follow the cantonal act) and čl. 45 st. 7 (the maker 'mora naročito osigurati usklađenost planskog dokumenta' with it). These are not read as making čl. 46 st. 4 yield, since it is the act's own rule on this step (as in BIH-0722,
BIH-0768 and BIH-0899); on the other reading the decree's rule would be settled (`settled_if_reference_yields`). FBiH law čl. 27 also binds the maker to the decree, and čl. 116a tells the cantons to harmonise; neither
says which norm applies until then.

Modelling choices.
* The situation is one remark whose entry breaks no law and no plan of a wider area (decree čl. 8 st. 3 has the maker follow the law).
* 'Smatra' is the maker's own opinion, a fact of the situation, not a standard another body determines, so it is no open term.
  Likewise 'prihvaćene': the holder's position either accepts the remark or does not.
-/

namespace BihLaw.Findings.Bih1614

open BihLaw

/-- Kinds of planning documents. -/
inductive PlanKind where
  /-- Prostorni plan (of the canton, a municipality or an area with special features). -/
  | spatialPlan
  | urbanPlan
  /-- Zoning plan, regulation plan, urban project. -/
  | detailedPlan
  deriving DecidableEq, Repr

/-- The version of the plan the remark is about. -/
inductive Version where
  /-- Prednacrt: accepted changes go into the draft. -/
  | preDraft
  /-- Nacrt: accepted changes go into the proposal. -/
  | draft
  deriving DecidableEq, Repr

/-- Who made the remark. -/
inductive Author where
  /-- Nosilac pripreme. -/
  | holder
  /-- A member of the plan council (savjet plana). -/
  | councilMember
  /-- A representative of a body or organisation invited to the session on the pre-draft. -/
  | invitedBody
  /-- The public: owners, users of the area, citizens. -/
  | public
  deriving DecidableEq, Repr

/-- A remark on a version of a planning document, lawful and in line with the plan of the wider area. -/
structure Remark where
  kind : PlanKind
  version : Version
  author : Author
  /-- The holder of preparation accepted the remark in its position and sent the position to the maker. -/
  accepted : Bool
  /-- The maker considers the change justified ('smatra opravdanim'). -/
  makerFavours : Bool
  deriving Repr

/-- What the maker does with the remark in the next version of the plan. -/
structure Handling where
  /-- The change is entered in the textual and the graphic part. -/
  entered : Bool
  /-- The version is handed to the holder with an explanation. -/
  explained : Bool
  deriving Repr

/-- The authors the paragraph before the cantonal rule names (čl. 46 st. 3). -/
def namedInCanton : Author → Prop
  | .holder => True
  | .councilMember => True
  | .invitedBody => False
  | .public => False

/-- Zeničko-dobojski kanton čl. 46 st. 4: "Nosilac izrade razmatra primjedbe, mišljenja i sugestije na prednacrt, a one izmjene koje smatra opravdanim, ugrađuje u nacrt planskog dokumenta i dostavlja ga nosiocu pripreme, uz odgovarajuće obrazloženje."

Conditions encoded: a planning document of any kind; a remark on the pre-draft; the maker does not consider the change
justified. `covers` says whose remarks are meant. Allowed: leaving the change out of the draft, with an explanation. -/
def choice (covers : Author → Prop) : Norm Remark Handling :=
  ({ source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
                 gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article := "čl. 46 st. 4" }
     applies := fun s => s.version = .preDraft ∧ s.makerFavours = false ∧ covers s.author
     allows := fun _ c => c.entered = false ∧ c.explained = true } : Permission Remark Handling).toNorm

/-- Decree čl. 10 st. 4: "Nosioc izrade plana dužan je unijeti sve prihavćene primjedbe i sugestije u testualni i grafički dio
nacrta, odnosno prijedloga Prostornog plana." (misprints as in the source). st. 3: "Nosioc pripreme plana zauzima stav u pogledu
dostavljenih primjedbi i sugestija, kao i mišljenja Savjeta plana, daje obrazloženje i razloge za neprihvatanje pojedinih
primjedbi i sugestija i dostavlja ga nosiocu izrade plana."

Conditions encoded: a spatial plan (chapter on the 'Prostorni plan'); a remark delivered to the holder, so not the holder's own;
accepted by the holder. `covers` says whose remarks are meant. 'Sve': no exception for the maker's opinion. Compliant: the change
is entered in the next version. -/
def mustEnter (covers : Author → Prop) : Norm Remark Handling :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
                gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article := "čl. 10 st. 4" }
    scope := fun s => s.kind = .spatialPlan ∧ s.accepted = true ∧ s.author ≠ .holder ∧ covers s.author
    deontic := .duty fun _ c => c.entered = true }

/-- The cantonal rule as written: remarks on the pre-draft, whoever made them. -/
def makersChoice : Norm Remark Handling := choice fun _ => True

/-- The decree's rule as written: every remark delivered to the holder. -/
def acceptedGoesIn : Norm Remark Handling := mustEnter fun _ => True

/-- Whatever authors the two rules cover, a remark within both collides. -/
theorem collide_of {p q : Author → Prop} (s : Remark) (hc : (choice p).scope s) (hd : (mustEnter q).scope s) :
    Collide (choice p) (mustEnter q) s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hd,
    ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

theorem genuine_of {p q : Author → Prop} (s : Remark) (hc : (choice p).scope s) (hd : (mustEnter q).scope s) :
    GenuineConflict (choice p) (mustEnter q) :=
  ⟨s, collide_of s hc hd, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness: a remark of a member of the plan council on the pre-draft of a spatial plan, accepted by the holder. -/
def witness : Remark :=
  { kind := .spatialPlan, version := .preDraft, author := .councilMember, accepted := true, makerFavours := false }

/-- The witness in words: a member of the council of a municipality's spatial plan hands the holder of preparation a remark on
the course of a road in the pre-draft. The holder accepts it and sends its position to the maker, who does not consider the
change justified. By the cantonal čl. 46 st. 4 the maker may leave it out of the draft with an explanation; by decree čl. 10 st. 4 it
must enter every accepted remark in the draft. The council is formed if needed (čl. 43 st. 4; čl. 46 st. 2 has it consider the pre-draft); in the witness it is. The norms are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict makersChoice acceptedGoesIn :=
  genuine_of witness ⟨rfl, rfl, trivial⟩ ⟨rfl, rfl, fun h => Author.noConfusion h, trivial⟩

/-- The conflict stays if the cantonal rule covers only the authors the paragraph before it names. -/
theorem conflict_canton_narrow : GenuineConflict (choice namedInCanton) acceptedGoesIn :=
  genuine_of witness ⟨rfl, rfl, trivial⟩ ⟨rfl, rfl, fun h => Author.noConfusion h, trivial⟩

/-- The conflict stays if the decree covers only remarks of the public: the same remark, made by a landowner. -/
theorem conflict_decree_narrow : GenuineConflict makersChoice (mustEnter fun a => a = .public) :=
  genuine_of { witness with author := .public } ⟨rfl, rfl, trivial⟩ ⟨rfl, rfl, fun h => Author.noConfusion h, rfl⟩

/-- If both are read narrowly, no remark falls under both rules. -/
theorem no_collision_both_narrow (s : Remark) :
    ¬ Collide (choice namedInCanton) (mustEnter fun a => a = .public) s := by
  intro ⟨⟨⟨_, _, hn⟩, _⟩, ⟨⟨_, _, _, hp⟩, _⟩, _⟩
  have hp' : s.author = .public := hp
  rw [hp'] at hn
  exact hn

/-- The reading not taken: the act's references to the decree (čl. 27 st. 2, čl. 41 st. 2, čl. 45 st. 7) make the cantonal rule give way to it. -/
def choiceYielding : Norm Remark Handling :=
  { makersChoice with yields := fun src => src.act = "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata" }

/-- On that reading the decree's rule would be settled over the cantonal one, by an express clause. The conflict rests on
not reading a general reference as a clause that sets aside the act's own rule on this step. -/
theorem settled_if_reference_yields : Settled acceptedGoesIn choiceYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control: a remark the holder did not accept is the maker's to weigh. -/
theorem no_collision_not_accepted (s : Remark) (h : s.accepted = false) : ¬ Collide makersChoice acceptedGoesIn s := by
  intro ⟨_, ⟨⟨_, ha, _⟩, _⟩, _⟩
  exact Bool.noConfusion (h.symm.trans ha)

/-- Control: a remark on the draft is outside the cantonal rule, which speaks of the pre-draft. -/
theorem no_collision_on_draft (s : Remark) (h : s.version = .draft) : ¬ Collide makersChoice acceptedGoesIn s := by
  intro ⟨⟨⟨hv, _⟩, _⟩, _, _⟩
  exact Version.noConfusion (h.symm.trans hv)

/-- Control: čl. 10 covers only spatial plans. -/
theorem no_collision_other_plan (s : Remark) (h : s.kind ≠ .spatialPlan) : ¬ Collide makersChoice acceptedGoesIn s :=
  fun ⟨_, ⟨⟨hk, _⟩, _⟩, _⟩ => h hk

end BihLaw.Findings.Bih1614
