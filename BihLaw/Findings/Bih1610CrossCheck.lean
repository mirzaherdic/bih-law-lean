import BihLaw.Defeasible

/-!
# BIH-1610, cross-check (MH-1481)

Bosansko-podrinjski kanton, Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde čl. 42 st. 4
(the maker of a plan puts into the draft only those changes it considers a better solution), against the FBiH Uredba o
jedinstvenoj metodologiji za izradu planskih dokumenata čl. 10 st. 3–4 (the maker must put in every objection the
holder of preparation accepted).

Written from the claim and the articles only, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih1610CrossCheck

open BihLaw

/-- The planning documents of the FBiH planning law čl. 6 st. 2, below the Federation's own. -/
inductive PlanKind where
  /-- 'prostorni plan kantona' -/
  | cantonSpatial
  /-- 'prostorni plan područja posebnih obilježja' -/
  | specialAreaSpatial
  /-- 'prostorni plan općine' (grada, jedinice lokalne samouprave) -/
  | localSpatial
  | urban
  | detailed
  deriving DecidableEq

/-- The text the remark is about. -/
inductive Stage where
  /-- 'prednacrt' -/
  | preliminaryDraft
  /-- 'nacrt' -/
  | draft
  deriving DecidableEq

/-- Who made the remark. -/
inductive Author where
  /-- 'nosilac pripreme' itself -/
  | holder
  /-- a member of the 'savjet plana' -/
  | councilMember
  /-- a body invited to the session on the 'prednacrt' -/
  | invitedBody
  /-- anybody else, e.g. in the public debate -/
  | publicPerson
  deriving DecidableEq

/-- One objection or suggestion ('primjedba, sugestija') asking for one change of a plan that a 'nosilac izrade' is
making. -/
structure Situation where
  /-- the plan is made under the planning law of Bosansko-podrinjski kanton -/
  underCantonalLaw : Bool
  kind : PlanKind
  stage : Stage
  author : Author
  /-- the holder of preparation accepted it ('prihvaćene primjedbe') -/
  acceptedByHolder : Bool
  /-- the position on it was sent to the maker -/
  positionSentToMaker : Bool
  /-- the maker itself considers the change a better solution. This is the maker's own opinion, which the article makes
  decisive ('koje smatra'), and not whether the change is in truth a better solution: a fact of the case, no open term. -/
  considersBetter : Bool

/-- What the maker does with the change when it makes the next text. -/
structure Handling where
  /-- the change is in the text and drawings -/
  entered : Bool
  /-- the text goes to the holder with reasons ('uz odgovarajuće obrazloženje') -/
  reasonsGiven : Bool

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26"
    article := article }

def decreeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata"
    gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10"
    article := article }

/-- A 'Prostorni plan'. -/
def IsSpatialPlan (s : Situation) : Prop :=
  s.kind = .cantonSpatial ∨ s.kind = .specialAreaSpatial ∨ s.kind = .localSpatial

/-- Whose remarks čl. 42 st. 3 puts before the maker. -/
def Heard (s : Situation) : Prop := s.author = .holder ∨ s.author = .councilMember ∨ s.author = .invitedBody

/-- Bosansko-podrinjski kanton, čl. 42 st. 4: "Nosilac izrade razmatra primjedbe, mišljenja i sugestije na prednacrt, a
one izmjene koje smatra boljim rješenjima, ugrađuje u nacrt dokumenta prostornog uređenja i dostavlja ga nosiocu
pripreme, uz odgovarajuće obrazloženje." čl. 42 st. 3: "Na ovoj sjednici se razmatraju eventualne primjedbe od strane
nosioca pripreme, članova Savjeta ili predstavnika pozvanih organizacija, zauzima stav i formuliraju zaključci sa
preporukama koji se dostavljaju nosiocu izrade."

Conditions: a planning document made under this law, of any kind (the article does not distinguish); a remark on the
'prednacrt'; made by one of those čl. 42 st. 3 hears; the position on it taken and sent to the maker; the maker does
not consider the change a better solution.

What it allows: the maker examines the remarks and builds in the changes it considers a better solution, so it may
leave the others out. The conclusions reach it as 'preporuke', which confirms the choice is the maker's, also when the
position taken was favourable. The draft goes to the holder 'uz odgovarajuće obrazloženje', so leaving the change out
is allowed only with reasons.

No clause gives way to the decree. Čl. 26 st. 2: "Dokumenti prostornog uređenja se rade na osnovu posebne Uredbe o
jedinstvenoj metodologiji …" adopts the decree beside the law and does not say which prevails. Čl. 41 st. 4 has the
maker work "u skladu sa ovim Zakonom, propisima donesenim na osnovu ovog Zakona … kao i svim dokumentima dostavljenim
od strane nosioca pripreme"; read as making the holder's conclusions binding it would leave čl. 42 st. 4 without
content, so it is read of the documentation of čl. 40. `yields` keeps its default. -/
def makerChooses : Norm Situation Handling :=
  { source := cantonSource "čl. 42 st. 3, čl. 42 st. 4"
    scope := fun s => s.underCantonalLaw = true ∧ s.stage = .preliminaryDraft ∧ Heard s ∧
      s.positionSentToMaker = true ∧ s.considersBetter = false
    deontic := .permission fun _ h => h.entered = false ∧ h.reasonsGiven = true }

/-- Decree čl. 10 st. 4: "Nosioc izrade plana dužan je unijeti sve prihavćene primjedbe i sugestije u testualni i grafički
dio nacrta, odnosno prijedloga Prostornog plana." (misprints as in the gazette). St. 3: "Nosioc pripreme plana zauzima
stav u pogledu dostavljenih primjedbi i sugestija, kao i mišljenja Savjeta plana, daje obrazloženje i razloge za
neprihvatanje pojedinih primjedbi i sugestija i dostavlja ga nosiocu izrade plana."

Conditions: a 'Prostorni plan' (čl. 10 stands in the part on that plan; the urban and detailed plans have articles of
their own), at any level of planning in the Federation (čl. 1), so also one a canton or a municipality adopts; a
remark submitted to the holder (the holder's own is left out, st. 3 'dostavljenih'); accepted by the holder; the
position sent to the maker. A remark that goes into the 'nacrt' is one made before it, on the 'prednacrt'; one on the
'nacrt' goes into the 'prijedlog'. Both stages are in the scope.

The duty has no exception for a change the maker finds wrong. The decree rests on the Zakon o prostornom planiranju i
korištenju zemljišta na nivou Federacije BiH: čl. 8 st. 2 ("Način pripreme, izrada i sadržaj planskih dokumenata u
Federaciji uređuje se propisom o jedinstvenoj metodologiji"), čl. 27 (the maker is bound by it), čl. 112 (it stays in
force). That law leaves to the cantons who the holder is (čl. 24 st. 4), not this step. So `yields` keeps its default. -/
def acceptedGoesIn : Norm Situation Handling :=
  { source := decreeSource "čl. 10 st. 3–4"
    scope := fun s => IsSpatialPlan s ∧ s.author ≠ .holder ∧ s.acceptedByHolder = true ∧ s.positionSentToMaker = true
    deontic := .duty fun _ h => h.entered = true }

/-- The change is left out and the reasons are given. -/
def leftOutWithReasons : Handling := { entered := false, reasonsGiven := true }

/-- Wherever both norms govern, they collide. -/
theorem collide_of_scopes {s : Situation} (hc : makerChooses.scope s) (hf : acceptedGoesIn.scope s) :
    Collide makerChooses acceptedGoesIn s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    leftOutWithReasons, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- A representative of an invited water management body objects to the 'prednacrt' of the canton's spatial plan. -/
def witness : Situation :=
  { underCantonalLaw := true, kind := .cantonSpatial, stage := .preliminaryDraft, author := .invitedBody
    acceptedByHolder := true, positionSentToMaker := true, considersBetter := false }

theorem witness_canton : makerChooses.scope witness := by
  refine ⟨rfl, rfl, ?_, rfl, rfl⟩
  unfold Heard
  decide

theorem witness_decree : acceptedGoesIn.scope witness := ⟨Or.inl rfl, by decide, rfl, rfl⟩

/-- **The conflict.** A representative of an invited water management body objects to the 'prednacrt' of the spatial plan of Bosansko-
podrinjski kanton. The holder of preparation accepts the objection and sends its position to the maker; the maker does
not consider the change a better solution. čl. 42 st. 4 of the cantonal law lets the maker leave it out, with reasons.
The decree, which governs spatial plans at every level, says every accepted objection must go into the draft. The
norms belong to two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict makerChooses acceptedGoesIn :=
  ⟨witness, collide_of_scopes witness_canton witness_decree,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The cantonal law refers to the decree itself. Were the decree's rule therefore taken for a bylaw of the canton, it
would still be a bylaw against a law, which no reconciling rule settles: the result does not depend on that reading. -/
def decreeAsCantonalBylaw : Norm Situation Handling :=
  { acceptedGoesIn with source := { decreeSource "čl. 10 st. 3–4" with jurisdiction := .canton "Bosansko-podrinjski" } }

theorem conflict_as_cantonal_bylaw : GenuineConflict makerChooses decreeAsCantonalBylaw :=
  ⟨witness, collide_of_scopes witness_canton witness_decree,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a change the maker considers a better solution causes no collision. -/
theorem no_collision_if_maker_agrees (s : Situation) (h : s.considersBetter = true) :
    ¬ Collide makerChooses acceptedGoesIn s := by
  intro hc
  have h2 : s.considersBetter = false := hc.1.1.2.2.2.2
  rw [h] at h2
  cases h2

/-- Control: an objection the holder did not accept causes none either; the decree does not ask for it. -/
theorem no_collision_if_not_accepted (s : Situation) (h : s.acceptedByHolder = false) :
    ¬ Collide makerChooses acceptedGoesIn s := by
  intro hc
  have h2 : s.acceptedByHolder = true := hc.2.1.1.2.2.1
  rw [h] at h2
  cases h2

end BihLaw.Findings.Bih1610CrossCheck
