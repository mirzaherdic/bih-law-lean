import BihLaw.Defects

/-!
# BIH-3991: election to a teaching title at a college in Unsko-sanski kanton must rest on the draft decision of a faculty council, an organ a college does not have (Zakon o visokom obrazovanju čl. 107 st. 2)

Formalized in MH-3216. Zakon o visokom obrazovanju na području Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 26/24.

**The duty.**
* čl. 107 st. 1: 'Izbor kandidata u naučno-nastavna, umjetničko-nastavna, nastavna i saradnička zvanja vrši senat.' 'Nastavna zvanja' exist only at a college (čl. 90 st. 4: 'Nastavna zvanja na visokoj školi su: a) profesor visoke
  škole; b) predavač visoke škole').
* čl. 107 st. 2: 'Odluka o izboru u zvanje donosi se većinom glasova ukupnog broja članova senata, a na osnovu prijedloga odluke vijeća fakulteta i izvještaja komisije iz člana 105. ovog Zakona.'
* čl. 102 st. 3: 'Izbor u zvanje nastavnika i saradnika visokoškolska ustanova obavlja u roku od šest mjeseci od dana objavljivanja konkursa.' So once the competition is published the institution must decide; leaving the post
  undecided does not comply.

**What the law makes possible.**
* čl. 76 st. 2: 'Organi visoke škole su: a) upravni odbor; b) senat; c) direktor.' St. 3: 'Organi fakulteta, odnosno umjetničke akademije su: a) nastavno-naučno, odnosno nastavno-umjetničko vijeće; b) dekan.'
* čl. 87 st. 1: 'Stručni organ fakulteta, odnosno umjetničke akademije je nastavno-naučno vijeće, odnosno nastavno-umjetničko vijeće (u daljnjem tekstu: vijeće).'
* čl. 74 st. 1: 'Fakultet je organizaciona jedinica univerziteta'. So a college has no faculty and no council of one.

**The reading** (`Reading`).
* `.letter`, on which the theorem rests: the draft of a 'vijeće' of a faculty (or academy, čl. 87 st. 1) is the basis of every decision on an election, as st. 2 says without a distinction.
* `.whereFaculty`: the draft is asked for only where there is a faculty. For it: čl. 87 st. 6 tač. f has the council draft the decision for 'naučno-nastavno, odnosno umjetničko-nastavno zvanje', the titles of a university. Against it:
  čl. 107 st. 1 names the 'nastavna zvanja' of a college, and st. 2 governs every election of st. 1.
* `.senateInstead`: at a college the senate takes the council's place, as čl. 104 st. 1, 6 and 7 say in so many words ('Vijeće organizacione jedinice univerziteta, odnosno senat visoke škole') for the commission on the trial
  lecture. čl. 107 does not say it.
* `.statutoryOrgan`: an organ the college sets up by its statute (čl. 76 st. 4: 'Visokoškolska ustanova može uspostaviti i druge organe') would do. It is no council of a faculty.
On each of the last three the duty can be met (`whereFaculty_meetable`, `senateInstead_meetable`, `statutoryOrgan_meetable`). No words of the act choose between them and the letter.

Modelling choices.
* Situation: an election at a faculty or academy of a university, or at a college, by its senate. Other units of a university (institutes) are left out, and so is the first election at a new institution, made before there is a
  senate by the founding commission (rulebook 19/26 čl. 12 st. 4 tač. c).
* The report of the commission of čl. 105 is taken as obtainable everywhere, although čl. 105 st. 1 has the 'vijeće organizacione jedinice' appoint it: the defect does not rest on it.
* The state framework law (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) has the senate elect 'na prijedlog naučno-nastavnog vijeća, odnosno naučnoistraživačkog vijeća organizacione jedinice'; it gives a college no council.
-/

namespace BihLaw.Findings.Bih3991

/-- Where the candidate is elected. -/
inductive Place where
  /-- a faculty or art academy of a university (čl. 74) -/
  | faculty
  /-- a college (čl. 31) -/
  | college
  deriving DecidableEq, Repr

structure Election where
  place : Place
  /-- the competition was published (čl. 102 st. 1) -/
  published : Bool
  /-- the institution has its senate; otherwise it is only being founded -/
  hasSenate : Bool
  deriving DecidableEq, Repr

/-- Whose draft decision the senate has before it. -/
inductive Draft where
  /-- the council of the faculty or academy -/
  | council
  /-- the senate's own -/
  | senate
  /-- another organ, set up by the statute (čl. 76 st. 4) -/
  | statutory
  /-- none -/
  | absent
  deriving DecidableEq, Repr

structure Decision where
  /-- taken within six months of the publication (čl. 102 st. 3) -/
  inTime : Bool
  /-- by a majority of all members of the senate -/
  majority : Bool
  /-- on the report of the commission of čl. 105 -/
  report : Bool
  draft : Draft
  deriving DecidableEq, Repr

inductive Reading where
  | letter
  | whereFaculty
  | senateInstead
  | statutoryOrgan
  deriving DecidableEq, Repr

/-- The draft is one čl. 107 st. 2 accepts. -/
def Accepted : Reading → Election → Draft → Prop
  | .letter, _, d => d = .council
  | .whereFaculty, e, d => e.place = .faculty → d = .council
  | .senateInstead, e, d => d = .council ∨ (e.place = .college ∧ d = .senate)
  | .statutoryOrgan, e, d => d = .council ∨ (e.place = .college ∧ d = .statutory)

/-- A council gives a draft only where there is one: at a faculty or academy (čl. 74 st. 1, 76 st. 2, 3, 87 st. 1). -/
def Possible (e : Election) (d : Draft) : Prop := d = .council → e.place = .faculty

/-- čl. 107 st. 2 with čl. 102 st. 3 (quoted above). Conditions encoded: a published competition for a title of čl. 107 st. 1, at an institution whose senate elects. Compliant: a decision in time, by the majority of all members, on
the commission's report and on an accepted draft that can exist. -/
def decide107 (r : Reading) : Norm Election Decision :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article := "čl. 107 st. 2" }
    scope := fun e => e.published = true ∧ e.hasSenate = true
    deontic := .duty fun e c => c.inTime = true ∧ c.majority = true ∧ c.report = true ∧ Accepted r e c.draft ∧ Possible e c.draft }

/-- Witness: a college with its senate has published a competition for a college lecturer (a hypothetical case). -/
def witness : Election := { place := .college, published := true, hasSenate := true }

/-- At every college the duty governs, no decision complies: whatever organs its statute adds, it has no faculty council. -/
theorem at_every_college (e : Election) (hc : e.place = .college) (hp : e.published = true) (hs : e.hasSenate = true) :
    ImpossibleDutyAt (decide107 .letter) e :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hp, hs⟩, fun _ h => Place.noConfusion (hc.symm.trans (h.2.2.2.2 h.2.2.2.1))⟩

/-- The senate of the college must decide on the published competition, čl. 107 st. 2 wants the draft of a faculty council as the basis, and a college has none; so no decision complies. -/
theorem defect : ImpossibleDuty (decide107 .letter) := ⟨witness, at_every_college witness rfl rfl rfl⟩

/-- Control: at a faculty or academy the duty can be met, on every reading. -/
theorem faculty_meetable (r : Reading) (e : Election) (h : e.place = .faculty) : ¬ ImpossibleDutyAt (decide107 r) e := fun hi =>
  hi.2 ⟨true, true, true, .council⟩ ⟨rfl, rfl, rfl, by
    cases r
    · exact rfl
    · exact fun _ => rfl
    · exact Or.inl rfl
    · exact Or.inl rfl, fun _ => h⟩

/-- If the draft is asked for only where there is a faculty, the duty can always be met. -/
theorem whereFaculty_meetable : ¬ ImpossibleDuty (decide107 .whereFaculty) := fun ⟨e, hi⟩ => by
  cases h : e.place with
  | faculty => exact faculty_meetable _ e h hi
  | college => exact hi.2 ⟨true, true, true, .absent⟩ ⟨rfl, rfl, rfl, fun hf => Place.noConfusion (h.symm.trans hf), fun hd => Draft.noConfusion hd⟩

/-- If the senate takes the council's place at a college (as in čl. 104 st. 1), the duty can always be met. -/
theorem senateInstead_meetable : ¬ ImpossibleDuty (decide107 .senateInstead) := fun ⟨e, hi⟩ => by
  cases h : e.place with
  | faculty => exact faculty_meetable _ e h hi
  | college => exact hi.2 ⟨true, true, true, .senate⟩ ⟨rfl, rfl, rfl, Or.inr ⟨h, rfl⟩, fun hd => Draft.noConfusion hd⟩

/-- If an organ set up by the college's statute would do, the duty can always be met. -/
theorem statutoryOrgan_meetable : ¬ ImpossibleDuty (decide107 .statutoryOrgan) := fun ⟨e, hi⟩ => by
  cases h : e.place with
  | faculty => exact faculty_meetable _ e h hi
  | college => exact hi.2 ⟨true, true, true, .statutory⟩ ⟨rfl, rfl, rfl, Or.inr ⟨h, rfl⟩, fun hd => Draft.noConfusion hd⟩

end BihLaw.Findings.Bih3991
