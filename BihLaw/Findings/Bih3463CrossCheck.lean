import BihLaw.Defeasible

/-!
# BIH-3463, cross-check (MH-2510)

Arrest and detention of a judge of a court in Unsko-sanski kanton. Written from the articles and the claim alone,
before the first module was opened. After the comparison the suspicion, the prognoses of čl. 146 and the need for
detention were made open terms, and the hearing was dropped where čl. 145 st. 2 does not ask for it.
-/

namespace BihLaw.Findings.Bih3463CrossCheck

inductive Person where
  /-- a judge of the cantonal court (not its president) or of a municipal court in the canton -/
  | judgeInCanton
  /-- the president of the Kantonalni sud, the highest court of the canton (čl. V.C.9) -/
  | presidentOfCantonalCourt
  | other
  deriving DecidableEq

structure Case where
  person : Person
  /-- 'ako se krije' (čl. 146 st. 1 tač. a) -/
  inHiding : Bool
  /-- The heaviest prison sentence for the offence, in years (čl. 146 st. 1 tač. c, d). -/
  maxSentence : Nat
  /-- 'na prijedlog tužitelja' (čl. 148 st. 1) -/
  proposed : Bool
  /-- The court has heard the suspect (čl. 145 st. 2). -/
  heard : Bool
  /-- The suspicion concerns an opinion or a decision given in office (state Zakon o VSTV čl. 87 st. 1). -/
  forOpinionOrDecision : Bool

inductive Deprivation where
  | policeArrest
  | courtDetention
  deriving DecidableEq

/-- What is done: the person is deprived of liberty or not, and which prior approvals there are. -/
structure Conduct where
  deprived : Option Deprivation
  approvedByPresident : Bool
  approvedBySession : Bool

def kzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

def ustavUsk : String := "Ustav Unsko-sanskog kantona"
def ustavGazette : String := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst), 11/04"

/-! ## Open terms -/

def grounds : OpenTerm Case where
  term := "osnovi sumnje"
  source := kzp "čl. 153 st. 1"
  decidedBy := "the police body, then the prosecutor (čl. 153 st. 5)"
  why := "whether the known facts point to the person is a judgment on the evidence of the case"

def founded : OpenTerm Case where
  term := "osnovana sumnja"
  source := kzp "čl. 146 st. 1"
  decidedBy := "the judge for preliminary proceedings, under appeal to the panel"
  why := "čl. 21 m) calls it a higher degree of suspicion based on collected evidence"

def necessity : OpenTerm Case where
  term := "samo ako se isti cilj ne može ostvariti drugom mjerom"
  source := kzp "čl. 145 st. 1"
  decidedBy := "the judge for preliminary proceedings, under appeal to the panel"
  why := "whether a milder measure is enough depends on the case"

def flight : OpenTerm Case where
  term := "druge okolnosti koje ukazuju na opasnost od bjekstva"
  source := kzp "čl. 146 st. 1 tač. a"
  decidedBy := "the police body for an arrest, the court for detention"
  why := "a prognosis from the circumstances"

def obstruction : OpenTerm Case where
  term := "osnovana bojazan … ili ako naročite okolnosti ukazuju da će ometati krivični postupak"
  source := kzp "čl. 146 st. 1 tač. b"
  decidedBy := "the police body for an arrest, the court for detention"
  why := "a prognosis from the circumstances"

def repetition : OpenTerm Case where
  term := "naročite okolnosti opravdavaju bojazan da će ponoviti krivično djelo"
  source := kzp "čl. 146 st. 1 tač. c"
  decidedBy := "the police body for an arrest, the court for detention"
  why := "a prognosis from the circumstances"

def publicOrder : OpenTerm Case where
  term := "u vanrednim okolnostima … stvarnom prijetnjom narušavanja javnog reda"
  source := kzp "čl. 146 st. 1 tač. d"
  decidedBy := "the police body for an arrest, the court for detention"
  why := "a prognosis from the circumstances"

/-- Tač. a. -/
def ReasonA (s : Case) : Prop := s.inHiding = true ∨ flight.Holds s

/-- 'bilo koji razlog predviđen u članu 146.': tač. c only from three years of prison, tač. d only from ten. -/
def Reason146 (s : Case) : Prop :=
  ReasonA s ∨ obstruction.Holds s ∨ (repetition.Holds s ∧ 3 ≤ s.maxSentence) ∨ (publicOrder.Holds s ∧ 10 ≤ s.maxSentence)

/-! ## The norms -/

/-- State Zakon o VSTV čl. 87 st. 1: a judge may not be "uhapšen ili zadržan u pritvoru … za mišljenja koja daje ili za
odluke koje donese u okviru svojih službenih dužnosti". It takes these cases out of the powers of the procedure law. -/
def opinionImmunity : Exception Case where
  source := ⟨.state, .law, "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", "čl. 87 st. 1"⟩
  holds s := s.person ≠ .other ∧ s.forOpinionOrDecision = true

/-- KZP FBiH čl. 153 st. 1: "Policijski organ može osobi oduzeti slobodu ako postoje osnovi sumnje da je ta osoba
počinila krivično djelo i ako postoji bilo koji razlog predviđen u članu 146. ovog Zakona". Conditions: grounds for
suspicion (or more) and one reason of čl. 146. No approval is asked for (čl. 2 st. 2: liberty may be limited 'samo pod
uvjetima koje propisuje ovaj zakon'). -/
def policeMayArrest : Norm Case Conduct where
  source := kzp "čl. 153 st. 1; čl. 146 st. 1"
  scope s := grounds.Holds s ∧ Reason146 s
  exceptions := [opinionImmunity]
  deontic := .permission fun _ c => c.deprived = some .policeArrest

/-- KZP FBiH čl. 146 st. 1: "Ako postoji osnovana sumnja da je određena osoba učinila krivično djelo pritvor joj se
može odrediti: …"; čl. 148 st. 1: "Pritvor se određuje rješenjem suda, a na prijedlog tužitelja."; čl. 145 st. 1: "samo
ako se isti cilj ne može ostvariti drugom mjerom"; st. 2: after hearing the suspect, 'osim u slučaju iz
člana 146. stav (1) tačka a)'. -/
def courtMayDetain : Norm Case Conduct where
  source := kzp "čl. 146 st. 1; čl. 148 st. 1; čl. 145 st. 1, 2"
  scope s := founded.Holds s ∧ Reason146 s ∧ necessity.Holds s ∧ s.proposed = true ∧ (s.heard = true ∨ ReasonA s)
  exceptions := [opinionImmunity]
  deontic := .permission fun _ c => c.deprived = some .courtDetention

/-- Constitution of the canton čl. V.C.8 st. 2: "Sudac suda u Kantonu ne može biti pritvoren ni lišen slobode bez
predhodnog odobrenja predsjednika najvišeg suda Kantona." Condition: a judge of a court in the canton. Unlike st. 1 it
names no act in office, so it covers every suspicion. The president has the rule of st. 3. -/
def judgeNeedsApproval : Norm Case Conduct where
  source := ⟨.canton "Unsko-sanski", .constitution, ustavUsk, ustavGazette, "čl. V.C.8 st. 2"⟩
  scope s := s.person = .judgeInCanton
  deontic := .duty fun _ c => c.deprived ≠ none → c.approvedByPresident = true

/-- Čl. V.C.8 st. 3: "Predsjednik najvišeg suda Kantona ne može biti pritvoren ni lišen slobode bez predhodnog odobrenja
sjednice tog suda." -/
def presidentNeedsApproval : Norm Case Conduct where
  source := ⟨.canton "Unsko-sanski", .constitution, ustavUsk, ustavGazette, "čl. V.C.8 st. 3"⟩
  scope s := s.person = .presidentOfCantonalCourt
  deontic := .duty fun _ c => c.deprived ≠ none → c.approvedBySession = true

/-- A judge suspected of a crime outside the office with up to five years of prison is in hiding; the prosecutor has
proposed detention. -/
def witness (p : Person) : Case := ⟨p, true, 5, true, false, false⟩

theorem not_defeated (p : Person) : ∀ e ∈ [opinionImmunity], ¬ e.holds (witness p) := by
  intro e he h
  cases List.mem_singleton.1 he
  exact absurd h.2 (by simp [witness])

theorem unsettled_across {a b : Norm Case Conduct} (ha : a.source.jurisdiction = .fbih)
    (hb : b.source.jurisdiction = .canton "Unsko-sanski") (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) :
    ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne (by rw [ha, hb]; simp) hya hyb

/-- **BIH-3463, second formalization**: the arrest. In `witness .judgeInCanton` the police may take the judge into
custody on the grounds of čl. 146 alone; the constitution of the canton forbids it without the approval of the
president of the cantonal court. The conduct that shows it is the arrest without that approval. -/
theorem conflict (h : Determined [grounds] (witness .judgeInCanton)) :
    GenuineConflict policeMayArrest judgeNeedsApproval :=
  ⟨witness .judgeInCanton,
    ⟨⟨⟨h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩, not_defeated _⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨some .policeArrest, false, false⟩, rfl, fun h => absurd (h (by simp)) (by simp)⟩,
    unsettled_across rfl rfl id id⟩

/-- The same for detention ordered by the court. -/
theorem conflict_detention (h : Determined [founded, necessity] (witness .judgeInCanton)) :
    GenuineConflict courtMayDetain judgeNeedsApproval :=
  ⟨witness .judgeInCanton,
    ⟨⟨⟨h _ (by simp), Or.inl (Or.inl rfl), h _ (by simp), rfl, Or.inr (Or.inl rfl)⟩, not_defeated _⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨some .courtDetention, false, false⟩, rfl, fun h => absurd (h (by simp)) (by simp)⟩,
    unsettled_across rfl rfl id id⟩

/-- The same for the president of the cantonal court (st. 3). -/
theorem conflict_president (h : Determined [grounds] (witness .presidentOfCantonalCourt)) :
    GenuineConflict policeMayArrest presidentNeedsApproval :=
  ⟨witness .presidentOfCantonalCourt,
    ⟨⟨⟨h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩, not_defeated _⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨some .policeArrest, false, false⟩, rfl, fun h => absurd (h (by simp)) (by simp)⟩,
    unsettled_across rfl rfl id id⟩

/-- KZP čl. 223 makes the prosecutor wait for an approval that a law or another general act asks for 'za krivično
gonjenje pojedinih osoba'. It stops the investigation and the charge and does not speak of liberty. If it were extended
to arrest, the police would have no power without the approval. -/
def policeMayArrestIfApproved : Norm Case Conduct :=
  { policeMayArrest with
    deontic := .permission fun s c => c.deprived = some .policeArrest ∧
      (s.person = .judgeInCanton → c.approvedByPresident = true) }

/-- Control: with čl. 223 so extended nothing would collide. -/
theorem no_collision_if_223_extended (s : Case) : ¬ Collide policeMayArrestIfApproved judgeNeedsApproval s := by
  rintro ⟨_, hd, c, hc, hn⟩
  exact hn fun _ => hc.2 hd.1

/-- Čl. V.C.14 st. 3 and VI.17 st. 3 leave the immunity of judges to the law of the Federation; read as an exception of
čl. V.C.8 st. 2. -/
def judgeNeedsApprovalRemitted : Norm Case Conduct :=
  { judgeNeedsApproval with
    exceptions := [⟨⟨.canton "Unsko-sanski", .constitution, ustavUsk, ustavGazette, "čl. V.C.14 st. 3; čl. VI.17 st. 3"⟩,
      fun s => s.person = .judgeInCanton⟩] }

/-- Control: so read, the paragraph governs no case at all, which is why it is not so read. The
amendments of 11/04 went through this part (they deleted čl. V.C.7 and changed čl. V.C.10) and left čl. V.C.8. -/
theorem remission_empties (s : Case) : ¬ judgeNeedsApprovalRemitted.applies s :=
  fun h => h.2 _ (List.mem_singleton.2 rfl) h.1

end BihLaw.Findings.Bih3463CrossCheck
