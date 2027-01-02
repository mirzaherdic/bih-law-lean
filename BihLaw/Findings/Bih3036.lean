import BihLaw.Defeasible

/-!
# BIH-3036: who sets the price of a travel document issued within a shorter time: the Ministry of Civil Affairs (state Zakon o putnim ispravama čl. 19 st. 5) or the Council of Ministers (state Zakon o Agenciji za identifikacione dokumente čl. 4 st. 3)

Formalized in MH-2863.

Zakon o putnim ispravama Bosne i Hercegovine, ZPI (Službeni glasnik BiH 4/97 … 60/13), amendments applied in the corpus, paragraphs counted by position.
* Čl. 19 st. 4: the request is decided within 30 days, 60 abroad.
* Čl. 19 st. 5: 'Postupak, cijenu i nadležnost organa za izdavanje putnih isprava u kraćem roku od propisanog u prethodnom stavu ovog člana propisat će Ministarstvo civilnih
  poslova BiH.' Written by 33/08 čl. 13, published 22 April 2008, in force on the eighth day (čl. 22): 30 April 2008. 60/13 čl. 8 only renumbered it (st. 6 became st. 5).

Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH, ZA (Službeni glasnik BiH 56/08), in force 22 July 2008.
* Čl. 4 st. 2: 'Prihodi Agencije ostvareni po osnovu utvrđenih cijena identifikacionih dokumenata i drugih ostvarenih naknada za pružene usluge predstavljaju prihode budžeta.'
* Čl. 4 st. 3: 'Vijeće ministara …, na prijedlog Agencije, utvrđuje cijenu identifikacionih dokumenata, drugih dokumenata i usluga iz stava (2) ovog člana.'
* Čl. 8 st. 2: the identification documents are, among others, 'd) putnih isprava'.

**One price, one setter**, as in BIH-0266 and BIH-1725: each rule names the body that sets the price the applicant pays for the document (`Reading.wholePrice`, taken, because
čl. 19 st. 5 says 'cijenu', the word čl. 4 st. 3 uses). If it means only what is paid on top of the ordinary price for the quicker procedure (`.additionOnly`), both can be honoured
(`no_collision_if_addition_only`). The Ministry's instruction 86/14 čl. 4 is built that way: the ordinary price, and a 'naknada za dodatne troškove nadležnog organa' of 200 KM.

**Priority.** Two state laws. The Ministry's rule is earlier and covers one of the documents of ZA čl. 8 st. 2, in one case; the Council's is later and covers all of them. ZA names
travel documents, but nowhere those issued within a shorter time, so the Ministry's rule is the narrower one also when it is compared with the Council's rule for travel
documents alone (`conflict_travel_documents_alone`). No clause: ZA čl. 25 repeals only the law on central records and the decision on the CIPS directorate; čl. 1 st. 2 sends to
other laws on organisation only.
-/

namespace BihLaw.Findings.Bih3036

open BihLaw

/-- The documents of ZA čl. 8 st. 2. -/
inductive Document where
  | identityCard
  | foreignersIdentityCard
  | drivingLicence
  | travelDocument
  | vehicleRegistration
  | other
  deriving DecidableEq, Repr

/-- A price that is to be set. -/
structure Price where
  document : Document
  /-- the document is issued within a shorter time than ZPI čl. 19 st. 4 lays down -/
  shorterTime : Bool
  deriving DecidableEq, Repr

inductive Body where
  | ministryOfCivilAffairs
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- How the price is set. -/
structure Setting where
  /-- who sets the price of the document -/
  priceBy : Body
  /-- who sets what is paid on top for the quicker procedure, if that is another amount -/
  additionBy : Body
  /-- the Agency proposed the price -/
  agencyProposed : Bool
  deriving DecidableEq, Repr

/-- What 'cijenu … za izdavanje putnih isprava u kraćem roku' is. -/
inductive Reading where
  /-- the price of the document issued so -/
  | wholePrice
  /-- only the amount added to the ordinary price -/
  | additionOnly
  deriving DecidableEq, Repr

def zpi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

/-- ZPI čl. 19 st. 5 (quoted above). Conditions encoded: a travel document; issued within a shorter time than st. 4 lays down. Compliant: the Ministry sets the price. -/
def byMinistry (r : Reading) : Norm Price Setting :=
  { source := zpi "čl. 19 st. 5"
    enacted := 20080430
    scope := fun s => s.document = .travelDocument ∧ s.shorterTime = true
    deontic := .duty fun _ c => match r with
      | .wholePrice => c.priceBy = .ministryOfCivilAffairs
      | .additionOnly => c.additionBy = .ministryOfCivilAffairs }

/-- ZA čl. 4 st. 3 with čl. 8 st. 2 (quoted above). Condition encoded: an identification document, of any kind of čl. 8 st. 2 (every situation of this type is one). Compliant: the
Council of Ministers sets the price, on the Agency's proposal. -/
def byCouncil : Norm Price Setting :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 56/08", article := "čl. 4 st. 3, čl. 8 st. 2 tač. d" }
    enacted := 20080722
    scope := fun _ => True
    deontic := .duty fun _ c => c.priceBy = .councilOfMinisters ∧ c.agencyProposed = true }

/-- A passport to be issued within 72 hours. -/
def witness : Price := ⟨.travelDocument, true⟩

theorem collide : Collide (byMinistry .wholePrice) byCouncil witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h₁, h₂, _⟩ => Body.noConfusion (h₁.symm.trans h₂)⟩

/-- The witness in words: the price of a passport issued within 72 hours is to be changed. Set by the Ministry it leaves the law on the Agency unmet, set by the Council of
Ministers the law on travel documents. The earlier law has the special rule, the later the general one: no rule decides. -/
theorem conflict : GenuineConflict (byMinistry .wholePrice) byCouncil :=
  ⟨witness, collide,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, ⟨.identityCard, false⟩, trivial, fun h => Document.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! ## The comparison narrowed, and the readings not taken -/

/-- The Council's rule for travel documents alone, which ZA čl. 8 st. 2 tač. d names. -/
def byCouncilTravel : Norm Price Setting :=
  { byCouncil with scope := fun s => s.document = .travelDocument }

/-- Compared for travel documents alone the Ministry's rule is still the narrower one, and the conflict stays. -/
theorem conflict_travel_documents_alone : GenuineConflict (byMinistry .wholePrice) byCouncilTravel :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h₁, h₂, _⟩ => Body.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, ⟨.travelDocument, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- If the Ministry sets only the amount added for the quicker procedure, nothing collides: the Council sets the price, the Ministry the addition. -/
theorem no_collision_if_addition_only (s : Price) : ¬ Collide (byMinistry .additionOnly) byCouncil s :=
  fun ⟨_, _, h⟩ => h ⟨.councilOfMinisters, .ministryOfCivilAffairs, true⟩ ⟨rfl, rfl, rfl⟩

/-- The Ministry's rule dated by 60/13 (in force 7 August 2013), as if leaving st. 5 standing enacted it anew. -/
def byMinistryKept2013 : Norm Price Setting :=
  { byMinistry .wholePrice with enacted := 20130807 }

/-- Then it would be special and later, and would prevail. 60/13 only renumbered the paragraph, so this dating is not taken. -/
theorem settled_if_enacted_anew : Settled byMinistryKept2013 byCouncil := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Document.noConfusion (hp.2.2.1 ⟨.identityCard, false⟩ trivial).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id And.left
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by unfold Rank.Above; decide)
    · cases h
    · exact h

/-- ZPI čl. 28 st. 4, by 60/13: 'Na prijedlog Agencije, Vijeće ministara Bosne i Hercegovine utvrđuje cijenu putnih isprava.' -/
def byCouncilSameLaw : Norm Price Setting :=
  { source := zpi "čl. 28 st. 4"
    enacted := 20130807
    scope := fun s => s.document = .travelDocument
    deontic := .duty fun _ c => c.priceBy = .councilOfMinisters ∧ c.agencyProposed = true }

/-- Within the travel documents law čl. 19 st. 5 is the special rule and prevails, so čl. 28 st. 4 does not take this price from the Ministry. -/
theorem settled_within_travel_law : Settled (byMinistry .wholePrice) byCouncilSameLaw :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.travelDocument, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3036
