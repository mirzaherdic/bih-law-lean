import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1471: re-employment offer to a dismissed worker (Kanton 10 Zakon o radu čl. 96 st. 3, čl. 110 st. 3) vs public-sector admission only after a public notice and in the order of the list (Uredba o postupku prijema čl. 4 st. 1, čl. 12 st. 5)

Formalized in MH-1046, the counterpart of BIH-0051.

The cantonal Zakon o radu (Narodne novine Hercegbosanske županije 10/22, in force since 21. 9. 2022) and the Government's Uredba
o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji (4/23, in force since 20. 4. 2023), adopted under
čl. 20 st. 5 of the law. Both as published.

Modelling choices.
* Situation: one post filled, after 20. 4. 2023, by an employer the decree names (čl. 1 st. 1), with X, a worker it dismissed
  earlier. X accepts or does not accept the offer; X is or is not on the list of successful candidates, and in turn on it or not.
* Conduct: whether the post was filled on the basis of a public notice, and by whom.
* The law's 'ponuditi uposlenje' is read, as in BIH-0051, as an offer X can take by accepting it. If an invitation to apply to the
  notice were the offer, the law would be met and nothing would collide.
* **Čl. 15 of the decree** ('potrebno je dati prednost kandidatima koji po posebnom zakonu imaju prednost u zapošljavanju') is a
  parameter (`Priority`). `.notLabourLaw`, the better reading: the labour law is the general law of employment, not a 'poseban
  zakon', and čl. 96 st. 3 gives a claim to an offer, not a preference among applicants proved by documents enclosed with the
  application (čl. 15 st. 2). `.labourLawToo`: X, if a successful candidate, goes first. Čl. 15 speaks on either reading only of
  'kandidatima', those who applied, so it does not make X first where X did not apply. The conflict is proved on both readings
  (`conflict_either_way`). On the better one it also arises where X is on the list but not in turn (`collide_second_on_list`).
* Čl. 20 st. 4 of the law also asks for a notice; within the law the employer can publish it and still offer X the post first.
-/

namespace BihLaw.Findings.Bih1471

/-- Why X's contract was terminated. -/
inductive Ground where
  /-- 'iz ekonomskih, tehničkih ili organizacijskih razloga' (law čl. 96 st. 1 tač. a), no collective redundancy -/
  | individual
  /-- the same reasons, in a redundancy of čl. 109: an employer of more than 30 workers, at least five dismissals within three
  months -/
  | collective
  | other
  deriving Repr, DecidableEq

/-- One post filled by an employer of the decree (čl. 1 st. 1). -/
structure Filling where
  /-- A civil service body, a public educational institution, or another employer whose admission procedure a special regulation
  governs (decree čl. 1 st. 1 and 2). -/
  specialRegime : Bool
  /-- The admission is a case of decree čl. 5 tač. a–d. -/
  article5Case : Bool
  ground : Ground
  /-- Whole months since X's contract was terminated. -/
  monthsSinceDismissal : Nat
  /-- 's istim kvalifikacijama i stupnjem stručne spreme ili na istom radnom mjestu' -/
  sameQualificationsOrPost : Bool
  /-- X accepts the offer of employment. -/
  accepts : Bool
  /-- X applied and is on the list of successful candidates (decree čl. 12 st. 1, 3). -/
  onList : Bool
  /-- By points X is first on the list, or everybody before X has withdrawn (decree čl. 12 st. 5). -/
  inTurnByPoints : Bool
  deriving Repr

/-- Who gets the post. -/
inductive Hiree where
  /-- X, the worker dismissed earlier. -/
  | dismissed
  /-- The candidate, other than X, whose turn it is on the list. -/
  | nextOnList
  | other
  deriving Repr, DecidableEq

structure Conduct where
  /-- The admission rests on the mandatory public notice (decree čl. 4). -/
  notice : Bool
  hired : Hiree
  deriving Repr

/-- Two readings of 'poseban zakon' in decree čl. 15 st. 1. -/
inductive Priority where
  | notLabourLaw
  | labourLawToo
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw,
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 4/23", article }

/-- What both re-employment rules ask: if X accepts the offer, X gets the post. -/
def offered (s : Filling) (c : Conduct) : Prop := s.accepts = true → c.hired = .dismissed

/-- Law čl. 96 st. 3: "Ako u razdoblju od jedne godine od otkazivanja ugovora o radu u smislu stavka 1. točka a. ovoga članka
poslodavac namjerava uposliti radnika s istim kvalifikacijama i stupnjem stručne spreme ili na istom radnom mjestu, prije
upošljavanja drugih osoba dužan je ponuditi uposlenje onim radnicima čiji su ugovori o radu otkazani."

Priority, čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno": it yields to another law or a treaty, not
to a bylaw. Conditions: X dismissed for those reasons (a collective redundancy included), less than a year ago, the same
qualifications or post. -/
def reemployment96 : Norm Filling Conduct :=
  { source := lawSource "čl. 96 st. 3"
    enacted := 20220921
    scope := fun s => s.ground ≠ .other ∧ s.monthsSinceDismissal < 12 ∧ s.sameQualificationsOrPost = true
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty offered }

/-- Law čl. 110 st. 3: "Ako u razdoblju od jedne godine od otkazivanja ugovora o radu, u smislu članka 109. ovoga zakona, poslodavac
namjerava uposliti radnike s istim kvalifikacijama i stupnjem stručne spreme ili na istom radnom mjestu, prije upošljavanja drugih
osoba dužan je ponuditi uposlenje onim radnicima čiji su ugovori o radu otkazani." Conditions as in čl. 96 st. 3, for a collective
redundancy only. -/
def reemployment110 : Norm Filling Conduct :=
  { reemployment96 with
    source := lawSource "čl. 110 st. 3"
    scope := fun s => s.ground = .collective ∧ s.monthsSinceDismissal < 12 ∧ s.sameQualificationsOrPost = true }

/-- Decree čl. 5: "Iznimno od odredbe članka 4. ove Uredbe, … prijem u radni odnos vrši se bez provedene procedure obveznog javnog
oglašavanja u slučaju: a) … d) …". None of the points concerns re-employment. -/
def article5 : Exception Filling :=
  { source := decreeSource "čl. 5", holds := fun s => s.article5Case = true }

/-- It is X's turn on the list: by points, or, if the labour law counts as a 'poseban zakon', because X is on the list and has the
priority of čl. 15. -/
def InTurn (r : Priority) (s : Filling) : Prop :=
  s.onList = true ∧ (s.inTurnByPoints = true ∨ r = .labourLawToo)

/-- Decree čl. 4 st. 1: "Postupak prijema u radni odnos na određeno i neodređeno vrijeme kod poslodavaca iz članka 1. stavak (1) ove
Uredbe, vrši se na temelju provedene procedure obveznog javnog oglašavanja za prijem u radni odnos." Čl. 12 st. 5: "Poslodavac u
radni odnos prima onog kandidata koji se nalazi prvi na listi uspješnih kandidata, a ako on odustane i ne prihvati uposlenje
poslodavac prima u radni odnos slijedećeg kandidata s liste uspješnih kandidata." Čl. 15 st. 1 through `InTurn`.

Conditions: an employer under no special regime (čl. 1 st. 1 "osim ako postupak prijema u radni odnos nije reguliran posebnim
propisom", st. 2); the cases of čl. 5 excepted. Priority: the decree yields to a 'poseban propis' on the admission procedure, read,
as in BIH-0050, as a regulation other than the labour law it implements; čl. 96 st. 3 regulates no procedure either. -/
def inOrderOfList (r : Priority) : Norm Filling Conduct :=
  { source := decreeSource "čl. 4 st. 1, čl. 12 st. 5"
    enacted := 20230420
    scope := fun s => s.specialRegime = false
    exceptions := [article5]
    yields := fun src => src.act ≠ "Zakon o radu"
    deontic := .duty fun s c => c.notice = true ∧
      ((c.hired = .nextOnList ∧ ¬ InTurn r s) ∨ (c.hired = .dismissed ∧ InTurn r s)) }

/-- A cantonal public institution dismissed X in a collective redundancy five months ago and fills the same post for an indefinite
time. X accepts the offer but did not apply to the notice. -/
def witness : Filling :=
  { specialRegime := false, article5Case := false, ground := .collective, monthsSinceDismissal := 5,
    sameQualificationsOrPost := true, accepts := true, onList := false, inTurnByPoints := false }

/-- The decree governs every filling under no special regime and outside čl. 5. -/
theorem decree_applies {r : Priority} {s : Filling} (h : s.specialRegime = false) (h5 : s.article5Case = false) :
    (inOrderOfList r).applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  simp [inOrderOfList] at he
  subst he
  simp [article5, h5] at hs

/-- Where X accepts and it is not X's turn, no way of filling the post honours both. -/
theorem clash {r : Priority} {s : Filling} (ha : s.accepts = true) (ht : ¬ InTurn r s) :
    ∀ c, ¬ (offered s c ∧ c.notice = true ∧
      ((c.hired = .nextOnList ∧ ¬ InTurn r s) ∨ (c.hired = .dismissed ∧ InTurn r s))) := by
  intro c ⟨ho, _, h⟩
  have hx := ho ha
  rcases h with ⟨h, _⟩ | ⟨_, h⟩
  · rw [hx] at h; cases h
  · exact ht h

theorem not_inTurn_witness (r : Priority) : ¬ InTurn r witness := fun h => Bool.false_ne_true h.1

/-- The conflict on either reading of čl. 15, X not having applied. -/
theorem conflict_either_way (r : Priority) : GenuineConflict reemployment96 (inOrderOfList r) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Ground.noConfusion h, by decide, rfl⟩,
      decree_applies rfl rfl, clash rfl (not_inTurn_witness r)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => Rank.noConfusion h.1) (fun h => h rfl)⟩

/-- The witness in words: a public institution of the canton, under no special regime, dismissed X for organisational reasons five
months ago and now fills the same post permanently (no case of čl. 5). X accepts the offer but did not apply to the notice. The law
gives X the post before anybody else; the decree gives it to the first on the list. The ranks differ and neither norm yields to the
other, so nothing reconciles them. -/
theorem conflict : GenuineConflict reemployment96 (inOrderOfList .notLabourLaw) :=
  conflict_either_way .notLabourLaw

/-- The same for a collective redundancy under čl. 110 st. 3. -/
theorem conflict_110 (r : Priority) : GenuineConflict reemployment110 (inOrderOfList r) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
      decree_applies rfl rfl, clash rfl (not_inTurn_witness r)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => Rank.noConfusion h.1) (fun h => h rfl)⟩

/-- On the better reading of čl. 15 the norms also collide where X applied and is on the list, but not in turn. -/
theorem collide_second_on_list :
    Collide reemployment96 (inOrderOfList .notLabourLaw) { witness with onList := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Ground.noConfusion h, by decide, rfl⟩, decree_applies rfl rfl,
    clash rfl fun h => h.2.elim Bool.false_ne_true (fun h => Priority.noConfusion h)⟩

/-- Where it is X's turn, admitting X after the notice honours both. -/
theorem no_collision_in_turn (r : Priority) (s : Filling) (h : InTurn r s) :
    ¬ Collide reemployment96 (inOrderOfList r) s :=
  fun ⟨_, _, hc⟩ => hc ⟨true, .dismissed⟩ ⟨fun _ => rfl, rfl, Or.inr ⟨rfl, h⟩⟩

/-- *Lex superior* decides for the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (r : Priority) (s : Filling) (ha : reemployment96.applies s) (hb : (inOrderOfList r).applies s) :
    Prevails reemployment96 (inOrderOfList r) s :=
  (superior_beats_posterior (a := reemployment96) (b := inOrderOfList r) rfl
    (show Rank.law.Above Rank.bylaw by decide)
    (fun h => Rank.noConfusion h.1) (fun h => h) ha hb).2

end BihLaw.Findings.Bih1471
