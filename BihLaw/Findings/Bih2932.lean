import BihLaw.Defeasible

/-!
# BIH-2932: a collector with nine registered old weapons in Kanton Sarajevo: the permit is issued from nine pieces (čl. 33 st. 1) vs it is a document for who has more than ten (čl. 5 st. 1 tač. c item 5)

Formalized in MH-2046. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26 (in force 15 May 2026).

**The text.**
* čl. 33 st. 1: 'Nadležna policijska uprava izdaje odobrenje za sakupljanje starog oružja fizičkom licu, pravnom licu i obrtniku koji se bavi sakupljanjem starog oružja ili kolekcionarstvom, koji posjeduje najmanje
  četiri, odnosno devet komada za kolekcionare, registrovanog starog oružja i raspolaže prostornim i tehničkim uslovima za smještaj i čuvanje, kojima se obezbjeđuje da staro oružje ne dođe u posjed neovlaštenih lica
  i ne ugrozi bezbjednost ljudi i objekata.'
* čl. 33 st. 2: 'Nadležna policijska uprava izdaje odobrenje za sakupljanje starog oružja ili kolekcionarstvo fizičkom licu koje ispunjava opće i posebne uslove iz člana 11. ovog zakona i stava (1) ovog člana.'
* čl. 5 st. 1 tač. c item 5: '"kolekcionarska dozvola" je isprava za sakupljanje i držanje starog oružja koja se izdaje fizičkom, pravnom licu i obrtniku odnosno kolekcionaru koje posjeduje više od deset komada
  različitog registrovanog oružja, bez prava nošenja'.

**Modelling choices.**
* Situation: an application of a natural person for the collector's document. Conduct: what the department does.
* **One document** (`Document.same`). Čl. 33 speaks of the 'odobrenje … za kolekcionarstvo', the definition of the 'kolekcionarska dozvola', and čl. 9 st. 1 lists the 'odobrenje za sakupljanje starog oružja' (tač. f) and the
  'kolekcionarska dozvola' (tač. h) apart. But čl. 12 st. 8 speaks of the 'kolekcionarsku dozvolu iz člana 33. ovog zakona', and no other article issues that permit. So for a collector čl. 33 issues the permit. If it
  issued him only the approval of tač. f, nothing would collide (`no_collision_if_two_documents`).
* **The definition as a rule.** 'Koja se izdaje … koje posjeduje više od deset komada' says to whom the document is issued, so the department may not issue it to who has ten or fewer. The main objection: a
  definition may only describe the usual case, as the one of the 'odobrenje za držanje oružja' does (item 2 names legal persons only, čl. 9 st. 1 tač. d gives it to natural persons too). Then čl. 33 alone decides
  (`no_collision_if_description`). No words of the act say which; here the definition gives a number of its own, different from the one in čl. 33.
* *Specialis*: the definition is taken as a rule for applicants with ten pieces or fewer, so the conditions cross (three pieces: only the definition; twelve: only čl. 33). If it is compared as a limit on every issue of the
  permit, čl. 33 with its conditions is the narrower rule and prevails (`settled_if_general_limit`). Nothing in the text chooses.
* The definition counts all registered weapons, čl. 33 the old ones: `others` are registered weapons that are not old. The witness has none. 'Različitog' is met: his pieces differ.
* Who may hold nine old weapons before this permit: a person with the approval to collect old weapons, issued from four pieces on (čl. 33 st. 1; without it at most four, čl. 32 st. 1).
* Two conditions are assessed by a body and are open terms: the space for keeping the weapons and the absence of circumstances that point to misuse. Čl. 3 (state bodies) is left out of both norms.
-/

namespace BihLaw.Findings.Bih2932

/-- A natural person's application for the collector's document. -/
structure Application where
  /-- a 'kolekcionar' (čl. 5 st. 1 tač. d item 7) -/
  collector : Bool
  /-- registered old weapons, each different -/
  old : Nat
  /-- other registered weapons -/
  others : Nat
  /-- čl. 11 st. 4 tač. a, čl. 12: a purpose the law accepts as a justified reason, such as hunting, with its certificates -/
  reason : Bool
  /-- čl. 11 st. 4 tač. b: aged 21 or more -/
  aged21 : Bool
  /-- čl. 11 st. 4 tač. c, d, e: no conviction, charge or misdemeanour named there, no unpaid fine -/
  cleanRecord : Bool
  /-- čl. 11 st. 5: health, knowledge of the rules, the statement on safe keeping -/
  specialConditions : Bool
  deriving DecidableEq, Repr

/-- What the department decides. -/
inductive Decision where
  | permit
  | approvalOldWeapons
  | refuse
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article }

/-- The space and the equipment for keeping the collection. -/
def safeSpace : OpenTerm Application :=
  { term := "raspolaže prostornim i tehničkim uslovima za smještaj i čuvanje, kojima se obezbjeđuje da staro oružje ne dođe u posjed neovlaštenih lica"
    source := src "čl. 33 st. 1"
    decidedBy := "the commission of the police department (čl. 33 st. 4, čl. 11 st. 10)"
    why := "the law sets no measure for the space" }

/-- No circumstances that point to misuse. -/
def noMisuse : OpenTerm Application :=
  { term := "da ne postoje druge okolnosti koje ukazuju da bi oružje moglo biti zloupotrijebljeno"
    source := src "čl. 11 st. 4 tač. f"
    decidedBy := "the commission of the police department (čl. 33 st. 4, čl. 11 st. 10)"
    why := "the list of circumstances is open ('kao i druge okolnosti')" }

/-- Which document čl. 33 issues to a collector. -/
inductive Document where
  /-- the collector's permit (čl. 12 st. 8: 'kolekcionarsku dozvolu iz člana 33.') -/
  | same
  /-- only the approval of čl. 9 st. 1 tač. f -/
  | separate
  deriving DecidableEq, Repr

/-- čl. 33 st. 1 and 2 (quoted above). Conditions encoded: a collector; at least nine registered old weapons; the space; the general and special conditions of čl. 11 st. 4 and 5. -/
def issue (d : Document) : Norm Application Decision :=
  { source := src "čl. 33 st. 1, 2"
    enacted := 20260515
    scope := fun s => s.collector = true ∧ 9 ≤ s.old ∧ safeSpace.Holds s ∧
      s.reason = true ∧ s.aged21 = true ∧ s.cleanRecord = true ∧ s.specialConditions = true ∧ noMisuse.Holds s
    deontic := .duty fun _ c => match d with
      | .same => c = .permit
      | .separate => c = .approvalOldWeapons }

/-- čl. 5 st. 1 tač. c item 5 (quoted above). Condition encoded: the applicant has ten registered weapons or fewer. Compliant: not to issue the permit. -/
def onlyAboveTen : Norm Application Decision :=
  { source := src "čl. 5 st. 1 tač. c item 5"
    enacted := 20260515
    scope := fun s => s.old + s.others ≤ 10
    deontic := .duty fun _ c => c ≠ .permit }

/-- A hunter who collects old weapons and has nine of them. -/
def witness : Application :=
  { collector := true, old := 9, others := 0, reason := true, aged21 := true, cleanRecord := true, specialConditions := true }

/-- The same person with twelve. -/
def twelve : Application := { witness with old := 12 }

/-- The same person with three. -/
def three : Application := { witness with old := 3 }

/-- What the commission must have found for an applicant. -/
def Assessed (s : Application) : Prop := Determined [safeSpace, noMisuse] s

theorem issue_scope (d : Document) {s : Application} (h : Assessed s) (hc : s.collector = true) (hn : 9 ≤ s.old)
    (h1 : s.reason = true) (h2 : s.aged21 = true) (h3 : s.cleanRecord = true) (h4 : s.specialConditions = true) :
    (issue d).scope s :=
  ⟨hc, hn, h _ (List.Mem.head _), h1, h2, h3, h4, h _ (List.Mem.tail _ (List.Mem.head _))⟩

theorem collide (h : Assessed witness) : Collide (issue .same) onlyAboveTen witness :=
  ⟨Norm.applies_of_no_exceptions rfl (issue_scope _ h rfl (by decide) rfl rfl rfl rfl),
    Norm.applies_of_no_exceptions rfl (show (9 + 0 : Nat) ≤ 10 by decide), fun _ hc => hc.2 hc.1⟩

/-- The witness in words: a hunter who collects old weapons has nine different registered ones and nothing else, and the commission finds all conditions of čl. 33 met. Čl. 33 has the department issue the collector's
document from nine pieces on; the definition of that document has it issued only to who has more than ten. The department can issue or refuse, not both. Neither rule is narrower: čl. 33 also covers a collection of twelve, the
definition also one of three. The second hypothesis, for the collection of twelve, only serves that comparison. -/
theorem conflict (h : Assessed witness) (h12 : Assessed twelve) : GenuineConflict (issue .same) onlyAboveTen :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := twelve) (issue_scope _ h12 rfl (by decide) rfl rfl rfl rfl)
        (show ¬ (12 + 0 : Nat) ≤ 10 by decide))
      (not_moreSpecific_of (t := three) (show (3 + 0 : Nat) ≤ 10 by decide) (fun hs => absurd hs.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If čl. 33 issued a collector another document than the one defined, both rules could be kept. -/
theorem no_collision_if_two_documents (s : Application) : ¬ Collide (issue .separate) onlyAboveTen s :=
  fun hc => hc.2.2 .approvalOldWeapons ⟨rfl, by intro h; cases h⟩

/-- The definition as a mere description asks nothing of the department. -/
def description : Norm Application Decision := { onlyAboveTen with deontic := .duty fun _ _ => True }

/-- Then čl. 33 alone decides. The main objection. -/
theorem no_collision_if_description (s : Application) : ¬ Collide (issue .same) description s :=
  fun hc => hc.2.2 .permit ⟨rfl, trivial⟩

/-- The definition as a limit on every issue of the permit. -/
def generalLimit : Norm Application Decision :=
  { onlyAboveTen with
    scope := fun _ => True
    deontic := .duty fun s c => c = .permit → 10 < s.old + s.others }

/-- Compared so, čl. 33 is the narrower rule and prevails. -/
theorem settled_if_general_limit : Settled (issue .same) generalLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, three, trivial, fun hs => absurd hs.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With more than ten registered weapons nothing collides. -/
theorem no_collision_above_ten (s : Application) (h : 10 < s.old + s.others) : ¬ Collide (issue .same) onlyAboveTen s :=
  fun hc => Nat.not_le_of_gt h hc.2.1.1

end BihLaw.Findings.Bih2932
