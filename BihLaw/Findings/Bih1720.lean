import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1720 (rejected): the conditions of election to a scientific title in the Kanton 10 research law (čl. 24) and the points of the state instruction (čl. 6 and 9) are cumulative

Formalized in MH-1267; decided as its twins BIH-1264 (Tuzlanski kanton) and BIH-1336 (Kanton Sarajevo).

Zakon o znanstvenoistraživačkoj djelatnosti (Narodne novine Hercegbosanske županije 5/99):
* čl. 24 st. 2 (in the print 'Uvjeli za izbor su'): 'za znanstvenog suradnika: znanstveni stupanj doktora znanosti i najmanje tri
  recenzirana znanstvena rada …, objavljena u afirmiranim znanstvenim časopisima i zbornicima'; five papers or results in
  application, and training of researchers, for viši znanstveni suradnik; eight cited papers, a monograph or recognised results,
  and training of researchers for znanstveni savjetnik; st. 4: for the same or a higher title only works since the last election;
* čl. 24 st. 5: 'Bliži uvjeti za izbor u znanstveno zvanje utvrđuju se pravilima odnosno statutom znanstvenoistraživačke pravne
  osobe';
* čl. 29: the scientific council elects 'uz prethodno pribavljenu suglasnost sveučilišta', which the university may refuse
  (čl. 32 st. 2);
* čl. 43 lets the Ministry annul an election made against the law, čl. 45 st. 1 no. 2 fines titles given 'suprotno člancima 24. i
  26.'. No article obliges a council to elect whoever meets čl. 24, or gives such a person a right to the title.

Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja (Službeni
glasnik BiH 47/12): čl. 6 'Minimalni uslovi za sticanje naučnih zvanja su: a) Za naučnog saradnika može biti biran
kandidat koji: … 2) ima minimum kvantitativih uslova predviđenih članom 9. …'; čl. 11: 'Na osnovu ovog Uputstva nadležna
ministarstva u Bosni i Hercegovini donijet će ili uskladiti postojeće pravilnike …'.

Modelling choices.
* Situation: a candidate for one of the three scientific titles. Conduct: the scientific council elects or does not.
* **What čl. 24 says.** It lists conditions, st. 5 adds the closer conditions of the statute, and čl. 29 the university's consent.
  So the law does not say that čl. 24 st. 2 is enough: both norms limit whom a council may elect, and neither obliges it to elect.
* **The difference from the twins.** Their laws add the criteria of a canton's rulebook, which framework law 43/09 čl. 12 st. 2 wants
  in accordance with the instruction. Here the statute adds them, and nothing in the law makes a statute ask for points. A statute
  that is silent does not turn a list of conditions into a permission, so `no_collision` does not depend on it. Only the
  candidate's reading, a permission to elect whoever meets čl. 24, collides (`collide_if_enough_alone`).
* The instruction is given its widest reach, as if it bound the council directly. Its addressees are the ministries that make the
  rulebooks (čl. 1, 11). If it reaches only them, there is less to collide.
* Points are counted in thousandths, after the share by number of authors (čl. 9 st. 2, 3) and the cap at the end of čl. 9
  st. 1 tač. c, so that every value of čl. 7 is whole.
-/

namespace BihLaw.Findings.Bih1720

/-- The scientific titles (research law čl. 24 st. 1; instruction čl. 2). -/
inductive Title where
  | suradnik
  | visiSuradnik
  | savjetnik
  deriving Repr, DecidableEq

/-- The three groups of sciences of instruction čl. 5. -/
inductive Group where
  /-- Natural, medical and health sciences. -/
  | one
  /-- Engineering, technology and agricultural sciences. -/
  | two
  /-- Social sciences and humanities. -/
  | three
  deriving Repr, DecidableEq

structure Candidate where
  title : Title
  group : Group
  /-- 'znanstveni stupanj doktora znanosti'. -/
  doctorate : Bool
  /-- Reviewed papers of the kind the title asks for; after an earlier election only those since then (čl. 24 st. 4). -/
  papers : Nat
  /-- A published reviewed scientific monograph (since the last election, if any). -/
  monograph : Bool
  /-- 'rezultati vlastitih istraživanja u primjeni' (since the last election, if any). -/
  appliedResults : Bool
  /-- 'doprinos u podizanju novog znanstvenoistraživačkog kadra' in one of the ways of čl. 24 st. 3. -/
  training : Bool
  /-- At least one election period spent in the title directly below, in the field (instruction čl. 6 tač. b no. 1, tač. c no. 1). -/
  periodBelow : Bool
  /-- The candidate meets the closer conditions of the statute (čl. 24 st. 5). -/
  statuteMet : Bool
  /-- The university has consented, or is taken not to object (čl. 29, 32). -/
  consent : Bool
  /-- Total points, in thousandths (instruction čl. 7 and 9). -/
  points : Nat
  /-- Points from the categories of row 1 of the table for the title and group. -/
  row1 : Nat
  /-- Points from the categories of row 2. -/
  row2 : Nat
  /-- One paper of the listed national categories in a language of the constituent peoples (čl. 9 st. 1). -/
  nationalPaper : Bool
  deriving Repr

inductive Decision where
  | elect
  | notElect
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o znanstvenoistraživačkoj djelatnosti",
    gazette := "Narodne novine Hercegbosanske županije 5/99",
    article := "čl. 24 st. 2, 4, 5, čl. 29" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja",
    gazette := "Službeni glasnik BiH 47/12",
    article := "čl. 6, 9 st. 1" }

/-- 'afirmiranim znanstvenim časopisima i zbornicima' (čl. 24 st. 2, first two titles): the law gives no list or measure. -/
def established : OpenTerm Candidate :=
  { term := "afirmiranim znanstvenim časopisima i zbornicima"
    source := { cantonSource with article := "čl. 24 st. 2" }
    decidedBy := "the scientific council, on the commission's proposal (čl. 29, 31)"
    why := "the law does not say which journals and collections are established" }

/-- What čl. 24 st. 2 asks of znanstveni savjetnik beyond the counts: papers 'koji utječu na razvoj znanstvenih polja', results
'priznati u znanstvenoj javnosti'. -/
def influence : OpenTerm Candidate :=
  { term := "koji utječu na razvoj znanstvenih polja"
    source := { cantonSource with article := "čl. 24 st. 2" }
    decidedBy := "the scientific council, on the commission's proposal (čl. 29, 31)"
    why := "the law gives no measure of a paper's influence on the development of a field" }

/-- The conditions of čl. 24 st. 2 for each title. -/
def LawConditions (k : Candidate) : Prop :=
  k.doctorate = true ∧
  match k.title with
  | .suradnik => 3 ≤ k.papers ∧ established.Holds k
  | .visiSuradnik => ((5 ≤ k.papers ∧ established.Holds k) ∨ k.appliedResults = true) ∧ k.training = true
  | .savjetnik => 8 ≤ k.papers ∧ influence.Holds k ∧ (k.monograph = true ∨ k.appliedResults = true) ∧ k.training = true

/-- The minima of instruction čl. 9 st. 1 in thousandths: total, row 1, row 2. -/
def minima : Title → Group → Nat × Nat × Nat
  | .suradnik, .one => (16000, 10000, 5000)
  | .suradnik, .two => (16000, 9000, 4000)
  | .suradnik, .three => (16000, 10000, 7000)
  | .visiSuradnik, .one => (38000, 30000, 18000)
  | .visiSuradnik, .two => (38000, 30000, 12000)
  | .visiSuradnik, .three => (38000, 30000, 20000)
  | .savjetnik, .one => (55000, 45000, 32000)
  | .savjetnik, .two => (55000, 45000, 26000)
  | .savjetnik, .three => (55000, 45000, 34000)

/-- Instruction čl. 6 with čl. 9: the doctorate for naučni saradnik, one period in the title below for the others, and the minima;
for naučni savjetnik in groups one and two also the paper in a language of the constituent peoples. -/
def StateConditions (k : Candidate) : Prop :=
  (if k.title = .suradnik then k.doctorate = true else k.periodBelow = true) ∧
  (minima k.title k.group).1 ≤ k.points ∧
  (minima k.title k.group).2.1 ≤ k.row1 ∧
  (minima k.title k.group).2.2 ≤ k.row2 ∧
  (k.title = .savjetnik → k.group ≠ .three → k.nationalPaper = true)

/-- Čl. 24 with čl. 29: a council may elect only a person who meets the law's conditions **and** those of the statute, with the
university's consent. -/
def cantonElection : Norm Candidate Decision :=
  { source := cantonSource
    enacted := 19990518
    scope := fun _ => True
    deontic := .duty fun k d => d = .elect → LawConditions k ∧ k.statuteMet = true ∧ k.consent = true }

/-- Instruction čl. 6 and 9, read as binding the council directly: only a candidate with the minima may be elected. -/
def stateMinimum : Norm Candidate Decision :=
  { source := stateSource
    enacted := 20120619
    scope := fun _ => True
    deontic := .duty fun k d => d = .elect → StateConditions k }

/-- The two sets of conditions add up: not electing a candidate who misses either honours both norms. -/
theorem no_collision (k : Candidate) : ¬ Collide cantonElection stateMinimum k := by
  rintro ⟨_, _, h⟩
  exact h .notElect ⟨(nomatch ·), (nomatch ·)⟩

/-- No genuine conflict in any situation: the rejection of BIH-1720. -/
theorem not_genuine : ¬ GenuineConflict cantonElection stateMinimum := by
  rintro ⟨k, hk, _⟩
  exact no_collision k hk

/-- A candidate who meets both sets of conditions can be elected with both norms honoured, so the rejection does not rest on
electing nobody. -/
theorem election_honours_both (k : Candidate) (hl : LawConditions k) (hs : k.statuteMet = true) (hc : k.consent = true)
    (hp : StateConditions k) :
    (Decision.elect = .elect → LawConditions k ∧ k.statuteMet = true ∧ k.consent = true) ∧
    (Decision.elect = .elect → StateConditions k) :=
  ⟨fun _ => ⟨hl, hs, hc⟩, fun _ => hp⟩

/-- The candidate's reading, not taken: čl. 24 st. 2 allows the election of whoever meets it. -/
def cantonAlone : Norm Candidate Decision :=
  { cantonElection with
    scope := LawConditions
    deontic := .permission fun _ _ => True }

/-- A doctor of science in the natural sciences with three single-author papers in a 'naučni časopis' (R53, 1 point each) and the
dissertation (R71, 6 points): 9 points of 16, none in the two rows. -/
def witness : Candidate :=
  { title := .suradnik, group := .one, doctorate := true, papers := 3, monograph := false, appliedResults := false,
    training := false, periodBelow := false, statuteMet := true, consent := true, points := 9000, row1 := 0, row2 := 0,
    nationalPaper := false }

/-- What the rejection rests on: read as a permission, čl. 24 st. 2 collides with the points, for a candidate whose journals the
council finds established. -/
theorem collide_if_enough_alone (h : established.Holds witness) : Collide cantonAlone stateMinimum witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 3, h⟩,
    Norm.applies_of_no_exceptions rfl trivial, .elect, trivial, ?_⟩
  intro hn
  have hp : 16000 ≤ 9000 := (hn rfl).2.1
  omega

end BihLaw.Findings.Bih1720
