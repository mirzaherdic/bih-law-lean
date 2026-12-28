import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1973, cross-check (MH-2699)

Second formalization, written without reading `BihLaw.Findings.Bih1973` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2699 and the texts in
`corpus/canton-sarajevo/zakon-o-lokalnoj-samoupravi/`, `corpus/fbih/ustav-federacije-bosne-i-hercegovine/` and
`corpus/fbih/zakon-o-izboru-prestanku-mandata-opozivu-i-zamjeni-nacelnika-opcina-u-federaciji-bosne-i-hercegovine/`.

**What was read beside the cited paragraphs.**

* KS law čl. 1, 2 and 54: the law speaks of the municipalities of the canton; it applies to Grad Sarajevo only
  'shodno'. The Constitution has the city council elect the city's mayor (čl. VI.A st. 5 b), so the city is left out
  of all three norms by their own word 'općinski načelnik' / 'načelnik općina'.
* KS law čl. 33 st. 1: a vacant office is filled by the council too. The witness is not a vacancy.
* Constitution čl. VI.5 st. 1: 'Općinsko vijeće stvara uvjete za izbor općinskog načelnika': the council prepares the
  election, it is not said to elect.
* Law 19/08 čl. 7 st. 2: until a new election the council elects a person who performs the mayor's duty. That person is
  not the mayor; the situation type keeps the two apart (`Office`).
* Law 19/08 čl. 13 st. 2 repeals only the federal law of 20/04, and čl. 10 speaks of statutes: no clause ends the
  cantonal provision by name.
* Law 49/06 on the principles of local self-government čl. 58 st. 4: 'prestaju da važe odredbe kantonalnih zakona o
  lokalnoj samoupravi … koje su u suprotnosti sa odredbama ovog zakona', that is, of 49/06. 49/06 does not say who
  elects the mayor: čl. 13 st. 2 lists what the council elects (its chair and deputy chair) and ends with 'druge poslove
  utvrđene zakonom i statutom'. So čl. 28 st. 1 is not read as ended by it; the other reading is a control below.
* Izborni zakon BiH čl. 13.7: the mayor is elected 'u skladu s ovim Zakonom, ustavima, entitetskim zakonima i statutom
  općine', and 'ako se … bira neposredno' by the registered voters. It leaves the choice to the constitutions and
  entity laws and orders none of the norms here.
-/

namespace BihLaw.Findings.Bih1973CrossCheck

/-- The unit whose mayor is to be elected. -/
inductive LocalUnit where
  /-- A municipality ('općina'). -/
  | municipality
  /-- A city ('grad'), Grad Sarajevo among them. -/
  | city
  deriving DecidableEq

/-- The office to be filled. -/
inductive Office where
  /-- 'općinski načelnik'. -/
  | mayor
  /-- The person who performs the duty until a new election (law 19/08 čl. 7 st. 2), or while the mayor is absent. -/
  | acting
  deriving DecidableEq

/-- An office at the head of a local unit in the Federation has to be filled. -/
structure Situation where
  /-- The unit is in Kanton Sarajevo. -/
  inKantonSarajevo : Bool
  localUnit : LocalUnit
  office : Office
  /-- The office fell vacant before the end of the term. -/
  vacancy : Bool

/-- Whose vote gives the office. -/
inductive Elector where
  | council
  | voters
  deriving DecidableEq

/-- How the office is filled. Both bodies may vote on it; `chosenBy` is the one whose vote gives the office. -/
structure Election where
  chosenBy : Elector
  /-- A majority of the elected councillors votes for the person. -/
  councilMajority : Bool
  /-- The voters vote directly, without electors in between. -/
  direct : Bool
  secret : Bool
  /-- In the whole area of the municipality. -/
  wholeArea : Bool
  /-- Those who vote are entered in the central voters' register in that municipality. -/
  registeredVoters : Bool

def ksSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o lokalnoj samoupravi"
    gazette := "Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)"
    article := article }

def ustavSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

def zakonSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/08"
    article := article }

/-- KS law čl. 28 st. 1: "Općinskog načelnika bira Općinsko vijeće većinom glasova izabranih općinskih vijećnika, na način
i po postupku utvrđenom poslovnikom vijeća, u skladu sa statutom općine."

Conditions: a municipality of the canton, the office of its mayor, at the end of a term or in a vacancy (čl. 33 st. 1).
'U skladu sa statutom općine' concerns the manner; it is no clause that gives way to a higher act (`yields` stays
empty). The day the law of 1997 entered into force is not in the corpus and decides nothing here. -/
def ks28 : Norm Situation Election :=
  { source := ksSrc "čl. 28 st. 1"
    scope := fun s => s.inKantonSarajevo = true ∧ s.localUnit = .municipality ∧ s.office = .mayor
    deontic := .duty fun _ c => c.chosenBy = .council ∧ c.councilMajority = true }

/-- Constitution of the Federation čl. VI.3 st. 3: "Općinske vijećnike i općinskog načelnika biraju, demokratskim putem,
birači na neposrednim i tajnim izborima na cijelom području općine na način utvrđen zakonom."

Conditions: a municipality (of any canton) and the office of its mayor. 'Na način utvrđen zakonom' leaves the manner to
a law, not who elects. `outranks`: čl. IV.C.12 b, a law 'bilo kojeg kantona' found 'nije u skladu sa ovim ustavom' …
'neće se primjenjivati'. -/
def ustavVI3 : Norm Situation Election :=
  { source := ustavSrc "čl. VI.3 st. 3"
    scope := fun s => s.localUnit = .municipality ∧ s.office = .mayor
    outranks := fun src => src.jurisdiction = .canton "Sarajevo"
    deontic := .duty fun _ c =>
      c.chosenBy = .voters ∧ c.direct = true ∧ c.secret = true ∧ c.wholeArea = true }

/-- Law 19/08 čl. 4 st. 1: "Načelnik se bira direktnim izborom od birača upisanih u Centralni birački spisak u toj
općini." čl. 1: 'načelnik' is the mayor of a municipality in the Federation. In force 17. 4. 2008 (čl. 13 st. 1). -/
def zakon4 : Norm Situation Election :=
  { source := zakonSrc "čl. 4 st. 1"
    enacted := 20080417
    scope := fun s => s.localUnit = .municipality ∧ s.office = .mayor
    deontic := .duty fun _ c => c.chosenBy = .voters ∧ c.direct = true ∧ c.registeredVoters = true }

/-- A municipality of Kanton Sarajevo (Ilidža, say) elects its mayor at the end of a regular term. -/
def witness : Situation :=
  { inKantonSarajevo := true, localUnit := .municipality, office := .mayor, vacancy := false }

/-- A municipality in Kanton Sarajevo has to get a new mayor at the end of the regular term. čl. 28 st. 1 of the
canton's law has the municipal council elect the mayor by a majority of its members; čl. VI.3 st. 3 of the Federation's
Constitution has the voters elect the mayor directly and secretly. One office is given either by the council's vote or
by the voters', so no election honours both. The norms stand in different legal orders and ranks and neither yields. -/
theorem conflict : GenuineConflict ks28 ustavVI3 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Elector.noConfusion (h.1.1.symm.trans h.2.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same situation under the federal law that carries the Constitution out. -/
theorem conflict_zakon : GenuineConflict ks28 zakon4 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Elector.noConfusion (h.1.1.symm.trans h.2.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norms collide wherever the cantonal one speaks, in a vacancy too. -/
theorem collide_everywhere (s : Situation) (h : ks28.scope s) : Collide ks28 ustavVI3 s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.2,
    fun _ hc => Elector.noConfusion (hc.1.1.symm.trans hc.2.1)⟩

/-- *Lex superior*: the Constitution is the norm to apply. That does not cure the cantonal provision. -/
theorem constitution_prevails : PrevailsBy .superior ustavVI3 ks28 :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-! ## Controls -/

/-- The Constitution's rule and the federal law can be honoured together. -/
theorem federal_norms_agree (s : Situation) : ¬ Collide ustavVI3 zakon4 s :=
  fun h => h.2.2 ⟨.voters, false, true, true, true, true⟩ ⟨⟨rfl, rfl, rfl, rfl⟩, rfl, rfl, rfl⟩

/-- A city is outside the norms: the city council elects its mayor under the Constitution itself (čl. VI.A st. 5 b). -/
theorem no_collision_city (s : Situation) (h : s.localUnit = .city) : ¬ Collide ks28 ustavVI3 s := by
  intro hc
  have := hc.1.1.2.1
  rw [h] at this
  cases this

/-- A person who only performs the duty until a new election is not the mayor. -/
theorem no_collision_acting (s : Situation) (h : s.office = .acting) : ¬ Collide ks28 ustavVI3 s := by
  intro hc
  have := hc.1.1.2.2
  rw [h] at this
  cases this

/-- The reading not taken: 'bira Općinsko vijeće' only has the council vote on whoever the voters elected. The article
calls the council's act the election and čl. 29 item 5 has the council dismiss the mayor too, so nothing speaks for it. -/
def ks28Confirms : Norm Situation Election :=
  { ks28 with deontic := .duty fun _ c => c.councilMajority = true }

theorem no_conflict_if_council_only_confirms : ¬ GenuineConflict ks28Confirms ustavVI3 := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨.voters, true, true, true, true, true⟩ ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- The reading not taken: čl. 58 st. 4 of the law 49/06 ended čl. 28 st. 1 on 7. 9. 2006. It ends only what is contrary to
49/06, which does not say who elects the mayor. Read more widely, the provision would no longer govern anything. -/
def ks28Ended : Norm Situation Election :=
  { ks28 with
    exceptions := [{ source :=
                       { jurisdiction := .fbih, rank := .law
                         act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
                         gazette := "Službene novine Federacije BiH 49/06"
                         article := "čl. 58 st. 4" }
                     holds := fun _ => True }] }

theorem no_conflict_if_ended : ¬ GenuineConflict ks28Ended ustavVI3 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, trivial⟩) h

end BihLaw.Findings.Bih1973CrossCheck
